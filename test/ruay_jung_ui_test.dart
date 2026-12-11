import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';
import 'package:ruay_jung/src/features/transactions/presentation/pages/transaction_form_page.dart';

import 'support/ruay_harness.dart';

void main() {
  testWidgets('Transactions shows each category even when it is the first tab opened', (tester) async {
    await pumpRuayJung(tester, location: '/ruay-jung/transactions');
    expect(find.text('Coffee'), findsWidgets);
    expect(find.text('—'), findsNothing, reason: 'no row may fall back to a dash for its category');
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
  });

  testWidgets('adding a transaction: quick amount, category tile, default account, save', (tester) async {
    final repo = FakeTransactionRepository();
    final before = repo.transactions.length;
    await pumpRuayJung(tester, location: '/ruay-jung/transactions', transactions: repo);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add Transaction'), findsOneWidget);

    await tester.tap(find.text('฿100'));
    await tester.pump();
    expect(find.widgetWithText(TextFormField, '100'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(TransactionFormPage), matching: find.text('Coffee')));
    await tester.pump();
    await tester.tap(find.text('Save Transaction'));
    await tester.pumpAndSettle();

    expect(repo.transactions.length, before + 1);
    final added = repo.transactions.last;
    expect(added.amount, 100);
    expect(added.categoryId, 'coffee');
    expect(added.kind, TransactionKind.expense);
    expect(added.accountId, 'a1', reason: 'defaults to the first account');
    expect(find.text('Add Transaction'), findsNothing, reason: 'pops back to the list');
  });

  testWidgets('Overview shows the remaining budget and top categories', (tester) async {
    await pumpRuayJung(tester);
    expect(find.text('Remaining budget'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('Top categories'), findsOneWidget);
    expect(find.textContaining('vs last month'), findsWidgets);
  });

  testWidgets('Overview flags spending past the budget', (tester) async {
    final now = DateTime.now();
    final repo = FakeTransactionRepository(seed: [
      Transaction(
        id: 'big',
        accountId: 'a2',
        categoryId: 'shop',
        kind: TransactionKind.expense,
        amount: 20000,
        occurredOn: DateTime(now.year, now.month, now.day),
      ),
    ]);
    await pumpRuayJung(tester, transactions: repo);
    expect(find.text('Over budget'), findsOneWidget);
    expect(find.text('Remaining budget'), findsNothing);
  });

  testWidgets('Budgets shows each category against its budget', (tester) async {
    await pumpRuayJung(tester, location: '/ruay-jung/budgets');
    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.textContaining('left'), findsWidgets);
  });

  testWidgets('the floating nav switches tabs', (tester) async {
    await pumpRuayJung(tester);
    await tester.tap(find.bySemanticsLabel('Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Total balance'), findsOneWidget);
  });

  group('saving a transaction', () {
    Future<FakeTransactionRepository> openForm(WidgetTester tester, {Size size = const Size(390, 844)}) async {
      final repo = FakeTransactionRepository();
      await pumpRuayJung(tester, location: '/ruay-jung/transactions', transactions: repo, size: size);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      return repo;
    }

    /// Scoped to the form: the Transactions list underneath it shows the
    /// same category names.
    Future<void> tapCategory(WidgetTester tester, String name) async {
      final tile = find.descendant(of: find.byType(TransactionFormPage), matching: find.text(name));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pump();
    }

    testWidgets('accepts amounts typed with a thousands separator', (tester) async {
      final repo = await openForm(tester);
      final before = repo.transactions.length;
      await tester.enterText(find.byType(TextFormField).first, '1,200');
      await tapCategory(tester, 'Coffee');
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(repo.transactions.length, before + 1);
      expect(repo.transactions.last.amount, 1200);
    });

    testWidgets('also accepts "฿1 500.50"', (tester) async {
      final repo = await openForm(tester);
      await tester.enterText(find.byType(TextFormField).first, '฿1 500.50');
      await tapCategory(tester, 'Bills');
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(repo.transactions.last.amount, 1500.5);
    });

    testWidgets('Save says what is missing instead of doing nothing', (tester) async {
      final repo = await openForm(tester);
      final before = repo.transactions.length;
      expect(find.text('Choose a category'), findsNothing, reason: 'no red hint before trying to save');

      await tester.enterText(find.byType(TextFormField).first, '80');
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(repo.transactions.length, before, reason: 'nothing saved without a category');
      expect(find.text('Choose a category'), findsWidgets, reason: 'explained (message + inline hint)');
    });

    testWidgets('Save without an amount explains why', (tester) async {
      final repo = await openForm(tester);
      final before = repo.transactions.length;
      await tapCategory(tester, 'Coffee');
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(repo.transactions.length, before);
      expect(find.text('Enter an amount'), findsWidgets);
    });

    testWidgets('on a short phone, scrolled down, a valid transaction still saves', (tester) async {
      final repo = await openForm(tester, size: const Size(360, 560));
      final before = repo.transactions.length;
      await tester.enterText(find.byType(TextFormField).first, '250');
      // Like a user: close the keyboard with Done before scrolling on.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tapCategory(tester, 'Coffee');
      await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -800));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(repo.transactions.length, before + 1);
      expect(repo.transactions.last.amount, 250);
    });
  });

  testWidgets('the add-account sheet sits above the floating nav and saves', (tester) async {
    await pumpRuayJung(tester, location: '/ruay-jung/accounts');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Account'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    expect(sheet, findsOneWidget);
    final save = find.descendant(of: sheet, matching: find.widgetWithText(FilledButton, 'Add Account'));
    expect(save.hitTestable(), findsOneWidget, reason: 'the floating nav bar must not cover the sheet');

    await tester.enterText(find.descendant(of: sheet, matching: find.byType(TextField)), 'Savings');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Savings'), findsOneWidget, reason: 'the new account is listed');
  });

  testWidgets('adding an account with no name says so instead of doing nothing', (tester) async {
    await pumpRuayJung(tester, location: '/ruay-jung/accounts');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Account'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    await tester.tap(find.descendant(of: sheet, matching: find.widgetWithText(FilledButton, 'Add Account')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget, reason: 'stays open');
    expect(find.text('Name is required'), findsOneWidget);
  });

  testWidgets('Profile has Language and Theme, and their sheets sit above the floating nav', (tester) async {
    await pumpRuayJung(tester, location: '/ruay-jung/profile');
    expect(find.text('Preferences'), findsOneWidget);

    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    final dark = find.descendant(of: find.byType(BottomSheet), matching: find.text('Dark'));
    expect(dark.hitTestable(), findsOneWidget, reason: 'not covered by the nav bar');
    await tester.tap(dark);
    await tester.pumpAndSettle();
    expect(harnessThemeModeCubit.state, ThemeMode.dark);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('ไทย')));
    await tester.pumpAndSettle();
    expect(harnessLocaleCubit.state.languageCode, 'th');
  });
}
