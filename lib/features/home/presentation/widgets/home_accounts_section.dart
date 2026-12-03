import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../accounts/presentation/state/accounts_providers.dart';
import '../../../accounts/presentation/widgets/account_carousel.dart';
import '../../../accounts/presentation/widgets/account_tile.dart';
import '../../../accounts/presentation/widgets/card_account_view.dart';
import 'home_quick_actions.dart';
import 'section_states.dart';

/// Tarjetas arriba, acciones y cuentas normales abajo; cada cuenta aparece una sola vez.
class HomeAccountsSection extends ConsumerWidget {
  const HomeAccountsSection({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(activeAccountsProvider(uid));

    return accounts.when(
      loading: () => const SectionSkeleton(height: 190),
      error: (_, _) => SectionMessage(
        icon: Icons.error_outline,
        title: l10n.homeAccountsError,
        onRetry: () => ref.invalidate(activeAccountsProvider(uid)),
      ),
      data: (snapshot) {
        final layout = ref.read(arrangeHomeAccountsProvider)(snapshot.accounts);
        if (layout.isEmpty) {
          return SectionMessage(
            icon: Icons.account_balance_wallet_outlined,
            title: l10n.homeAccountsEmptyTitle,
            body: l10n.homeAccountsEmptyBody,
          );
        }
        final titleStyle = Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (layout.cards.isNotEmpty) ...[
              AccountCarousel(
                pageHeight: CardAccountView.pageHeight,
                children: [
                  for (final card in layout.cards)
                    CardAccountView(key: ValueKey(card.id), account: card),
                ],
              ),
              const SizedBox(height: 20),
              const HomeQuickActions(showReceive: true),
            ],
            if (layout.regular.isNotEmpty) ...[
              if (layout.cards.isNotEmpty) const SizedBox(height: 24),
              Text(l10n.homeAccountsTitle, style: titleStyle),
              const SizedBox(height: 12),
              AccountCarousel(
                pageHeight: AccountTile.pageHeight,
                children: [
                  for (final account in layout.regular)
                    AccountTile(key: ValueKey(account.id), account: account),
                ],
              ),
              if (layout.cards.isEmpty) ...[
                const SizedBox(height: 20),
                const HomeQuickActions(showReceive: false),
              ],
            ],
          ],
        );
      },
    );
  }
}
