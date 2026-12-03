import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/assistant_account.dart';
import 'assistant_account_tile.dart';

/// Cuentas consultadas, en el orden recibido.
class AccountListCard extends StatelessWidget {
  const AccountListCard({required this.accounts, super.key});

  final List<AssistantAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.assistantAccountListTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 4),
            if (accounts.isEmpty)
              Text(
                l10n.assistantAccountListEmpty,
                style: theme.textTheme.bodyMedium,
              )
            else
              AssistantAccountColumn(accounts: accounts),
          ],
        ),
      ),
    );
  }
}
