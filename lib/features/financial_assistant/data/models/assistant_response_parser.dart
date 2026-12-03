import '../../domain/entities/assistant_failure.dart';
import '../../domain/entities/assistant_request.dart';
import '../../domain/entities/assistant_result.dart';
import 'assistant_component_parser.dart';

/// Valida estrictamente el cuerpo de la Callable y lo convierte en resultado.
///
/// Exige exactamente `success: true`, `message` y `components` con cero o un
/// componente válido.
AssistantResult parseAssistantResponse(Object? data) {
  const invalid = AssistantError(AssistantInvalidResponse());
  if (data is! Map || data.length != 3) return invalid;
  if (data.keys.any((key) => key is! String)) return invalid;
  if (data['success'] != true) return invalid;
  final components = data['components'];
  if (components is! List || components.length > 1) return invalid;
  final message = data['message'];
  if (message is! String) return invalid;
  final text = message.trim();
  if (text.isEmpty || text.length > AssistantLimits.maxReplyLength) {
    return invalid;
  }
  if (components.isEmpty) return AssistantReply(text);
  final component = parseAssistantComponent(components.first);
  if (component == null) return invalid;
  return AssistantReply(text, component: component);
}
