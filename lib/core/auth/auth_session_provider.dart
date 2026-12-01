import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'entities/auth_user.dart';
import 'sign_in_guard.dart';
import 'sign_out_precondition.dart';

/// Se sobrescribe en la raíz de composición con `authStateChanges()`.
final authStateStreamProvider = Provider<Stream<AuthUser?>>(
  (ref) => throw UnimplementedError('authStateStreamProvider no inicializado'),
);

/// Sesión actual (`null` si no hay usuario autenticado).
final authSessionProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authStateStreamProvider),
);

/// Se sobrescribe en la composición cuando existe un paso previo al cierre.
final signOutPreconditionProvider = Provider<SignOutPrecondition>(
  (ref) => const NoSignOutPrecondition(),
);

/// Se sobrescribe en la composición cuando existe una restricción de acceso.
final signInGuardProvider = Provider<SignInGuard>(
  (ref) => const AllowAllSignInGuard(),
);
