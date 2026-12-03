import '../entities/assistant_request.dart';
import '../entities/chat_message.dart';

/// Construye la solicitud: valida el mensaje actual y elige el contexto.
///
/// Solo entran turnos completos (mensaje del usuario ya respondido), desde el
/// más reciente y sin truncar. La selección se detiene en el primer turno que
/// no cabe, para que el contexto sea siempre contiguo.
class BuildAssistantRequest {
  const BuildAssistantRequest();

  /// Devuelve `null` si [text] no cumple el límite del mensaje actual.
  AssistantRequest? call({
    required List<ChatMessage> messages,
    required String text,
    required AssistantLocale locale,
  }) {
    final message = text.trim();
    if (message.isEmpty || message.length > AssistantLimits.maxMessageLength) {
      return null;
    }
    return AssistantRequest(
      message: message,
      locale: locale,
      history: _selectHistory(messages, message.length),
    );
  }

  List<AssistantHistoryEntry> _selectHistory(
    List<ChatMessage> messages,
    int currentLength,
  ) {
    final turns = <(ChatMessage, ChatMessage)>[];
    for (var i = 0; i + 1 < messages.length;) {
      final user = messages[i];
      final reply = messages[i + 1];
      if (_isCompleteTurn(user, reply)) {
        turns.add((user, reply));
        i += 2;
      } else {
        i++;
      }
    }

    final selected = <(String, String)>[];
    var count = 0;
    var total = currentLength;
    for (final (user, reply) in turns.reversed) {
      final userText = user.text.trim();
      final replyText = reply.text.trim();
      final cost = userText.length + replyText.length;
      if (!_fits(userText) ||
          !_fits(replyText) ||
          count + 2 > AssistantLimits.maxHistoryMessages ||
          total + cost > AssistantLimits.maxContextLength) {
        break;
      }
      selected.add((userText, replyText));
      count += 2;
      total += cost;
    }

    return [
      for (final (userText, replyText) in selected.reversed) ...[
        AssistantHistoryEntry(role: ChatRole.user, text: userText),
        AssistantHistoryEntry(role: ChatRole.assistant, text: replyText),
      ],
    ];
  }

  bool _isCompleteTurn(ChatMessage user, ChatMessage reply) =>
      user.role == ChatRole.user &&
      user.status == ChatMessageStatus.sent &&
      reply.role == ChatRole.assistant &&
      reply.status == ChatMessageStatus.sent;

  bool _fits(String text) =>
      text.isNotEmpty && text.length <= AssistantLimits.maxHistoryTextLength;
}
