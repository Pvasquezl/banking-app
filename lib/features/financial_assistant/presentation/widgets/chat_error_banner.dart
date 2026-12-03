import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/assistant_failure.dart';

/// Mensaje localizado de un fallo; nunca expone detalles del proveedor.
String assistantFailureMessage(
  AppLocalizations l10n,
  AssistantFailure failure,
) => switch (failure) {
  AssistantUnauthenticated() => l10n.assistantErrorUnauthenticated,
  AssistantInvalidArgument() => l10n.assistantErrorInvalidArgument,
  AssistantResourceExhausted() => l10n.assistantErrorResourceExhausted,
  AssistantUnavailable() => l10n.assistantErrorUnavailable,
  AssistantDeadlineExceeded() => l10n.assistantErrorDeadlineExceeded,
  AssistantInternal() => l10n.assistantErrorInternal,
  AssistantNetworkFailure() => l10n.assistantErrorNetwork,
  AssistantInvalidResponse() => l10n.assistantErrorInvalidResponse,
};

/// Error del último mensaje, con reintento (si es recuperable) y descarte.
class ChatErrorBanner extends StatelessWidget {
  const ChatErrorBanner({
    required this.failure,
    required this.onRetry,
    required this.onDiscard,
    super.key,
  });

  final AssistantFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                assistantFailureMessage(l10n, failure),
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: onDiscard,
                    child: Text(l10n.assistantDiscard),
                  ),
                  if (failure.isRecoverable)
                    TextButton(
                      onPressed: onRetry,
                      child: Text(l10n.assistantRetry),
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
