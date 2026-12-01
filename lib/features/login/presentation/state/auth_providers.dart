import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../../../core/auth/auth_session_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/use_cases/sign_in_with_email.dart';
import '../../domain/use_cases/sign_out.dart';

/// Se sobrescribe en la raíz de composición (`main.dart`) con la implementación real.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('authRepositoryProvider no inicializado'),
);

/// Conecta [repository] con los providers compartidos de `core/auth`.
List<Override> authProviderOverrides(AuthRepository repository) => [
  authRepositoryProvider.overrideWithValue(repository),
  authStateStreamProvider.overrideWith(
    (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
  ),
];

final signInWithEmailProvider = Provider<SignInWithEmail>(
  (ref) => SignInWithEmail(
    ref.watch(authRepositoryProvider),
    ref.watch(signInGuardProvider),
  ),
);

final signOutProvider = Provider<SignOut>(
  (ref) => SignOut(
    ref.watch(authRepositoryProvider),
    ref.watch(signOutPreconditionProvider),
  ),
);
