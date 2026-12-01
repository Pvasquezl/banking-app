import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../domain/repositories/foreground_message_source.dart';
import '../../domain/repositories/notification_permission_gate.dart';
import '../../domain/repositories/notification_presenter.dart';
import '../../domain/services/foreground_notification_service.dart';

/// Los tres puertos se sobrescriben en la raíz de composición (`main.dart`).
final foregroundMessageSourceProvider = Provider<ForegroundMessageSource>(
  (ref) => throw UnimplementedError(
    'foregroundMessageSourceProvider no inicializado',
  ),
);

final notificationPresenterProvider = Provider<NotificationPresenter>(
  (ref) =>
      throw UnimplementedError('notificationPresenterProvider no inicializado'),
);

final notificationPermissionGateProvider = Provider<NotificationPermissionGate>(
  (ref) => throw UnimplementedError(
    'notificationPermissionGateProvider no inicializado',
  ),
);

/// Único servicio de notificaciones en primer plano; `BankingApp` lo mantiene
/// vivo, así que el listener se registra una sola vez.
final foregroundNotificationServiceProvider =
    Provider<ForegroundNotificationService>((ref) {
      final service = ForegroundNotificationService(
        source: ref.watch(foregroundMessageSourceProvider),
        presenter: ref.watch(notificationPresenterProvider),
        gate: ref.watch(notificationPermissionGateProvider),
      )..start();
      ref.onDispose(() => unawaited(service.dispose()));
      return service;
    });

List<Override> notificationsOverrides({
  required ForegroundMessageSource source,
  required NotificationPresenter presenter,
  required NotificationPermissionGate gate,
}) => [
  foregroundMessageSourceProvider.overrideWithValue(source),
  notificationPresenterProvider.overrideWithValue(presenter),
  notificationPermissionGateProvider.overrideWithValue(gate),
];
