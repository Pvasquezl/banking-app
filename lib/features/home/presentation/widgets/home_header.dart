import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/auth/entities/auth_user.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../login/presentation/state/sign_out_notifier.dart';
import '../../../user_profile/domain/entities/user_profile.dart';
import '../../../user_profile/presentation/state/user_profile_providers.dart';
import '../../../user_profile/presentation/widgets/user_avatar.dart';

/// Nombre visible: perfil de autenticación, luego el correo, luego un texto genérico.
String displayNameOf(AppLocalizations l10n, AuthUser? user) {
  final name = user?.displayName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final email = user?.email?.trim();
  if (email != null && email.isNotEmpty) return email.split('@').first;
  return l10n.homeUserFallback;
}

/// Saludo, nombre y botón de cerrar sesión; este reutiliza [signOutNotifierProvider].
class HomeHeader extends ConsumerWidget {
  const HomeHeader({required this.user, super.key});

  final AuthUser? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLoading = ref.watch(
      signOutNotifierProvider.select((s) => s.isLoading),
    );
    final profile = switch (ref.watch(currentUserProfileProvider)) {
      AsyncData(value: ProfileAvailable(:final profile)) => profile,
      _ => null,
    };

    return Row(
      children: [
        UserAvatar(profile: profile),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.homeGreeting,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                profile?.fullName ?? displayNameOf(l10n, user),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: l10n.homeSignOut,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          onPressed: isLoading
              ? null
              : () => ref.read(signOutNotifierProvider.notifier).submit(),
          icon: isLoading
              ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: l10n.commonLoading,
                  ),
                )
              : const Icon(Icons.logout),
        ),
      ],
    );
  }
}
