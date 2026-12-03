import 'chat_message.dart';

/// Idioma en que el asistente debe responder.
enum AssistantLocale {
  es,
  en;

  /// Resuelve un código de idioma; cualquier otro usa español.
  static AssistantLocale fromLanguageCode(String code) =>
      code == 'en' ? AssistantLocale.en : AssistantLocale.es;
}

/// Límites del contrato de `financialAssistant`, medidos en unidades UTF-16.
abstract final class AssistantLimits {
  static const maxMessageLength = 1000;
  static const maxHistoryMessages = 12;
  static const maxHistoryTextLength = 4000;
  static const maxContextLength = 12000;
  static const maxReplyLength = 4000;
}

/// Mensaje anterior enviado como contexto.
class AssistantHistoryEntry {
  const AssistantHistoryEntry({required this.role, required this.text});

  final ChatRole role;
  final String text;
}

/// Solicitud ya validada contra los límites del contrato.
class AssistantRequest {
  const AssistantRequest({
    required this.message,
    required this.locale,
    required this.history,
  });

  final String message;
  final AssistantLocale locale;
  final List<AssistantHistoryEntry> history;
}
