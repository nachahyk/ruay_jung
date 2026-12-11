import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/core/utils/formatters.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_cubit.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_state.dart';
import 'package:ruay_jung/src/features/categories/presentation/widgets/category_sheets.dart';
import 'package:ruay_jung/src/features/budgets/presentation/controllers/budgets_cubit.dart';
import 'package:ruay_jung/src/features/budgets/presentation/controllers/budgets_state.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_cubit.dart';

/// This month's budgets: the total and how much of it is spent, where the
/// money went (a donut by category), then each category's progress — tap
/// one to set or change its budget.
class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  late final DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    context.read<CategoriesCubit>().loadCategories();
    context.read<BudgetsCubit>().loadBudgets(_month);
    context.read<TransactionsCubit>().loadTransactions();
  }

  /// Budget and color for one category, in one sheet.
  Future<void> _editCategory(Category category, double? currentBudget) async {
    final result = await showEditCategorySheet(context, category: category, budget: currentBudget);
    if (result == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final budgets = context.read<BudgetsCubit>();
    final categories = context.read<CategoriesCubit>();
    final budget = result.budget;
    if (budget != null && budget != currentBudget) {
      budgets.setBudget(categoryId: category.id, amount: budget);
    }
    final hex = colorToHex(result.color);
    final shownBefore = categoryStyle(id: category.id, name: category.name, color: category.color).color;
    if (category.color != hex && shownBefore.toARGB32() != result.color.toARGB32()) {
      try {
        await categories.updateCategoryColor(category.id, hex);
      } catch (_) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.commonSomethingWentWrong)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final categoriesState = context.watch<CategoriesCubit>().state;
    final budgetsState = context.watch<BudgetsCubit>().state;
    final transactions = context.watch<TransactionsCubit>().state;
    final isLoading = (categoriesState.status == CategoriesStatus.loading && categoriesState.categories.isEmpty) ||
        (budgetsState.status == BudgetsStatus.loading && budgetsState.budgets.isEmpty);

    final categories = categoriesState.expenseCategories;
    final rows = [
      for (final category in categories)
        (
          category: category,
          style: categoryStyle(id: category.id, name: category.name, color: category.color),
          spent: transactions.spentOnCategoryInMonth(category.id, _month),
          budget: budgetsState.forCategory(category.id),
        ),
    ];
    final totalBudget = budgetsState.budgets.fold(0.0, (sum, b) => sum + b.amount);
    final totalSpent = rows.fold(0.0, (sum, r) => sum + r.spent);
    final slices = [
      for (final r in rows)
        if (r.spent > 0) (label: r.category.name, value: r.spent, color: r.style.color),
    ]..sort((a, b) => b.value.compareTo(a.value));

    return RjHeroPage(
      title: l10n.budgetsTitle,
      onRefresh: () => Future.wait([
        context.read<CategoriesCubit>().loadCategories(),
        context.read<BudgetsCubit>().loadBudgets(_month),
        context.read<TransactionsCubit>().loadTransactions(),
      ]),
      hero: _BudgetHeadline(totalBudget: totalBudget, totalSpent: totalSpent),
      overlap: slices.isEmpty ? null : _BreakdownCard(slices: slices, total: totalSpent),
      children: isLoading
          ? const [SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))]
          : categories.isEmpty
              ? [
                  RjCard(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Column(
                      children: [
                        Icon(Icons.pie_chart_outline, size: 40, color: colors.goldBright),
                        const SizedBox(height: 14),
                        Text(l10n.budgetsEmptyTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.ink)),
                        const SizedBox(height: 6),
                        Text(l10n.budgetsEmptyBody,
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: colors.inkMuted)),
                      ],
                    ),
                  ),
                ]
              : [
                  RjSectionHeader(title: l10n.budgetsCategories),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                    child: Text(l10n.budgetsSubtitle, style: TextStyle(fontSize: 12.5, color: colors.onCoverMuted, height: 1.4)),
                  ),
                  for (final r in rows) ...[
                    _CategoryBudgetRow(
                      category: r.category,
                      style: r.style,
                      spent: r.spent,
                      budget: r.budget,
                      onTap: () => _editCategory(r.category, r.budget),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
    );
  }
}

class _BudgetHeadline extends StatelessWidget {
  const _BudgetHeadline({required this.totalBudget, required this.totalSpent});

  final double totalBudget;
  final double totalSpent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final ratio = totalBudget <= 0 ? 0.0 : (totalSpent / totalBudget).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.budgetsTotal, style: TextStyle(fontSize: 13.5, color: colors.onHeroMuted)),
        const SizedBox(height: 4),
        Text(
          Formatters.baht(totalBudget),
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: colors.onHero, letterSpacing: -0.5),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.budgetsSpentOf(Formatters.baht(totalSpent), Formatters.baht(totalBudget)),
          style: TextStyle(fontSize: 13, color: colors.onHero),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: colors.onHero.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(totalSpent > totalBudget && totalBudget > 0 ? colors.clay : colors.gold),
          ),
        ),
      ],
    );
  }
}

typedef _Slice = ({String label, double value, Color color});

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.slices, required this.total});

  final List<_Slice> slices;
  final double total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return RjCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.budgetsBreakdown, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.ink)),
          const SizedBox(height: 16),
          Center(
            child: SizedBox.square(
              dimension: 180,
              child: Semantics(
                label: [for (final s in slices) '${s.label} ${Formatters.baht(s.value)}'].join(', '),
                child: CustomPaint(
                  painter: _DonutPainter(slices: slices, total: total, track: colors.pageLine),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.budgetsSpentLabel, style: TextStyle(fontSize: 12, color: colors.inkMuted)),
                        Text(Formatters.baht(total), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: colors.ink)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            runSpacing: 10,
            children: [
              for (final s in slices)
                FractionallySizedBox(
                  widthFactor: 0.5,
                  child: Row(
                    children: [
                      Container(width: 4, height: 28, decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: colors.ink)),
                            Text(
                              '${(s.value / total * 100).round()}% · ${Formatters.baht(s.value)}',
                              style: TextStyle(fontSize: 11, color: colors.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.slices, required this.total, required this.track});

  final List<_Slice> slices;
  final double total;
  final Color track;

  static const _stroke = 26.0;
  static const _gap = 0.04; // radians between slices

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(arcRect, 0, math.pi * 2, false, paint..color = track);
    if (total <= 0) return;

    var start = -math.pi / 2;
    final gap = slices.length > 1 ? _gap : 0.0;
    for (final slice in slices) {
      final sweep = slice.value / total * math.pi * 2;
      if (sweep > gap) {
        canvas.drawArc(arcRect, start + gap / 2, sweep - gap, false, paint..color = slice.color);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.slices != slices || old.total != total || old.track != track;
}

class _CategoryBudgetRow extends StatelessWidget {
  const _CategoryBudgetRow({
    required this.category,
    required this.style,
    required this.spent,
    required this.budget,
    required this.onTap,
  });

  final Category category;
  final CategoryStyle style;
  final double spent;
  final double? budget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final budget = this.budget;
    final ratio = budget == null || budget <= 0 ? 0.0 : spent / budget;
    final barColor = ratio >= 1 ? colors.clay : (ratio >= 0.85 ? colors.gold : colors.emerald);

    return RjCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      child: Row(
        children: [
          CategoryAvatar(style: style, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: colors.ink),
                      ),
                    ),
                    Text(Formatters.baht(spent), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.ink)),
                  ],
                ),
                const SizedBox(height: 8),
                if (budget == null)
                  Row(
                    children: [
                      Icon(Icons.add_circle_outline, size: 14, color: colors.goldBright),
                      const SizedBox(width: 4),
                      Text(l10n.budgetsNotSet,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.goldBright)),
                    ],
                  )
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: colors.pageLine,
                      valueColor: AlwaysStoppedAnimation(barColor),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${(ratio * 100).round()}% · ${Formatters.baht(budget)}',
                          style: TextStyle(fontSize: 11.5, color: colors.inkMuted),
                        ),
                      ),
                      Text(
                        spent <= budget
                            ? l10n.budgetsLeft(Formatters.baht(budget - spent))
                            : l10n.budgetsOver(Formatters.baht(spent - budget)),
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: spent <= budget ? colors.emerald : colors.clay),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
