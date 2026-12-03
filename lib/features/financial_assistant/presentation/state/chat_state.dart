import '../../domain/entities/assistant_failure.dart';
import '../../domain/entities/chat_message.dart';

/// Estado inmutable de la conversación en memoria.
class ChatState {
  const ChatState({
    required this.generation,
    this.messages = const [],
    this.isSending = false,
    this.failure,
  });

  /// Identifica la conversación; cambia al iniciar otra o perder la sesión.
  final int generation;

  /// Mensajes visibles; pueden superar el contexto enviado al backend.
  final List<ChatMessage> messages;
  final bool isSending;

  /// Fallo del mensaje [failedMessage]; `null` si no hay ninguno sin resolver.
  final AssistantFailure? failure;

  /// Mensaje del usuario cuya solicitud falló y aún no se resuelve.
  ChatMessage? get failedMessage {
    for (final message in messages) {
      if (message.status == ChatMessageStatus.failed) return message;
    }
    return null;
  }

  bool get hasUnresolvedFailure => failedMessage != null;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    AssistantFailure? failure,
    bool clearFailure = false,
  }) => ChatState(
    generation: generation,
    messages: messages ?? this.messages,
    isSending: isSending ?? this.isSending,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}
