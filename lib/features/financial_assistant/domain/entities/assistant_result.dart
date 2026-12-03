import 'assistant_failure.dart';

/// Resultado de consultar al asistente.
sealed class AssistantResult {
  const AssistantResult();
}

final class AssistantReply extends AssistantResult {
  const AssistantReply(this.text);

  /// Texto ya validado: recortado, no vacío y dentro del límite.
  final String text;
}

final class AssistantError extends AssistantResult {
  const AssistantError(this.failure);

  final AssistantFailure failure;
}
