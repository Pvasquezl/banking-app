import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/network/functions_region.dart';

/// Invoca una Callable y devuelve el cuerpo de su respuesta.
typedef TransferCallableInvoker = Future<Object?> Function(
  String name,
  Map<String, Object?> data,
);

/// Error de una Callable: solo el código y la razón del contrato, nunca el
/// mensaje del backend.
class CallableError implements Exception {
  const CallableError(this.code, [this.reason]);

  final String code;
  final String? reason;
}

/// Acceso a las Callable `addBeneficiary` y `createTransfer`.
class TransfersFunctionsDataSource {
  TransfersFunctionsDataSource(this._invoke);

  /// Usa la región centralizada del proyecto.
  factory TransfersFunctionsDataSource.firebase([
    FirebaseFunctions? functions,
  ]) {
    final instance =
        functions ?? FirebaseFunctions.instanceFor(region: kFunctionsRegion);
    return TransfersFunctionsDataSource((name, data) async {
      final result = await instance.httpsCallable(name).call<Object?>(data);
      return result.data;
    });
  }

  static const addBeneficiaryName = 'addBeneficiary';
  static const createTransferName = 'createTransfer';

  final TransferCallableInvoker _invoke;

  /// Solo envía `accountNumber`; el UID lo deriva el backend de la sesión.
  Future<Object?> addBeneficiary(String accountNumber) =>
      _call(addBeneficiaryName, {'accountNumber': accountNumber});

  /// Envía exactamente los cinco campos del contrato.
  Future<Object?> createTransfer({
    required String sourceAccountId,
    required String destinationAccountNumber,
    required int amountCents,
    required String description,
    required String requestId,
  }) => _call(createTransferName, {
    'sourceAccountId': sourceAccountId,
    'destinationAccountNumber': destinationAccountNumber,
    'amount': amountCents % 100 == 0 ? amountCents ~/ 100 : amountCents / 100,
    'description': description,
    'requestId': requestId,
  });

  Future<Object?> _call(String name, Map<String, Object?> data) async {
    try {
      return await _invoke(name, data);
    } on FirebaseFunctionsException catch (e) {
      final details = e.details;
      final reason = details is Map ? details['reason'] : null;
      throw CallableError(e.code, reason is String ? reason : null);
    } on Object {
      throw const CallableError('unknown');
    }
  }
}
