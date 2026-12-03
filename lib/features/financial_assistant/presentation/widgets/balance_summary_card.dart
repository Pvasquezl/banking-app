import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/assistant_component.dart';
import 'assistant_account_tile.dart';

/// Totales por moneda de exactamente las cuentas consultadas.
class BalanceSummaryCard extends StatelessWidget {
  const BalanceSummaryCard({required this.component, super.key});

  final BalanceSummaryComponent component;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.assistantSummaryTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            if (component.accounts.isEmpty)
              Text(
                l10n.assistantSummaryEmpty,
                style: theme.textTheme.bodyMedium,
              )
            else ...[
              Text(
                l10n.assistantSummaryTotalsTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              for (final total in component.totals)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 4),
                  child: Text(
                    formatAssistantCents(
                      context,
                      total.totalCents,
                      total.currency,
                    ),
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                l10n.assistantSummaryAccountsTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              AssistantAccountColumn(accounts: component.accounts),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.assistantSummaryNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
