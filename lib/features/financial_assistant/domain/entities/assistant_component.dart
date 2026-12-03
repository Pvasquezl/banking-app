import 'assistant_account.dart';

/// Componente financiero nativo que acompaña a una respuesta del asistente.
///
/// Solo existen los tipos autorizados por el contrato; los datos de cada uno ya
/// fueron validados y sus colecciones no son modificables.
sealed class AssistantComponent {
  const AssistantComponent();
}

/// Totales por moneda y cuentas incluidas de exactamente la consulta realizada.
final class BalanceSummaryComponent extends AssistantComponent {
  BalanceSummaryComponent({
    required List<AssistantCurrencyTotal> totals,
    required List<AssistantAccount> accounts,
  }) : totals = List.unmodifiable(totals),
       accounts = List.unmodifiable(accounts);

  final List<AssistantCurrencyTotal> totals;
  final List<AssistantAccount> accounts;
}

/// Cuentas encontradas por la consulta, en el orden recibido.
final class AccountListComponent extends AssistantComponent {
  AccountListComponent({required List<AssistantAccount> accounts})
    : accounts = List.unmodifiable(accounts);

  final List<AssistantAccount> accounts;
}
