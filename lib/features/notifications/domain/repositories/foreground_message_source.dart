import '../entities/foreground_message.dart';

/// Origen de los mensajes recibidos con la aplicación en primer plano.
abstract interface class ForegroundMessageSource {
  /// Flujo de mensajes; solo se escucha en plataformas soportadas.
  Stream<ForegroundMessage> messages();
}
