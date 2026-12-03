import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/user_profile.dart';

/// Avatar circular: fotografía, si no iniciales, si no el icono genérico.
class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.profile, this.radius = 26, super.key});

  final UserProfile? profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = profile;
    final photoUrl = user?.photoUrl;
    final initials = user?.initials ?? '';

    final fallback = initials.isEmpty
        ? Icon(Icons.person, color: scheme.onPrimaryContainer)
        : Padding(
            padding: const EdgeInsets.all(6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                initials,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: photoUrl == null
          ? fallback
          : Image.network(
              photoUrl,
              width: radius * 2,
              height: radius * 2,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : fallback,
              errorBuilder: (_, _, _) => fallback,
            ),
    );

    if (user == null) return avatar;
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).homeProfileAvatarLabel(user.fullName),
      excludeSemantics: true,
      child: avatar,
    );
  }
}
