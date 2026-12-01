import 'package:flutter/foundation.dart';

import '../../domain/entities/device_support.dart';

/// Política de plataforma: solo Android está soportado en la versión 1.
class PlatformDeviceSupport implements DeviceSupportPolicy {
  const PlatformDeviceSupport({this.isWeb = kIsWeb, this.platform});

  final bool isWeb;

  /// Plataforma a evaluar; `null` usa [defaultTargetPlatform].
  final TargetPlatform? platform;

  @override
  DeviceSupport resolve() {
    if (isWeb) return const DeviceNotApplicable();
    return switch (platform ?? defaultTargetPlatform) {
      TargetPlatform.android => const DeviceSupported(DevicePlatform.android),
      TargetPlatform.iOS ||
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia => const DeviceNotApplicable(),
    };
  }
}
