/// Contenido visible de un mensaje recibido con la aplicación en primer plano.
///
/// Es independiente de Firebase. No incluye payload personalizado: el
/// contrato de navegación al abrir una notificación aún no está definido.
class ForegroundMessage {
  const ForegroundMessage({this.id, this.title, this.body});

  /// Identificador del mensaje en FCM; sirve para descartar duplicados.
  final String? id;
  final String? title;
  final String? body;

  /// Si es `false` (mensaje solo de datos o vacío) no hay nada que mostrar.
  bool get hasVisibleContent =>
      (title?.trim().isNotEmpty ?? false) || (body?.trim().isNotEmpty ?? false);
}
