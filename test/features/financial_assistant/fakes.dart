import 'dart:async';

import 'package:banking_app/features/financial_assistant/domain/entities/assistant_request.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_result.dart';
import 'package:banking_app/features/financial_assistant/domain/repositories/financial_assistant_repository.dart';

/// Repositorio controlable: cada llamada queda pendiente hasta completarla.
class FakeAssistantRepository implements FinancialAssistantRepository {
  final requests = <AssistantRequest>[];
  final _pending = <Completer<AssistantResult>>[];

  /// Si no es null, responde de inmediato con este resultado.
  AssistantResult? autoResult;

  int get calls => requests.length;

  @override
  Future<AssistantResult> send(AssistantRequest request) {
    requests.add(request);
    final auto = autoResult;
    if (auto != null) return Future.value(auto);
    final completer = Completer<AssistantResult>();
    _pending.add(completer);
    return completer.future;
  }

  void complete(int index, AssistantResult result) =>
      _pending[index].complete(result);
}
