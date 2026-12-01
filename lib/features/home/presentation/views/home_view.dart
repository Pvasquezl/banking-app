import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../device_management/presentation/widgets/device_status_panel.dart';
import '../../../login/presentation/state/sign_out_notifier.dart';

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

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.homeWelcome),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: DeviceStatusPanel(),
            ),
            const SizedBox(height: 24),
            if (_signOutMessage(l10n, state) case final message?) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton(
              onPressed: state.isLoading
                  ? null
                  : () => ref.read(signOutNotifierProvider.notifier).submit(),
              child: state.isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: l10n.commonLoading,
                      ),
                    )
                  : Text(l10n.homeSignOut),
            ),
          ],
        ),
      ),
    );
  }
}
