// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSomethingWentWrong => 'Something went wrong';

  @override
  String get navBackToSwitcher => 'Back to Jung Studio';

  @override
  String get navOverview => 'Overview';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get overviewIncome => 'Income';

  @override
  String get overviewExpense => 'Expense';

  @override
  String get overviewSaved => 'Saved so far';

  @override
  String get overviewSafeToSpend => 'Safe to spend / day';

  @override
  String get overviewBudgetSectionTitle => 'This month\'s budget';

  @override
  String get overviewNoBudgets => 'No budgets set for this month yet';

  @override
  String overviewDaysLeft(int count) {
    return '$count days left';
  }

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transactionsEmptyTitle => 'No transactions yet';

  @override
  String get transactionsEmptyBody =>
      'Log your first income or expense to get started.';

  @override
  String get transactionsLoadError => 'Failed to load transactions';

  @override
  String get transactionFormAddTitle => 'Add Transaction';

  @override
  String get transactionFormEditTitle => 'Edit Transaction';

  @override
  String get transactionFormAmountLabel => 'Amount';

  @override
  String get transactionFormAmountRequired => 'Enter an amount';

  @override
  String get transactionFormIncome => 'Income';

  @override
  String get transactionFormExpense => 'Expense';

  @override
  String get transactionFormCategoryLabel => 'Category';

  @override
  String get transactionFormCategoryRequired => 'Choose a category';

  @override
  String get transactionFormAccountLabel => 'Account';

  @override
  String get transactionFormAccountRequired => 'Choose an account';

  @override
  String get transactionFormDateLabel => 'Date';

  @override
  String get transactionFormNoteLabel => 'Note (optional)';

  @override
  String get transactionFormSaveButton => 'Save Transaction';

  @override
  String get transactionFormDeleteButton => 'Delete Transaction';

  @override
  String get transactionFormNewCategory => '+ New category';

  @override
  String get transactionFormNewCategoryTitle => 'New Category';

  @override
  String get transactionFormNewCategoryNameLabel => 'Category Name';

  @override
  String get transactionFormNewCategoryNameRequired => 'Name is required';

  @override
  String get transactionFormNoAccountsYet => 'Add an account first';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get budgetsSubtitle =>
      'Set how much you plan to spend in each category this month.';

  @override
  String get budgetsEmptyTitle => 'No expense categories yet';

  @override
  String get budgetsEmptyBody =>
      'Add an expense category from the transaction form, then set its budget here.';

  @override
  String get budgetsAmountLabel => 'Monthly budget';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get accountsEmptyTitle => 'No accounts yet';

  @override
  String get accountsEmptyBody =>
      'Add a cash, bank, or e-wallet account to start logging transactions.';

  @override
  String get accountsAddButton => 'Add Account';

  @override
  String get accountFormTitle => 'Add Account';

  @override
  String get accountFormNameLabel => 'Account Name';

  @override
  String get accountFormNameRequired => 'Name is required';

  @override
  String get accountFormTypeLabel => 'Type';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank';

  @override
  String get accountTypeEWallet => 'E-Wallet';

  @override
  String get accountTypeOther => 'Other';

  @override
  String get accountFormSaveButton => 'Add Account';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileGuestBadge => 'Guest account';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profilePhoneLabel => 'Phone';

  @override
  String get profileAddressLabel => 'Address';

  @override
  String get profileMemberSinceLabel => 'Member since';

  @override
  String get profileNotSet => 'Not set';

  @override
  String get profileEditButton => 'Edit profile';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileFullNameLabel => 'Full name';

  @override
  String get profileFullNameRequired => 'Please enter your name';

  @override
  String get profileSavedMessage => 'Profile updated';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get navProfile => 'Profile';

  @override
  String overviewBudgetFor(String month) {
    return 'Budget for $month';
  }

  @override
  String overviewSpentIn(String month) {
    return 'Spent in $month';
  }

  @override
  String get overviewRemaining => 'Remaining budget';

  @override
  String get overviewOverBudget => 'Over budget';

  @override
  String get overviewSetBudgetsHint => 'Set budgets to see what\'s left';

  @override
  String overviewPerDay(String amount) {
    return '$amount / day';
  }

  @override
  String get overviewLast7Days => 'Last 7 days';

  @override
  String get overviewToday => 'Today';

  @override
  String get overviewYesterday => 'Yesterday';

  @override
  String get overviewThisMonth => 'This month';

  @override
  String get overviewTopCategories => 'Top categories';

  @override
  String get overviewSeeAll => 'See all';

  @override
  String get overviewNoSpending => 'No spending yet this month';

  @override
  String overviewVsLastMonth(String percent) {
    return '$percent% vs last month';
  }

  @override
  String get overviewNewThisMonth => 'New this month';

  @override
  String get transactionsAdd => 'Add';

  @override
  String get transactionsThisMonth => 'This month';

  @override
  String get budgetsTotal => 'Total budget';

  @override
  String budgetsSpentOf(String spent, String budget) {
    return '$spent of $budget spent';
  }

  @override
  String get budgetsBreakdown => 'Spending by category';

  @override
  String get budgetsCategories => 'Categories';

  @override
  String budgetsLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetsOver(String amount) {
    return '$amount over';
  }

  @override
  String get budgetsNotSet => 'Tap to set a budget';

  @override
  String get budgetsSpentLabel => 'Spent';

  @override
  String get accountsTotalBalance => 'Total balance';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Theme';

  @override
  String get themeModeSystem => 'Match device';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get transactionFormRepeatLabel => 'Repeat';

  @override
  String get transactionFormRepeatHint =>
      'Added for you each time it comes round.';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get transactionRepeatAction => 'Repeat this transaction';

  @override
  String get transactionsRepeating => 'Repeating';

  @override
  String recurringNext(String frequency, String date) {
    return '$frequency · next $date';
  }

  @override
  String get recurringStop => 'Stop repeating';

  @override
  String get recurringStopped => 'Stopped repeating';

  @override
  String get recurringSetupFailed =>
      'Saved, but the repeat couldn\'t be set up. Try again from the transaction.';

  @override
  String get categoryColorLabel => 'Color';

  @override
  String get categoryEditTitle => 'Edit category';

  @override
  String get profileChangePasswordButton => 'Change Password';

  @override
  String get profileChangePasswordTitle => 'Change password';

  @override
  String get profileCurrentPasswordLabel => 'Current Password';

  @override
  String get profileNewPasswordLabel => 'New Password';

  @override
  String get profileConfirmPasswordLabel => 'Confirm New Password';

  @override
  String get profilePasswordTooShort => 'Use at least 6 characters';

  @override
  String get profilePasswordsDoNotMatch => 'Passwords don\'t match';

  @override
  String get profilePasswordMustDiffer =>
      'Choose a password different from your current one';

  @override
  String get profileWrongCurrentPassword => 'Current password is incorrect';

  @override
  String get profilePasswordChanged => 'Your password has been changed.';
}
