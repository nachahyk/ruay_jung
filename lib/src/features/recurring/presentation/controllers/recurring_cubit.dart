import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';
import 'package:ruay_jung/src/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:ruay_jung/src/features/transactions/domain/entities/transaction.dart';
import 'package:ruay_jung/src/features/transactions/domain/repositories/transaction_repository.dart';

enum RecurringStatus { initial, loading, loaded, error }

class RecurringState extends Equatable {
  const RecurringState({this.status = RecurringStatus.initial, this.items = const [], this.error});

  final RecurringStatus status;
  final List<RecurringTransaction> items;
  final String? error;

  RecurringState copyWith({RecurringStatus? status, List<RecurringTransaction>? items, String? error}) =>
      RecurringState(status: status ?? this.status, items: items ?? this.items, error: error);

  @override
  List<Object?> get props => [status, items, error];
}

/// Repeating transactions: loads them, adds new ones, stops them, and adds
/// every occurrence that has come due as an ordinary transaction.
class RecurringCubit extends Cubit<RecurringState> {
  RecurringCubit(this._repository, this._transactions) : super(const RecurringState());

  final RecurringRepository _repository;
  final TransactionRepository _transactions;

  /// A safety cap on catch-up after a long absence (a year of daily repeats).
  static const maxCatchUp = 366;

  Future<void> load() async {
    emit(state.copyWith(status: RecurringStatus.loading));
    try {
      emit(state.copyWith(status: RecurringStatus.loaded, items: await _repository.fetchRecurring()));
    } catch (error) {
      emit(state.copyWith(status: RecurringStatus.error, error: error.toString()));
    }
  }

  /// Starts repeating [first] (an occurrence the caller has already saved)
  /// every [frequency], from the occurrence after it.
  Future<void> startRepeating(Transaction first, RecurrenceFrequency frequency) async {
    final day = DateTime(first.occurredOn.year, first.occurredOn.month, first.occurredOn.day);
    final rule = RecurringTransaction(
      id: '',
      accountId: first.accountId,
      categoryId: first.categoryId,
      kind: first.kind,
      amount: first.amount,
      note: first.note,
      frequency: frequency,
      startOn: day,
      nextOn: frequency.next(day, anchorDay: day.day),
    );
    final created = await _repository.createRecurring(rule);
    emit(state.copyWith(items: [...state.items, created]..sort((a, b) => a.nextOn.compareTo(b.nextOn))));
  }

  Future<void> stop(String id) async {
    await _repository.deleteRecurring(id);
    emit(state.copyWith(items: [for (final r in state.items) if (r.id != id) r]));
  }

  /// Adds every occurrence due on or before [today] (catching up after time
  /// away) and returns how many transactions were added. Each rule is
  /// claimed first — its next date moved past today — so another device
  /// running this at the same moment can't add the same occurrences twice.
  Future<int> processDue({DateTime? today}) async {
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    if (state.status != RecurringStatus.loaded) await load();

    var added = 0;
    final updated = <RecurringTransaction>[];
    for (final rule in state.items) {
      if (rule.nextOn.isAfter(day)) {
        updated.add(rule);
        continue;
      }
      final due = <DateTime>[];
      var next = rule.nextOn;
      while (!next.isAfter(day) && due.length < maxCatchUp) {
        due.add(next);
        next = rule.nextAfter(next);
      }
      try {
        final claimed = await _repository.claimDue(id: rule.id, expectedNextOn: rule.nextOn, newNextOn: next);
        if (claimed) {
          for (final date in due) {
            await _transactions.createTransaction(Transaction(
              id: '',
              accountId: rule.accountId,
              categoryId: rule.categoryId,
              kind: rule.kind,
              amount: rule.amount,
              occurredOn: date,
              note: rule.note,
            ));
            added++;
          }
        }
        updated.add(rule.copyWith(nextOn: next));
      } catch (_) {
        // Leave this rule for the next run; carry on with the others.
        updated.add(rule);
      }
    }
    emit(state.copyWith(items: updated..sort((a, b) => a.nextOn.compareTo(b.nextOn))));
    return added;
  }
}
