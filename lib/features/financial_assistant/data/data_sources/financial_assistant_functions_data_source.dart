import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/network/functions_region.dart';
import '../../domain/entities/assistant_failure.dart';
import '../../domain/entities/assistant_request.dart';
import '../../domain/entities/chat_message.dart';

/// Invoca una Callable y devuelve el cuerpo de su respuesta.
typedef AssistantCallableInvoker = Future<Object?> Function(
  String name,
  Map<String, Object?> data,
);

/// Acceso a la Callable `financialAssistant`.
class FinancialAssistantFunctionsDataSource {
  FinancialAssistantFunctionsDataSource(this._invoke);

  /// Usa la región centralizada y un timeout mayor que el de la Callable (30 s),
  /// para recibir sus errores controlados.
  factory FinancialAssistantFunctionsDataSource.firebase([
    FirebaseFunctions? functions,
  ]) {
    final instance =
        functions ?? FirebaseFunctions.instanceFor(region: kFunctionsRegion);
    return FinancialAssistantFunctionsDataSource((name, data) async {
      final callable = instance.httpsCallable(
        name,
        options: HttpsCallableOptions(timeout: clientTimeout),
      );
      final result = await callable.call<Object?>(data);
      return result.data;
    });
  }

  static const callableName = 'financialAssistant';
  static const clientTimeout = Duration(seconds: 60);

  final AssistantCallableInvoker _invoke;

  /// Envía exactamente `message`, `locale` e `history`; nunca el UID.
  ///
  /// Lanza solo un [AssistantFailure]: el mensaje original no se propaga.
  Future<Object?> send(AssistantRequest request) async {
    try {
      return await _invoke(callableName, {
        'message': request.message,
        'locale': request.locale.name,
        'history': [
          for (final entry in request.history)
            {'role': _roleName(entry.role), 'text': entry.text},
        ],
      });
    } on FirebaseFunctionsException catch (e) {
      throw mapAssistantErrorCode(e.code);
    } on Object {
      throw const AssistantNetworkFailure();
    }
  }
}

String _roleName(ChatRole role) => switch (role) {
  ChatRole.user => 'user',
  ChatRole.assistant => 'assistant',
};

/// Traduce un código público de la Callable a un [AssistantFailure].
AssistantFailure mapAssistantErrorCode(String code) => switch (code) {
  'unauthenticated' => const AssistantUnauthenticated(),
  'invalid-argument' => const AssistantInvalidArgument(),
  'resource-exhausted' => const AssistantResourceExhausted(),
  'unavailable' => const AssistantUnavailable(),
  'deadline-exceeded' => const AssistantDeadlineExceeded(),
  _ => const AssistantInternal(),
};
