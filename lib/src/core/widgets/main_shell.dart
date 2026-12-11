import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/src/features/recurring/presentation/controllers/recurring_cubit.dart';
import 'package:ruay_jung/src/features/transactions/presentation/controllers/transactions_cubit.dart';

/// Ruay Jung's five tabs under one floating, rounded nav bar. The selected
/// tab grows into a coral pill with its label; the rest are icon-only (each
/// still labelled for screen readers and in a tooltip).
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    _addDueRepeats();
  }

  /// Opening Ruay Jung adds any repeating transactions that have come due
  /// (catching up after time away), then refreshes the list if it added any.
  Future<void> _addDueRepeats() async {
    final transactions = context.read<TransactionsCubit>();
    try {
      final added = await context.read<RecurringCubit>().processDue();
      if (added > 0) await transactions.loadTransactions();
    } catch (_) {
      // Not worth blocking the app over; it runs again next time.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final tabs = [
      (Icons.dashboard_outlined, Icons.dashboard, l10n.navOverview),
      (Icons.receipt_long_outlined, Icons.receipt_long, l10n.navTransactions),
      (Icons.pie_chart_outline, Icons.pie_chart, l10n.navBudgets),
      (Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, l10n.navAccounts),
      (Icons.person_outline, Icons.person, l10n.navProfile),
    ];

    return Scaffold(
      // Pages scroll underneath the floating bar.
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 8)),
            ],
          ),
          child: Material(
            color: colors.card,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  for (final (index, (icon, selectedIcon, label)) in tabs.indexed)
                    Expanded(
                      flex: index == navigationShell.currentIndex ? 5 : 2,
                      child: _NavItem(
                        icon: icon,
                        selectedIcon: selectedIcon,
                        label: label,
                        selected: index == navigationShell.currentIndex,
                        onTap: () => navigationShell.goBranch(
                          index,
                          initialLocation: index == navigationShell.currentIndex,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? colors.gold : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? selectedIcon : icon, size: 22, color: selected ? colors.onAccent : colors.inkMuted),
                if (selected) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colors.onAccent),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
