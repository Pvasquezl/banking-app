import 'package:banking_app/core/auth/sign_in_guard.dart';
import 'package:banking_app/features/device_management/data/repositories/device_local_store_impl.dart';
import 'package:banking_app/features/device_management/domain/entities/pending_sign_out.dart';
import 'package:banking_app/features/device_management/presentation/state/device_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'fakes.dart';

/// Infraestructura fake de Device Management para pruebas de Presentation.
///
/// Usa el almacén real sobre un almacén clave-valor en memoria, de modo que
/// las marcas de logout se comportan como en producción.
class DeviceHarness {
  DeviceHarness({bool supported = true, this.decorateGuard})
    : support = FakeSupport(supported: supported);

  /// Sustituye o envuelve el guard de inicio de sesión real.
  final SignInGuard Function(SignInGuard guard)? decorateGuard;
  final FakeSupport support;
  final keyValues = FakeKeyValueStore();
  final repository = FakeDeviceRepository();
  final push = FakePushMessaging();

  late final localStore = DeviceLocalStoreImpl(
    keyValues,
    generateId: () => uuidA,
  );

  List<Override> get overrides => deviceManagementOverrides(
    repository: repository,
    store: localStore,
    push: push,
    support: support,
    decorateGuard: decorateGuard,
  );

  /// Deja una marca de logout pendiente, como si la app se hubiera reiniciado.
  Future<void> seedPending(String uid, SignOutPhase phase) async {
    await localStore.getOrCreateDeviceId();
    await localStore.writePendingSignOut(
      PendingSignOut(uid: uid, phase: phase),
    );
  }

  Future<PendingSignOut?> get pending => localStore.readPendingSignOut();
}
