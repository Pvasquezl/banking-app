import 'device_failure.dart';

/// Resultado de un caso de uso de Device Management.
sealed class DeviceResult<T> {
  const DeviceResult();
}

final class DeviceOk<T> extends DeviceResult<T> {
  const DeviceOk(this.value);

  final T value;
}

/// La plataforma no está soportada. No es un error.
final class DeviceSkipped<T> extends DeviceResult<T> {
  const DeviceSkipped();
}

final class DeviceError<T> extends DeviceResult<T> {
  const DeviceError(this.failure);

  final DeviceFailure failure;
}
