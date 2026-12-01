import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/foreground_message.dart';
import '../../domain/repositories/foreground_message_source.dart';

/// Mensajes de `FirebaseMessaging.onMessage`, que solo emite con la app en
/// primer plano. El plugin se toca únicamente al escuchar.
class FcmForegroundMessageSource implements ForegroundMessageSource {
  FcmForegroundMessageSource([Stream<RemoteMessage> Function()? onMessage])
    : _onMessage = onMessage ?? (() => FirebaseMessaging.onMessage);

  final Stream<RemoteMessage> Function() _onMessage;

  @override
  Stream<ForegroundMessage> messages() => _onMessage().map(map);

  /// Solo usa la parte `notification`; un mensaje de datos no tiene contenido
  /// visible y no se interpreta (su contrato aún no existe).
  static ForegroundMessage map(RemoteMessage message) => ForegroundMessage(
    id: message.messageId,
    title: message.notification?.title,
    body: message.notification?.body,
  );
}
