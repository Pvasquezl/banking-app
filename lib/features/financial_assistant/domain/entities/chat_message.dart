import 'assistant_component.dart';

/// Autor de un mensaje de la conversación.
enum ChatRole { user, assistant }

/// Estado de un mensaje visible.
enum ChatMessageStatus {
  /// Enviado y, en caso de ser del usuario, ya respondido.
  sent,

  /// Del usuario, a la espera de la respuesta.
  pending,

  /// Del usuario, cuya solicitud falló y aún no se resuelve.
  failed,
}

/// Mensaje visible de la conversación.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.status = ChatMessageStatus.sent,
    this.component,
  }) : assert(
         component == null || role == ChatRole.assistant,
         'Solo el asistente puede llevar un componente',
       );

  /// Identificador local, único dentro del proceso; no se envía al backend.
  final int id;
  final ChatRole role;
  final String text;
  final ChatMessageStatus status;

  /// Componente financiero del mensaje exitoso del asistente; solo en memoria
  /// y nunca parte del contexto enviado al backend.
  final AssistantComponent? component;

  ChatMessage withStatus(ChatMessageStatus status) => ChatMessage(
    id: id,
    role: role,
    text: text,
    status: status,
    component: component,
  );
}
