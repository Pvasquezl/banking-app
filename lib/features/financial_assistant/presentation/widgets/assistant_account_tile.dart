import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/assistant_account.dart';

/// Importe en centavos con la moneda y el formato del idioma activo.
///
/// Reutiliza [formatMoney] mientras un `double` conserva los centavos; por
/// encima de ese rango formatea la parte entera y los centavos por separado
/// para no perder precisión.
String formatAssistantCents(
  BuildContext context,
  int cents,
  AssistantCurrency currency,
) {
  final locale = Localizations.localeOf(context).toString();
  if (cents < _exactDoubleCentsLimit) {
    return formatMoney(cents / 100, currency.code, locale);
  }
  final number = NumberFormat.decimalPattern(locale);
  final fraction = (cents % 100).toString().padLeft(2, '0');
  return '${currency.code} ${number.format(cents ~/ 100)}'
      '${number.symbols.DECIMAL_SEP}$fraction';
}

// Por debajo de 10^15 centavos el espaciado de un double es menor que 0,005.
const int _exactDoubleCentsLimit = 1000000000000000;

String _typeLabel(AppLocalizations l10n, AssistantAccountType type) =>
    switch (type) {
      AssistantAccountType.monetary => l10n.accountTypeMonetary,
      AssistantAccountType.savings => l10n.accountTypeSavings,
      AssistantAccountType.card => l10n.accountTypeCard,
    };

/// Fila de una cuenta consultada; nombre e importe se ajustan en varias líneas.
class AssistantAccountTile extends StatelessWidget {
  const AssistantAccountTile({required this.account, super.key});

  final AssistantAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final type = _typeLabel(l10n, account.type);
    final balance = formatAssistantCents(
      context,
      account.balanceCents,
      account.currency,
    );
    final semanticsLabel = [
      account.name,
      type,
      account.maskedNumber,
      if (account.isPrimary) l10n.assistantPrimaryAccount,
      '${l10n.assistantAccountBalance}: $balance',
    ].join(', ');

    return Semantics(
      container: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(account.name, style: theme.textTheme.titleSmall),
            const SizedBox(height: 2),
            Text(
              '$type · ${account.maskedNumber}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (account.isPrimary) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 16, color: scheme.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      l10n.assistantPrimaryAccount,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Text(
              '${l10n.assistantAccountBalance}: $balance',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista de cuentas separadas por divisores.
class AssistantAccountColumn extends StatelessWidget {
  const AssistantAccountColumn({required this.accounts, super.key});

  final List<AssistantAccount> accounts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < accounts.length; i++) ...[
        if (i > 0) const Divider(height: 1),
        AssistantAccountTile(account: accounts[i]),
      ],
    ],
  );
}
