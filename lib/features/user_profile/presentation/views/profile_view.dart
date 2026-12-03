import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/auth/accessible_user_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../device_management/presentation/widgets/device_status_panel.dart';
import '../../../home/presentation/widgets/home_header.dart' show displayNameOf;
import '../../../login/presentation/state/sign_out_notifier.dart';
import '../../domain/entities/user_profile.dart';
import '../state/user_profile_providers.dart';
import '../widgets/user_avatar.dart';

/// Mensaje del último intento de cierre de sesión; `null` si no hubo error.
String? _signOutMessage(AppLocalizations l10n, SignOutState state) {
  if (state.blockedByPrecondition) return l10n.homeSignOutUnlinkPending;
  if (state.failure == null) return null;
  return state.preconditionConfirmed
      ? l10n.homeSignOutAuthPending
      : l10n.homeSignOutError;
}

/// Perfil mínimo: identidad, estado del dispositivo y cierre de sesión.
///
/// Comparte [signOutNotifierProvider] con Home: un solo cierre a la vez.
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(accessibleUserProvider);
    final profileAsync = ref.watch(currentUserProfileProvider);
    final signOut = ref.watch(signOutNotifierProvider);
    final profile = switch (profileAsync) {
      AsyncData(value: ProfileAvailable(:final profile)) => profile,
      _ => null,
    };
    final email = user?.email?.trim();
    final message = _signOutMessage(l10n, signOut);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
              children: [
                Center(child: UserAvatar(profile: profile, radius: 44)),
                const SizedBox(height: 16),
                Text(
                  profile?.fullName ?? displayNameOf(l10n, user),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (email != null && email.isNotEmpty)
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 12),
                _ProfileStatus(profileAsync: profileAsync),
                const SizedBox(height: 24),
                Text(
                  l10n.profileDeviceTitle,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const DeviceStatusPanel(handlesPrompts: false),
                const SizedBox(height: 24),
                if (message != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton.tonalIcon(
                  onPressed: signOut.isLoading
                      ? null
                      : () =>
                            ref.read(signOutNotifierProvider.notifier).submit(),
                  icon: signOut.isLoading
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            semanticsLabel: l10n.commonLoading,
                          ),
                        )
                      : const Icon(Icons.logout),
                  label: Text(l10n.homeSignOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carga o error de la lectura del perfil; los datos de Auth siguen visibles.
class _ProfileStatus extends ConsumerWidget {
  const _ProfileStatus({required this.profileAsync});

  final AsyncValue<UserProfileSnapshot>? profileAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final async = profileAsync;
    if (async == null) return const SizedBox.shrink();
    if (async.hasError && !async.hasValue) {
      return Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.profileLoadError,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error),
            ),
          ),
          TextButton(
            onPressed: () {
              final uid = ref.read(accessibleUidProvider);
              if (uid != null) ref.invalidate(userProfileProvider(uid));
            },
            child: Text(l10n.homeRetry),
          ),
        ],
      );
    }
    if (async.isLoading && !async.hasValue) {
      return Center(
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: l10n.commonLoading,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
