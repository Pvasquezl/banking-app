import '../../domain/entities/assistant_account.dart';
import '../../domain/entities/assistant_component.dart';

const int _maxSafeInteger = 9007199254740991;
const int _maxAccounts = 50;
const int _maxTotals = 2;
const int _maxNameLength = 100;
final RegExp _decimalPattern = RegExp(r'^([0-9]+)(?:\.([0-9]{1,2}))?$');
final RegExp _maskPattern = RegExp(r'^\*{4}[0-9]{4}$');

/// Valida un componente del asistente y lo convierte en tipo de dominio.
///
/// Devuelve `null` ante cualquier desviación del contrato: no hay valores
/// predeterminados, truncamientos ni correcciones.
AssistantComponent? parseAssistantComponent(Object? raw) {
  final component = _exactMap(raw, const {'type', 'data'});
  if (component == null) return null;
  return switch (component['type']) {
    'balance_summary' => _parseBalanceSummary(component['data']),
    'account_list' => _parseAccountList(component['data']),
    _ => null,
  };
}

AssistantComponent? _parseAccountList(Object? raw) {
  final data = _exactMap(raw, const {'accounts'});
  if (data == null) return null;
  final accounts = _parseAccounts(data['accounts']);
  if (accounts == null) return null;
  return AccountListComponent(accounts: accounts);
}

AssistantComponent? _parseBalanceSummary(Object? raw) {
  final data = _exactMap(raw, const {'totals', 'accounts'});
  if (data == null) return null;
  final accounts = _parseAccounts(data['accounts']);
  final totals = _parseTotals(data['totals']);
  if (accounts == null || totals == null) return null;
  if (!_totalsMatchAccounts(totals, accounts)) return null;
  return BalanceSummaryComponent(totals: totals, accounts: accounts);
}

List<AssistantAccount>? _parseAccounts(Object? raw) {
  if (raw is! List || raw.length > _maxAccounts) return null;
  final accounts = <AssistantAccount>[];
  for (final item in raw) {
    final account = _parseAccount(item);
    if (account == null) return null;
    accounts.add(account);
  }
  return accounts;
}

AssistantAccount? _parseAccount(Object? raw) {
  final map = _exactMap(raw, const {
    'name',
    'accountType',
    'accountNumberMasked',
    'currency',
    'balance',
    'isPrimary',
  });
  if (map == null) return null;
  final name = map['name'];
  final mask = map['accountNumberMasked'];
  final isPrimary = map['isPrimary'];
  if (name is! String || name != name.trim()) return null;
  if (name.isEmpty || name.length > _maxNameLength) return null;
  if (mask is! String || !_maskPattern.hasMatch(mask)) return null;
  if (isPrimary is! bool) return null;
  final type = _accountType(map['accountType']);
  final currency = _currency(map['currency']);
  final cents = _toRepresentableCents(map['balance']);
  if (type == null || currency == null || cents == null) return null;
  return AssistantAccount(
    name: name,
    type: type,
    maskedNumber: mask,
    currency: currency,
    balanceCents: cents,
    isPrimary: isPrimary,
  );
}

List<AssistantCurrencyTotal>? _parseTotals(Object? raw) {
  if (raw is! List || raw.length > _maxTotals) return null;
  final totals = <AssistantCurrencyTotal>[];
  for (final item in raw) {
    final map = _exactMap(item, const {'currency', 'totalBalance'});
    if (map == null) return null;
    final currency = _currency(map['currency']);
    final cents = _toRepresentableCents(map['totalBalance']);
    if (currency == null || cents == null) return null;
    if (totals.any((total) => total.currency == currency)) return null;
    totals.add(AssistantCurrencyTotal(currency: currency, totalCents: cents));
  }
  return totals;
}

/// Los totales deben cubrir exactamente las monedas de las cuentas y coincidir
/// con la suma en centavos, verificando el límite seguro en cada acumulación.
bool _totalsMatchAccounts(
  List<AssistantCurrencyTotal> totals,
  List<AssistantAccount> accounts,
) {
  final sums = <AssistantCurrency, int>{};
  for (final account in accounts) {
    final next = (sums[account.currency] ?? 0) + account.balanceCents;
    if (next > _maxSafeInteger) return false;
    sums[account.currency] = next;
  }
  if (sums.length != totals.length) return false;
  for (final total in totals) {
    if (sums[total.currency] != total.totalCents) return false;
  }
  return true;
}

Map<String, Object?>? _exactMap(Object? raw, Set<String> keys) {
  if (raw is! Map || raw.length != keys.length) return null;
  final result = <String, Object?>{};
  for (final entry in raw.entries) {
    final key = entry.key;
    if (key is! String || !keys.contains(key)) return null;
    result[key] = entry.value;
  }
  return result;
}

AssistantAccountType? _accountType(Object? raw) => switch (raw) {
  'monetary' => AssistantAccountType.monetary,
  'savings' => AssistantAccountType.savings,
  'card' => AssistantAccountType.card,
  _ => null,
};

AssistantCurrency? _currency(Object? raw) => switch (raw) {
  'GTQ' => AssistantCurrency.gtq,
  'USD' => AssistantCurrency.usd,
  _ => null,
};

/// Centavos de un importe válido que además vuelve a representarse igual como
/// unidades monetarias.
int? _toRepresentableCents(Object? value) {
  final cents = toSafeCents(value);
  if (cents == null) return null;
  return toSafeCents(cents / 100) == cents ? cents : null;
}

/// Convierte un número del contrato a centavos enteros.
///
/// Reproduce `toCents` del backend: número finito no negativo con a lo sumo dos
/// decimales en notación decimal simple, y resultado entero seguro de
/// JavaScript. Devuelve `null` si el valor no cumple.
int? toSafeCents(Object? value) {
  if (value is int) {
    if (value < 0 || value > _maxSafeInteger ~/ 100) return null;
    return value * 100;
  }
  if (value is! double || !value.isFinite || value < 0) return null;
  if (value == value.truncateToDouble()) {
    if (value > _maxSafeInteger ~/ 100) return null;
    return value.toInt() * 100;
  }
  final match = _decimalPattern.firstMatch(value.toString());
  if (match == null) return null;
  final whole = int.tryParse(match.group(1)!);
  if (whole == null || whole > _maxSafeInteger ~/ 100) return null;
  final cents = whole * 100 + int.parse(match.group(2)!.padRight(2, '0'));
  return cents > _maxSafeInteger ? null : cents;
}
