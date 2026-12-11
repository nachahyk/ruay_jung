import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/core/utils/formatters.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/routes/app_routes.dart';
import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';
import 'package:ruay_jung/src/features/recurring/presentation/controllers/recurring_cubit.dart';
import 'package:ruay_jung/src/features/recurring/presentation/repeat_labels.dart';
import 'package:ruay_jung/src/features/accounts/domain/entities/account.dart';
import 'package:ruay_jung/src/features/accounts/presentation/controllers/accounts_cubit.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_cubit.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_cubit.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_state.dart';

/// Every transaction, newest first, grouped by day under a running
/// headline of this month's income and expense.
class TransactionsListPage extends StatefulWidget {
  const TransactionsListPage({super.key});

  @override
  State<TransactionsListPage> createState() => _TransactionsListPageState();
}

class _TransactionsListPageState extends State<TransactionsListPage> {
  @override
  void initState() {
    super.initState();
    // Categories and accounts are needed for each row's name/icon/account —
    // loaded here too, so the list is complete even when this is the first
    // tab opened (not only after Overview has loaded them).
    context.read<TransactionsCubit>().loadTransactions();
    context.read<CategoriesCubit>().loadCategories();
    context.read<AccountsCubit>().loadAccounts();
    context.read<RecurringCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final state = context.watch<TransactionsCubit>().state;
    final categories = {for (final c in context.watch<CategoriesCubit>().state.categories) c.id: c};
    final accounts = {for (final a in context.watch<AccountsCubit>().state.accounts) a.id: a};
    final recurring = context.watch<RecurringCubit>().state.items;
    final now = DateTime.now();
    final month = DateTime(now.year, now.month, 1);

    final List<Widget> body;
    if (state.status == TransactionsStatus.loading && state.transactions.isEmpty) {
      body = const [SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))];
    } else if (state.status == TransactionsStatus.error && state.transactions.isEmpty) {
      body = [_Message(icon: Icons.cloud_off_outlined, title: state.error ?? l10n.transactionsLoadError)];
    } else if (state.transactions.isEmpty) {
      body = [_Message(icon: Icons.receipt_long_outlined, title: l10n.transactionsEmptyTitle, body: l10n.transactionsEmptyBody)];
    } else {
      body = [
        if (recurring.isNotEmpty) ...[
          RjSectionHeader(title: l10n.transactionsRepeating),
          RjCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (index, rule) in recurring.indexed) ...[
                  if (index > 0) Divider(height: 1, indent: 72, color: colors.pageLine),
                  _RecurringRow(rule: rule, category: categories[rule.categoryId]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
        ],
        for (final day in _groupByDay(state.transactions)) ...[
          _DayHeader(day: day.date, net: day.net, today: DateTime(now.year, now.month, now.day)),
          RjCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (index, transaction) in day.items.indexed) ...[
                  if (index > 0) Divider(height: 1, indent: 72, color: colors.pageLine),
                  _TransactionRow(
                    transaction: transaction,
                    category: categories[transaction.categoryId],
                    account: accounts[transaction.accountId],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ];
    }

    return RjHeroPage(
      title: l10n.transactionsTitle,
      onRefresh: () => context.read<TransactionsCubit>().loadTransactions(),
      hero: Row(
        children: [
          Expanded(child: _HeroTotal(label: l10n.overviewIncome, amount: state.incomeInMonth(month), sign: '+')),
          Container(width: 1, height: 40, color: colors.onHero.withValues(alpha: 0.15)),
          const SizedBox(width: 16),
          Expanded(child: _HeroTotal(label: l10n.overviewExpense, amount: state.expenseInMonth(month), sign: '−')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.transactionNew),
        icon: const Icon(Icons.add),
        label: Text(l10n.transactionsAdd),
        shape: const StadiumBorder(),
      ),
      children: body,
    );
  }

  static List<({DateTime date, List<Transaction> items, double net})> _groupByDay(List<Transaction> transactions) {
    final sorted = [...transactions]..sort((a, b) => b.occurredOn.compareTo(a.occurredOn));
    final groups = <({DateTime date, List<Transaction> items, double net})>[];
    for (final t in sorted) {
      final date = DateTime(t.occurredOn.year, t.occurredOn.month, t.occurredOn.day);
      if (groups.isEmpty || groups.last.date != date) {
        groups.add((date: date, items: [t], net: t.signedAmount));
      } else {
        final last = groups.removeLast();
        groups.add((date: date, items: [...last.items, t], net: last.net + t.signedAmount));
      }
    }
    return groups;
  }
}

class _HeroTotal extends StatelessWidget {
  const _HeroTotal({required this.label, required this.amount, required this.sign});

  final String label;
  final double amount;
  final String sign;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label · ${l10n.transactionsThisMonth}', style: TextStyle(fontSize: 12.5, color: colors.onHeroMuted)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '$sign${Formatters.baht(amount)}',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: colors.onHero),
          ),
        ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.net, required this.today});

  final DateTime day;
  final double net;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final label = switch (today.difference(day).inDays) {
      0 => l10n.overviewToday,
      1 => l10n.overviewYesterday,
      _ => Formatters.day(day),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: colors.onCover)),
          ),
          Text(
            '${net >= 0 ? '+' : '−'}${Formatters.baht(net.abs())}',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: colors.onCoverMuted),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction, required this.category, required this.account});

  final Transaction transaction;
  final Category? category;
  final Account? account;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isIncome = transaction.kind == TransactionKind.income;
    final style = categoryStyle(
      id: transaction.categoryId,
      name: category?.name ?? '',
      isIncome: isIncome,
      color: category?.color,
    );
    final title = transaction.note?.isNotEmpty == true ? transaction.note! : (category?.name ?? '—');
    final subtitle = [
      if (transaction.note?.isNotEmpty == true && category != null) category!.name,
      if (account != null) account!.name,
    ].join(' · ');

    return InkWell(
      onTap: () => context.push(AppRoutes.transactionEdit(transaction.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CategoryAvatar(style: style, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: colors.ink),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: colors.inkMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${isIncome ? '+' : '−'}${Formatters.baht(transaction.amount)}',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isIncome ? colors.emerald : colors.clay),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, this.body});

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return RjCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: colors.goldTint, shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: colors.goldBright),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.ink)),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(body!, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: colors.inkMuted)),
          ],
        ],
      ),
    );
  }
}

/// One repeating transaction: what, how often, when next. Tap to stop it.
class _RecurringRow extends StatelessWidget {
  const _RecurringRow({required this.rule, required this.category});

  final RecurringTransaction rule;
  final Category? category;

  Future<void> _confirmStop(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final stop = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                rule.note?.isNotEmpty == true ? rule.note! : (category?.name ?? '—'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.ink),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.recurringNext(repeatLabel(l10n, rule.frequency), Formatters.day(rule.nextOn)),
                style: TextStyle(fontSize: 13, color: colors.inkMuted),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: colors.clay, foregroundColor: colors.onAccent),
                onPressed: () => Navigator.of(sheetContext).pop(true),
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(l10n.recurringStop),
              ),
              TextButton(onPressed: () => Navigator.of(sheetContext).pop(false), child: Text(l10n.commonCancel)),
            ],
          ),
        ),
      ),
    );
    if (stop != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<RecurringCubit>().stop(rule.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.recurringStopped)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.commonSomethingWentWrong)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final isIncome = rule.kind == TransactionKind.income;
    final style = categoryStyle(
      id: rule.categoryId,
      name: category?.name ?? '',
      isIncome: isIncome,
      color: category?.color,
    );
    return InkWell(
      onTap: () => _confirmStop(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CategoryAvatar(style: style, size: 42),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: colors.card, shape: BoxShape.circle),
                    child: Icon(Icons.repeat, size: 13, color: colors.goldBright),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rule.note?.isNotEmpty == true ? rule.note! : (category?.name ?? '—'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: colors.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.recurringNext(repeatLabel(l10n, rule.frequency), Formatters.day(rule.nextOn)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${isIncome ? '+' : '−'}${Formatters.baht(rule.amount)}',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isIncome ? colors.emerald : colors.clay),
            ),
          ],
        ),
      ),
    );
  }
}
