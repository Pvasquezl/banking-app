import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/bank_transaction.dart';
import '../../domain/use_cases/resolve_transaction_direction.dart';

/// Un movimiento reciente: icono por tipo, descripción, fecha, estado e importe.
/// Entrada, salida y movimiento interno se distinguen por signo, color y texto.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    required this.direction,
    super.key,
  });

  final BankTransaction transaction;
  final TransactionDirection direction;

  IconData get _icon => switch (transaction.type) {
    TransactionType.purchase => Icons.shopping_bag_outlined,
    TransactionType.transfer => Icons.swap_horiz,
    TransactionType.deposit => Icons.south_west,
    TransactionType.withdrawal => Icons.north_east,
    TransactionType.payment => Icons.receipt_long_outlined,
    TransactionType.fee => Icons.request_quote_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();

    final (color, sign, directionLabel) = switch (direction) {
      TransactionDirection.incoming => (
        scheme.tertiary,
        '+',
        l10n.transactionIncoming,
      ),
      TransactionDirection.outgoing => (
        scheme.error,
        '-',
        l10n.transactionOutgoing,
      ),
      TransactionDirection.internal => (
        scheme.onSurfaceVariant,
        '',
        l10n.transactionInternal,
      ),
    };
    final statusLabel = switch (transaction.status) {
      TransactionStatus.completed => null,
      TransactionStatus.pending => l10n.transactionStatusPending,
      TransactionStatus.failed => l10n.transactionStatusFailed,
      TransactionStatus.reversed => l10n.transactionStatusReversed,
    };
    final date = DateFormat.yMMMd(locale).format(transaction.createdAt);
    final amount =
        '$sign${formatMoney(transaction.amount, transaction.currency, locale)}';
    final inactive = transaction.status != TransactionStatus.completed;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 44,
              child: Icon(_icon, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  statusLabel == null ? date : '$date · $statusLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: inactive ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Semantics(
              label: '$directionLabel: $amount',
              excludeSemantics: true,
              child: Text(
                amount,
                textAlign: TextAlign.end,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  decoration: inactive ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
