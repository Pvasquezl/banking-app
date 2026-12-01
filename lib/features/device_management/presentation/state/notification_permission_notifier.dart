import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/sign_in_access_provider.dart';
import '../../domain/entities/device_result.dart';
import '../../domain/repositories/push_messaging.dart';
import 'device_management_notifier.dart';
import 'device_providers.dart';

/// Estado del permiso de notificaciones para la interfaz.
///
/// No participa en el registro del dispositivo ni en el dispositivo principal.
class NotificationPermissionState {
  const NotificationPermissionState({
    this.permission,
    this.explanationShown = false,
    this.isRequesting = false,
    this.manualRequestFailed = false,
  });

  /// `null` hasta consultarlo, o si no aplica o la consulta falló.
  final PushPermission? permission;

  /// La explicación ya se presentó en esta sesión (en memoria, no se persiste).
  final bool explanationShown;

  final bool isRequesting;

  /// Una solicitud iniciada por el usuario no concedió el permiso.
  final bool manualRequestFailed;

  bool get needsExplanation =>
      permission == PushPermission.notDetermined &&
      !explanationShown &&
      !isRequesting;

  bool get isDisabled =>
      permission == PushPermission.denied ||
      permission == PushPermission.deniedPermanently;

  /// Solo se puede activar desde los ajustes de Android.
  bool get needsSettings =>
      permission == PushPermission.deniedPermanently ||
      (isDisabled && manualRequestFailed);

  /// El usuario puede pedir una vez más el aviso del sistema.
  bool get canRequestAgain =>
      permission == PushPermission.denied && !manualRequestFailed;

  NotificationPermissionState copyWith({
    PushPermission? permission,
    bool? explanationShown,
    bool? isRequesting,
    bool? manualRequestFailed,
  }) => NotificationPermissionState(
    permission: permission ?? this.permission,
    explanationShown: explanationShown ?? this.explanationShown,
    isRequesting: isRequesting ?? this.isRequesting,
    manualRequestFailed: manualRequestFailed ?? this.manualRequestFailed,
  );
}

final notificationPermissionProvider =
    NotifierProvider<
      NotificationPermissionNotifier,
      NotificationPermissionState
    >(NotificationPermissionNotifier.new);

/// Hay que explicar y solicitar el permiso: el registro terminó bien y no hay
/// otro diálogo (confirmación de principal) pendiente.
final notificationPromptDueProvider = Provider<bool>((ref) {
  final device = ref.watch(deviceManagementProvider);
  final permission = ref.watch(notificationPermissionProvider);
  return device.session.registration != null &&
      device.session.failure == null &&
      !device.needsPrimaryConfirmation &&
      !device.isSettingPrimary &&
      permission.needsExplanation;
});

class NotificationPermissionNotifier
    extends Notifier<NotificationPermissionState> {
  @override
  NotificationPermissionState build() {
    // Un cambio de identidad olvida lo presentado en la sesión anterior.
    ref.watch(accessibleSessionProvider.select((s) => s.value?.uid));
    return const NotificationPermissionState();
  }

  /// Lee el estado actual; no solicita nada ni toca el registro.
  Future<void> refresh() async {
    final result = await ref
        .read(manageNotificationPermissionProvider)
        .current();
    if (!ref.mounted) return;
    _apply(result);
  }

  void markExplained() => state = state.copyWith(explanationShown: true);

  /// Muestra el aviso del sistema; ignora llamadas simultáneas.
  Future<void> request({bool manual = false}) async {
    if (state.isRequesting) return;
    state = state.copyWith(isRequesting: true);
    final result = await ref
        .read(manageNotificationPermissionProvider)
        .request();
    if (!ref.mounted) return;
    state = state.copyWith(isRequesting: false);
    _apply(result);
    if (manual && state.permission != PushPermission.granted) {
      state = state.copyWith(manualRequestFailed: true);
    }
  }

  void _apply(DeviceResult<PushPermission> result) {
    if (result case DeviceOk(:final value)) {
      state = state.copyWith(permission: value);
    }
  }
}
