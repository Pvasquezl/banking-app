import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/sign_in_access_provider.dart';
import '../../domain/entities/device_failure.dart';
import '../../domain/entities/device_result.dart';
import '../../domain/services/device_session_coordinator.dart';
import 'device_providers.dart';

/// Estado inmutable de Device Management para la interfaz.
class DeviceUiState {
  const DeviceUiState({
    required this.session,
    this.confirmationPrompted = false,
    this.isSettingPrimary = false,
    this.setPrimaryFailure,
  });

  final DeviceSessionState session;

  /// El diálogo de confirmación ya se presentó en esta sesión (aceptado o no).
  /// Vive solo en memoria: no se persiste el rechazo.
  final bool confirmationPrompted;

  final bool isSettingPrimary;
  final DeviceFailure? setPrimaryFailure;

  bool get needsPrimaryConfirmation =>
      session.registration?.requiresPrimaryConfirmation == true &&
      !confirmationPrompted &&
      !isSettingPrimary;

  bool get isRegistering =>
      session.uid != null &&
      !session.notApplicable &&
      session.registration == null &&
      session.failure == null;

  DeviceUiState copyWith({
    DeviceSessionState? session,
    bool? confirmationPrompted,
    bool? isSettingPrimary,
    DeviceFailure? setPrimaryFailure,
    bool clearSetPrimaryFailure = false,
  }) => DeviceUiState(
    session: session ?? this.session,
    confirmationPrompted: confirmationPrompted ?? this.confirmationPrompted,
    isSettingPrimary: isSettingPrimary ?? this.isSettingPrimary,
    setPrimaryFailure: clearSetPrimaryFailure
        ? null
        : setPrimaryFailure ?? this.setPrimaryFailure,
  );
}

final deviceManagementProvider =
    NotifierProvider<DeviceManagementNotifier, DeviceUiState>(
      DeviceManagementNotifier.new,
    );

class DeviceManagementNotifier extends Notifier<DeviceUiState> {
  @override
  DeviceUiState build() {
    // Un cambio de identidad reconstruye el notifier y olvida el rechazo.
    ref.watch(accessibleSessionProvider.select((s) => s.value?.uid));
    final coordinator = ref.watch(deviceSessionCoordinatorProvider);
    final subscription = coordinator.changes.listen(
      (session) => state = state.copyWith(session: session),
    );
    ref.onDispose(() => unawaited(subscription.cancel()));
    return DeviceUiState(session: coordinator.state);
  }

  /// Marca el diálogo como presentado para no repetirlo durante la sesión.
  void markPrompted() => state = state.copyWith(confirmationPrompted: true);

  /// Ejecuta `setPrimaryDevice` tras el consentimiento; ignora duplicados.
  Future<void> confirmPrimary() async {
    if (state.isSettingPrimary) return;
    state = state.copyWith(
      isSettingPrimary: true,
      confirmationPrompted: true,
      clearSetPrimaryFailure: true,
    );
    final result = await ref
        .read(deviceSessionCoordinatorProvider)
        .setPrimary();
    if (!ref.mounted) return;
    state = switch (result) {
      DeviceError(:final failure) => state.copyWith(
        isSettingPrimary: false,
        setPrimaryFailure: failure,
      ),
      _ => state.copyWith(isSettingPrimary: false),
    };
  }

  /// Reintento manual del registro; no hay reintentos automáticos.
  Future<void> retryRegistration() =>
      ref.read(deviceSessionCoordinatorProvider).registerForSession();
}
