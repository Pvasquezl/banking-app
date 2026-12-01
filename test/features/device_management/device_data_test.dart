import 'package:banking_app/features/device_management/data/data_sources/device_functions_data_source.dart';
import 'package:banking_app/features/device_management/data/repositories/device_repository_impl.dart';
import 'package:banking_app/features/device_management/data/repositories/platform_device_support.dart';
import 'package:banking_app/features/device_management/data/repositories/push_messaging_impl.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/entities/device_support.dart';
import 'package:banking_app/features/device_management/domain/repositories/push_messaging.dart';
import 'package:banking_app/core/network/functions_region.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Exception extends FirebaseFunctionsException {
  _Exception(String code, {super.details}) : super(message: 'x', code: code);
}

class _Call {
  _Call(this.name, this.data);

  final String name;
  final Map<String, Object?> data;
}

void main() {
  late List<_Call> calls;
  late Object? response;
  late Object? error;
  late DeviceRepositoryImpl repository;

  setUp(() {
    calls = [];
    response = null;
    error = null;
    repository = DeviceRepositoryImpl(
      DeviceFunctionsDataSource((name, data) async {
        calls.add(_Call(name, data));
        if (error != null) throw error!;
        return response;
      }),
    );
  });

  Map<String, Object?> registered({bool primary = true, bool? requires}) => {
    'success': true,
    'deviceId': uuidA,
    'isPrimary': primary,
    'requiresPrimaryConfirmation': requires ?? !primary,
  };

  test('la región es us-central1 en un único punto', () {
    expect(kFunctionsRegion, 'us-central1');
  });

  group('registerOrCheckDevice', () {
    test('envía deviceId, platform y fcmToken, sin uid', () async {
      response = registered();
      await repository.register(
        deviceId: uuidA,
        platform: 'android',
        fcmToken: 'tok',
      );
      expect(calls.single.name, 'registerOrCheckDevice');
      expect(calls.single.data, {
        'deviceId': uuidA,
        'platform': 'android',
        'fcmToken': 'tok',
      });
    });

    test('omite fcmToken (nunca null ni vacío) cuando no hay token', () async {
      response = registered();
      await repository.register(deviceId: uuidA, platform: 'android');
      expect(calls.single.data, {'deviceId': uuidA, 'platform': 'android'});
      expect(calls.single.data.containsKey('fcmToken'), isFalse);
    });

    test('respuesta principal', () async {
      response = registered();
      final r = await repository.register(deviceId: uuidA, platform: 'android');
      expect(r.isPrimary, isTrue);
      expect(r.requiresPrimaryConfirmation, isFalse);
    });

    test('respuesta secundaria exige confirmación', () async {
      response = registered(primary: false);
      final r = await repository.register(deviceId: uuidA, platform: 'android');
      expect(r.isPrimary, isFalse);
      expect(r.requiresPrimaryConfirmation, isTrue);
    });

    test('respuestas fuera del contrato son InvalidResponse', () async {
      final invalid = <Object?>[
        null,
        'texto',
        <String, Object?>{},
        {...registered(), 'success': false},
        {...registered(), 'deviceId': uuidB},
        registered(primary: true, requires: true),
        registered(primary: false, requires: false),
        {...registered()}..remove('isPrimary'),
        {...registered(), 'requiresPrimaryConfirmation': 'false'},
      ];
      for (final raw in invalid) {
        response = raw;
        await expectLater(
          repository.register(deviceId: uuidA, platform: 'android'),
          throwsA(isA<DeviceInvalidResponse>()),
          reason: '$raw',
        );
      }
    });
  });

  group('setPrimaryDevice', () {
    test('envía solo deviceId y valida la respuesta', () async {
      response = {'success': true, 'deviceId': uuidA, 'isPrimary': true};
      await repository.setPrimary(uuidA);
      expect(calls.single.name, 'setPrimaryDevice');
      expect(calls.single.data, {'deviceId': uuidA});
    });

    test('isPrimary distinto de true no confirma el cambio', () async {
      response = {'success': true, 'deviceId': uuidA, 'isPrimary': false};
      await expectLater(
        repository.setPrimary(uuidA),
        throwsA(isA<DeviceInvalidResponse>()),
      );
    });

    test('respuesta incompleta no confirma el cambio', () async {
      response = {'success': true};
      await expectLater(
        repository.setPrimary(uuidA),
        throwsA(isA<DeviceInvalidResponse>()),
      );
    });
  });

  group('unregisterDevice', () {
    test('envía solo deviceId y exige success true', () async {
      response = {'success': true};
      await repository.unregister(uuidA);
      expect(calls.single.name, 'unregisterDevice');
      expect(calls.single.data, {'deviceId': uuidA});
    });

    test('success distinto de true no es confirmación', () async {
      for (final raw in <Object?>[
        {'success': false},
        <String, Object?>{},
        null,
      ]) {
        response = raw;
        await expectLater(
          repository.unregister(uuidA),
          throwsA(isA<DeviceInvalidResponse>()),
        );
      }
    });
  });

  group('errores Callable', () {
    final cases = <String, Matcher>{
      'unauthenticated': isA<DeviceUnauthenticated>(),
      'invalid-argument': isA<DeviceInvalidArgument>(),
      'failed-precondition': isA<DevicePreconditionFailed>(),
      'permission-denied': isA<DevicePermissionDenied>(),
      'not-found': isA<DeviceNotFound>(),
      'unavailable': isA<DeviceUnavailable>(),
      'internal': isA<DeviceInternal>(),
      'otro-codigo': isA<DeviceUnknownFailure>(),
    };
    cases.forEach((code, matcher) {
      test(code, () async {
        error = _Exception(code);
        await expectLater(repository.unregister(uuidA), throwsA(matcher));
        await expectLater(repository.setPrimary(uuidA), throwsA(matcher));
        await expectLater(
          repository.register(deviceId: uuidA, platform: 'android'),
          throwsA(matcher),
        );
      });
    });

    test('failed-precondition + DEVICE_ALREADY_ASSOCIATED', () async {
      error = _Exception(
        'failed-precondition',
        details: {'reason': 'DEVICE_ALREADY_ASSOCIATED'},
      );
      await expectLater(
        repository.register(deviceId: uuidA, platform: 'android'),
        throwsA(isA<DeviceAlreadyAssociated>()),
      );
    });

    test(
      'failed-precondition con otra razón no es DeviceAlreadyAssociated',
      () async {
        error = _Exception('failed-precondition', details: {'reason': 'OTRA'});
        await expectLater(
          repository.register(deviceId: uuidA, platform: 'android'),
          throwsA(isA<DevicePreconditionFailed>()),
        );
      },
    );

    test('un error no Callable se convierte en Unknown', () async {
      error = StateError('x');
      await expectLater(
        repository.unregister(uuidA),
        throwsA(isA<DeviceUnknownFailure>()),
      );
    });
  });

  group('PlatformDeviceSupport', () {
    test('solo Android es soportado', () {
      for (final p in TargetPlatform.values) {
        final result = PlatformDeviceSupport(platform: p).resolve();
        if (p == TargetPlatform.android) {
          expect(result, isA<DeviceSupported>());
          expect((result as DeviceSupported).platform.wireName, 'android');
        } else {
          expect(result, isA<DeviceNotApplicable>(), reason: '$p');
        }
      }
    });

    test('Web nunca es soportado, aunque la plataforma sea Android', () {
      expect(
        const PlatformDeviceSupport(
          isWeb: true,
          platform: TargetPlatform.android,
        ).resolve(),
        isA<DeviceNotApplicable>(),
      );
    });
  });

  group('PushMessagingImpl', () {
    test('no toca Firebase Messaging al construirse', () {
      var touched = false;
      PushMessagingImpl(() {
        touched = true;
        throw StateError('no debe usarse');
      });
      expect(touched, isFalse);
    });

    test('mapea los estados de autorización', () {
      expect(
        PushMessagingImpl.mapAuthorization(AuthorizationStatus.authorized),
        PushPermission.granted,
      );
      expect(
        PushMessagingImpl.mapAuthorization(AuthorizationStatus.provisional),
        PushPermission.granted,
      );
      expect(
        PushMessagingImpl.mapAuthorization(AuthorizationStatus.denied),
        PushPermission.denied,
      );
      expect(
        PushMessagingImpl.mapAuthorization(
          AuthorizationStatus.deniedPermanently,
        ),
        PushPermission.deniedPermanently,
      );
      expect(
        PushMessagingImpl.mapAuthorization(AuthorizationStatus.notDetermined),
        PushPermission.notDetermined,
      );
    });

    test('un fallo al obtener el token devuelve null', () async {
      final push = PushMessagingImpl(() => throw StateError('sin plugin'));
      expect(await push.getToken(), isNull);
    });
  });
}
