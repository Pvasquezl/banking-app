import 'package:banking_app/core/auth/accessible_user_provider.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_account.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_component.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_failure.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_request.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_result.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/chat_message.dart';
import 'package:banking_app/features/financial_assistant/presentation/state/financial_assistant_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Uid extends Notifier<String?> {
  @override
  String? build() => 'u1';

  // ignore: use_setters_to_change_properties
  void set(String? value) => state = value;
}

final _uidProvider = NotifierProvider<_Uid, String?>(_Uid.new);

const _es = AssistantLocale.es;

void main() {
  late FakeAssistantRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeAssistantRepository();
    container = ProviderContainer(
      overrides: [
        ...financialAssistantOverrides(repo),
        accessibleUidProvider.overrideWith((ref) => ref.watch(_uidProvider)),
      ],
    );
    addTearDown(container.dispose);
    // Mantiene vivo el provider como lo haría la UI.
    container.listen(financialAssistantProvider, (_, _) {});
  });

  FinancialAssistantNotifier notifier() =>
      container.read(financialAssistantProvider.notifier);
  dynamic state() => container.read(financialAssistantProvider);

  const reply = AssistantReply('respuesta');
  const unavailable = AssistantError(AssistantUnavailable());

  test('envío correcto agrega usuario y asistente', () async {
    final f = notifier().send('  hola ', _es);
    expect(state().isSending, isTrue);
    expect(state().messages.single.status, ChatMessageStatus.pending);
    repo.complete(0, reply);
    await f;
    expect(state().isSending, isFalse);
    expect(state().messages.map((m) => m.text), ['hola', 'respuesta']);
    expect(state().messages.first.status, ChatMessageStatus.sent);
  });

  test('pulsaciones repetidas envían una sola solicitud', () async {
    final f = notifier().send('uno', _es);
    await notifier().send('dos', _es);
    await notifier().send('tres', _es);
    expect(repo.calls, 1);
    repo.complete(0, reply);
    await f;
  });

  test('texto vacío o demasiado largo no envía', () async {
    await notifier().send('   ', _es);
    await notifier().send('a' * 1001, _es);
    expect(repo.calls, 0);
  });

  test('el contexto del segundo mensaje no incluye el actual', () async {
    final f1 = notifier().send('uno', _es);
    repo.complete(0, reply);
    await f1;
    final f2 = notifier().send('dos', _es);
    expect(repo.requests[1].message, 'dos');
    expect(repo.requests[1].history.map((e) => e.text), ['uno', 'respuesta']);
    repo.complete(1, reply);
    await f2;
  });

  test(
    'error: conserva el mensaje, bloquea envíos y reintenta sin duplicar',
    () async {
      final f = notifier().send('hola', _es);
      repo.complete(0, unavailable);
      await f;
      expect(state().messages, hasLength(1));
      expect(state().messages.single.status, ChatMessageStatus.failed);
      expect(state().failure, isA<AssistantUnavailable>());

      await notifier().send('otro', _es);
      expect(repo.calls, 1, reason: 'bloqueado con un fallo sin resolver');

      final r = notifier().retry();
      expect(state().messages.single.status, ChatMessageStatus.pending);
      expect(repo.requests[1].message, repo.requests[0].message);
      expect(repo.requests[1].locale, repo.requests[0].locale);
      expect(repo.requests[1].history, repo.requests[0].history);
      repo.complete(1, reply);
      await r;
      expect(state().messages.map((m) => m.text), ['hola', 'respuesta']);
      expect(state().failure, isNull);
    },
  );

  test('reintento conserva el idioma original', () async {
    final f = notifier().send('hello', AssistantLocale.en);
    repo.complete(0, unavailable);
    await f;
    final r = notifier().retry();
    expect(repo.requests[1].locale, AssistantLocale.en);
    repo.complete(1, reply);
    await r;
  });

  test('errores no recuperables no se reintentan', () async {
    final f = notifier().send('hola', _es);
    repo.complete(0, const AssistantError(AssistantInvalidArgument()));
    await f;
    await notifier().retry();
    expect(repo.calls, 1);
  });

  test('descartar elimina el mensaje fallido y desbloquea', () async {
    final f = notifier().send('hola', _es);
    repo.complete(0, unavailable);
    await f;
    notifier().dismissFailed();
    expect(state().messages, isEmpty);
    expect(state().failure, isNull);
    final f2 = notifier().send('nuevo', _es);
    expect(repo.calls, 2);
    repo.complete(1, reply);
    await f2;
  });

  test('excepción inesperada del repositorio es fallo interno', () async {
    final failing = FakeAssistantRepository();
    final c = ProviderContainer(
      overrides: [
        ...financialAssistantOverrides(_Throwing()),
        accessibleUidProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(c.dispose);
    c.listen(financialAssistantProvider, (_, _) {});
    await c.read(financialAssistantProvider.notifier).send('hola', _es);
    expect(
      c.read(financialAssistantProvider).failure,
      isA<AssistantInternal>(),
    );
    expect(failing.calls, 0);
  });

  test(
    'nueva conversación durante una solicitud descarta la respuesta tardía',
    () async {
      final f = notifier().send('viejo', _es);
      notifier().newConversation();
      expect(state().messages, isEmpty);
      expect(state().isSending, isFalse);
      repo.complete(0, reply);
      await f;
      expect(state().messages, isEmpty);
    },
  );

  test('error tardío de una conversación anterior se descarta', () async {
    final f = notifier().send('viejo', _es);
    notifier().newConversation();
    repo.complete(0, unavailable);
    await f;
    expect(state().failure, isNull);
    expect(state().messages, isEmpty);
  });

  test('la solicitud vieja no altera isSending de la nueva', () async {
    final old = notifier().send('viejo', _es);
    notifier().newConversation();
    final fresh = notifier().send('nuevo', _es);
    expect(state().isSending, isTrue);
    repo.complete(0, reply);
    await old;
    expect(state().isSending, isTrue);
    expect(state().messages.single.text, 'nuevo');
    repo.complete(1, reply);
    await fresh;
    expect(state().messages.map((m) => m.text), ['nuevo', 'respuesta']);
  });

  test('cambio de usuario limpia y descarta respuestas tardías', () async {
    final f = notifier().send('de u1', _es);
    container.read(_uidProvider.notifier).set('u2');
    expect(state().messages, isEmpty);
    repo.complete(0, reply);
    await f;
    expect(state().messages, isEmpty);
    expect(state().isSending, isFalse);
  });

  test('pérdida y recuperación del acceso limpian la conversación', () async {
    final f = notifier().send('hola', _es);
    repo.complete(0, reply);
    await f;
    container.read(_uidProvider.notifier).set(null);
    expect(state().messages, isEmpty);
    await notifier().send('sin acceso', _es);
    expect(repo.calls, 1);
    container.read(_uidProvider.notifier).set('u1');
    expect(state().messages, isEmpty);
  });

  test(
    'el mismo usuario tras perder acceso no recibe respuesta vieja',
    () async {
      final f = notifier().send('hola', _es);
      container.read(_uidProvider.notifier).set(null);
      expect(state().messages, isEmpty);
      container.read(_uidProvider.notifier).set('u1');
      repo.complete(0, reply);
      await f;
      expect(state().messages, isEmpty);
    },
  );

  test('el historial visible supera el contexto enviado', () async {
    for (var i = 0; i < 8; i++) {
      final f = notifier().send('m$i', _es);
      repo.complete(i, reply);
      await f;
    }
    expect(state().messages, hasLength(16));
    final f = notifier().send('último', _es);
    expect(repo.requests.last.history, hasLength(12));
    repo.complete(8, reply);
    await f;
    expect(state().messages, hasLength(18));
  });

  group('componentes financieros', () {
    final component = AccountListComponent(
      accounts: const [
        AssistantAccount(
          name: 'Cuenta',
          type: AssistantAccountType.monetary,
          maskedNumber: '****1234',
          currency: AssistantCurrency.gtq,
          balanceCents: 10050,
          isPrimary: true,
        ),
      ],
    );

    test('solo el mensaje exitoso del asistente lleva el componente', () async {
      final f = notifier().send('mis cuentas', _es);
      expect(state().messages.single.component, isNull);
      repo.complete(0, AssistantReply('Aquí', component: component));
      await f;
      final messages = state().messages as List<ChatMessage>;
      expect(messages.first.role, ChatRole.user);
      expect(messages.first.component, isNull);
      expect(messages.last.component, same(component));
    });

    test(
      'un error no incorpora componentes y el reintento no duplica',
      () async {
        final f = notifier().send('mis cuentas', _es);
        repo.complete(0, unavailable);
        await f;
        expect(
          (state().messages as List<ChatMessage>).every(
            (m) => m.component == null,
          ),
          isTrue,
        );
        final r = notifier().retry();
        repo.complete(1, AssistantReply('Aquí', component: component));
        await r;
        final messages = state().messages as List<ChatMessage>;
        expect(messages, hasLength(2));
        expect(messages.where((m) => m.component != null), hasLength(1));
      },
    );

    test('el componente no forma parte del historial enviado', () async {
      final f1 = notifier().send('mis cuentas', _es);
      repo.complete(0, AssistantReply('Aquí', component: component));
      await f1;
      final f2 = notifier().send('gracias', _es);
      final history = repo.requests[1].history;
      expect(history.map((e) => e.text), ['mis cuentas', 'Aquí']);
      repo.complete(1, reply);
      await f2;
    });

    test('componente tardío tras perder el acceso se descarta', () async {
      final f = notifier().send('mis cuentas', _es);
      container.read(_uidProvider.notifier).set(null);
      repo.complete(0, AssistantReply('Aquí', component: component));
      await f;
      expect(state().messages, isEmpty);
      container.read(_uidProvider.notifier).set('u1');
      expect(state().messages, isEmpty);
    });

    test('componente tardío tras nueva conversación se descarta', () async {
      final f = notifier().send('mis cuentas', _es);
      notifier().newConversation();
      repo.complete(0, AssistantReply('Aquí', component: component));
      await f;
      expect(state().messages, isEmpty);
    });

    test('el componente se limpia al cambiar de usuario', () async {
      final f = notifier().send('mis cuentas', _es);
      repo.complete(0, AssistantReply('Aquí', component: component));
      await f;
      container.read(_uidProvider.notifier).set('u2');
      expect(state().messages, isEmpty);
    });
  });
}

class _Throwing extends FakeAssistantRepository {
  @override
  Future<AssistantResult> send(AssistantRequest request) =>
      throw StateError('detalle interno');
}
