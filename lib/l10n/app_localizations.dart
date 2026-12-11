import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonSomethingWentWrong;

  /// No description provided for @navBackToSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Back to Jung Studio'**
  String get navBackToSwitcher;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @overviewIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get overviewIncome;

  /// No description provided for @overviewExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get overviewExpense;

  /// No description provided for @overviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get overviewSaved;

  /// No description provided for @overviewSafeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend / day'**
  String get overviewSafeToSpend;

  /// No description provided for @overviewBudgetSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'This month\'s budget'**
  String get overviewBudgetSectionTitle;

  /// No description provided for @overviewNoBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets set for this month yet'**
  String get overviewNoBudgets;

  /// No description provided for @overviewDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String overviewDaysLeft(int count);

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @transactionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get transactionsEmptyTitle;

  /// No description provided for @transactionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Log your first income or expense to get started.'**
  String get transactionsEmptyBody;

  /// No description provided for @transactionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load transactions'**
  String get transactionsLoadError;

  /// No description provided for @transactionFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get transactionFormAddTitle;

  /// No description provided for @transactionFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get transactionFormEditTitle;

  /// No description provided for @transactionFormAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get transactionFormAmountLabel;

  /// No description provided for @transactionFormAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get transactionFormAmountRequired;

  /// No description provided for @transactionFormIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactionFormIncome;

  /// No description provided for @transactionFormExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get transactionFormExpense;

  /// No description provided for @transactionFormCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transactionFormCategoryLabel;

  /// No description provided for @transactionFormCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get transactionFormCategoryRequired;

  /// No description provided for @transactionFormAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get transactionFormAccountLabel;

  /// No description provided for @transactionFormAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get transactionFormAccountRequired;

  /// No description provided for @transactionFormDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionFormDateLabel;

  /// No description provided for @transactionFormNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get transactionFormNoteLabel;

  /// No description provided for @transactionFormSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Transaction'**
  String get transactionFormSaveButton;

  /// No description provided for @transactionFormDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get transactionFormDeleteButton;

  /// No description provided for @transactionFormNewCategory.
  ///
  /// In en, this message translates to:
  /// **'+ New category'**
  String get transactionFormNewCategory;

  /// No description provided for @transactionFormNewCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get transactionFormNewCategoryTitle;

  /// No description provided for @transactionFormNewCategoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get transactionFormNewCategoryNameLabel;

  /// No description provided for @transactionFormNewCategoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get transactionFormNewCategoryNameRequired;

  /// No description provided for @transactionFormNoAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'Add an account first'**
  String get transactionFormNoAccountsYet;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @budgetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set how much you plan to spend in each category this month.'**
  String get budgetsSubtitle;

  /// No description provided for @budgetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No expense categories yet'**
  String get budgetsEmptyTitle;

  /// No description provided for @budgetsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add an expense category from the transaction form, then set its budget here.'**
  String get budgetsEmptyBody;

  /// No description provided for @budgetsAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get budgetsAmountLabel;

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// No description provided for @accountsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get accountsEmptyTitle;

  /// No description provided for @accountsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a cash, bank, or e-wallet account to start logging transactions.'**
  String get accountsEmptyBody;

  /// No description provided for @accountsAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accountsAddButton;

  /// No description provided for @accountFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accountFormTitle;

  /// No description provided for @accountFormNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountFormNameLabel;

  /// No description provided for @accountFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get accountFormNameRequired;

  /// No description provided for @accountFormTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get accountFormTypeLabel;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountTypeBank;

  /// No description provided for @accountTypeEWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get accountTypeEWallet;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountTypeOther;

  /// No description provided for @accountFormSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accountFormSaveButton;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuestName;

  /// No description provided for @profileGuestBadge.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get profileGuestBadge;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhoneLabel;

  /// No description provided for @profileAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddressLabel;

  /// No description provided for @profileMemberSinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get profileMemberSinceLabel;

  /// No description provided for @profileNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileNotSet;

  /// No description provided for @profileEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditButton;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileFullNameLabel;

  /// No description provided for @profileFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get profileFullNameRequired;

  /// No description provided for @profileSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSavedMessage;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @overviewBudgetFor.
  ///
  /// In en, this message translates to:
  /// **'Budget for {month}'**
  String overviewBudgetFor(String month);

  /// No description provided for @overviewSpentIn.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String overviewSpentIn(String month);

  /// No description provided for @overviewRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining budget'**
  String get overviewRemaining;

  /// No description provided for @overviewOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get overviewOverBudget;

  /// No description provided for @overviewSetBudgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Set budgets to see what\'s left'**
  String get overviewSetBudgetsHint;

  /// No description provided for @overviewPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String overviewPerDay(String amount);

  /// No description provided for @overviewLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get overviewLast7Days;

  /// No description provided for @overviewToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get overviewToday;

  /// No description provided for @overviewYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get overviewYesterday;

  /// No description provided for @overviewThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get overviewThisMonth;

  /// No description provided for @overviewTopCategories.
  ///
  /// In en, this message translates to:
  /// **'Top categories'**
  String get overviewTopCategories;

  /// No description provided for @overviewSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get overviewSeeAll;

  /// No description provided for @overviewNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending yet this month'**
  String get overviewNoSpending;

  /// No description provided for @overviewVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent}% vs last month'**
  String overviewVsLastMonth(String percent);

  /// No description provided for @overviewNewThisMonth.
  ///
  /// In en, this message translates to:
  /// **'New this month'**
  String get overviewNewThisMonth;

  /// No description provided for @transactionsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get transactionsAdd;

  /// No description provided for @transactionsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get transactionsThisMonth;

  /// No description provided for @budgetsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total budget'**
  String get budgetsTotal;

  /// No description provided for @budgetsSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {budget} spent'**
  String budgetsSpentOf(String spent, String budget);

  /// No description provided for @budgetsBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get budgetsBreakdown;

  /// No description provided for @budgetsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get budgetsCategories;

  /// No description provided for @budgetsLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetsLeft(String amount);

  /// No description provided for @budgetsOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budgetsOver(String amount);

  /// No description provided for @budgetsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Tap to set a budget'**
  String get budgetsNotSet;

  /// No description provided for @budgetsSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetsSpentLabel;

  /// No description provided for @accountsTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get accountsTotalBalance;

  /// No description provided for @accountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String accountsCount(int count);

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferences;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileTheme;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @transactionFormRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get transactionFormRepeatLabel;

  /// No description provided for @transactionFormRepeatHint.
  ///
  /// In en, this message translates to:
  /// **'Added for you each time it comes round.'**
  String get transactionFormRepeatHint;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @transactionRepeatAction.
  ///
  /// In en, this message translates to:
  /// **'Repeat this transaction'**
  String get transactionRepeatAction;

  /// No description provided for @transactionsRepeating.
  ///
  /// In en, this message translates to:
  /// **'Repeating'**
  String get transactionsRepeating;

  /// No description provided for @recurringNext.
  ///
  /// In en, this message translates to:
  /// **'{frequency} · next {date}'**
  String recurringNext(String frequency, String date);

  /// No description provided for @recurringStop.
  ///
  /// In en, this message translates to:
  /// **'Stop repeating'**
  String get recurringStop;

  /// No description provided for @recurringStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped repeating'**
  String get recurringStopped;

  /// No description provided for @recurringSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the repeat couldn\'t be set up. Try again from the transaction.'**
  String get recurringSetupFailed;

  /// No description provided for @categoryColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoryColorLabel;

  /// No description provided for @categoryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryEditTitle;

  /// No description provided for @profileChangePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get profileChangePasswordButton;

  /// No description provided for @profileChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePasswordTitle;

  /// No description provided for @profileCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get profileCurrentPasswordLabel;

  /// No description provided for @profileNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get profileNewPasswordLabel;

  /// No description provided for @profileConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get profileConfirmPasswordLabel;

  /// No description provided for @profilePasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get profilePasswordTooShort;

  /// No description provided for @profilePasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get profilePasswordsDoNotMatch;

  /// No description provided for @profilePasswordMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from your current one'**
  String get profilePasswordMustDiffer;

  /// No description provided for @profileWrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get profileWrongCurrentPassword;

  /// No description provided for @profilePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed.'**
  String get profilePasswordChanged;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
