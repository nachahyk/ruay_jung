import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ruay_jung/ruay_jung.dart';
import 'package:ruay_jung/src/core/widgets/rj_ui.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';
import 'package:ruay_jung/src/features/transactions/presentation/pages/transaction_form_page.dart';

import 'support/ruay_harness.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

RecurringTransaction _rule({required DateTime start, required DateTime next, RecurrenceFrequency f = RecurrenceFrequency.monthly}) =>
    RecurringTransaction(
      id: '',
      accountId: 'a2',
      categoryId: 'bills',
      kind: TransactionKind.expense,
      amount: 9000,
      note: 'Rent',
      frequency: f,
      startOn: start,
      nextOn: next,
    );

Finder _inForm(String text) => find.descendant(of: find.byType(TransactionFormPage), matching: find.text(text));

void main() {
  group('repeat dates', () {
    test('monthly returns to the start day, clamped to short months', () {
      const m = RecurrenceFrequency.monthly;
      final feb = m.next(DateTime(2026, 1, 31), anchorDay: 31);
      expect(feb, DateTime(2026, 2, 28));
      expect(m.next(feb, anchorDay: 31), DateTime(2026, 3, 31), reason: 'back to the 31st, not stuck on the 28th');
      expect(m.next(DateTime(2028, 1, 31), anchorDay: 31), DateTime(2028, 2, 29), reason: 'leap year');
    });

    test('daily, weekly and yearly', () {
      expect(RecurrenceFrequency.daily.next(DateTime(2026, 12, 31), anchorDay: 31), DateTime(2027, 1, 1));
      expect(RecurrenceFrequency.weekly.next(DateTime(2026, 2, 26), anchorDay: 26), DateTime(2026, 3, 5));
      expect(RecurrenceFrequency.yearly.next(DateTime(2028, 2, 29), anchorDay: 29), DateTime(2029, 2, 28));
    });
  });

  group('adding due repeats', () {
    test('catches up every missed occurrence once, then nothing', () async {
      final today = _day(DateTime.now());
      final start = DateTime(today.year, today.month - 3, 5);
      final recurring = FakeRecurringRepository();
      final transactions = FakeTransactionRepository(seed: []);
      final cubit = RecurringCubit(recurring, transactions);
      await recurring.createRecurring(_rule(start: start, next: DateTime(start.year, start.month + 1, 5)));

      final added = await cubit.processDue(today: today);
      final expected = [
        for (var k = 1; k <= 3; k++)
          if (!DateTime(start.year, start.month + k, 5).isAfter(today)) DateTime(start.year, start.month + k, 5),
      ];
      expect(added, expected.length);
      expect(transactions.transactions.map((t) => t.occurredOn), expected);
      expect(transactions.transactions.every((t) => t.amount == 9000 && t.note == 'Rent'), isTrue);
      expect(cubit.state.items.single.nextOn.isAfter(today), isTrue);

      expect(await cubit.processDue(today: today), 0, reason: 'never added twice');
    });

    test('adds nothing when another device already claimed them', () async {
      final today = _day(DateTime.now());
      final recurring = _AlwaysClaimedElsewhere();
      final transactions = FakeTransactionRepository(seed: []);
      await recurring.createRecurring(_rule(start: today, next: today, f: RecurrenceFrequency.daily));
      expect(await RecurringCubit(recurring, transactions).processDue(today: today), 0);
      expect(transactions.transactions, isEmpty);
    });
  });

  group('in the app', () {
    testWidgets('a monthly transaction is set up to repeat and can be stopped', (tester) async {
      final recurring = FakeRecurringRepository();
      await pumpRuayJung(tester, location: '/ruay-jung/transactions', recurring: recurring);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '9000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.ensureVisible(_inForm('Bills'));
      await tester.tap(_inForm('Bills'));
      await tester.pump();
      await tester.ensureVisible(_inForm('Monthly'));
      await tester.tap(_inForm('Monthly'));
      await tester.pump();
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();

      expect(recurring.rules, hasLength(1));
      expect(recurring.rules.single.frequency, RecurrenceFrequency.monthly);
      expect(recurring.rules.single.categoryId, 'bills');
      expect(find.text('Repeating'), findsOneWidget);
      expect(find.textContaining('Monthly · next'), findsOneWidget);

      await tester.tap(find.textContaining('Monthly · next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop repeating'));
      await tester.pumpAndSettle();
      expect(recurring.rules, isEmpty);
      expect(find.text('Repeating'), findsNothing);
    });

    testWidgets('"Repeat this transaction" opens a new one pre-filled, dated today', (tester) async {
      final transactions = FakeTransactionRepository();
      final before = transactions.transactions.length;
      final old = transactions.transactions.firstWhere((t) => t.note == 'Electricity');
      await pumpRuayJung(tester, location: '/ruay-jung/transactions/${old.id}/edit', transactions: transactions);

      await tester.tap(find.byTooltip('Repeat this transaction'));
      await tester.pumpAndSettle();
      expect(find.text('Add Transaction'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '2150'), findsOneWidget);

      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(transactions.transactions.length, before + 1);
      final copy = transactions.transactions.last;
      expect((copy.amount, copy.categoryId, copy.accountId, copy.note), (2150, 'bills', old.accountId, 'Electricity'));
      expect(_day(copy.occurredOn), _day(DateTime.now()));
    });

    testWidgets('a new category is saved with the color picked for it', (tester) async {
      final categories = FakeCategoryRepository();
      await pumpRuayJung(tester, location: '/ruay-jung/transactions/new', categories: categories);
      await tester.ensureVisible(_inForm('New category'));
      await tester.tap(_inForm('New category'));
      await tester.pumpAndSettle();

      final sheet = find.byType(BottomSheet);
      await tester.enterText(find.descendant(of: sheet, matching: find.byType(TextField)), 'Pets');
      final orchid = categoryPalette[10];
      await tester.tap(find.descendant(of: sheet, matching: find.bySemanticsLabel(colorToHex(orchid))));
      await tester.pump();
      await tester.tap(find.descendant(of: sheet, matching: find.text('Save')));
      await tester.pumpAndSettle();

      final pets = categories.categories.firstWhere((c) => c.name == 'Pets');
      expect(pets.color, colorToHex(orchid));
      expect(categoryStyle(id: pets.id, name: pets.name, color: pets.color).color.toARGB32(), orchid.toARGB32());
    });

    testWidgets("Budgets' edit sheet changes a category's color", (tester) async {
      final categories = FakeCategoryRepository();
      await pumpRuayJung(tester, location: '/ruay-jung/budgets', categories: categories);
      // Scrolled to mid-screen: the page runs under the floating nav bar.
      await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.text('Coffee').last), alignment: 0.5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coffee').last);
      await tester.pumpAndSettle();
      expect(find.text('Edit category'), findsOneWidget);

      final jade = categoryPalette[9];
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.bySemanticsLabel(colorToHex(jade))));
      await tester.pump();
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Save')));
      await tester.pumpAndSettle();
      expect(categories.categories.firstWhere((c) => c.id == 'coffee').color, colorToHex(jade));
    });
  });
}

/// Every claim loses: another device got there first.
class _AlwaysClaimedElsewhere extends FakeRecurringRepository {
  @override
  Future<bool> claimDue({required String id, required DateTime expectedNextOn, required DateTime newNextOn}) async => false;
}
