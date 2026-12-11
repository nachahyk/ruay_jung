import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';

abstract class RecurringRepository {
  Future<List<RecurringTransaction>> fetchRecurring();

  /// [rule]'s id is ignored; the created rule (with its id) is returned.
  Future<RecurringTransaction> createRecurring(RecurringTransaction rule);

  /// Moves the rule's next date from [expectedNextOn] to [newNextOn], only if
  /// it still is [expectedNextOn]. Returns whether this call made the move —
  /// `false` means another device already added those occurrences.
  Future<bool> claimDue({required String id, required DateTime expectedNextOn, required DateTime newNextOn});

  Future<void> deleteRecurring(String id);
}
