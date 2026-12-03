import '../entities/assistant_request.dart';
import '../entities/assistant_result.dart';

/// Acceso al asistente financiero; nunca lanza: los fallos son valores.
abstract interface class FinancialAssistantRepository {
  Future<AssistantResult> send(AssistantRequest request);
}
