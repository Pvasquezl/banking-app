import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/account.dart';

/// Cuenta `savings` o `monetary`: nombre, número enmascarado, saldo, moneda y estado.
class AccountTile extends StatelessWidget {
  const AccountTile({required this.account, super.key});

  final Account account;

  static double pageHeight(BuildContext context, double pageWidth) =>
      200 * MediaQuery.textScalerOf(context).scale(1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final typeLabel = switch (account.type) {
      AccountType.card => l10n.accountTypeCard,
      AccountType.savings => l10n.accountTypeSavings,
      AccountType.monetary => l10n.accountTypeMonetary,
    };
    final statusLabel = switch (account.status) {
      AccountStatus.active => l10n.accountStatusActive,
      AccountStatus.inactive => l10n.accountStatusInactive,
      AccountStatus.blocked => l10n.accountStatusBlocked,
    };
    final icon = account.type == AccountType.savings
        ? Icons.savings_outlined
        : Icons.account_balance_wallet_outlined;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SizedBox.square(
                dimension: 56,
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${account.maskedNumber} · $typeLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatMoney(account.balance, account.currency, locale),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    statusLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: account.status == AccountStatus.active
                          ? scheme.tertiary
                          : scheme.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
