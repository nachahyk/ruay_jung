import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/core/utils/formatters.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/routes/app_routes.dart';
import 'package:ruay_jung/src/features/budgets/presentation/controllers/budgets_cubit.dart';
import 'package:ruay_jung/src/features/budgets/presentation/controllers/budgets_state.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_cubit.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_state.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_cubit.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_state.dart';

/// The daily-driver screen: this month's budget as the headline, what's
/// left of it and the last 7 days of spending in the card below, then the
/// month's totals and the categories eating most of it.
class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  late final DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    context.read<TransactionsCubit>().loadTransactions();
    context.read<CategoriesCubit>().loadCategories();
    context.read<BudgetsCubit>().loadBudgets(_month);
  }

  Future<void> _refresh() => Future.wait([
        context.read<TransactionsCubit>().loadTransactions(),
        context.read<CategoriesCubit>().loadCategories(),
        context.read<BudgetsCubit>().loadBudgets(_month),
      ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final transactionsState = context.watch<TransactionsCubit>().state;
    final categoriesState = context.watch<CategoriesCubit>().state;
    final budgetsState = context.watch<BudgetsCubit>().state;

    final isFirstLoad = transactionsState.status != TransactionsStatus.loaded &&
        transactionsState.transactions.isEmpty &&
        (categoriesState.status == CategoriesStatus.loading || transactionsState.status == TransactionsStatus.loading ||
            budgetsState.status == BudgetsStatus.loading);

    final now = DateTime.now();
    final income = transactionsState.incomeInMonth(_month);
    final expense = transactionsState.expenseInMonth(_month);
    final totalBudget = budgetsState.budgets.fold(0.0, (sum, b) => sum + b.amount);
    final remaining = totalBudget - expense;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final daysLeft = (daysInMonth - now.day + 1).clamp(1, daysInMonth);
    final monthLabel = Formatters.month(_month);

    return RjHeroPage(
      title: l10n.overviewTitle,
      onRefresh: _refresh,
      hero: _Headline(
        label: totalBudget > 0 ? l10n.overviewBudgetFor(monthLabel) : l10n.overviewSpentIn(monthLabel),
        amount: totalBudget > 0 ? totalBudget : expense,
        chips: [
          RjHeroChip(icon: Icons.event_outlined, label: l10n.overviewDaysLeft(daysLeft)),
          if (remaining > 0)
            RjHeroChip(
              icon: Icons.savings_outlined,
              label: l10n.overviewPerDay(Formatters.baht(remaining / daysLeft)),
            ),
        ],
      ),
      overlap: isFirstLoad
          ? const RjCard(child: SizedBox(height: 180, child: Center(child: CircularProgressIndicator())))
          : _BudgetCard(
              hasBudgets: totalBudget > 0,
              remaining: remaining,
              transactions: transactionsState.transactions,
              today: DateTime(now.year, now.month, now.day),
            ),
      children: isFirstLoad
          ? const []
          : [
              RjSectionHeader(title: l10n.overviewThisMonth),
              Row(
                children: [
                  Expanded(child: _MiniStat(label: l10n.overviewIncome, value: income, tone: _Tone.positive, icon: Icons.south_west)),
                  const SizedBox(width: 10),
                  Expanded(child: _MiniStat(label: l10n.overviewExpense, value: expense, tone: _Tone.negative, icon: Icons.north_east)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(
                      label: l10n.overviewSaved,
                      value: income - expense,
                      tone: income - expense >= 0 ? _Tone.positive : _Tone.negative,
                      icon: Icons.savings_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              RjSectionHeader(
                title: l10n.overviewTopCategories,
                actionLabel: l10n.overviewSeeAll,
                onAction: () => context.go(AppRoutes.budgets),
              ),
              _TopCategories(
                categories: categoriesState.expenseCategories,
                transactions: transactionsState,
                month: _month,
              ),
            ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.label, required this.amount, required this.chips});

  final String label;
  final double amount;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 13.5, color: colors.onHeroMuted)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            Formatters.baht(amount),
            style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: colors.onHero, letterSpacing: -0.5),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    );
  }
}

/// Remaining budget on a colored strip, then the last 7 days of spending
/// as bars, then today's and yesterday's totals.
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.hasBudgets, required this.remaining, required this.transactions, required this.today});

  final bool hasBudgets;
  final double remaining;
  final List<Transaction> transactions;
  final DateTime today;

  double _spentOn(DateTime day) => transactions
      .where((t) =>
          t.kind == TransactionKind.expense &&
          t.occurredOn.year == day.year &&
          t.occurredOn.month == day.month &&
          t.occurredOn.day == day.day)
      .fold(0.0, (sum, t) => sum + t.amount);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    final spent = [for (final day in days) _spentOn(day)];

    final Widget strip;
    if (!hasBudgets) {
      strip = Material(
        color: colors.goldTint,
        child: InkWell(
          onTap: () => context.go(AppRoutes.budgets),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.pie_chart_outline, color: colors.goldBright),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.overviewSetBudgetsHint,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.ink),
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.goldBright),
              ],
            ),
          ),
        ),
      );
    } else {
      final over = remaining < 0;
      strip = Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        color: over ? colors.clay : colors.emerald,
        child: Column(
          children: [
            Text(
              over ? l10n.overviewOverBudget : l10n.overviewRemaining,
              style: TextStyle(fontSize: 13, color: colors.onAccent.withValues(alpha: 0.85)),
            ),
            const SizedBox(height: 2),
            Text(
              Formatters.baht(remaining.abs()),
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: colors.onAccent, letterSpacing: 0.3),
            ),
          ],
        ),
      );
    }

    return RjCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          strip,
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.overviewLast7Days, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: colors.inkMuted)),
                const SizedBox(height: 12),
                _WeekBars(days: days, amounts: spent),
                Divider(height: 28, color: colors.pageLine),
                Row(
                  children: [
                    Expanded(child: _DayTotal(label: l10n.overviewToday, amount: spent.last, color: colors.clay)),
                    Container(width: 1, height: 34, color: colors.pageLine),
                    Expanded(child: _DayTotal(label: l10n.overviewYesterday, amount: spent[5], color: colors.ink)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days, required this.amounts});

  final List<DateTime> days;
  final List<double> amounts;

  static const _maxBarHeight = 84.0;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final peak = amounts.fold(0.0, (a, b) => a > b ? a : b);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, day) in days.indexed)
          Expanded(
            child: Tooltip(
              message: '${Formatters.day(day)} · ${Formatters.baht(amounts[index])}',
              child: Column(
                children: [
                  SizedBox(
                    height: _maxBarHeight,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        width: 10,
                        // A sliver of bar even on a zero day keeps the rhythm.
                        height: peak <= 0 ? 4 : (amounts[index] / peak * _maxBarHeight).clamp(4.0, _maxBarHeight),
                        decoration: BoxDecoration(
                          color: index == days.length - 1 ? colors.gold : colors.inkFaint.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: index == days.length - 1 ? FontWeight.w800 : FontWeight.w500,
                      color: index == days.length - 1 ? colors.ink : colors.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DayTotal extends StatelessWidget {
  const _DayTotal({required this.label, required this.amount, required this.color});

  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      children: [
        Text(label.toUpperCase(), style: TextStyle(fontSize: 11, letterSpacing: 0.6, color: colors.inkFaint)),
        const SizedBox(height: 4),
        Text(Formatters.baht(amount), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

enum _Tone { positive, negative }

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.tone, required this.icon});

  final String label;
  final double value;
  final _Tone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = tone == _Tone.positive ? colors.emerald : colors.clay;
    return RjCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 10),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: colors.inkMuted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(Formatters.baht(value), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
          ),
        ],
      ),
    );
  }
}

/// Up to four expense categories with the most spent this month, each with
/// its change against last month.
class _TopCategories extends StatelessWidget {
  const _TopCategories({required this.categories, required this.transactions, required this.month});

  final List<Category> categories;
  final TransactionsState transactions;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final lastMonth = DateTime(month.year, month.month - 1, 1);
    // Compare like with like: this month so far against last month up to the
    // same day — not a few days of this month against all of last month,
    // which would make every category look far down early in the month.
    final today = DateTime.now().day;
    double lastMonthToDate(String categoryId) => transactions
        .inMonth(lastMonth)
        .where((t) => t.categoryId == categoryId && t.kind == TransactionKind.expense && t.occurredOn.day <= today)
        .fold(0.0, (sum, t) => sum + t.amount);
    final ranked = [
      for (final category in categories)
        (category: category, spent: transactions.spentOnCategoryInMonth(category.id, month)),
    ].where((e) => e.spent > 0).toList()
      ..sort((a, b) => b.spent.compareTo(a.spent));

    if (ranked.isEmpty) {
      return RjCard(
        child: Row(
          children: [
            Icon(Icons.inbox_outlined, color: colors.inkFaint),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.overviewNoSpending, style: TextStyle(color: colors.inkMuted))),
          ],
        ),
      );
    }

    final top = ranked.take(4).toList();
    Widget tile(int i) => _CategoryTile(
          category: top[i].category,
          spent: top[i].spent,
          lastMonth: lastMonthToDate(top[i].category.id),
          onTap: () => context.go(AppRoutes.budgets),
        );
    // Rows of two, each sized to its content (not a fixed aspect ratio, so
    // large text or long names never overflow), tiles in a row kept equal.
    return Column(
      children: [
        for (var i = 0; i < top.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(i)),
                const SizedBox(width: 12),
                Expanded(child: i + 1 < top.length ? tile(i + 1) : const SizedBox()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.spent, required this.lastMonth, required this.onTap});

  final Category category;
  final double spent;
  final double lastMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final style = categoryStyle(id: category.id, name: category.name, color: category.color);

    final Widget delta;
    if (lastMonth <= 0) {
      delta = Text(l10n.overviewNewThisMonth, style: TextStyle(fontSize: 11, color: colors.inkFaint));
    } else {
      final change = (spent - lastMonth) / lastMonth * 100;
      // Spending less than last month is the good direction.
      final good = change <= 0;
      delta = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(good ? Icons.arrow_downward : Icons.arrow_upward, size: 12, color: good ? colors.emerald : colors.clay),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              l10n.overviewVsLastMonth(change.abs().round().toString()),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: good ? colors.emerald : colors.clay),
            ),
          ),
        ],
      );
    }

    return RjCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CategoryAvatar(style: style, size: 52),
          const SizedBox(height: 10),
          Text(
            category.name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.4, color: colors.ink),
          ),
          const SizedBox(height: 4),
          Text(Formatters.baht(spent), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: colors.inkMuted)),
          const SizedBox(height: 4),
          delta,
        ],
      ),
    );
  }
}
