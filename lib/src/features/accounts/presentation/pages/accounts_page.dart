import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/core/utils/formatters.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/features/accounts/domain/entities/account.dart';
import 'package:ruay_jung/src/features/accounts/presentation/controllers/accounts_cubit.dart';
import 'package:ruay_jung/src/features/accounts/presentation/controllers/accounts_state.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_cubit.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AccountsCubit>().loadAccounts();
    context.read<TransactionsCubit>().loadTransactions();
  }

  Future<void> _addAccount() async {
    final result = await showModalBottomSheet<({String name, AccountType type})>(
      context: context,
      // Above everything, the floating nav bar included: the tab's own
      // navigator sits under the shell's bar (pages scroll beneath it), so a
      // sheet opened there would have its button covered.
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _AddAccountSheet(typeLabel: _typeLabel),
    );
    if (result == null || !mounted) return;
    context.read<AccountsCubit>().createAccount(name: result.name, type: result.type);
  }

  String _typeLabel(AppLocalizations l10n, AccountType type) {
    return switch (type) {
      AccountType.cash => l10n.accountTypeCash,
      AccountType.bank => l10n.accountTypeBank,
      AccountType.eWallet => l10n.accountTypeEWallet,
      AccountType.other => l10n.accountTypeOther,
    };
  }

  IconData _typeIcon(AccountType type) {
    return switch (type) {
      AccountType.cash => Icons.payments_outlined,
      AccountType.bank => Icons.account_balance_outlined,
      AccountType.eWallet => Icons.smartphone_outlined,
      AccountType.other => Icons.wallet_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final accountsState = context.watch<AccountsCubit>().state;
    final transactionsState = context.watch<TransactionsCubit>().state;
    final accounts = accountsState.accounts;
    final total = accounts.fold(0.0, (sum, a) => sum + transactionsState.totalForAccount(a.id));

    return RjHeroPage(
      title: l10n.accountsTitle,
      onRefresh: () => Future.wait([
        context.read<AccountsCubit>().loadAccounts(),
        context.read<TransactionsCubit>().loadTransactions(),
      ]),
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.accountsTotalBalance, style: TextStyle(fontSize: 13.5, color: colors.onHeroMuted)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${total < 0 ? '−' : ''}${Formatters.baht(total.abs())}',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: colors.onHero, letterSpacing: -0.5),
            ),
          ),
          const SizedBox(height: 12),
          RjHeroChip(icon: Icons.account_balance_wallet_outlined, label: l10n.accountsCount(accounts.length)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAccount,
        icon: const Icon(Icons.add),
        label: Text(l10n.accountsAddButton),
        shape: const StadiumBorder(),
      ),
      children: accountsState.status == AccountsStatus.loading && accounts.isEmpty
          ? const [SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))]
          : accounts.isEmpty
              ? [
                  RjCard(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(color: colors.goldTint, shape: BoxShape.circle),
                          child: Icon(Icons.account_balance_wallet_outlined, size: 30, color: colors.goldBright),
                        ),
                        const SizedBox(height: 14),
                        Text(l10n.accountsEmptyTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.ink)),
                        const SizedBox(height: 6),
                        Text(l10n.accountsEmptyBody,
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: colors.inkMuted)),
                      ],
                    ),
                  ),
                ]
              : [
                  for (final account in accounts) ...[
                    _AccountCard(
                      icon: _typeIcon(account.type),
                      name: account.name,
                      typeLabel: _typeLabel(l10n, account.type),
                      balance: transactionsState.totalForAccount(account.id),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.icon, required this.name, required this.typeLabel, required this.balance});

  final IconData icon;
  final String name;
  final String typeLabel;
  final double balance;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return RjCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: colors.goldTint, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, size: 22, color: colors.goldBright),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.ink)),
                const SizedBox(height: 2),
                Text(typeLabel, style: TextStyle(fontSize: 12, color: colors.inkMuted)),
              ],
            ),
          ),
          Text(
            '${balance < 0 ? '−' : ''}${Formatters.baht(balance.abs())}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: balance >= 0 ? colors.ink : colors.clay,
            ),
          ),
        ],
      ),
    );
  }
}

/// The "Add Account" sheet. Owns its text field's controller (disposed with
/// the sheet, after its closing animation — disposing it as soon as the
/// sheet returned crashed the still-animating field), and pops the chosen
/// name and type for the page to create.
class _AddAccountSheet extends StatefulWidget {
  const _AddAccountSheet({required this.typeLabel});

  final String Function(AppLocalizations l10n, AccountType type) typeLabel;

  @override
  State<_AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends State<_AddAccountSheet> {
  final _nameController = TextEditingController();
  AccountType _type = AccountType.cash;
  bool _showNameError = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    Navigator.of(context).pop((name: name, type: _type));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.accountFormTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.ink)),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              onChanged: (_) {
                if (_showNameError) setState(() => _showNameError = false);
              },
              decoration: InputDecoration(
                labelText: l10n.accountFormNameLabel,
                errorText: _showNameError ? l10n.accountFormNameRequired : null,
              ),
            ),
            const SizedBox(height: 14),
            Text(l10n.accountFormTypeLabel, style: TextStyle(fontSize: 12.5, color: colors.inkMuted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in AccountType.values)
                  ChoiceChip(
                    label: Text(widget.typeLabel(l10n, type)),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(l10n.accountFormSaveButton)),
          ],
        ),
      ),
    );
  }
}
