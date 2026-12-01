import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/entities/foreground_message.dart';
import '../../domain/repositories/notification_presenter.dart';

/// Presenta notificaciones del sistema con `flutter_local_notifications`.
///
/// El plugin se inicializa una sola vez y de forma diferida. No registra
/// callbacks de toque: la navegación desde notificaciones queda fuera de
/// alcance. No solicita permisos.
class LocalNotificationPresenter implements NotificationPresenter {
  LocalNotificationPresenter({
    FlutterLocalNotificationsPlugin? plugin,
    this.channelName = 'Notificaciones',
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// Canal propio, distinto del que usa FCM en segundo plano.
  static const channelId = 'foreground_alerts';

  /// Nombre visible del canal en los ajustes de Android.
  final String channelName;

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialized;
  int _nextId = 0;

  @override
  Future<void> show(ForegroundMessage message) async {
    await (_initialized ??= _initialize());
    await _plugin.show(
      id: _idFor(message),
      title: message.title,
      body: message.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> _initialize() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
    } on Object {
      // Permite reintentar en el siguiente mensaje.
      _initialized = null;
      rethrow;
    }
  }

  /// Un mismo mensaje reutiliza su id y reemplaza a la notificación anterior.
  int _idFor(ForegroundMessage message) {
    final id = message.id;
    if (id != null && id.isNotEmpty) return id.hashCode & 0x7fffffff;
    return _nextId++;
  }
}
