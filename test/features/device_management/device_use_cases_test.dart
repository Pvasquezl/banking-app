import 'dart:async';

import 'package:banking_app/features/device_management/data/data_sources/string_key_value_store.dart';
import 'package:banking_app/features/device_management/data/repositories/device_local_store_impl.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/entities/device_result.dart';
import 'package:banking_app/features/device_management/domain/entities/pending_sign_out.dart';
import 'package:banking_app/features/device_management/domain/repositories/push_messaging.dart';
import 'package:banking_app/features/device_management/domain/use_cases/check_sign_in_allowed.dart';
import 'package:banking_app/features/device_management/domain/use_cases/clear_pending_sign_out.dart';
import 'package:banking_app/features/device_management/domain/use_cases/manage_notification_permission.dart';
import 'package:banking_app/features/device_management/domain/use_cases/register_device.dart';
import 'package:banking_app/features/device_management/domain/use_cases/set_primary_device.dart';
import 'package:banking_app/features/device_management/domain/use_cases/unregister_device.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Falla en la escritura indicada por [shouldFail] (se evalúa en cada escritura).
class _FailingSecondWriteStore implements StringKeyValueStore {
  _FailingSecondWriteStore(this._inner, this._shouldFail);

  final StringKeyValueStore _inner;
  final bool Function() _shouldFail;

  @override
  Future<String?> read(String key) => _inner.read(key);

  @override
  Future<void> write(String key, String value) async {
    if (_shouldFail()) throw StateError('disco lleno');
    await _inner.write(key, value);
  }

  @override
  Future<void> remove(String key) => _inner.remove(key);
}

void main() {
  late FakeKeyValueStore kv;
  late DeviceLocalStoreImpl store;
  late FakeDeviceRepository repo;
  late FakePushMessaging push;
  late FakeSupport support;

  setUp(() {
    kv = FakeKeyValueStore();
    store = DeviceLocalStoreImpl(kv, generateId: () => uuidA);
    repo = FakeDeviceRepository();
    push = FakePushMessaging();
    support = FakeSupport();
  });

  RegisterDevice register() => RegisterDevice(
    support: support,
    store: store,
    push: push,
    repository: repo,
  );
  SetPrimaryDevice setPrimary() =>
      SetPrimaryDevice(support: support, store: store, repository: repo);
  UnregisterDevice unregister() =>
      UnregisterDevice(support: support, store: store, repository: repo);

  Future<void> mark(String uid, SignOutPhase phase) =>
      store.writePendingSignOut(PendingSignOut(uid: uid, phase: phase));

  DeviceFailure failureOf<T>(DeviceResult<T> r) =>
      (r as DeviceError<T>).failure;

  group('ManageNotificationPermission', () {
    ManageNotificationPermission manage() =>
        ManageNotificationPermission(support: support, push: push);

    test('consulta y solicita sin tocar el registro ni el principal', () async {
      push
        ..permissionValue = PushPermission.notDetermined
        ..requestResult = PushPermission.denied;
      expect(
        (await manage().current() as DeviceOk).value,
        PushPermission.notDetermined,
      );
      expect(
        (await manage().request() as DeviceOk).value,
        PushPermission.denied,
      );
      expect(repo.registerCalls, isEmpty);
      expect(repo.setPrimaryCalls, isEmpty);
      expect(push.tokenCalls, 0);
    });

    test('plataforma no soportada: Skipped sin tocar el plugin', () async {
      support = FakeSupport(supported: false);
      expect(await manage().current(), isA<DeviceSkipped>());
      expect(await manage().request(), isA<DeviceSkipped>());
      expect(push.permissionCalls + push.requestCalls, 0);
    });
  });

  group('RegisterDevice', () {
    test(
      'primer dispositivo: queda principal, con token y plataforma android',
      () async {
        final r = await register()();
        final registration = (r as DeviceOk).value;
        expect(registration.isPrimary, isTrue);
        expect(registration.requiresPrimaryConfirmation, isFalse);
        expect(repo.registerCalls.single.deviceId, uuidA);
        expect(repo.registerCalls.single.platform, 'android');
        expect(repo.registerCalls.single.fcmToken, 'token-0');
      },
    );

    test('dispositivo secundario: requiere confirmación', () async {
      repo.isPrimaryFor = (_) => false;
      final r = await register()();
      final registration = (r as DeviceOk).value;
      expect(registration.isPrimary, isFalse);
      expect(registration.requiresPrimaryConfirmation, isTrue);
    });

    test(
      'con el permiso denegado igualmente obtiene y envía el token',
      () async {
        for (final permission in PushPermission.values) {
          push.permissionValue = permission;
          repo.registerCalls.clear();
          await register()();
          expect(
            repo.registerCalls.single.fcmToken,
            'token-0',
            reason: '$permission',
          );
        }
        expect(push.permissionCalls, 0);
      },
    );

    test('con permiso concedido envía el token', () async {
      push.permissionValue = PushPermission.granted;
      await register()();
      expect(repo.registerCalls.single.fcmToken, 'token-0');
    });

    test(
      'ausencia temporal de token: omite fcmToken, no lo envía vacío',
      () async {
        push.permissionValue = PushPermission.denied;
        push.token = null;
        final r = await register()();
        expect(r, isA<DeviceOk>());
        expect(repo.registerCalls.single.fcmToken, isNull);
      },
    );

    test('sin token disponible se registra igualmente', () async {
      push.token = null;
      final r = await register()();
      expect(r, isA<DeviceOk>());
      expect(repo.registerCalls.single.fcmToken, isNull);
    });

    test('un token vacío se omite', () async {
      push.token = '   ';
      await register()();
      expect(repo.registerCalls.single.fcmToken, isNull);
    });

    test('withToken envía el token renovado con deviceId y platform', () async {
      final r = await register().withToken('nuevo');
      expect(r, isA<DeviceOk>());
      final call = repo.registerCalls.single;
      expect(
        [call.deviceId, call.platform, call.fcmToken],
        [uuidA, 'android', 'nuevo'],
      );
      expect(push.tokenCalls, 0);
    });

    test('reutiliza el mismo UUID en registros sucesivos', () async {
      await register()();
      await register().withToken('x');
      expect(repo.registerCalls.map((c) => c.deviceId).toSet(), {uuidA});
    });

    test(
      'fallo de almacenamiento: StorageFailure, sin llamar al backend',
      () async {
        kv.writeError = StateError('x');
        final r = await register()();
        expect(failureOf(r), isA<DeviceStorageFailure>());
        expect(repo.registerCalls, isEmpty);
      },
    );

    test(
      'errores del backend se propagan sin convertirse en NotApplicable',
      () async {
        repo.registerFailure = const DeviceAlreadyAssociated();
        expect(failureOf(await register()()), isA<DeviceAlreadyAssociated>());
        repo.registerFailure = const DeviceUnavailable();
        expect(failureOf(await register()()), isA<DeviceUnavailable>());
      },
    );

    test('con desasociación pendiente (cualquier fase) se bloquea', () async {
      for (final phase in SignOutPhase.values) {
        await mark('u1', phase);
        expect(failureOf(await register()()), isA<DeviceUnlinkPending>());
        expect(
          failureOf(await register().withToken('t')),
          isA<DeviceUnlinkPending>(),
        );
      }
      expect(repo.registerCalls, isEmpty);
    });

    test(
      'plataforma no soportada: NotApplicable sin UUID, token ni llamadas',
      () async {
        support.supported = false;
        expect(await register()(), isA<DeviceSkipped>());
        expect(await register().withToken('t'), isA<DeviceSkipped>());
        expect(kv.values, isEmpty);
        expect(kv.writeCount, 0);
        expect(
          push.permissionCalls + push.tokenCalls + push.refreshSubscriptions,
          0,
        );
        expect(repo.log, isEmpty);
      },
    );
  });

  group('SetPrimaryDevice', () {
    test('usa el UUID persistido', () async {
      await store.getOrCreateDeviceId();
      expect(await setPrimary()(), isA<DeviceOk>());
      expect(repo.setPrimaryCalls, [uuidA]);
    });

    test(
      'sin UUID registrado: StorageFailure y sin llamada ni UUID nuevo',
      () async {
        expect(failureOf(await setPrimary()()), isA<DeviceStorageFailure>());
        expect(repo.setPrimaryCalls, isEmpty);
        expect(kv.values, isEmpty);
      },
    );

    test('errores de la Callable se propagan', () async {
      await store.getOrCreateDeviceId();
      for (final f in <DeviceFailure>[
        const DeviceNotFound(),
        const DevicePermissionDenied(),
        const DevicePreconditionFailed(),
        const DeviceUnavailable(),
      ]) {
        repo.setPrimaryFailure = f;
        expect(failureOf(await setPrimary()()), same(f));
      }
    });

    test(
      'con desasociación pendiente se bloquea el cambio de principal',
      () async {
        await store.getOrCreateDeviceId();
        await mark('u1', SignOutPhase.unregisterPending);
        expect(failureOf(await setPrimary()()), isA<DeviceUnlinkPending>());
        expect(repo.setPrimaryCalls, isEmpty);
      },
    );

    test('NotApplicable fuera de Android', () async {
      support.supported = false;
      expect(await setPrimary()(), isA<DeviceSkipped>());
      expect(repo.setPrimaryCalls, isEmpty);
    });
  });

  group('UnregisterDevice', () {
    setUp(() async => store.getOrCreateDeviceId());

    test('marca unregisterPending ya persistida mientras la Callable está en curso', () async {
      final gate = Completer<void>();
      repo.unregisterGates.add(gate);
      final future = unregister()('u1');
      await pumpEventQueue();
      expect(repo.unregisterCalls, [uuidA]);
      expect(
        await store.readPendingSignOut(),
        const PendingSignOut(uid: 'u1', phase: SignOutPhase.unregisterPending),
      );
      gate.complete();
      expect(await future, isA<DeviceOk>());
    });

    test(
      'éxito: la marca queda en authSignOutPending y se conserva el UUID',
      () async {
        expect(await unregister()('u1'), isA<DeviceOk>());
        expect(
          await store.readPendingSignOut(),
          const PendingSignOut(
            uid: 'u1',
            phase: SignOutPhase.authSignOutPending,
          ),
        );
        expect(await store.readDeviceId(), uuidA);
      },
    );

    test('fallo de la Callable: la marca sigue en unregisterPending', () async {
      repo.unregisterFailure = const DeviceUnavailable();
      expect(failureOf(await unregister()('u1')), isA<DeviceUnavailable>());
      expect(
        await store.readPendingSignOut(),
        const PendingSignOut(uid: 'u1', phase: SignOutPhase.unregisterPending),
      );
    });

    test('reintento con la misma cuenta vuelve a llamar y completa', () async {
      repo.unregisterFailure = const DeviceUnavailable();
      await unregister()('u1');
      repo.unregisterFailure = null;
      expect(await unregister()('u1'), isA<DeviceOk>());
      expect(repo.unregisterCalls.length, 2);
      expect(
        (await store.readPendingSignOut())!.phase,
        SignOutPhase.authSignOutPending,
      );
    });

    test('fase authSignOutPending: no repite la Callable', () async {
      await mark('u1', SignOutPhase.authSignOutPending);
      expect(await unregister()('u1'), isA<DeviceOk>());
      expect(repo.unregisterCalls, isEmpty);
    });

    test(
      'cuenta distinta con marca pendiente: nunca llama a la Callable',
      () async {
        for (final phase in SignOutPhase.values) {
          await mark('u1', phase);
          expect(
            failureOf(await unregister()('u2')),
            isA<DeviceAccountMismatch>(),
          );
        }
        expect(repo.unregisterCalls, isEmpty);
        expect((await store.readPendingSignOut())!.uid, 'u1');
      },
    );

    test('si falla escribir la segunda fase: Failed y la marca sigue en la primera', () async {
      var writes = 0;
      final flaky = _FailingSecondWriteStore(kv, () => ++writes == 2);
      final local = DeviceLocalStoreImpl(flaky, generateId: () => uuidA);
      final useCase = UnregisterDevice(
        support: support,
        store: local,
        repository: repo,
      );
      expect(failureOf(await useCase('u1')), isA<DeviceStorageFailure>());
      expect(
        (await local.readPendingSignOut())!.phase,
        SignOutPhase.unregisterPending,
      );
    });

    test(
      'si no se puede persistir la marca, no se llama a la Callable',
      () async {
        kv.dropWrites = true;
        expect(
          failureOf(await unregister()('u1')),
          isA<DeviceStorageFailure>(),
        );
        expect(repo.unregisterCalls, isEmpty);
      },
    );

    test('marca sin UUID: StorageFailure, sin regenerar', () async {
      kv.values.remove(DeviceLocalStoreImpl.deviceIdKey);
      await mark('u1', SignOutPhase.unregisterPending);
      expect(failureOf(await unregister()('u1')), isA<DeviceStorageFailure>());
      expect(repo.unregisterCalls, isEmpty);
    });

    test(
      'instalación nunca registrada: nada que desasociar, sin crear UUID',
      () async {
        kv.values.clear();
        expect(await unregister()('u1'), isA<DeviceOk>());
        expect(repo.unregisterCalls, isEmpty);
        expect(kv.values, isEmpty);
      },
    );

    test('NotApplicable fuera de Android', () async {
      support.supported = false;
      expect(await unregister()('u1'), isA<DeviceSkipped>());
      expect(repo.unregisterCalls, isEmpty);
    });
  });

  group('ClearPendingSignOut', () {
    test('elimina authSignOutPending', () async {
      await mark('u1', SignOutPhase.authSignOutPending);
      await ClearPendingSignOut(store)();
      expect(await store.readPendingSignOut(), isNull);
    });

    test('nunca elimina unregisterPending', () async {
      await mark('u1', SignOutPhase.unregisterPending);
      await ClearPendingSignOut(store)();
      expect(await store.readPendingSignOut(), isNotNull);
    });
  });

  group('CheckSignInAllowed', () {
    CheckSignInAllowed guard() =>
        CheckSignInAllowed(support: support, store: store);

    test('sin marca permite', () async => expect(await guard()('u2'), isTrue));

    test('misma cuenta permite', () async {
      await mark('u1', SignOutPhase.unregisterPending);
      expect(await guard()('u1'), isTrue);
    });

    test('otra cuenta con unregisterPending: bloquea', () async {
      await mark('u1', SignOutPhase.unregisterPending);
      expect(await guard()('u2'), isFalse);
      expect(await store.readPendingSignOut(), isNotNull);
    });

    test(
      'otra cuenta con authSignOutPending: permite y limpia la marca obsoleta',
      () async {
        await mark('u1', SignOutPhase.authSignOutPending);
        expect(await guard()('u2'), isTrue);
        expect(await store.readPendingSignOut(), isNull);
      },
    );

    test('marca ilegible: bloquea (falla cerrado)', () async {
      kv.values[DeviceLocalStoreImpl.pendingSignOutKey] = '{';
      expect(await guard()('u2'), isFalse);
    });

    test('fuera de Android siempre permite', () async {
      support.supported = false;
      kv.values[DeviceLocalStoreImpl.pendingSignOutKey] = '{';
      expect(await guard()('u2'), isTrue);
    });
  });
}
