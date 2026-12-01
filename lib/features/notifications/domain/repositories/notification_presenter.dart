import '../entities/foreground_message.dart';

/// Muestra visualmente un mensaje al usuario.
abstract interface class NotificationPresenter {
  Future<void> show(ForegroundMessage message);
}
