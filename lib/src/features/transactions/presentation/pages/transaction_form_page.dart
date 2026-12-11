import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/core/widgets/rj_page_header.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/routes/app_routes.dart';
import 'package:ruay_jung/src/features/categories/presentation/widgets/category_sheets.dart';
import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';
import 'package:ruay_jung/src/features/recurring/presentation/controllers/recurring_cubit.dart';
import 'package:ruay_jung/src/features/recurring/presentation/repeat_labels.dart';
import 'package:ruay_jung/src/features/accounts/presentation/controllers/accounts_cubit.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_cubit.dart';
import 'package:ruay_jung/src/features/categories/presentation/controllers/categories_state.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_cubit.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_state.dart';

/// Add/Edit form for a single transaction. When [transactionId] is null
/// this creates a new one; otherwise it edits the existing one, looked up
/// from `TransactionsCubit`'s already-loaded list.
class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({super.key, this.transactionId, this.template});

  final String? transactionId;

  /// For "Repeat this transaction": a new transaction pre-filled from this
  /// one (amount, kind, category, account, note), dated today.
  final Transaction? template;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountKey = GlobalKey(debugLabel: 'amount');
  final _categoryKey = GlobalKey(debugLabel: 'category');
  final _accountKey = GlobalKey(debugLabel: 'account');

  /// How a new transaction repeats; null = it doesn't.
  RecurrenceFrequency? _repeat;

  /// Set after a Save attempt with something missing, so the inline hints
  /// only appear once they explain why nothing was saved.
  bool _showMissing = false;

  /// Reads an amount the way people type it: "1,200", "1 200", "฿1200",
  /// "12.50" — `double.tryParse` alone rejects the thousands separator.
  static double? parseAmount(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[,\s฿]'), '');
    final value = double.tryParse(cleaned);
    return (value == null || value <= 0) ? null : value;
  }

  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  Transaction? _editing;
  TransactionKind _kind = TransactionKind.expense;
  String? _categoryId;
  String? _accountId;
  DateTime _occurredOn = DateTime.now();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Opened straight from a deep link or the Overview, these may not be
    // loaded yet — the pickers need them.
    context.read<CategoriesCubit>().loadCategories();
    context.read<AccountsCubit>().loadAccounts();
    // Editing by link (or a refresh) before the list was ever loaded: load it,
    // and the form fills itself in once this transaction arrives.
    final transactions = context.read<TransactionsCubit>();
    if (widget.transactionId != null && transactions.state.transactions.isEmpty) {
      transactions.loadTransactions();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _initFromExisting(Transaction transaction) {
    _editing = transaction;
    _amountController.text = transaction.amount.toStringAsFixed(0);
    _noteController.text = transaction.note ?? '';
    _kind = transaction.kind;
    _categoryId = transaction.categoryId;
    _accountId = transaction.accountId;
    _occurredOn = transaction.occurredOn;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredOn,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked == null) return;
    setState(() => _occurredOn = picked);
  }

  Future<void> _addCategory() async {
    _dismissKeyboard();
    final result = await showNewCategorySheet(context, existing: context.read<CategoriesCubit>().state.categories);
    if (result == null || !mounted) return;
    final category = await context.read<CategoriesCubit>().createCategory(
      name: result.name,
      kind: _kind,
      color: colorToHex(result.color),
    );
    if (!mounted) return;
    setState(() => _categoryId = category.id);
  }

  /// Closes the keyboard. Picking anything below the amount dismisses it, so
  /// the focused amount field stops pulling the form back up and the rest of
  /// the form (and the Save bar) isn't hidden behind the keyboard.
  void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  /// Save stays tappable; when something's missing it says what, scrolls
  /// to it and highlights it — rather than a disabled button whose reason
  /// may be off-screen.
  void _submit() {
    _dismissKeyboard();
    final l10n = AppLocalizations.of(context)!;
    final accounts = context.read<AccountsCubit>().state.accounts;
    final amountValid = _formKey.currentState!.validate();
    final (String, GlobalKey)? missing = !amountValid
        ? (l10n.transactionFormAmountRequired, _amountKey)
        : _categoryId == null
        ? (l10n.transactionFormCategoryRequired, _categoryKey)
        : accounts.isEmpty
        ? (l10n.transactionFormNoAccountsYet, _accountKey)
        : _accountId == null
        ? (l10n.transactionFormAccountRequired, _accountKey)
        : null;
    if (missing != null) {
      setState(() => _showMissing = true);
      final target = missing.$2.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target, alignment: 0.2, duration: const Duration(milliseconds: 300));
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(missing.$1)));
      return;
    }
    final accountId = _accountId!;
    final categoryId = _categoryId!;

    final transaction = Transaction(
      id: _editing?.id ?? '',
      accountId: accountId,
      categoryId: categoryId,
      kind: _kind,
      amount: parseAmount(_amountController.text)!,
      occurredOn: _occurredOn,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    final cubit = context.read<TransactionsCubit>();
    if (_editing == null) {
      cubit.addTransaction(transaction);
      final repeat = _repeat;
      if (repeat != null) _startRepeating(transaction, repeat);
    } else {
      cubit.updateTransaction(transaction);
    }
  }

  /// Sets up the repeat, then adds any occurrences already due (a repeat
  /// started in the past catches up straight away).
  Future<void> _startRepeating(Transaction first, RecurrenceFrequency frequency) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final recurring = context.read<RecurringCubit>();
    final transactions = context.read<TransactionsCubit>();
    try {
      await recurring.startRepeating(first, frequency);
      if (await recurring.processDue() > 0) await transactions.loadTransactions();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.recurringSetupFailed)));
    }
  }

  /// Opens a new transaction pre-filled from this one, dated today.
  void _repeatThis() {
    final editing = _editing;
    if (editing == null) return;
    context.pushReplacement(AppRoutes.transactionNew, extra: editing);
  }

  void _delete() {
    final id = _editing?.id;
    if (id == null) return;
    context.read<TransactionsCubit>().deleteTransaction(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final categoriesState = context.watch<CategoriesCubit>().state;
    final accounts = context.watch<AccountsCubit>().state.accounts;

    if (!_initialized) {
      _initialized = true;
      final template = widget.template;
      if (template != null) {
        _amountController.text = template.amount.toStringAsFixed(template.amount % 1 == 0 ? 0 : 2);
        _noteController.text = template.note ?? '';
        _kind = template.kind;
        _categoryId = template.categoryId;
        _accountId = template.accountId;
        _occurredOn = DateTime.now();
      }
    }
    // Editing: fill in once the transaction is available — right away when
    // the list is already loaded, else as soon as it loads.
    final transactionId = widget.transactionId;
    if (transactionId != null && _editing == null) {
      for (final transaction in context.watch<TransactionsCubit>().state.transactions) {
        if (transaction.id == transactionId) {
          _initFromExisting(transaction);
          break;
        }
      }
    }
    // A new transaction defaults to the first account — also once accounts
    // finish loading after the form opened.
    if (transactionId == null && _accountId == null && accounts.isNotEmpty) {
      _accountId = accounts.first.id;
    }

    final categoriesForKind = _kind == TransactionKind.income
        ? categoriesState.incomeCategories
        : categoriesState.expenseCategories;
    // Only once categories have loaded — before that, every id looks unknown
    // and an edited/pre-filled transaction would lose its category.
    if (_categoryId != null &&
        categoriesState.status == CategoriesStatus.loaded &&
        categoriesForKind.every((c) => c.id != _categoryId)) {
      _categoryId = null;
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: RjPageHeader(
        title: _editing == null ? l10n.transactionFormAddTitle : l10n.transactionFormEditTitle,
        actions: [
          if (_editing != null)
            IconButton(icon: const Icon(Icons.replay), tooltip: l10n.transactionRepeatAction, onPressed: _repeatThis),
        ],
      ),
      body: BlocListener<TransactionsCubit, TransactionsState>(
        listenWhen: (previous, current) => previous.actionStatus != current.actionStatus,
        listener: (context, state) {
          if (state.actionStatus == TransactionsActionStatus.success) {
            context.read<TransactionsCubit>().resetActionStatus();
            if (context.canPop()) context.pop();
          } else if (state.actionStatus == TransactionsActionStatus.failure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.actionError ?? l10n.commonSomethingWentWrong)));
            context.read<TransactionsCubit>().resetActionStatus();
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _dismissKeyboard,
          child: Form(
            key: _formKey,
            // A Column, not a lazy ListView: every field stays built, so
            // validation always covers the amount even when scrolled away.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RjCard(
                    key: _amountKey,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                    child: Column(
                      children: [
                        _KindToggle(
                          kind: _kind,
                          expenseLabel: l10n.transactionFormExpense,
                          incomeLabel: l10n.transactionFormIncome,
                          onChanged: (kind) => setState(() {
                            _dismissKeyboard();
                            _kind = kind;
                            _categoryId = null;
                          }),
                        ),
                        const SizedBox(height: 18),
                        Text(l10n.transactionFormAmountLabel, style: TextStyle(fontSize: 12.5, color: colors.inkMuted)),
                        TextFormField(
                          controller: _amountController,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textInputAction: TextInputAction.done,
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color: _kind == TransactionKind.income ? colors.emerald : colors.clay,
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            prefixText: '฿ ',
                            prefixStyle: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: colors.inkMuted),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),
                          validator: (value) {
                            return parseAmount(value ?? '') == null ? l10n.transactionFormAmountRequired : null;
                          },
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final quick in const [50, 100, 200, 500, 1000])
                              _QuickAmount(
                                label: '฿$quick',
                                onTap: () => setState(() => _amountController.text = '$quick'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  KeyedSubtree(key: _categoryKey, child: _FieldLabel(l10n.transactionFormCategoryLabel)),
                  _CategoryGrid(
                    categories: categoriesForKind,
                    isIncome: _kind == TransactionKind.income,
                    selectedId: _categoryId,
                    onSelected: (id) {
                      _dismissKeyboard();
                      setState(() => _categoryId = id);
                    },
                    addLabel: l10n.transactionFormNewCategory.replaceAll('+', '').trim(),
                    onAdd: _addCategory,
                  ),
                  if (_showMissing && _categoryId == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, left: 4),
                      child: Text(
                        l10n.transactionFormCategoryRequired,
                        style: TextStyle(fontSize: 12, color: colors.clay),
                      ),
                    ),
                  const SizedBox(height: 20),
                  KeyedSubtree(key: _accountKey, child: _FieldLabel(l10n.transactionFormAccountLabel)),
                  if (accounts.isEmpty)
                    Text(l10n.transactionFormNoAccountsYet, style: TextStyle(fontSize: 13, color: colors.onCoverMuted))
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final account in accounts)
                          _AccountChip(
                            label: account.name,
                            selected: _accountId == account.id,
                            onTap: () {
                              _dismissKeyboard();
                              setState(() => _accountId = account.id);
                            },
                          ),
                      ],
                    ),
                  if (_editing == null) ...[
                    const SizedBox(height: 20),
                    _FieldLabel(l10n.transactionFormRepeatLabel),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in <RecurrenceFrequency?>[null, ...RecurrenceFrequency.values])
                          ChoiceChip(
                            label: Text(repeatLabel(l10n, option)),
                            selected: _repeat == option,
                            onSelected: (_) {
                              _dismissKeyboard();
                              setState(() => _repeat = option);
                            },
                          ),
                      ],
                    ),
                    if (_repeat != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 4),
                        child: Text(
                          l10n.transactionFormRepeatHint,
                          style: TextStyle(fontSize: 12, color: colors.onCoverMuted),
                        ),
                      ),
                  ],
                  const SizedBox(height: 20),
                  RjCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.event_outlined, color: colors.goldBright),
                          title: Text(
                            l10n.transactionFormDateLabel,
                            style: TextStyle(fontSize: 13, color: colors.inkMuted),
                          ),
                          trailing: Text(
                            '${_occurredOn.day}/${_occurredOn.month}/${_occurredOn.year}',
                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: colors.ink),
                          ),
                          onTap: _pickDate,
                        ),
                        Divider(height: 1, color: colors.pageLine),
                        TextFormField(
                          controller: _noteController,
                          maxLines: 2,
                          minLines: 1,
                          style: TextStyle(color: colors.ink),
                          decoration: InputDecoration(
                            icon: Icon(Icons.notes_outlined, color: colors.goldBright),
                            hintText: l10n.transactionFormNoteLabel,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_editing != null) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton.icon(
                        onPressed:
                            context.watch<TransactionsCubit>().state.actionStatus == TransactionsActionStatus.saving
                            ? null
                            : _delete,
                        style: TextButton.styleFrom(foregroundColor: colors.clay),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l10n.transactionFormDeleteButton),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BlocBuilder<TransactionsCubit, TransactionsState>(
        builder: (context, state) {
          final isSaving = state.actionStatus == TransactionsActionStatus.saving;
          return SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: isSaving ? null : _submit,
              child: isSaving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.transactionFormSaveButton),
            ),
          );
        },
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.of(context).onCover),
      ),
    );
  }
}

/// Expense / Income as two halves of one pill — terracotta and green.
class _KindToggle extends StatelessWidget {
  const _KindToggle({
    required this.kind,
    required this.expenseLabel,
    required this.incomeLabel,
    required this.onChanged,
  });

  final TransactionKind kind;
  final String expenseLabel;
  final String incomeLabel;
  final ValueChanged<TransactionKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    Widget half(TransactionKind value, String label, IconData icon, Color color) {
      final selected = kind == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: GestureDetector(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: selected ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: selected ? colors.onAccent : colors.inkMuted),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.onAccent : colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      // A tint of the card's own ink, so the track reads on both the white
      // (light) and charcoal (dark) card.
      decoration: BoxDecoration(color: colors.ink.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          half(TransactionKind.expense, expenseLabel, Icons.north_east, colors.clay),
          half(TransactionKind.income, incomeLabel, Icons.south_west, colors.emerald),
        ],
      ),
    );
  }
}

class _QuickAmount extends StatelessWidget {
  const _QuickAmount({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.ink.withValues(alpha: 0.06),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colors.ink),
          ),
        ),
      ),
    );
  }
}

/// Categories as icon tiles, four to a row, plus a "New" tile at the end.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.isIncome,
    required this.selectedId,
    required this.onSelected,
    required this.addLabel,
    required this.onAdd,
  });

  final List<Category> categories;
  final bool isIncome;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final String addLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final columns = constraints.maxWidth >= 520 ? 6 : 4;
        final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final category in categories)
              SizedBox(
                width: width,
                child: _CategoryTile(
                  label: category.name,
                  style: categoryStyle(id: category.id, name: category.name, isIncome: isIncome, color: category.color),
                  selected: selectedId == category.id,
                  onTap: () => onSelected(category.id),
                ),
              ),
            SizedBox(
              width: width,
              child: _CategoryTile(
                label: addLabel,
                style: (icon: Icons.add, color: colors.goldBright),
                selected: false,
                onTap: onAdd,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.style, required this.selected, required this.onTap});

  final String label;
  final CategoryStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? style.color.withValues(alpha: 0.14) : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? style.color : colors.pageLine, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              children: [
                CategoryAvatar(style: style, size: 40),
                const SizedBox(height: 8),
                SizedBox(
                  height: 30,
                  child: Center(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: colors.ink, height: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.gold : colors.card,
        shape: StadiumBorder(side: BorderSide(color: selected ? colors.gold : colors.pageLine)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: selected ? colors.onAccent : colors.inkMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.onAccent : colors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
