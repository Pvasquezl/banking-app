import '../../domain/entities/assistant_failure.dart';
import '../../domain/entities/assistant_request.dart';
import '../../domain/entities/assistant_result.dart';
import '../../domain/repositories/financial_assistant_repository.dart';
import '../data_sources/financial_assistant_functions_data_source.dart';
import '../models/assistant_response_parser.dart';

class FinancialAssistantRepositoryImpl implements FinancialAssistantRepository {
  FinancialAssistantRepositoryImpl(this._source);

  final FinancialAssistantFunctionsDataSource _source;

  @override
  Future<AssistantResult> send(AssistantRequest request) async {
    try {
      return parseAssistantResponse(await _source.send(request));
    } on AssistantFailure catch (failure) {
      return AssistantError(failure);
    }
  }
}
