import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:ruay_jung/src/features/categories/domain/entities/transaction_kind.dart';
import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

RecurringTransaction _fromMap(Map<String, dynamic> map) => RecurringTransaction(
      id: map['id'] as String,
      accountId: map['account_id'] as String,
      categoryId: map['category_id'] as String,
      kind: map['kind'] == 'income' ? TransactionKind.income : TransactionKind.expense,
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String?,
      frequency: RecurrenceFrequency.fromName(map['frequency'] as String),
      startOn: DateTime.parse(map['start_on'] as String),
      nextOn: DateTime.parse(map['next_on'] as String),
    );

class RecurringRemoteDataSource {
  RecurringRemoteDataSource(this._client);

  final SupabaseClient _client;

  static const _table = 'rj_recurring_transactions';

  Future<List<RecurringTransaction>> fetchRecurring() async {
    final rows = await _client.from(_table).select().order('next_on');
    return rows.map(_fromMap).toList();
  }

  Future<RecurringTransaction> createRecurring(RecurringTransaction rule) async {
    final row = await _client
        .from(_table)
        .insert({
          'account_id': rule.accountId,
          'category_id': rule.categoryId,
          'kind': rule.kind.name,
          'amount': rule.amount,
          'note': rule.note,
          'frequency': rule.frequency.name,
          'start_on': _dateKey(rule.startOn),
          'next_on': _dateKey(rule.nextOn),
        })
        .select()
        .single();
    return _fromMap(row);
  }

  Future<bool> claimDue({required String id, required DateTime expectedNextOn, required DateTime newNextOn}) async {
    final rows = await _client
        .from(_table)
        .update({'next_on': _dateKey(newNextOn)})
        .eq('id', id)
        .eq('next_on', _dateKey(expectedNextOn))
        .select('id');
    return rows.isNotEmpty;
  }

  Future<void> deleteRecurring(String id) => _client.from(_table).delete().eq('id', id);
}
