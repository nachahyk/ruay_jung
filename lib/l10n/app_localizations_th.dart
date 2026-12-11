// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get commonCancel => 'ยกเลิก';

  @override
  String get commonSave => 'บันทึก';

  @override
  String get commonDelete => 'ลบ';

  @override
  String get commonSomethingWentWrong => 'เกิดข้อผิดพลาด';

  @override
  String get navBackToSwitcher => 'กลับไป Jung Studio';

  @override
  String get navOverview => 'ภาพรวม';

  @override
  String get navTransactions => 'รายการ';

  @override
  String get navBudgets => 'งบประมาณ';

  @override
  String get navAccounts => 'บัญชี';

  @override
  String get overviewTitle => 'ภาพรวม';

  @override
  String get overviewIncome => 'รายรับ';

  @override
  String get overviewExpense => 'รายจ่าย';

  @override
  String get overviewSaved => 'เก็บได้แล้ว';

  @override
  String get overviewSafeToSpend => 'ใช้ได้ต่อวัน';

  @override
  String get overviewBudgetSectionTitle => 'งบประมาณเดือนนี้';

  @override
  String get overviewNoBudgets => 'ยังไม่ได้ตั้งงบประมาณเดือนนี้';

  @override
  String overviewDaysLeft(int count) {
    return 'เหลืออีก $count วัน';
  }

  @override
  String get transactionsTitle => 'รายการ';

  @override
  String get transactionsEmptyTitle => 'ยังไม่มีรายการ';

  @override
  String get transactionsEmptyBody => 'เริ่มบันทึกรายรับหรือรายจ่ายแรกของคุณ';

  @override
  String get transactionsLoadError => 'โหลดรายการไม่สำเร็จ';

  @override
  String get transactionFormAddTitle => 'เพิ่มรายการ';

  @override
  String get transactionFormEditTitle => 'แก้ไขรายการ';

  @override
  String get transactionFormAmountLabel => 'จำนวนเงิน';

  @override
  String get transactionFormAmountRequired => 'กรุณากรอกจำนวนเงิน';

  @override
  String get transactionFormIncome => 'รายรับ';

  @override
  String get transactionFormExpense => 'รายจ่าย';

  @override
  String get transactionFormCategoryLabel => 'หมวดหมู่';

  @override
  String get transactionFormCategoryRequired => 'กรุณาเลือกหมวดหมู่';

  @override
  String get transactionFormAccountLabel => 'บัญชี';

  @override
  String get transactionFormAccountRequired => 'กรุณาเลือกบัญชี';

  @override
  String get transactionFormDateLabel => 'วันที่';

  @override
  String get transactionFormNoteLabel => 'โน้ต (ไม่บังคับ)';

  @override
  String get transactionFormSaveButton => 'บันทึกรายการ';

  @override
  String get transactionFormDeleteButton => 'ลบรายการ';

  @override
  String get transactionFormNewCategory => '+ หมวดหมู่ใหม่';

  @override
  String get transactionFormNewCategoryTitle => 'หมวดหมู่ใหม่';

  @override
  String get transactionFormNewCategoryNameLabel => 'ชื่อหมวดหมู่';

  @override
  String get transactionFormNewCategoryNameRequired => 'กรุณากรอกชื่อหมวดหมู่';

  @override
  String get transactionFormNoAccountsYet => 'กรุณาเพิ่มบัญชีก่อน';

  @override
  String get budgetsTitle => 'งบประมาณ';

  @override
  String get budgetsSubtitle => 'ตั้งงบที่วางแผนจะใช้ในแต่ละหมวดหมู่เดือนนี้';

  @override
  String get budgetsEmptyTitle => 'ยังไม่มีหมวดหมู่รายจ่าย';

  @override
  String get budgetsEmptyBody =>
      'เพิ่มหมวดหมู่รายจ่ายจากฟอร์มรายการ แล้วค่อยตั้งงบที่นี่';

  @override
  String get budgetsAmountLabel => 'งบประมาณต่อเดือน';

  @override
  String get accountsTitle => 'บัญชี';

  @override
  String get accountsEmptyTitle => 'ยังไม่มีบัญชี';

  @override
  String get accountsEmptyBody =>
      'เพิ่มบัญชีเงินสด ธนาคาร หรือ e-wallet เพื่อเริ่มบันทึกรายการ';

  @override
  String get accountsAddButton => 'เพิ่มบัญชี';

  @override
  String get accountFormTitle => 'เพิ่มบัญชี';

  @override
  String get accountFormNameLabel => 'ชื่อบัญชี';

  @override
  String get accountFormNameRequired => 'กรุณากรอกชื่อบัญชี';

  @override
  String get accountFormTypeLabel => 'ประเภท';

  @override
  String get accountTypeCash => 'เงินสด';

  @override
  String get accountTypeBank => 'ธนาคาร';

  @override
  String get accountTypeEWallet => 'E-Wallet';

  @override
  String get accountTypeOther => 'อื่นๆ';

  @override
  String get accountFormSaveButton => 'เพิ่มบัญชี';

  @override
  String get profileTitle => 'โปรไฟล์';

  @override
  String get profileGuestName => 'ผู้เยี่ยมชม';

  @override
  String get profileGuestBadge => 'บัญชีผู้เยี่ยมชม';

  @override
  String get profileEmailLabel => 'อีเมล';

  @override
  String get profilePhoneLabel => 'เบอร์โทรศัพท์';

  @override
  String get profileAddressLabel => 'ที่อยู่';

  @override
  String get profileMemberSinceLabel => 'เป็นสมาชิกตั้งแต่';

  @override
  String get profileNotSet => 'ยังไม่ได้ระบุ';

  @override
  String get profileEditButton => 'แก้ไขโปรไฟล์';

  @override
  String get profileEditTitle => 'แก้ไขโปรไฟล์';

  @override
  String get profileFullNameLabel => 'ชื่อ-นามสกุล';

  @override
  String get profileFullNameRequired => 'กรุณากรอกชื่อ';

  @override
  String get profileSavedMessage => 'อัปเดตโปรไฟล์แล้ว';

  @override
  String get profileSignOut => 'ออกจากระบบ';

  @override
  String get navProfile => 'โปรไฟล์';

  @override
  String overviewBudgetFor(String month) {
    return 'งบประมาณเดือน $month';
  }

  @override
  String overviewSpentIn(String month) {
    return 'ใช้ไปเดือน $month';
  }

  @override
  String get overviewRemaining => 'งบคงเหลือ';

  @override
  String get overviewOverBudget => 'เกินงบแล้ว';

  @override
  String get overviewSetBudgetsHint => 'ตั้งงบเพื่อดูยอดคงเหลือ';

  @override
  String overviewPerDay(String amount) {
    return '$amount / วัน';
  }

  @override
  String get overviewLast7Days => '7 วันที่ผ่านมา';

  @override
  String get overviewToday => 'วันนี้';

  @override
  String get overviewYesterday => 'เมื่อวาน';

  @override
  String get overviewThisMonth => 'เดือนนี้';

  @override
  String get overviewTopCategories => 'หมวดที่ใช้มากที่สุด';

  @override
  String get overviewSeeAll => 'ดูทั้งหมด';

  @override
  String get overviewNoSpending => 'เดือนนี้ยังไม่มีรายจ่าย';

  @override
  String overviewVsLastMonth(String percent) {
    return '$percent% เทียบเดือนก่อน';
  }

  @override
  String get overviewNewThisMonth => 'ใหม่เดือนนี้';

  @override
  String get transactionsAdd => 'เพิ่ม';

  @override
  String get transactionsThisMonth => 'เดือนนี้';

  @override
  String get budgetsTotal => 'งบทั้งหมด';

  @override
  String budgetsSpentOf(String spent, String budget) {
    return 'ใช้ไป $spent จาก $budget';
  }

  @override
  String get budgetsBreakdown => 'สัดส่วนรายจ่าย';

  @override
  String get budgetsCategories => 'หมวดหมู่';

  @override
  String budgetsLeft(String amount) {
    return 'เหลือ $amount';
  }

  @override
  String budgetsOver(String amount) {
    return 'เกิน $amount';
  }

  @override
  String get budgetsNotSet => 'แตะเพื่อตั้งงบ';

  @override
  String get budgetsSpentLabel => 'ใช้ไป';

  @override
  String get accountsTotalBalance => 'ยอดรวมทุกบัญชี';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count บัญชี',
    );
    return '$_temp0';
  }

  @override
  String get profilePreferences => 'การตั้งค่า';

  @override
  String get profileLanguage => 'ภาษา';

  @override
  String get profileTheme => 'ธีม';

  @override
  String get themeModeSystem => 'ตามอุปกรณ์';

  @override
  String get themeModeLight => 'สว่าง';

  @override
  String get themeModeDark => 'มืด';

  @override
  String get transactionFormRepeatLabel => 'ทำซ้ำ';

  @override
  String get transactionFormRepeatHint =>
      'บันทึกให้อัตโนมัติทุกครั้งที่ถึงกำหนด';

  @override
  String get repeatNever => 'ไม่ทำซ้ำ';

  @override
  String get repeatDaily => 'ทุกวัน';

  @override
  String get repeatWeekly => 'ทุกสัปดาห์';

  @override
  String get repeatMonthly => 'ทุกเดือน';

  @override
  String get repeatYearly => 'ทุกปี';

  @override
  String get transactionRepeatAction => 'ทำรายการนี้ซ้ำ';

  @override
  String get transactionsRepeating => 'รายการประจำ';

  @override
  String recurringNext(String frequency, String date) {
    return '$frequency · ครั้งถัดไป $date';
  }

  @override
  String get recurringStop => 'หยุดทำซ้ำ';

  @override
  String get recurringStopped => 'หยุดทำซ้ำแล้ว';

  @override
  String get recurringSetupFailed =>
      'บันทึกแล้ว แต่ตั้งค่าการทำซ้ำไม่สำเร็จ ลองใหม่จากรายการนี้';

  @override
  String get categoryColorLabel => 'สี';

  @override
  String get categoryEditTitle => 'แก้ไขหมวดหมู่';

  @override
  String get profileChangePasswordButton => 'เปลี่ยนรหัสผ่าน';

  @override
  String get profileChangePasswordTitle => 'เปลี่ยนรหัสผ่าน';

  @override
  String get profileCurrentPasswordLabel => 'รหัสผ่านปัจจุบัน';

  @override
  String get profileNewPasswordLabel => 'รหัสผ่านใหม่';

  @override
  String get profileConfirmPasswordLabel => 'ยืนยันรหัสผ่านใหม่';

  @override
  String get profilePasswordTooShort => 'ใช้อย่างน้อย 6 ตัวอักษร';

  @override
  String get profilePasswordsDoNotMatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get profilePasswordMustDiffer =>
      'กรุณาเลือกรหัสผ่านที่ต่างจากรหัสผ่านปัจจุบัน';

  @override
  String get profileWrongCurrentPassword => 'รหัสผ่านปัจจุบันไม่ถูกต้อง';

  @override
  String get profilePasswordChanged => 'เปลี่ยนรหัสผ่านเรียบร้อยแล้ว';
}
