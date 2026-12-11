import 'package:ruay_jung/src/features/recurring/data/datasources/recurring_remote_data_source.dart';
import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';
import 'package:ruay_jung/src/features/recurring/domain/repositories/recurring_repository.dart';

class RecurringRepositoryImpl implements RecurringRepository {
  RecurringRepositoryImpl(this._remoteDataSource);

  final RecurringRemoteDataSource _remoteDataSource;

  @override
  Future<List<RecurringTransaction>> fetchRecurring() => _remoteDataSource.fetchRecurring();

  @override
  Future<RecurringTransaction> createRecurring(RecurringTransaction rule) => _remoteDataSource.createRecurring(rule);

  @override
  Future<bool> claimDue({required String id, required DateTime expectedNextOn, required DateTime newNextOn}) =>
      _remoteDataSource.claimDue(id: id, expectedNextOn: expectedNextOn, newNextOn: newNextOn);

  @override
  Future<void> deleteRecurring(String id) => _remoteDataSource.deleteRecurring(id);
}
