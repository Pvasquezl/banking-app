import '../entities/account.dart';

abstract interface class AccountRepository {
  /// Cuentas activas de [uid], ordenadas por `sortOrder`; emite ante cada cambio.
  Stream<AccountsSnapshot> watchActiveAccounts(String uid);
}
