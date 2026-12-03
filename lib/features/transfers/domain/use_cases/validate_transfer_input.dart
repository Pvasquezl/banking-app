const maxTransferDescriptionLength = 150;

final _amountPattern = RegExp(r'^[0-9]{1,12}([.,][0-9]{1,2})?$');
final _accountNumberPattern = RegExp(r'^[0-9]{10}$');

/// Monto en centavos enteros, o `null` si es inválido (vacío, cero, más de dos
/// decimales, signo o separadores de miles). Nunca redondea.
int? parseAmountCents(String input) {
  final text = input.trim();
  if (!_amountPattern.hasMatch(text)) return null;
  final parts = text.split(RegExp('[.,]'));
  final fraction = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
  final cents = int.parse(parts[0]) * 100 + int.parse(fraction);
  return cents > 0 ? cents : null;
}

/// Descripción recortada de 1 a 150 caracteres, o `null` si es inválida.
String? normalizeDescription(String input) {
  final text = input.trim();
  if (text.isEmpty || text.length > maxTransferDescriptionLength) return null;
  return text;
}

/// Número de cuenta de diez dígitos ASCII (recorta espacios exteriores).
String? normalizeAccountNumber(String input) {
  final text = input.trim();
  return _accountNumberPattern.hasMatch(text) ? text : null;
}
