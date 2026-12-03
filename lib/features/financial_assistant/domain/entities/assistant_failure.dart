/// Fallo de una consulta al asistente, independiente del idioma y del SDK.
sealed class AssistantFailure implements Exception {
  const AssistantFailure();

  /// Si el usuario puede reintentar la misma solicitud.
  bool get isRecoverable => true;
}

final class AssistantUnauthenticated extends AssistantFailure {
  const AssistantUnauthenticated();

  @override
  bool get isRecoverable => false;
}

final class AssistantInvalidArgument extends AssistantFailure {
  const AssistantInvalidArgument();

  @override
  bool get isRecoverable => false;
}

final class AssistantResourceExhausted extends AssistantFailure {
  const AssistantResourceExhausted();
}

final class AssistantUnavailable extends AssistantFailure {
  const AssistantUnavailable();
}

final class AssistantDeadlineExceeded extends AssistantFailure {
  const AssistantDeadlineExceeded();
}

final class AssistantInternal extends AssistantFailure {
  const AssistantInternal();
}

/// Error de comunicación ajeno al contrato de la Callable.
final class AssistantNetworkFailure extends AssistantFailure {
  const AssistantNetworkFailure();
}

/// La respuesta no cumple el contrato exacto.
final class AssistantInvalidResponse extends AssistantFailure {
  const AssistantInvalidResponse();
}
