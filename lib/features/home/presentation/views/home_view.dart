import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/auth/accessible_user_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/state/accounts_providers.dart';
import '../../../device_management/presentation/widgets/device_status_panel.dart';
import '../../../login/presentation/state/sign_out_notifier.dart';
import '../../../transactions/presentation/state/transactions_providers.dart';
import '../widgets/home_accounts_section.dart';
import '../widgets/home_header.dart';
import '../widgets/home_transactions_section.dart';

/// Mensaje del último intento de cierre de sesión; `null` si no hubo error.
String? _signOutMessage(AppLocalizations l10n, SignOutState state) {
  if (state.blockedByPrecondition) return l10n.homeSignOutUnlinkPending;
  if (state.failure == null) return null;
  return state.preconditionConfirmed
      ? l10n.homeSignOutAuthPending
      : l10n.homeSignOutError;
}

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signOutNotifierProvider);
    final user = ref.watch(accessibleUserProvider);
    final uid = user?.uid;

    final accounts = uid == null
        ? null
        : ref.watch(activeAccountsProvider(uid)).value;
    final transactions = uid == null
        ? null
        : ref.watch(recentTransactionsProvider(uid)).value;
    final showsCachedData =
        (accounts?.isFromCache ?? false) ||
        (transactions?.isFromCache ?? false);
    final ownAccountIds = <String>{
      for (final a in accounts?.accounts ?? const <Account>[]) a.id,
    };
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
              children: [
                HomeHeader(user: user),
                const SizedBox(height: 16),
                const DeviceStatusPanel(),
                if (_signOutMessage(l10n, state) case final message?) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ],
                if (showsCachedData) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.homeOfflineData,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 20),
                if (uid != null) ...[
                  HomeAccountsSection(uid: uid),
                  const SizedBox(height: 24),
                  HomeTransactionsSection(
                    uid: uid,
                    ownAccountIds: ownAccountIds,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
