import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// Estado inicial: presentación y sugerencias de consulta de cuentas y
/// educación financiera.
class ChatWelcome extends StatelessWidget {
  const ChatWelcome({required this.onSuggestion, super.key});

  /// Recibe el texto localizado de la sugerencia elegida.
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final suggestions = [
      l10n.assistantSuggestionBalance,
      l10n.assistantSuggestionAccounts,
      l10n.assistantSuggestionSavedAmount,
      l10n.assistantSuggestionSaveMore,
    ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 40, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              l10n.assistantWelcomeTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.assistantWelcomeBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final text in suggestions)
                  ActionChip(
                    label: Text(text),
                    onPressed: () => onSuggestion(text),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
