import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/chat_message.dart';
import 'assistant_component_view.dart';

/// Burbuja de un mensaje; el texto es plano y seleccionable, nunca se interpreta.
class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, super.key});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.role == ChatRole.user;
    final failed = message.status == ChatMessageStatus.failed;
    final background = !isUser
        ? scheme.surfaceContainerHigh
        : failed
        ? scheme.errorContainer
        : scheme.primaryContainer;
    final foreground = !isUser
        ? scheme.onSurface
        : failed
        ? scheme.onErrorContainer
        : scheme.onPrimaryContainer;

    return _BubbleFrame(
      isUser: isUser,
      color: background,
      semanticsLabel: isUser ? l10n.assistantYou : l10n.assistantName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectableText(
            message.text,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: foreground),
          ),
          if (message.component case final component?) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: AssistantComponentView(component: component),
            ),
          ],
          if (failed) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 16, color: foreground),
                const SizedBox(width: 4),
                Text(
                  l10n.assistantNotSent,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: foreground),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Indicador de que el asistente está generando una respuesta.
class TypingBubble extends StatelessWidget {
  const TypingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      label: l10n.assistantThinking,
      excludeSemantics: true,
      child: _BubbleFrame(
        isUser: false,
        color: scheme.surfaceContainerHigh,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.assistantThinking,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _BubbleFrame extends StatelessWidget {
  const _BubbleFrame({
    required this.isUser,
    required this.color,
    required this.child,
    this.semanticsLabel,
  });

  final bool isUser;
  final Color color;
  final Widget child;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(18);
    const tail = Radius.circular(4);
    final bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusDirectional.only(
          topStart: radius,
          topEnd: radius,
          bottomStart: isUser ? radius : tail,
          bottomEnd: isUser ? tail : radius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        child: child,
      ),
    );
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: semanticsLabel == null
            ? bubble
            : Semantics(label: semanticsLabel, child: bubble),
      ),
    );
  }
}
