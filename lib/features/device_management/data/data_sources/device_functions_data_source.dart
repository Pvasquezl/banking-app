import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/network/functions_region.dart';
import '../../domain/entities/device_failure.dart';

/// Invoca una Callable y devuelve su resultado de aplicación.
typedef CallableInvoker = Future<Object?> Function(
  String name,
  Map<String, Object?> data,
);

/// Acceso a las tres Callable Functions de Device Management (contrato v1.0).
class DeviceFunctionsDataSource {
  DeviceFunctionsDataSource(this._invoke);

  /// Usa Firebase Callable Functions en la región centralizada.
  factory DeviceFunctionsDataSource.firebase([FirebaseFunctions? functions]) {
    final instance =
        functions ?? FirebaseFunctions.instanceFor(region: kFunctionsRegion);
    return DeviceFunctionsDataSource((name, data) async {
      final result = await instance.httpsCallable(name).call<Object?>(data);
      return result.data;
    });
  }

  static const registerOrCheckDevice = 'registerOrCheckDevice';
  static const setPrimaryDevice = 'setPrimaryDevice';
  static const unregisterDevice = 'unregisterDevice';

  /// Razón de `failed-precondition` definida por el contrato.
  static const deviceAlreadyAssociatedReason = 'DEVICE_ALREADY_ASSOCIATED';

  final CallableInvoker _invoke;

  /// Nunca incluye `uid`; omite `fcmToken` cuando no hay token.
  Future<Object?> register({
    required String deviceId,
    required String platform,
    String? fcmToken,
  }) => _call(registerOrCheckDevice, {
    'deviceId': deviceId,
    'platform': platform,
    'fcmToken': ?fcmToken,
  });

  Future<Object?> setPrimary(String deviceId) =>
      _call(setPrimaryDevice, {'deviceId': deviceId});

  Future<Object?> unregister(String deviceId) =>
      _call(unregisterDevice, {'deviceId': deviceId});

  Future<Object?> _call(String name, Map<String, Object?> data) async {
    try {
      return await _invoke(name, data);
    } on FirebaseFunctionsException catch (e) {
      throw mapFunctionsError(e.code, e.details);
    } on DeviceFailure {
      rethrow;
    } on Object {
      throw const DeviceUnknownFailure();
    }
  }
}

/// Traduce un código Callable (y `details.reason`) a un [DeviceFailure].
DeviceFailure mapFunctionsError(String code, Object? details) {
  final reason = details is Map ? details['reason'] : null;
  return switch (code) {
    'unauthenticated' => const DeviceUnauthenticated(),
    'invalid-argument' => const DeviceInvalidArgument(),
    'failed-precondition' =>
      reason == DeviceFunctionsDataSource.deviceAlreadyAssociatedReason
          ? const DeviceAlreadyAssociated()
          : const DevicePreconditionFailed(),
    'permission-denied' => const DevicePermissionDenied(),
    'not-found' => const DeviceNotFound(),
    'unavailable' => const DeviceUnavailable(),
    'internal' => const DeviceInternal(),
    _ => const DeviceUnknownFailure(),
  };
}
