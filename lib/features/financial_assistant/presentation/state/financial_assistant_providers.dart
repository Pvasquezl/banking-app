import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../../../core/auth/accessible_user_provider.dart';
import '../../domain/entities/assistant_failure.dart';
import '../../domain/entities/assistant_request.dart';
import '../../domain/entities/assistant_result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/financial_assistant_repository.dart';
import '../../domain/use_cases/build_assistant_request.dart';
import 'chat_state.dart';

final financialAssistantRepositoryProvider =
    Provider<FinancialAssistantRepository>(
      (ref) => throw UnimplementedError(
        'financialAssistantRepositoryProvider no inicializado',
      ),
    );

List<Override> financialAssistantOverrides(
  FinancialAssistantRepository repository,
) => [financialAssistantRepositoryProvider.overrideWithValue(repository)];

final buildAssistantRequestProvider = Provider<BuildAssistantRequest>(
  (ref) => const BuildAssistantRequest(),
);

/// Conversación del usuario con acceso permitido, solo en memoria.
///
/// Se reinicia cuando cambia o se pierde el UID accesible. Ninguna respuesta
/// de una sesión o conversación anterior modifica el estado actual.
final financialAssistantProvider =
    NotifierProvider<FinancialAssistantNotifier, ChatState>(
      FinancialAssistantNotifier.new,
    );

class FinancialAssistantNotifier extends Notifier<ChatState> {
  /// Sobrevive a las reconstrucciones de [build]: invalida solicitudes viejas.
  int _generation = 0;
  int _nextMessageId = 0;

  /// Solicitud original del mensaje fallido, para reintentarla tal cual.
  AssistantRequest? _failedRequest;

  @override
  ChatState build() {
    ref.watch(accessibleUidProvider);
    // La reconstrucción es perezosa: este listener invalida de inmediato las
    // solicitudes en curso aunque el UID vuelva a su valor anterior.
    ref.listen(accessibleUidProvider, (_, _) => _generation++);
    return _reset();
  }

  ChatState _reset() {
    _generation++;
    _failedRequest = null;
    return ChatState(generation: _generation);
  }

  /// Envía [text]; se ignora si no hay UID accesible, hay una solicitud en
  /// curso, queda un mensaje fallido sin resolver o el texto no es válido.
  Future<void> send(String text, AssistantLocale locale) async {
    final uid = ref.read(accessibleUidProvider);
    if (uid == null || state.isSending || state.hasUnresolvedFailure) return;
    final request = ref
        .read(buildAssistantRequestProvider)
        .call(messages: state.messages, text: text, locale: locale);
    if (request == null) return;

    final message = ChatMessage(
      id: _nextMessageId++,
      role: ChatRole.user,
      text: request.message,
      status: ChatMessageStatus.pending,
    );
    state = state.copyWith(
      messages: [...state.messages, message],
      isSending: true,
      clearFailure: true,
    );
    await _dispatch(uid, message.id, request);
  }

  /// Reintenta el mensaje fallido con su contexto e idioma originales.
  Future<void> retry() async {
    final uid = ref.read(accessibleUidProvider);
    final failed = state.failedMessage;
    final request = _failedRequest;
    if (uid == null || state.isSending || failed == null || request == null) {
      return;
    }
    if (!(state.failure?.isRecoverable ?? false)) return;

    state = state.copyWith(
      messages: _withStatus(failed.id, ChatMessageStatus.pending),
      isSending: true,
      clearFailure: true,
    );
    await _dispatch(uid, failed.id, request);
  }

  /// Elimina el mensaje fallido y su error.
  void dismissFailed() {
    final failed = state.failedMessage;
    if (failed == null) return;
    _failedRequest = null;
    state = state.copyWith(
      messages: [
        for (final m in state.messages)
          if (m.id != failed.id) m,
      ],
      clearFailure: true,
    );
  }

  /// Descarta la conversación, incluso con una solicitud en curso; el backend
  /// no se cancela, solo se ignora su resultado.
  void newConversation() => state = _reset();

  Future<void> _dispatch(
    String uid,
    int messageId,
    AssistantRequest request,
  ) async {
    final generation = _generation;
    AssistantResult result;
    try {
      result = await ref
          .read(financialAssistantRepositoryProvider)
          .send(request);
    } on Object {
      result = const AssistantError(AssistantInternal());
    }
    if (!_isCurrent(uid, generation)) return;

    switch (result) {
      case AssistantReply(:final text, :final component):
        _failedRequest = null;
        state = ChatState(
          generation: generation,
          messages: [
            ..._withStatus(messageId, ChatMessageStatus.sent),
            ChatMessage(
              id: _nextMessageId++,
              role: ChatRole.assistant,
              text: text,
              component: component,
            ),
          ],
        );
      case AssistantError(:final failure):
        _failedRequest = request;
        state = ChatState(
          generation: generation,
          messages: _withStatus(messageId, ChatMessageStatus.failed),
          failure: failure,
        );
    }
  }

  bool _isCurrent(String uid, int generation) =>
      ref.mounted &&
      generation == _generation &&
      ref.read(accessibleUidProvider) == uid;

  List<ChatMessage> _withStatus(int id, ChatMessageStatus status) => [
    for (final m in state.messages) m.id == id ? m.withStatus(status) : m,
  ];
}
