import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/pending_transfer.dart';
import '../../domain/entities/transfer_result.dart';
import 'transfer_labels.dart';

/// Aviso de una transferencia pendiente de confirmar, con reintento explícito
/// (mismo `requestId` y payload). Si requiere revisión no ofrece reintento.
class PendingTransferBanner extends StatelessWidget {
  const PendingTransferBanner({
    required this.pending,
    required this.isBusy,
    required this.onRetry,
    this.error,
    super.key,
  });

  final PendingTransfer pending;
  final bool isBusy;
  final VoidCallback onRetry;
  final TransferError? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final amount = formatMoney(pending.amountCents / 100, 'GTQ', locale);
    final shownError = pending.requiresReview
        ? TransferError.requestIdConflict
        : error;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.transfersPendingTitle,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: scheme.onErrorContainer),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.transfersPendingBody(amount),
              style: TextStyle(color: scheme.onErrorContainer),
            ),
            if (shownError != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  transferErrorMessage(l10n, shownError),
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
            if (!pending.requiresReview) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: isBusy ? null : onRetry,
                child: Text(l10n.homeRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
