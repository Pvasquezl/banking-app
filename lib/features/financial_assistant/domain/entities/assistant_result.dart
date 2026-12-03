import 'assistant_failure.dart';
import 'assistant_component.dart';

/// Resultado de consultar al asistente.
sealed class AssistantResult {
  const AssistantResult();
}

final class AssistantReply extends AssistantResult {
  const AssistantReply(this.text, {this.component});

  /// Texto ya validado: recortado, no vacío y dentro del límite.
  final String text;

  /// Componente financiero ya validado; `null` en respuestas educativas.
  final AssistantComponent? component;
}

final class AssistantError extends AssistantResult {
  const AssistantError(this.failure);

  final AssistantFailure failure;
}
