import 'dart:async';
import 'dart:collection';

import '../entities/foreground_message.dart';
import '../repositories/foreground_message_source.dart';
import '../repositories/notification_permission_gate.dart';
import '../repositories/notification_presenter.dart';

/// Presenta los mensajes FCM recibidos en primer plano.
///
/// Escucha una única vez ([start] es idempotente), ignora mensajes sin
/// contenido visible o repetidos y no muestra nada si el permiso no está
/// concedido. En segundo plano o con la app terminada Android/FCM presenta el
/// mensaje por sí mismo; este servicio no interviene.
class ForegroundNotificationService {
  ForegroundNotificationService({
    required this._source,
    required this._presenter,
    required this._gate,
  });

  /// Cantidad de identificadores recientes recordados para evitar duplicados.
  static const _recentIdsLimit = 50;

  final ForegroundMessageSource _source;
  final NotificationPresenter _presenter;
  final NotificationPermissionGate _gate;
  final Queue<String> _recentIds = Queue<String>();
  StreamSubscription<ForegroundMessage>? _subscription;

  /// Whether ya hay una suscripción activa.
  bool get isListening => _subscription != null;

  /// Empieza a escuchar. No hace nada si ya se inició o la plataforma no es
  /// soportada.
  void start() {
    if (_subscription != null || !_gate.isSupported) return;
    _subscription = _source.messages().listen(
      (message) => unawaited(_handle(message)),
      onError: (Object _) {},
    );
  }

  Future<void> dispose() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  Future<void> _handle(ForegroundMessage message) async {
    if (!message.hasVisibleContent || _isDuplicate(message.id)) return;
    try {
      if (!await _gate.canShow()) return;
      await _presenter.show(message);
    } on Object {
      // Una notificación fallida no debe afectar a la sesión ni a la app.
    }
  }

  /// Registra el id de forma síncrona para que dos entregas concurrentes del
  /// mismo mensaje no pasen ambas.
  bool _isDuplicate(String? id) {
    if (id == null || id.isEmpty) return false;
    if (_recentIds.contains(id)) return true;
    _recentIds.add(id);
    if (_recentIds.length > _recentIdsLimit) _recentIds.removeFirst();
    return false;
  }
}
