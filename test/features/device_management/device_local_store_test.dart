import 'package:banking_app/features/device_management/data/repositories/device_local_store_impl.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/entities/pending_sign_out.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeKeyValueStore kv;
  late int generated;
  late DeviceLocalStoreImpl store;

  DeviceLocalStoreImpl newStore() {
    return DeviceLocalStoreImpl(
      kv,
      generateId: () {
        generated++;
        return generated == 1 ? uuidA : uuidB;
      },
    );
  }

  setUp(() {
    kv = FakeKeyValueStore();
    generated = 0;
    store = newStore();
  });

  group('UUID', () {
    test('se genera, se persiste y se relee antes de usarse', () async {
      final id = await store.getOrCreateDeviceId();
      expect(id, uuidA);
      expect(kv.values[DeviceLocalStoreImpl.deviceIdKey], uuidA);
    });

    test(
      'persiste entre reinicios (nueva instancia, mismo almacenamiento)',
      () async {
        await store.getOrCreateDeviceId();
        final restarted = newStore();
        expect(await restarted.getOrCreateDeviceId(), uuidA);
        expect(generated, 1);
      },
    );

    test('llamadas concurrentes generan un único UUID', () async {
      final ids = await Future.wait([
        store.getOrCreateDeviceId(),
        store.getOrCreateDeviceId(),
        store.getOrCreateDeviceId(),
      ]);
      expect(ids.toSet(), {uuidA});
      expect(generated, 1);
      expect(kv.writeCount, 1);
    });

    test('readDeviceId no genera nada', () async {
      expect(await store.readDeviceId(), isNull);
      expect(kv.writeCount, 0);
    });

    test('un UUID corrupto es StorageFailure y no se regenera', () async {
      kv.values[DeviceLocalStoreImpl.deviceIdKey] = 'no-es-uuid';
      await expectLater(
        store.getOrCreateDeviceId(),
        throwsA(isA<DeviceStorageFailure>()),
      );
      expect(generated, 0);
      expect(kv.values[DeviceLocalStoreImpl.deviceIdKey], 'no-es-uuid');
    });

    test('fallo de escritura: StorageFailure y no se entrega UUID', () async {
      kv.writeError = StateError('disco lleno');
      await expectLater(
        store.getOrCreateDeviceId(),
        throwsA(isA<DeviceStorageFailure>()),
      );
    });

    test('una escritura que no se persiste falla en la verificación', () async {
      kv.dropWrites = true;
      await expectLater(
        store.getOrCreateDeviceId(),
        throwsA(isA<DeviceStorageFailure>()),
      );
    });

    test(
      'un fallo no queda memorizado: el siguiente intento funciona',
      () async {
        kv.writeError = StateError('x');
        await expectLater(
          store.getOrCreateDeviceId(),
          throwsA(isA<DeviceStorageFailure>()),
        );
        kv.writeError = null;
        expect(await store.getOrCreateDeviceId(), isNotEmpty);
      },
    );

    test('fallo de lectura: StorageFailure', () async {
      kv.readError = StateError('x');
      await expectLater(
        store.getOrCreateDeviceId(),
        throwsA(isA<DeviceStorageFailure>()),
      );
    });

    test('con marca pendiente y sin UUID no se regenera', () async {
      await store.writePendingSignOut(
        const PendingSignOut(uid: 'u1', phase: SignOutPhase.unregisterPending),
      );
      await expectLater(
        store.getOrCreateDeviceId(),
        throwsA(isA<DeviceStorageFailure>()),
      );
      expect(generated, 0);
      expect(kv.values.containsKey(DeviceLocalStoreImpl.deviceIdKey), isFalse);
    });
  });

  group('marca de logout', () {
    const mark = PendingSignOut(
      uid: 'u1',
      phase: SignOutPhase.unregisterPending,
    );

    test('se escribe, se relee y sobrevive a un reinicio', () async {
      await store.writePendingSignOut(mark);
      expect(await newStore().readPendingSignOut(), mark);
    });

    test('las dos fases se distinguen', () async {
      await store.writePendingSignOut(
        const PendingSignOut(uid: 'u1', phase: SignOutPhase.authSignOutPending),
      );
      expect(
        (await store.readPendingSignOut())!.phase,
        SignOutPhase.authSignOutPending,
      );
    });

    test('una escritura no persistida falla antes de continuar', () async {
      kv.dropWrites = true;
      await expectLater(
        store.writePendingSignOut(mark),
        throwsA(isA<DeviceStorageFailure>()),
      );
    });

    test('una marca corrupta es StorageFailure, nunca "sin marca"', () async {
      for (final raw in [
        '{',
        '[]',
        '{"uid":"u1"}',
        '{"uid":"","phase":"unregisterPending"}',
        '{"uid":"u1","phase":"otra"}',
      ]) {
        kv.values[DeviceLocalStoreImpl.pendingSignOutKey] = raw;
        await expectLater(
          store.readPendingSignOut(),
          throwsA(isA<DeviceStorageFailure>()),
          reason: raw,
        );
      }
    });

    test('clear elimina la marca', () async {
      await store.writePendingSignOut(mark);
      await store.clearPendingSignOut();
      expect(await store.readPendingSignOut(), isNull);
    });

    test('fallo al borrar es StorageFailure', () async {
      kv.writeError = StateError('x');
      await expectLater(
        store.clearPendingSignOut(),
        throwsA(isA<DeviceStorageFailure>()),
      );
    });
  });
}
