import 'dart:async';

import 'package:banking_app/features/device_management/data/data_sources/string_key_value_store.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/entities/device_registration.dart';
import 'package:banking_app/features/device_management/domain/entities/device_support.dart';
import 'package:banking_app/features/device_management/domain/repositories/device_repository.dart';
import 'package:banking_app/features/device_management/domain/repositories/push_messaging.dart';

const uuidA = 'f47ac10b-58cc-4372-a567-0e02b2c3d479';
const uuidB = '0b3f6e3e-2f1c-4d1a-9f0e-6c1d7a9b8e21';

/// Almacén en memoria con inyección de fallos.
class FakeKeyValueStore implements StringKeyValueStore {
  final values = <String, String>{};
  Object? readError;
  Object? writeError;

  /// Simula una escritura que "termina" pero no se persiste.
  bool dropWrites = false;
  int writeCount = 0;

  @override
  Future<String?> read(String key) async {
    if (readError != null) throw readError!;
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (writeError != null) throw writeError!;
    writeCount++;
    if (!dropWrites) values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    if (writeError != null) throw writeError!;
    values.remove(key);
  }
}

class FakeSupport implements DeviceSupportPolicy {
  FakeSupport({this.supported = true});

  bool supported;

  @override
  DeviceSupport resolve() => supported
      ? const DeviceSupported(DevicePlatform.android)
      : const DeviceNotApplicable();
}

class RegisterCall {
  RegisterCall(this.deviceId, this.platform, this.fcmToken);

  final String deviceId;
  final String platform;
  final String? fcmToken;
}

/// Repositorio fake; cada llamada puede quedar retenida con un [Completer].
class FakeDeviceRepository implements DeviceRepository {
  final log = <String>[];
  final registerCalls = <RegisterCall>[];
  final setPrimaryCalls = <String>[];
  final unregisterCalls = <String>[];

  final registerGates = <Completer<void>>[];
  final unregisterGates = <Completer<void>>[];

  DeviceFailure? registerFailure;
  DeviceFailure? setPrimaryFailure;
  DeviceFailure? unregisterFailure;

  /// Respuesta por llamada de registro (por defecto, principal).
  bool Function(int callIndex) isPrimaryFor = (_) => true;

  @override
  Future<DeviceRegistration> register({
    required String deviceId,
    required String platform,
    String? fcmToken,
  }) async {
    final index = registerCalls.length;
    registerCalls.add(RegisterCall(deviceId, platform, fcmToken));
    log.add('register:start');
    if (registerGates.isNotEmpty) await registerGates.removeAt(0).future;
    log.add('register:end');
    final failure = registerFailure;
    if (failure != null) throw failure;
    final primary = isPrimaryFor(index);
    return DeviceRegistration(
      deviceId: deviceId,
      isPrimary: primary,
      requiresPrimaryConfirmation: !primary,
    );
  }

  @override
  Future<void> setPrimary(String deviceId) async {
    setPrimaryCalls.add(deviceId);
    log.add('setPrimary');
    final failure = setPrimaryFailure;
    if (failure != null) throw failure;
  }

  @override
  Future<void> unregister(String deviceId) async {
    unregisterCalls.add(deviceId);
    log.add('unregister:start');
    if (unregisterGates.isNotEmpty) await unregisterGates.removeAt(0).future;
    log.add('unregister:end');
    final failure = unregisterFailure;
    if (failure != null) throw failure;
  }
}

class FakePushMessaging implements PushMessaging {
  PushPermission permissionValue = PushPermission.granted;

  /// Estado que adopta el permiso al solicitarlo (si no, no cambia).
  PushPermission? requestResult;
  String? token = 'token-0';
  int permissionCalls = 0;
  int requestCalls = 0;
  int tokenCalls = 0;
  int refreshSubscriptions = 0;
  final refresh = StreamController<String>.broadcast();

  @override
  Future<PushPermission> permission() async {
    permissionCalls++;
    return permissionValue;
  }

  @override
  Future<PushPermission> requestPermission() async {
    requestCalls++;
    return permissionValue = requestResult ?? permissionValue;
  }

  @override
  Future<String?> getToken() async {
    tokenCalls++;
    return token;
  }

  @override
  Stream<String> onTokenRefresh() {
    refreshSubscriptions++;
    return refresh.stream;
  }
}
