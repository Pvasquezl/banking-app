import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// Marcador de carga de una sección, anunciado como "Cargando".
class SectionSkeleton extends StatelessWidget {
  const SectionSkeleton({required this.height, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).commonLoading,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(height: height, width: double.infinity),
    ),
  );
}

/// Mensaje de estado vacío o de error de una sección, con reintento opcional.
class SectionMessage extends StatelessWidget {
  const SectionMessage({
    required this.icon,
    required this.title,
    this.body,
    this.onRetry,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Semantics(
          liveRegion: onRetry != null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: scheme.onSurfaceVariant),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
              if (body != null) ...[
                const SizedBox(height: 4),
                Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onRetry,
                  child: Text(AppLocalizations.of(context).homeRetry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
