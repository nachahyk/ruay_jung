import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:core_infra/core_infra.dart' show LocaleCubit, ThemeModeCubit;
import 'package:core_jung/core_jung.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jung_studio_auth/jung_studio_auth.dart';

import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/ruay_jung.dart';
import 'package:ruay_jung/src/features/accounts/domain/entities/account.dart';
import 'package:ruay_jung/src/features/budgets/domain/entities/budget.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/category.dart';
import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';

/// Sample data + fakes for rendering Ruay Jung's real pages and routes in
/// widget tests.
final _now = DateTime.now();
DateTime _d(int monthsAgo, int day) => DateTime(_now.year, _now.month - monthsAgo, day);

const sampleAccounts = [
  Account(id: 'a1', name: 'Cash', type: AccountType.cash),
  Account(id: 'a2', name: 'KBank', type: AccountType.bank),
  Account(id: 'a3', name: 'TrueMoney', type: AccountType.eWallet),
];

const sampleCategories = [
  Category(id: 'food', name: 'อาหาร', kind: TransactionKind.expense),
  Category(id: 'travel', name: 'Transport', kind: TransactionKind.expense),
  Category(id: 'shop', name: 'Shopping', kind: TransactionKind.expense),
  Category(id: 'bills', name: 'Bills', kind: TransactionKind.expense),
  Category(id: 'coffee', name: 'Coffee', kind: TransactionKind.expense),
  Category(id: 'salary', name: 'Salary', kind: TransactionKind.income),
];

List<Transaction> sampleTransactions() {
  var n = 0;
  Transaction t(String cat, TransactionKind kind, double amount, DateTime on, {String account = 'a2', String? note}) =>
      Transaction(id: 't${n++}', accountId: account, categoryId: cat, kind: kind, amount: amount, occurredOn: on, note: note);
  final today = DateTime(_now.year, _now.month, _now.day);
  DateTime ago(int days) => today.subtract(Duration(days: days));
  return [
    t('salary', TransactionKind.income, 32000, _d(0, 1)),
    t('food', TransactionKind.expense, 120, ago(0), account: 'a1', note: 'ข้าวกะเพรา'),
    t('coffee', TransactionKind.expense, 65, ago(0), account: 'a3'),
    t('travel', TransactionKind.expense, 45, ago(1), account: 'a3', note: 'BTS'),
    t('food', TransactionKind.expense, 340, ago(1)),
    t('shop', TransactionKind.expense, 1290, ago(2), note: 'Sneakers'),
    t('bills', TransactionKind.expense, 2150, ago(3), note: 'Electricity'),
    t('coffee', TransactionKind.expense, 85, ago(4), account: 'a3'),
    t('food', TransactionKind.expense, 210, ago(5), account: 'a1'),
    t('travel', TransactionKind.expense, 380, ago(6)),
    // last month, for "vs last month" comparisons
    t('salary', TransactionKind.income, 32000, _d(1, 1)),
    t('food', TransactionKind.expense, 300, _d(1, 1)),
    t('coffee', TransactionKind.expense, 40, _d(1, 2)),
    t('food', TransactionKind.expense, 2400, _d(1, 10)),
    t('shop', TransactionKind.expense, 600, _d(1, 12)),
    t('bills', TransactionKind.expense, 2050, _d(1, 14)),
    t('coffee', TransactionKind.expense, 400, _d(1, 16)),
    t('travel', TransactionKind.expense, 900, _d(1, 18)),
  ];
}

class FakeAccountRepository implements AccountRepository {
  final accounts = [...sampleAccounts];
  @override
  Future<List<Account>> fetchAccounts() async => [...accounts]; // a copy, like a real fetch
  @override
  Future<Account> createAccount({required String name, required AccountType type}) async {
    final a = Account(id: 'a${accounts.length + 1}', name: name, type: type);
    accounts.add(a);
    return a;
  }

  @override
  Future<void> deleteAccount(String id) async => accounts.removeWhere((a) => a.id == id);
}

class FakeCategoryRepository implements CategoryRepository {
  final categories = [...sampleCategories];
  @override
  Future<List<Category>> fetchCategories() async => [...categories];
  @override
  Future<Category> createCategory({required String name, required TransactionKind kind, String? color}) async {
    final c = Category(id: name, name: name, kind: kind, color: color);
    categories.add(c);
    return c;
  }

  @override
  Future<Category> updateCategoryColor({required String id, required String color}) async {
    final i = categories.indexWhere((c) => c.id == id);
    categories[i] = categories[i].copyWith(color: color);
    return categories[i];
  }
}

class FakeRecurringRepository implements RecurringRepository {
  final rules = <RecurringTransaction>[];
  var _n = 0;
  @override
  Future<List<RecurringTransaction>> fetchRecurring() async => [...rules];
  @override
  Future<RecurringTransaction> createRecurring(RecurringTransaction rule) async {
    final created = RecurringTransaction(
      id: 'r${_n++}',
      accountId: rule.accountId,
      categoryId: rule.categoryId,
      kind: rule.kind,
      amount: rule.amount,
      note: rule.note,
      frequency: rule.frequency,
      startOn: rule.startOn,
      nextOn: rule.nextOn,
    );
    rules.add(created);
    return created;
  }

  @override
  Future<bool> claimDue({required String id, required DateTime expectedNextOn, required DateTime newNextOn}) async {
    final i = rules.indexWhere((r) => r.id == id);
    if (i < 0 || rules[i].nextOn != expectedNextOn) return false;
    rules[i] = rules[i].copyWith(nextOn: newNextOn);
    return true;
  }

  @override
  Future<void> deleteRecurring(String id) async => rules.removeWhere((r) => r.id == id);
}

class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository({List<Transaction>? seed}) : transactions = seed ?? sampleTransactions();
  final List<Transaction> transactions;
  @override
  Future<List<Transaction>> fetchTransactions() async => [...transactions]..sort((a, b) => b.occurredOn.compareTo(a.occurredOn));
  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    transactions.add(transaction);
    return transaction;
  }

  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    transactions[transactions.indexWhere((t) => t.id == transaction.id)] = transaction;
    return transaction;
  }

  @override
  Future<void> deleteTransaction(String id) async => transactions.removeWhere((t) => t.id == id);
}

class FakeBudgetRepository implements BudgetRepository {
  @override
  Future<List<Budget>> fetchBudgets(DateTime month) async => [
        Budget(id: 'b1', categoryId: 'food', month: month, amount: 4000),
        Budget(id: 'b2', categoryId: 'travel', month: month, amount: 1500),
        Budget(id: 'b3', categoryId: 'shop', month: month, amount: 1500),
        Budget(id: 'b4', categoryId: 'bills', month: month, amount: 2500),
        Budget(id: 'b5', categoryId: 'coffee', month: month, amount: 600),
      ];
  @override
  Future<Budget> setBudget({required String categoryId, required DateTime month, required double amount}) async =>
      Budget(id: 'b-$categoryId', categoryId: categoryId, month: month, amount: amount);
}

class _SignedIn implements AuthRepository {
  @override
  Stream<void> passwordRecoveryRequests() => const Stream.empty();

  @override
  Stream<AppUser?> authStateChanges() =>
      Stream.value(const AppUser(id: 'u1', isAnonymous: false, fullName: 'Pung', completedTours: {}));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The language/theme settings of the last [pumpRuayJung].
late LocaleCubit harnessLocaleCubit;
late ThemeModeCubit harnessThemeModeCubit;

/// Pumps Ruay Jung's real module routes (themes and all) at [location].
Future<GoRouter> pumpRuayJung(
  WidgetTester tester, {
  String location = '/ruay-jung/overview',
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
  FakeTransactionRepository? transactions,
  FakeRecurringRepository? recurring,
  FakeCategoryRepository? categories,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // AppTheme builds via google_fonts, which can't fetch in tests; build it
  // once in a zone that swallows those async load failures.
  await tester.runAsync(() async {
    runZonedGuarded(() {
      AppTheme.light;
      AppTheme.dark;
    }, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  harnessLocaleCubit = LocaleCubit(prefs);
  harnessThemeModeCubit = ThemeModeCubit(prefs);
  final authCubit = AuthCubit(_SignedIn());
  final txRepo = transactions ?? FakeTransactionRepository();
  final module = RuayJungModule(authCubit: authCubit);
  final router = GoRouter(initialLocation: location, routes: [
    GoRoute(path: '/', builder: (_, _) => const Text('switcher')),
    ...module.routes,
  ]);
  await tester.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider.value(value: authCubit),
      // App-wide settings the shell provides at its root (the shared profile
      // page's Language / Theme rows use them).
      BlocProvider.value(value: harnessLocaleCubit),
      BlocProvider.value(value: harnessThemeModeCubit),
      BlocProvider(create: (_) => AccountsCubit(FakeAccountRepository())),
      BlocProvider(create: (_) => CategoriesCubit(categories ?? FakeCategoryRepository())),
      BlocProvider(create: (_) => TransactionsCubit(txRepo)),
      BlocProvider(create: (_) => RecurringCubit(recurring ?? FakeRecurringRepository(), txRepo)),
      BlocProvider(create: (_) => BudgetsCubit(FakeBudgetRepository())),
    ],
    child: MiniAppThemeMode(
      mode: mode,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return router;
}
