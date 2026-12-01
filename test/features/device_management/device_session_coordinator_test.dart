import 'dart:async';

import 'package:banking_app/core/auth/sign_out_precondition.dart';
import 'package:banking_app/features/device_management/data/repositories/device_local_store_impl.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/entities/device_result.dart';
import 'package:banking_app/features/device_management/domain/entities/pending_sign_out.dart';
import 'package:banking_app/features/device_management/domain/services/device_session_coordinator.dart';
import 'package:banking_app/features/device_management/domain/use_cases/check_sign_in_allowed.dart';
import 'package:banking_app/features/device_management/domain/use_cases/clear_pending_sign_out.dart';
import 'package:banking_app/features/device_management/domain/use_cases/register_device.dart';
import 'package:banking_app/features/device_management/domain/use_cases/set_primary_device.dart';
import 'package:banking_app/features/device_management/domain/use_cases/unregister_device.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeKeyValueStore kv;
  late DeviceLocalStoreImpl store;
  late FakeDeviceRepository repo;
  late FakePushMessaging push;
  late FakeSupport support;
  late DeviceSessionCoordinator coordinator;

  setUp(() {
    kv = FakeKeyValueStore();
    store = DeviceLocalStoreImpl(kv, generateId: () => uuidA);
    repo = FakeDeviceRepository();
    push = FakePushMessaging();
    support = FakeSupport();
    coordinator = DeviceSessionCoordinator(
      support: support,
      push: push,
      registerDevice: RegisterDevice(
        support: support,
        store: store,
        push: push,
        repository: repo,
      ),
      setPrimaryDevice: SetPrimaryDevice(
        support: support,
        store: store,
        repository: repo,
      ),
      unregisterDevice: UnregisterDevice(
        support: support,
        store: store,
        repository: repo,
      ),
      clearPendingSignOut: ClearPendingSignOut(store),
      checkSignInAllowed: CheckSignInAllowed(support: support, store: store),
    );
    addTearDown(coordinator.dispose);
  });

  Future<void> settle() => pumpEventQueue();

  group('registro por sesión', () {
    test('un único registro por sesión aunque se pida varias veces', () async {
      coordinator.onSession('u1');
      await Future.wait([
        coordinator.registerForSession(),
        coordinator.registerForSession(),
        coordinator.registerForSession(),
      ]);
      expect(repo.registerCalls, hasLength(1));
      expect(coordinator.state.registration!.isPrimary, isTrue);
      // Repetir el mismo uid no reinicia la sesión.
      coordinator.onSession('u1');
      await settle();
      expect(repo.registerCalls, hasLength(1));
    });

    test('tras un fallo, volver a pedirlo es el reintento manual (sin automáticos)', () async {
      repo.registerFailure = const DeviceUnavailable();
      coordinator.onSession('u1');
      await settle();
      expect(coordinator.state.failure, isA<DeviceUnavailable>());
      expect(repo.registerCalls, hasLength(1));

      repo.registerFailure = null;
      await coordinator.registerForSession();
      expect(repo.registerCalls, hasLength(2));
      expect(coordinator.state.failure, isNull);
      expect(coordinator.state.registration, isNotNull);
    });

    test('dispositivo secundario queda reflejado en el estado', () async {
      repo.isPrimaryFor = (_) => false;
      coordinator.onSession('u1');
      await settle();
      expect(
        coordinator.state.registration!.requiresPrimaryConfirmation,
        isTrue,
      );
    });

    test('NotApplicable: sin UUID, token, suscripción ni llamadas', () async {
      support.supported = false;
      coordinator.onSession('u1');
      await settle();
      expect(coordinator.state.notApplicable, isTrue);
      expect(repo.log, isEmpty);
      expect(kv.values, isEmpty);
      expect(
        push.permissionCalls + push.tokenCalls + push.refreshSubscriptions,
        0,
      );
      expect(await coordinator.setPrimary(), isA<DeviceSkipped>());
      expect(
        await coordinator.prepare('u1'),
        isA<SignOutPreconditionNotApplicable>(),
      );
      expect(await coordinator.isAllowed('u9'), isTrue);
    });

    test('reinicio con marca de la misma cuenta: no registra', () async {
      await store.getOrCreateDeviceId();
      await store.writePendingSignOut(
        const PendingSignOut(uid: 'u1', phase: SignOutPhase.unregisterPending),
      );
      coordinator.onSession('u1');
      await settle();
      expect(repo.registerCalls, isEmpty);
      expect(coordinator.state.failure, isA<DeviceUnlinkPending>());
    });
  });

  group('token FCM', () {
    test('la renovación actualiza el token sin cambiar el principal', () async {
      coordinator.onSession('u1');
      await settle();
      push.refresh.add('t1');
      await settle();
      expect(repo.registerCalls.last.fcmToken, 't1');
      expect(coordinator.state.registration!.isPrimary, isTrue);
      expect(repo.setPrimaryCalls, isEmpty);
    });

    test(
      'renovaciones durante una operación se consolidan en la última',
      () async {
        final gate = Completer<void>();
        repo.registerGates.add(gate);
        coordinator.onSession('u1');
        await settle();
        unawaited(coordinator.onTokenRefreshed('t1'));
        unawaited(coordinator.onTokenRefreshed('t2'));
        unawaited(coordinator.onTokenRefreshed('t3'));
        gate.complete();
        await settle();
        expect(repo.registerCalls.map((c) => c.fcmToken), ['token-0', 't3']);
      },
    );

    test(
      'una renovación mientras se sincroniza otra genera una sola posterior',
      () async {
        coordinator.onSession('u1');
        await settle();
        final gate = Completer<void>();
        repo.registerGates.add(gate);
        unawaited(coordinator.onTokenRefreshed('t1'));
        await settle();
        unawaited(coordinator.onTokenRefreshed('t2'));
        unawaited(coordinator.onTokenRefreshed('t3'));
        gate.complete();
        await settle();
        expect(repo.registerCalls.map((c) => c.fcmToken), [
          'token-0',
          't1',
          't3',
        ]);
        // Nunca dos solicitudes simultáneas.
        expect(repo.log.where((e) => e.startsWith('register')).toList(), [
          'register:start',
          'register:end',
          'register:start',
          'register:end',
          'register:start',
          'register:end',
        ]);
      },
    );

    test(
      'sin registro confirmado la renovación no registra por su cuenta',
      () async {
        repo.registerFailure = const DeviceUnavailable();
        coordinator.onSession('u1');
        await settle();
        await coordinator.onTokenRefreshed('t1');
        expect(repo.registerCalls, hasLength(1));
      },
    );

    test('al terminar la sesión se cancelan las renovaciones', () async {
      coordinator.onSession('u1');
      await settle();
      coordinator.onSession(null);
      push.refresh.add('t9');
      await settle();
      expect(repo.registerCalls, hasLength(1));
    });
  });

  group('cambio de principal', () {
    test('llamadas simultáneas se ejecutan una sola vez', () async {
      repo.isPrimaryFor = (_) => false;
      coordinator.onSession('u1');
      await settle();
      final results = await Future.wait([
        coordinator.setPrimary(),
        coordinator.setPrimary(),
      ]);
      expect(results, everyElement(isA<DeviceOk>()));
      expect(repo.setPrimaryCalls, hasLength(1));
      final r = coordinator.state.registration!;
      expect([r.isPrimary, r.requiresPrimaryConfirmation], [true, false]);
    });

    test('espera al registro en curso y no se solapa con él', () async {
      repo.isPrimaryFor = (_) => false;
      final gate = Completer<void>();
      repo.registerGates.add(gate);
      coordinator.onSession('u1');
      await settle();
      final future = coordinator.setPrimary();
      await settle();
      expect(repo.setPrimaryCalls, isEmpty);
      gate.complete();
      await future;
      expect(repo.log, ['register:start', 'register:end', 'setPrimary']);
    });

    test('un error se refleja y no cambia el principal', () async {
      repo.isPrimaryFor = (_) => false;
      repo.setPrimaryFailure = const DeviceNotFound();
      coordinator.onSession('u1');
      await settle();
      final result = await coordinator.setPrimary();
      expect((result as DeviceError).failure, isA<DeviceNotFound>());
      expect(coordinator.state.registration!.isPrimary, isFalse);
    });

    test('sin sesión no llama al backend', () async {
      final result = await coordinator.setPrimary();
      expect((result as DeviceError).failure, isA<DeviceUnauthenticated>());
      expect(repo.setPrimaryCalls, isEmpty);
    });
  });

  group('sesiones y respuestas tardías', () {
    test(
      'la respuesta de una sesión anterior no modifica el estado actual',
      () async {
        repo.isPrimaryFor = (i) => i != 0;
        final gate = Completer<void>();
        repo.registerGates.add(gate);
        final states = <DeviceSessionState>[];
        coordinator.changes.listen(states.add);

        coordinator.onSession('u1');
        await settle();
        coordinator.onSession('u2');
        gate.complete();
        await settle();

        expect(
          states.where((s) => s.uid == 'u1' && s.registration != null),
          isEmpty,
        );
        expect(coordinator.state.uid, 'u2');
        expect(coordinator.state.registration, isNotNull);
        expect(repo.registerCalls, hasLength(2));
      },
    );

    test('setPrimary de una sesión anterior se descarta', () async {
      repo.isPrimaryFor = (_) => false;
      coordinator.onSession('u1');
      await settle();
      final future = coordinator.setPrimary();
      coordinator.onSession('u2');
      final result = await future;
      expect((result as DeviceError).failure, isA<DeviceAccountMismatch>());
      expect(repo.setPrimaryCalls, isEmpty);
    });
  });

  group('logout', () {
    Future<void> sessionReady() async {
      coordinator.onSession('u1');
      await settle();
    }

    test('desasocia primero; la marca pasa a authSignOutPending', () async {
      await sessionReady();
      expect(
        await coordinator.prepare('u1'),
        isA<SignOutPreconditionConfirmed>(),
      );
      expect(repo.unregisterCalls, [uuidA]);
      expect(
        await store.readPendingSignOut(),
        const PendingSignOut(uid: 'u1', phase: SignOutPhase.authSignOutPending),
      );
    });

    test('espera a las operaciones anteriores y bloquea las nuevas', () async {
      repo.isPrimaryFor = (_) => false;
      final gate = Completer<void>();
      await sessionReady();
      repo.registerGates.add(gate);
      unawaited(coordinator.onTokenRefreshed('t1'));
      await settle();
      expect(repo.log.last, 'register:start');

      final logout = coordinator.prepare('u1');
      expect(coordinator.isSignOutInProgress, isTrue);
      expect(repo.unregisterCalls, isEmpty);

      // Operaciones nuevas durante el logout se rechazan sin ejecutarse.
      final setPrimary = await coordinator.setPrimary();
      expect((setPrimary as DeviceError).failure, isA<DeviceUnlinkPending>());
      await coordinator.onTokenRefreshed('t2');
      await coordinator.registerForSession();

      gate.complete();
      expect(await logout, isA<SignOutPreconditionConfirmed>());
      expect(repo.log.skip(2), [
        'register:start',
        'register:end',
        'unregister:start',
        'unregister:end',
      ]);
      expect(repo.setPrimaryCalls, isEmpty);
      expect(repo.registerCalls.map((c) => c.fcmToken), ['token-0', 't1']);
    });

    test('solicitudes de logout simultáneas desasocian una sola vez', () async {
      await sessionReady();
      final results = await Future.wait([
        coordinator.prepare('u1'),
        coordinator.prepare('u1'),
      ]);
      expect(results, everyElement(isA<SignOutPreconditionConfirmed>()));
      expect(repo.unregisterCalls, hasLength(1));
    });

    test(
      'fallo: Pending, sin cerrar Auth, marca intacta y reintento posible',
      () async {
        await sessionReady();
        repo.unregisterFailure = const DeviceUnavailable();
        expect(
          await coordinator.prepare('u1'),
          isA<SignOutPreconditionPending>(),
        );
        expect(coordinator.state.failure, isA<DeviceUnavailable>());
        expect(
          (await store.readPendingSignOut())!.phase,
          SignOutPhase.unregisterPending,
        );
        expect(coordinator.isSignOutInProgress, isFalse);

        repo.unregisterFailure = null;
        expect(
          await coordinator.prepare('u1'),
          isA<SignOutPreconditionConfirmed>(),
        );
      },
    );

    test(
      'con una desasociación pendiente se bloquean registro y principal',
      () async {
        await sessionReady();
        repo.unregisterFailure = const DeviceUnavailable();
        await coordinator.prepare('u1');
        repo.registerCalls.clear();
        await coordinator.registerForSession();
        await coordinator.onTokenRefreshed('t');
        final result = await coordinator.setPrimary();
        expect((result as DeviceError).failure, isA<DeviceUnlinkPending>());
        expect(repo.registerCalls, isEmpty);
        expect(repo.setPrimaryCalls, isEmpty);
      },
    );

    test(
      'Auth falló tras desasociar: reintento sin repetir la Callable',
      () async {
        await sessionReady();
        await coordinator.prepare('u1');
        // Firebase Auth signOut falló: la sesión sigue activa y se reintenta.
        expect(
          await coordinator.prepare('u1'),
          isA<SignOutPreconditionConfirmed>(),
        );
        expect(repo.unregisterCalls, hasLength(1));
      },
    );

    test('éxito de Auth: la marca authSignOutPending se elimina y se conserva el UUID', () async {
      await sessionReady();
      await coordinator.prepare('u1');
      await coordinator.signOutCompleted();
      expect(await store.readPendingSignOut(), isNull);
      expect(await store.readDeviceId(), uuidA);
    });

    test(
      'Auth se perdió con authSignOutPending: se limpia al quedar sin sesión',
      () async {
        await sessionReady();
        await coordinator.prepare('u1');
        coordinator.onSession(null);
        await settle();
        expect(await store.readPendingSignOut(), isNull);
      },
    );

    test('Auth se perdió con unregisterPending: la marca se conserva y bloquea otra cuenta', () async {
      await sessionReady();
      repo.unregisterFailure = const DeviceUnavailable();
      await coordinator.prepare('u1');
      coordinator.onSession(null);
      await settle();
      expect(
        (await store.readPendingSignOut())!.phase,
        SignOutPhase.unregisterPending,
      );
      expect(await coordinator.isAllowed('u2'), isFalse);
      expect(await coordinator.isAllowed('u1'), isTrue);

      // Otra cuenta nunca desasocia ni registra el dispositivo.
      coordinator.onSession('u2');
      await settle();
      expect(
        await coordinator.prepare('u2'),
        isA<SignOutPreconditionPending>(),
      );
      expect(repo.unregisterCalls, hasLength(1));
      expect(repo.registerCalls, hasLength(1));
    });

    test(
      'prepare con una cuenta distinta a la sesión no llama al backend',
      () async {
        await sessionReady();
        expect(
          await coordinator.prepare('otra'),
          isA<SignOutPreconditionPending>(),
        );
        expect(coordinator.state.failure, isA<DeviceAccountMismatch>());
        expect(repo.unregisterCalls, isEmpty);
      },
    );

    test(
      'un fallo de almacenamiento al marcar no cierra la sesión (Pending)',
      () async {
        await sessionReady();
        kv.dropWrites = true;
        expect(
          await coordinator.prepare('u1'),
          isA<SignOutPreconditionPending>(),
        );
        expect(coordinator.state.failure, isA<DeviceStorageFailure>());
        expect(repo.unregisterCalls, isEmpty);
      },
    );
  });
}
