/// Plataformas en las que Device Management está implementado.
///
/// Solo Android en la versión 1; iOS se añadiría aquí cuando entre en alcance.
enum DevicePlatform {
  android('android');

  const DevicePlatform(this.wireName);

  /// Valor que el contrato del backend espera en `platform`.
  final String wireName;
}

/// Resultado de aplicar la política de soporte de la plataforma actual.
sealed class DeviceSupport {
  const DeviceSupport();
}

/// Device Management se ejecuta en [platform].
final class DeviceSupported extends DeviceSupport {
  const DeviceSupported(this.platform);

  final DevicePlatform platform;
}

/// La plataforma está fuera de alcance: no hay UUID, token ni llamadas.
final class DeviceNotApplicable extends DeviceSupport {
  const DeviceNotApplicable();
}

/// Política única que decide si Device Management aplica.
abstract interface class DeviceSupportPolicy {
  DeviceSupport resolve();
}
