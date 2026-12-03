import '../../domain/entities/assistant_failure.dart';
import '../../domain/entities/assistant_request.dart';
import '../../domain/entities/assistant_result.dart';

/// Valida estrictamente el cuerpo de la Callable y lo convierte en resultado.
///
/// Exige exactamente `success: true`, `message` y `components: []`.
AssistantResult parseAssistantResponse(Object? data) {
  const invalid = AssistantError(AssistantInvalidResponse());
  if (data is! Map || data.length != 3) return invalid;
  if (data.keys.any((key) => key is! String)) return invalid;
  if (data['success'] != true) return invalid;
  final components = data['components'];
  if (components is! List || components.isNotEmpty) return invalid;
  final message = data['message'];
  if (message is! String) return invalid;
  final text = message.trim();
  if (text.isEmpty || text.length > AssistantLimits.maxReplyLength) {
    return invalid;
  }
  return AssistantReply(text);
}
