/// Estado del permiso para *mostrar* notificaciones. No condiciona la
/// obtención del token FCM ni el registro del dispositivo.
enum PushPermission { granted, denied, deniedPermanently, notDetermined }

/// Acceso al token FCM y al permiso de notificaciones. El token nunca se
/// persiste localmente: lo gestiona Firebase Messaging.
abstract interface class PushMessaging {
  Future<PushPermission> permission();

  Future<PushPermission> requestPermission();

  /// Token actual o `null` si no se pudo obtener. Es independiente del permiso.
  Future<String?> getToken();

  /// Tokens renovados; solo se suscribe en plataformas soportadas.
  Stream<String> onTokenRefresh();
}
