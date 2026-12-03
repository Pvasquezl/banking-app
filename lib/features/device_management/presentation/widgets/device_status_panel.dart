import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/device_failure.dart';
import '../state/device_management_notifier.dart';
import '../state/notification_permission_notifier.dart';

/// Muestra el estado de Device Management, pide una vez por sesión confirmar si
/// este dispositivo pasa a ser el principal y, después, explica y solicita el
/// permiso de notificaciones. El permiso no altera el registro ni el principal.
class DeviceStatusPanel extends ConsumerStatefulWidget {
  /// Con [handlesPrompts] en `false` solo muestra el estado: otra instancia ya
  /// presenta los diálogos y no deben duplicarse.
  const DeviceStatusPanel({this.handlesPrompts = true, super.key});

  final bool handlesPrompts;

  @override
  ConsumerState<DeviceStatusPanel> createState() => _DeviceStatusPanelState();
}

class _DeviceStatusPanelState extends ConsumerState<DeviceStatusPanel>
    with WidgetsBindingObserver {
  /// Serializa los diálogos: nunca hay dos a la vez.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.handlesPrompts) {
      ref.listenManual(
        deviceManagementProvider.select((s) => s.needsPrimaryConfirmation),
        (_, needs) {
          if (needs) _schedulePrompts();
        },
        fireImmediately: true,
      );
      ref.listenManual(notificationPromptDueProvider, (_, due) {
        if (due) _schedulePrompts();
      }, fireImmediately: true);
    }
    ref.listenManual(
      deviceManagementProvider.select(
        (s) => s.session.registration != null && s.session.failure == null,
      ),
      (_, registered) {
        if (registered) _refreshPermission();
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Al volver de los ajustes de Android solo se actualiza el estado.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermission();
  }

  void _refreshPermission() {
    final registered = ref.read(deviceManagementProvider).session.registration;
    if (registered == null) return;
    ref.read(notificationPermissionProvider.notifier).refresh();
  }

  void _schedulePrompts() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPrompts());
  }

  Future<void> _showPrompts() async {
    if (!mounted || _busy) return;
    _busy = true;
    try {
      if (ref.read(deviceManagementProvider).needsPrimaryConfirmation) {
        await _showPrimaryDialog();
      }
      if (mounted && ref.read(notificationPromptDueProvider)) {
        await _showPermissionDialog();
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _showPermissionDialog() async {
    final notifier = ref.read(notificationPermissionProvider.notifier);
    notifier.markExplained();
    final l10n = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.notificationsDialogTitle),
        content: Text(l10n.notificationsDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.notificationsDialogLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.notificationsDialogContinue),
          ),
        ],
      ),
    );
    if (accepted == true) await notifier.request();
  }

  Future<void> _showPrimaryDialog() async {
    final notifier = ref.read(deviceManagementProvider.notifier);
    if (!mounted) return;
    notifier.markPrompted();

    final l10n = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.devicePrimaryDialogTitle),
        content: Text(l10n.devicePrimaryDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.devicePrimaryDialogDecline),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.devicePrimaryDialogConfirm),
          ),
        ],
      ),
    );
    if (accepted == true) await notifier.confirmPrimary();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(deviceManagementProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = state.session;

    if (session.uid == null || session.notApplicable) {
      return const SizedBox.shrink();
    }

    final registration = session.registration;
    final failure = state.setPrimaryFailure ?? session.failure;

    if (state.isRegistering || state.isSettingPrimary) {
      final label = state.isSettingPrimary
          ? l10n.deviceSettingPrimary
          : l10n.deviceRegistering;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: l10n.commonLoading,
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      );
    }

    if (failure != null) {
      final canRetry =
          failure is! DeviceUnlinkPending && failure is! DeviceAccountMismatch;
      final message = state.setPrimaryFailure != null
          ? l10n.deviceSetPrimaryError
          : _failureMessage(l10n, failure);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          if (canRetry &&
              (registration == null || state.setPrimaryFailure != null))
            TextButton(
              onPressed: () {
                final notifier = ref.read(deviceManagementProvider.notifier);
                if (state.setPrimaryFailure != null) {
                  notifier.confirmPrimary();
                } else {
                  notifier.retryRegistration();
                }
              },
              child: Text(l10n.deviceRetry),
            ),
        ],
      );
    }

    if (registration == null) return const SizedBox.shrink();
    final permission = ref.watch(notificationPermissionProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          registration.isPrimary
              ? l10n.devicePrimaryStatus
              : l10n.deviceSecondaryStatus,
          textAlign: TextAlign.center,
        ),
        if (permission.isDisabled) ...[
          const SizedBox(height: 8),
          Text(
            registration.isPrimary
                ? l10n.notificationsDisabledPrimary
                : l10n.notificationsDisabled,
            textAlign: TextAlign.center,
          ),
          if (permission.needsSettings)
            Text(l10n.notificationsSettingsHelp, textAlign: TextAlign.center)
          else if (permission.canRequestAgain)
            TextButton(
              onPressed: permission.isRequesting
                  ? null
                  : () => ref
                        .read(notificationPermissionProvider.notifier)
                        .request(manual: true),
              child: Text(l10n.notificationsEnable),
            ),
        ],
      ],
    );
  }
}

String _failureMessage(AppLocalizations l10n, DeviceFailure failure) =>
    switch (failure) {
      DeviceUnavailable() => l10n.deviceErrorNetwork,
      DeviceStorageFailure() => l10n.deviceErrorStorage,
      DeviceUnlinkPending() => l10n.deviceErrorUnlinkPending,
      DeviceAccountMismatch() => l10n.deviceErrorAccountMismatch,
      DeviceUnauthenticated() ||
      DeviceInvalidArgument() ||
      DeviceAlreadyAssociated() ||
      DevicePreconditionFailed() ||
      DevicePermissionDenied() ||
      DeviceNotFound() ||
      DeviceInternal() ||
      DeviceInvalidResponse() ||
      DeviceUnknownFailure() => l10n.deviceErrorGeneric,
    };
