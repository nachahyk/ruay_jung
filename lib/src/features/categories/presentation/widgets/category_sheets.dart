import 'package:flutter/material.dart';

import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/theme/app_colors.dart';

/// The first palette color no existing category already shows, so a new
/// category doesn't clash with the others by default.
Color _firstUnusedColor(List<Category> existing) {
  final used = {
    for (final c in existing)
      categoryStyle(id: c.id, name: c.name, isIncome: c.kind == TransactionKind.income, color: c.color)
          .color
          .toARGB32(),
  };
  return categoryPalette.firstWhere((c) => !used.contains(c.toARGB32()), orElse: () => categoryPalette.first);
}

/// "New category": a name and a color. Opened over the whole app (a floating
/// nav bar can't cover it). Returns null if dismissed.
Future<({String name, Color color})?> showNewCategorySheet(BuildContext context, {required List<Category> existing}) {
  return showModalBottomSheet<({String name, Color color})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _NewCategorySheet(initialColor: _firstUnusedColor(existing)),
  );
}

/// "Edit category" from Budgets: this month's budget and the color. Returns
/// the budget typed (null if left empty) and the color, or null if dismissed.
Future<({double? budget, Color color})?> showEditCategorySheet(
  BuildContext context, {
  required Category category,
  required double? budget,
}) {
  return showModalBottomSheet<({double? budget, Color color})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _EditCategorySheet(category: category, budget: budget),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
  }
}

class _NewCategorySheet extends StatefulWidget {
  const _NewCategorySheet({required this.initialColor});

  final Color initialColor;

  @override
  State<_NewCategorySheet> createState() => _NewCategorySheetState();
}

class _NewCategorySheetState extends State<_NewCategorySheet> {
  final _name = TextEditingController();
  late Color _color = widget.initialColor;
  bool _showNameError = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    Navigator.of(context).pop((name: name, color: _color));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return _SheetFrame(children: [
      Text(l10n.transactionFormNewCategoryTitle,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.ink)),
      const SizedBox(height: 16),
      Row(
        children: [
          CategoryAvatar(style: categoryStyle(id: '', name: _name.text, color: colorToHex(_color)), size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              onChanged: (_) => setState(() => _showNameError = false),
              decoration: InputDecoration(
                labelText: l10n.transactionFormNewCategoryNameLabel,
                errorText: _showNameError ? l10n.transactionFormNewCategoryNameRequired : null,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text(l10n.categoryColorLabel, style: TextStyle(fontSize: 12.5, color: colors.inkMuted)),
      const SizedBox(height: 10),
      CategoryColorPicker(selected: _color, onChanged: (c) => setState(() => _color = c)),
      const SizedBox(height: 22),
      FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
    ]);
  }
}

class _EditCategorySheet extends StatefulWidget {
  const _EditCategorySheet({required this.category, required this.budget});

  final Category category;
  final double? budget;

  @override
  State<_EditCategorySheet> createState() => _EditCategorySheetState();
}

class _EditCategorySheetState extends State<_EditCategorySheet> {
  late final _budget = TextEditingController(text: widget.budget?.toStringAsFixed(0) ?? '');
  late Color _color = categoryStyle(
    id: widget.category.id,
    name: widget.category.name,
    isIncome: widget.category.kind == TransactionKind.income,
    color: widget.category.color,
  ).color;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  void _save() {
    final cleaned = _budget.text.replaceAll(RegExp(r'[,\s฿]'), '');
    final amount = double.tryParse(cleaned);
    Navigator.of(context).pop((budget: amount != null && amount > 0 ? amount : null, color: _color));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final style = categoryStyle(id: widget.category.id, name: widget.category.name, color: colorToHex(_color));
    return _SheetFrame(children: [
      Text(l10n.categoryEditTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.ink)),
      const SizedBox(height: 14),
      Row(
        children: [
          CategoryAvatar(style: style, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Text(widget.category.name,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.ink)),
          ),
        ],
      ),
      if (widget.category.kind == TransactionKind.expense) ...[
        const SizedBox(height: 16),
        TextField(
          controller: _budget,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: l10n.budgetsAmountLabel, prefixText: '฿ '),
        ),
      ],
      const SizedBox(height: 18),
      Text(l10n.categoryColorLabel, style: TextStyle(fontSize: 12.5, color: colors.inkMuted)),
      const SizedBox(height: 10),
      CategoryColorPicker(selected: _color, onChanged: (c) => setState(() => _color = c)),
      const SizedBox(height: 22),
      FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
    ]);
  }
}
