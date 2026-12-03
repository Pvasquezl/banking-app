import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/account.dart';

/// Tarjeta destacada. Solo muestra datos no sensibles (marca y últimos cuatro dígitos).
class CardAccountView extends StatelessWidget {
  const CardAccountView({required this.account, super.key});

  final Account account;

  /// Alto de página: proporción de tarjeta, sin quedar por debajo de lo que
  /// necesita el contenido con la escala de texto actual.
  static double pageHeight(BuildContext context, double pageWidth) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final proportional = pageWidth * 0.63;
    final needed = 210 * scale;
    return proportional > needed ? proportional : needed;
  }

  String? _expiry() {
    final details = account.card;
    final month = details?.expiryMonth;
    final year = details?.expiryYear;
    if (month == null || year == null) return null;
    return '${month.toString().padLeft(2, '0')}/'
        '${(year % 100).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final details = account.card!;
    final balance = formatMoney(account.balance, account.currency, locale);
    final expiry = _expiry();
    final onCard = scheme.onInverseSurface;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: onCard.withValues(alpha: 0.7),
    );
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(color: onCard);

    return Semantics(
      label: l10n.cardSemantics(details.brand, details.last4, balance),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              scheme.inverseSurface,
              Color.lerp(scheme.inverseSurface, scheme.primary, 0.35)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.memory, size: 32, color: scheme.tertiaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      account.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: valueStyle,
                    ),
                  ),
                  Text(
                    details.brand.toUpperCase(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: onCard,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    balance,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: onCard,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.cardLast4(details.last4),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onCard,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.cardHolderLabel, style: labelStyle),
                        Text(
                          details.holderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: valueStyle,
                        ),
                      ],
                    ),
                  ),
                  if (expiry != null) ...[
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.cardExpiryLabel, style: labelStyle),
                        Text(expiry, style: valueStyle),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
