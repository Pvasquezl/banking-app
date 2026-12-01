import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../../../core/auth/auth_session_provider.dart';
import '../../../../core/auth/sign_in_access_provider.dart';
import '../../../../core/auth/sign_in_guard.dart';
import '../../domain/entities/device_support.dart';
import '../../domain/repositories/device_local_store.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/repositories/push_messaging.dart';
import '../../domain/services/device_session_coordinator.dart';
import '../../domain/use_cases/check_sign_in_allowed.dart';
import '../../domain/use_cases/clear_pending_sign_out.dart';
import '../../domain/use_cases/manage_notification_permission.dart';
import '../../domain/use_cases/register_device.dart';
import '../../domain/use_cases/set_primary_device.dart';
import '../../domain/use_cases/unregister_device.dart';

/// Los cuatro puertos se sobrescriben en la raíz de composición (`main.dart`).
final deviceRepositoryProvider = Provider<DeviceRepository>(
  (ref) => throw UnimplementedError('deviceRepositoryProvider no inicializado'),
);

final deviceLocalStoreProvider = Provider<DeviceLocalStore>(
  (ref) => throw UnimplementedError('deviceLocalStoreProvider no inicializado'),
);

final pushMessagingProvider = Provider<PushMessaging>(
  (ref) => throw UnimplementedError('pushMessagingProvider no inicializado'),
);

final deviceSupportPolicyProvider = Provider<DeviceSupportPolicy>(
  (ref) =>
      throw UnimplementedError('deviceSupportPolicyProvider no inicializado'),
);

/// Permiso de notificaciones: independiente del coordinador de registro.
final manageNotificationPermissionProvider =
    Provider<ManageNotificationPermission>(
      (ref) => ManageNotificationPermission(
        support: ref.watch(deviceSupportPolicyProvider),
        push: ref.watch(pushMessagingProvider),
      ),
    );

/// Único coordinador de Device Management.
///
/// Sigue a `accessibleSessionProvider` (derivado de `authSessionProvider`, la
/// única fuente de verdad de la sesión), así
/// que registra tanto tras un login como al restaurar una sesión. Una sesión
/// recién autenticada no se informa hasta que el guard la valida.
/// misma identidad es idempotente, por lo que los rebuilds no duplican registros.
final deviceSessionCoordinatorProvider = Provider<DeviceSessionCoordinator>((
  ref,
) {
  final support = ref.watch(deviceSupportPolicyProvider);
  final store = ref.watch(deviceLocalStoreProvider);
  final push = ref.watch(pushMessagingProvider);
  final repository = ref.watch(deviceRepositoryProvider);

  final coordinator = DeviceSessionCoordinator(
    support: support,
    push: push,
    registerDevice: RegisterDevice(
      support: support,
      store: store,
      push: push,
      repository: repository,
    ),
    setPrimaryDevice: SetPrimaryDevice(
      support: support,
      store: store,
      repository: repository,
    ),
    unregisterDevice: UnregisterDevice(
      support: support,
      store: store,
      repository: repository,
    ),
    clearPendingSignOut: ClearPendingSignOut(store),
    checkSignInAllowed: CheckSignInAllowed(support: support, store: store),
  );

  ref.listen(accessibleSessionProvider, (_, next) {
    // Mientras la sesión se resuelve o falla no se informa de ningún cambio.
    if (next case AsyncData(:final value)) coordinator.onSession(value?.uid);
  }, fireImmediately: true);
  ref.onDispose(() => unawaited(coordinator.dispose()));
  return coordinator;
});

/// Conecta los puertos de Domain y los puertos de `core/auth`.
///
/// [decorateGuard] permite envolver el guard real (p. ej. para simular un guard
/// lento en pruebas).
List<Override> deviceManagementOverrides({
  required DeviceRepository repository,
  required DeviceLocalStore store,
  required PushMessaging push,
  required DeviceSupportPolicy support,
  SignInGuard Function(SignInGuard guard)? decorateGuard,
}) => [
  deviceRepositoryProvider.overrideWithValue(repository),
  deviceLocalStoreProvider.overrideWithValue(store),
  pushMessagingProvider.overrideWithValue(push),
  deviceSupportPolicyProvider.overrideWithValue(support),
  signOutPreconditionProvider.overrideWith(
    (ref) => ref.watch(deviceSessionCoordinatorProvider),
  ),
  signInGuardProvider.overrideWith((ref) {
    final guard = ref.watch(deviceSessionCoordinatorProvider);
    return decorateGuard == null ? guard : decorateGuard(guard);
  }),
];
