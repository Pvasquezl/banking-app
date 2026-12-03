import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'entities/auth_user.dart';
import 'sign_in_access_provider.dart';

/// Usuario de la sesión accesible actual, o `null`.
///
/// Es `null` mientras la sesión se carga, se valida o falla: nunca expone el valor
/// previo de un `AsyncValue` durante una transición que aún no fue autorizada.
final accessibleUserProvider = Provider<AuthUser?>((ref) {
  final session = ref.watch(accessibleSessionProvider);
  if (session.isLoading || session.hasError) return null;
  return session.value;
});

/// UID de la sesión accesible; solo cambia cuando cambia la identidad.
final accessibleUidProvider = Provider<String?>(
  (ref) => ref.watch(accessibleUserProvider.select((user) => user?.uid)),
);
