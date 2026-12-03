import '../../../../core/network/firestore_snapshot.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../domain/entities/beneficiary.dart';

final _tenDigits = RegExp(r'^[0-9]{10}$');

/// Convierte un documento de `beneficiaries` en [Beneficiary]; `null` si es
/// inválido. `createdAt` es opcional.
Beneficiary? beneficiaryFromDocument(RawDocument doc) =>
    beneficiaryFromMap(doc.data);

/// Interpreta el mapa de un beneficiario (documento o respuesta de la Callable).
Beneficiary? beneficiaryFromMap(Map<Object?, Object?> data) {
  final number = data['accountNumber'];
  final masked = _text(data['accountNumberMasked']);
  final holder = _text(data['holderName']);
  final currency = _text(data['currency']);
  AccountType? type;
  for (final value in AccountType.values) {
    if (value.name == data['accountType']) type = value;
  }
  if (number is! String ||
      !_tenDigits.hasMatch(number) ||
      masked == null ||
      holder == null ||
      currency == null ||
      type == null) {
    return null;
  }
  final createdAt = data['createdAt'];
  return Beneficiary(
    accountNumber: number,
    accountNumberMasked: masked,
    holderName: holder,
    accountType: type,
    currency: currency,
    createdAt: createdAt is DateTime ? createdAt : null,
  );
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
