import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../transactions/presentation/state/transactions_providers.dart';
import '../../../transactions/presentation/widgets/transaction_tile.dart';
import 'section_states.dart';

/// Últimas transacciones; [ownAccountIds] define el sentido de cada una.
class HomeTransactionsSection extends ConsumerWidget {
  const HomeTransactionsSection({
    required this.uid,
    required this.ownAccountIds,
    super.key,
  });

  final String uid;
  final Set<String> ownAccountIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final transactions = ref.watch(recentTransactionsProvider(uid));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeTransactionsTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        transactions.when(
          loading: () => const SectionSkeleton(height: 160),
          error: (_, _) => SectionMessage(
            icon: Icons.error_outline,
            title: l10n.homeTransactionsError,
            onRetry: () => ref.invalidate(recentTransactionsProvider(uid)),
          ),
          data: (snapshot) {
            if (snapshot.transactions.isEmpty) {
              return SectionMessage(
                icon: Icons.receipt_long_outlined,
                title: l10n.homeTransactionsEmpty,
              );
            }
            final resolve = ref.read(resolveTransactionDirectionProvider);
            return Column(
              children: [
                for (final transaction in snapshot.transactions)
                  TransactionTile(
                    key: ValueKey(transaction.id),
                    transaction: transaction,
                    direction: resolve(transaction, ownAccountIds),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
