/// Tipo de cuenta tal como lo informa el asistente.
enum AssistantAccountType { monetary, savings, card }

/// Moneda admitida por el contrato del asistente.
enum AssistantCurrency {
  gtq('GTQ'),
  usd('USD');

  const AssistantCurrency(this.code);

  /// Código ISO que se muestra junto a los importes.
  final String code;
}

/// Cuenta consultada por el asistente, ya validada por el cliente.
class AssistantAccount {
  const AssistantAccount({
    required this.name,
    required this.type,
    required this.maskedNumber,
    required this.currency,
    required this.balanceCents,
    required this.isPrimary,
  });

  final String name;
  final AssistantAccountType type;

  /// Cuatro asteriscos y cuatro dígitos; el número completo nunca llega.
  final String maskedNumber;
  final AssistantCurrency currency;

  /// Saldo en centavos enteros, no negativo y representable con seguridad.
  /// En una tarjeta es solo el saldo informado, no deuda ni crédito disponible.
  final int balanceCents;
  final bool isPrimary;
}

/// Total de las cuentas consultadas en una misma moneda.
class AssistantCurrencyTotal {
  const AssistantCurrencyTotal({
    required this.currency,
    required this.totalCents,
  });

  final AssistantCurrency currency;
  final int totalCents;
}
