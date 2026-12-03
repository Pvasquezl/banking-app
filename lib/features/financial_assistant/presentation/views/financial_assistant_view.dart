import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../state/financial_assistant_providers.dart';
import '../widgets/chat_error_banner.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chat_welcome.dart';
import '../widgets/message_bubble.dart';

/// Pantalla del asistente financiero (etapa 1: educación general).
class FinancialAssistantView extends ConsumerWidget {
  const FinancialAssistantView({super.key});

  Future<void> _confirmNewConversation(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final state = ref.read(financialAssistantProvider);
    if (state.messages.isEmpty && !state.isSending) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.assistantNewChatTitle),
        content: Text(l10n.assistantNewChatBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.assistantNewChatCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.assistantNewChatConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(financialAssistantProvider.notifier).newConversation();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(financialAssistantProvider);
    final notifier = ref.read(financialAssistantProvider.notifier);
    final failure = state.failure;
    final showTyping = state.isSending;
    final itemCount = state.messages.length + (showTyping ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assistantTitle),
        actions: [
          IconButton(
            tooltip: l10n.assistantNewChat,
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () => _confirmNewConversation(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Expanded(
                  child: state.messages.isEmpty && !showTyping
                      ? ChatWelcome(
                          onSuggestion: (text) => unawaited(
                            notifier.send(text, assistantLocaleOf(context)),
                          ),
                        )
                      : ListView.builder(
                          reverse: true,
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            12,
                            16,
                            8,
                          ),
                          itemCount: itemCount,
                          itemBuilder: (context, index) {
                            if (showTyping && index == 0) {
                              return const Padding(
                                padding: EdgeInsetsDirectional.only(bottom: 8),
                                child: TypingBubble(),
                              );
                            }
                            final offset = showTyping ? index - 1 : index;
                            final message = state
                                .messages[state.messages.length - 1 - offset];
                            return Padding(
                              key: ValueKey(message.id),
                              padding: const EdgeInsetsDirectional.only(
                                bottom: 8,
                              ),
                              child: MessageBubble(message: message),
                            );
                          },
                        ),
                ),
                if (failure != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                    child: ChatErrorBanner(
                      failure: failure,
                      onRetry: () => unawaited(notifier.retry()),
                      onDiscard: notifier.dismissFailed,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 4),
                  child: Text(
                    l10n.assistantDisclaimer,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16, 4, 16, 8),
                  child: ChatInputBar(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
