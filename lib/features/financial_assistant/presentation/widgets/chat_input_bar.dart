import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/assistant_request.dart';
import '../state/financial_assistant_providers.dart';

/// Idioma efectivo de la app, en el formato del contrato del asistente.
AssistantLocale assistantLocaleOf(BuildContext context) =>
    AssistantLocale.fromLanguageCode(
      Localizations.localeOf(context).languageCode,
    );

/// Campo multilínea y botón de envío; el borrador vive solo aquí y se limpia
/// al cambiar la conversación o la sesión.
class ChatInputBar extends ConsumerStatefulWidget {
  const ChatInputBar({super.key});

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      financialAssistantProvider.select((s) => s.generation),
      (_, _) => _controller.clear(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text;
    _controller.clear();
    unawaited(
      ref
          .read(financialAssistantProvider.notifier)
          .send(text, assistantLocaleOf(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isIdle = ref.watch(
      financialAssistantProvider.select(
        (s) => !s.isSending && !s.hasUnresolvedFailure,
      ),
    );

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final length = value.text.trim().length;
        final isTooLong = length > AssistantLimits.maxMessageLength;
        final canSend = isIdle && length > 0 && !isTooLong;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.assistantInputHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  counter: Text(
                    l10n.assistantCharacterCount(
                      length,
                      AssistantLimits.maxMessageLength,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isTooLong ? scheme.error : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 22),
              child: IconButton.filled(
                tooltip: l10n.assistantSend,
                onPressed: canSend ? _submit : null,
                icon: const Icon(Icons.send),
              ),
            ),
          ],
        );
      },
    );
  }
}
