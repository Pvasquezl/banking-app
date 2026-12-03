import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../data_sources/accounts_data_source.dart';
import '../models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this._dataSource);

  final AccountsDataSource _dataSource;

  @override
  Stream<AccountsSnapshot> watchActiveAccounts(String uid) =>
      _dataSource.watchActive(uid).map((raw) {
        final accounts = [
          for (final doc in raw.documents) ?accountFromDocument(doc),
        ];
        return AccountsSnapshot(
          accounts: accounts,
          isFromCache: raw.isFromCache,
        );
      });
}
