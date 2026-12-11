import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';

/// How often a recurring transaction repeats.
enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  yearly;

  /// The occurrence after [from]. Monthly and yearly repeats return to
  /// [anchorDay] (the start date's day), clamped to the month's length —
  /// 31 Jan → 28/29 Feb → 31 Mar — rather than drifting to the 28th.
  DateTime next(DateTime from, {required int anchorDay}) {
    DateTime onDay(int year, int month) {
      final lastDay = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, anchorDay > lastDay ? lastDay : anchorDay);
    }

    return switch (this) {
      RecurrenceFrequency.daily => DateTime(from.year, from.month, from.day + 1),
      RecurrenceFrequency.weekly => DateTime(from.year, from.month, from.day + 7),
      RecurrenceFrequency.monthly => onDay(from.year, from.month + 1),
      RecurrenceFrequency.yearly => onDay(from.year + 1, from.month),
    };
  }

  static RecurrenceFrequency fromName(String name) =>
      values.firstWhere((f) => f.name == name, orElse: () => RecurrenceFrequency.monthly);
}

/// A transaction that repeats: each occurrence is added as an ordinary
/// transaction when it falls due. [nextOn] is the next one not yet added.
class RecurringTransaction {
  const RecurringTransaction({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.kind,
    required this.amount,
    required this.frequency,
    required this.startOn,
    required this.nextOn,
    this.note,
  });

  final String id;
  final String accountId;
  final String categoryId;
  final TransactionKind kind;
  final double amount;
  final String? note;
  final RecurrenceFrequency frequency;
  final DateTime startOn;
  final DateTime nextOn;

  DateTime nextAfter(DateTime date) => frequency.next(date, anchorDay: startOn.day);

  RecurringTransaction copyWith({DateTime? nextOn}) => RecurringTransaction(
        id: id,
        accountId: accountId,
        categoryId: categoryId,
        kind: kind,
        amount: amount,
        note: note,
        frequency: frequency,
        startOn: startOn,
        nextOn: nextOn ?? this.nextOn,
      );
}
