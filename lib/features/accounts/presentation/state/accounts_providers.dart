import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/use_cases/arrange_home_accounts.dart';

/// Se sobrescribe en la raíz de composición (`main.dart`) con la implementación real.
final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) =>
      throw UnimplementedError('accountRepositoryProvider no inicializado'),
);

List<Override> accountsOverrides(AccountRepository repository) => [
  accountRepositoryProvider.overrideWithValue(repository),
];

/// Cuentas activas del usuario [uid]. Al estar indexado por UID, un cambio de
/// sesión nunca reutiliza datos de la anterior. Los reintentos son manuales.
final activeAccountsProvider = StreamProvider.autoDispose
    .family<AccountsSnapshot, String>(
      (ref, uid) =>
          ref.watch(accountRepositoryProvider).watchActiveAccounts(uid),
      retry: (_, _) => null,
    );

final arrangeHomeAccountsProvider = Provider<ArrangeHomeAccounts>(
  (ref) => const ArrangeHomeAccounts(),
);
