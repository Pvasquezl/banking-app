import 'package:banking_app/features/financial_assistant/data/data_sources/financial_assistant_functions_data_source.dart';
import 'package:banking_app/features/financial_assistant/data/models/assistant_response_parser.dart';
import 'package:banking_app/features/financial_assistant/data/repositories/financial_assistant_repository_impl.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_failure.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_request.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_result.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/chat_message.dart';
import 'package:banking_app/features/financial_assistant/domain/use_cases/build_assistant_request.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

const _build = BuildAssistantRequest();

ChatMessage _m(int id, ChatRole role, String text) =>
    ChatMessage(id: id, role: role, text: text, status: ChatMessageStatus.sent);

List<ChatMessage> _turns(int count, {String text = 'x'}) => [
  for (var i = 0; i < count; i++) ...[
    _m(i * 2, ChatRole.user, '$text$i'),
    _m(i * 2 + 1, ChatRole.assistant, '$text$i'),
  ],
];

AssistantRequest? _req(List<ChatMessage> messages, String text) =>
    _build(messages: messages, text: text, locale: AssistantLocale.es);

Map<String, Object?> _ok([String message = 'Hola']) => {
  'success': true,
  'message': message,
  'components': <Object?>[],
};

void main() {
  group('límites del mensaje actual', () {
    test('vacío o solo espacios se rechaza', () {
      expect(_req([], ''), isNull);
      expect(_req([], '   \n'), isNull);
    });

    test('1000 caracteres tras trim es válido y 1001 no', () {
      expect(_req([], ' ${'a' * 1000} ')!.message.length, 1000);
      expect(_req([], 'a' * 1001), isNull);
    });

    test('los límites se miden en UTF-16 (emoji = 2 unidades)', () {
      expect(_req([], '😀' * 500), isNotNull);
      expect(_req([], '😀' * 501), isNull);
    });
  });

  group('selección del historial', () {
    test('no incluye el mensaje actual y conserva el orden', () {
      final request = _req(_turns(2), 'actual')!;
      expect(request.history.map((e) => e.text), ['x0', 'x0', 'x1', 'x1']);
      expect(request.history.map((e) => e.text), isNot(contains('actual')));
      expect(request.history.first.role, ChatRole.user);
      expect(request.history[1].role, ChatRole.assistant);
    });

    test('máximo 12 mensajes: conserva los más recientes', () {
      final request = _req(_turns(8), 'q')!;
      expect(request.history, hasLength(12));
      expect(request.history.first.text, 'x2');
      expect(request.history.last.text, 'x7');
    });

    test('excluye pendientes, fallidos y bienvenida/huérfanos', () {
      final messages = [
        ..._turns(1),
        ChatMessage(
          id: 90,
          role: ChatRole.user,
          text: 'fallido',
          status: ChatMessageStatus.failed,
        ),
        ChatMessage(
          id: 91,
          role: ChatRole.user,
          text: 'pendiente',
          status: ChatMessageStatus.pending,
        ),
      ];
      final request = _req(messages, 'q')!;
      expect(request.history.map((e) => e.text), ['x0', 'x0']);
    });

    test('no trunca: un mensaje de más de 4000 deja fuera ese turno', () {
      final messages = [
        ..._turns(1),
        _m(10, ChatRole.user, 'p'),
        _m(11, ChatRole.assistant, 'r' * 4001),
      ];
      final request = _req(messages, 'q')!;
      expect(request.history, isEmpty);
    });

    test('acepta mensajes de exactamente 4000', () {
      final messages = [
        _m(0, ChatRole.user, 'u'),
        _m(1, ChatRole.assistant, 'a' * 4000),
      ];
      expect(_req(messages, 'q')!.history, hasLength(2));
    });

    test('contexto agregado con el mensaje actual ≤ 12000', () {
      final messages = [
        for (var i = 0; i < 3; i++) ...[
          _m(i * 2, ChatRole.user, '${'u' * 1999}$i'),
          _m(i * 2 + 1, ChatRole.assistant, '${'a' * 1999}$i'),
        ],
      ];
      // 3 turnos de 4000 = 12000; con "q" solo caben 2.
      final request = _req(messages, 'q')!;
      final total =
          request.history.fold<int>(0, (s, e) => s + e.text.length) +
          request.message.length;
      expect(total, lessThanOrEqualTo(12000));
      expect(request.history, hasLength(4));
      expect(request.history.last.text.endsWith('2'), isTrue);
    });
  });

  group('contrato de solicitud', () {
    test('cuerpo exacto sin UID ni campos extra', () async {
      late String name;
      late Map<String, Object?> body;
      final source = FinancialAssistantFunctionsDataSource((n, d) async {
        name = n;
        body = d;
        return _ok();
      });
      await source.send(
        AssistantRequest(
          message: 'Hola',
          locale: AssistantLocale.en,
          history: const [
            AssistantHistoryEntry(role: ChatRole.user, text: 'a'),
            AssistantHistoryEntry(role: ChatRole.assistant, text: 'b'),
          ],
        ),
      );
      expect(name, 'financialAssistant');
      expect(body, {
        'message': 'Hola',
        'locale': 'en',
        'history': [
          {'role': 'user', 'text': 'a'},
          {'role': 'assistant', 'text': 'b'},
        ],
      });
    });
  });

  group('validación de la respuesta', () {
    test('respuesta válida', () {
      final result = parseAssistantResponse(_ok('Texto'));
      expect(result, isA<AssistantReply>());
      expect((result as AssistantReply).text, 'Texto');
    });

    for (final entry in <String, Object?>{
      'null': null,
      'no es mapa': 'texto',
      'success false': {..._ok(), 'success': false},
      'success ausente': {'message': 'a', 'components': <Object?>[]},
      'message vacío': _ok('   '),
      'message no texto': {..._ok(), 'message': 3},
      'message > 4000': _ok('a' * 4001),
      'components con elementos': {
        ..._ok(),
        'components': <Object?>[1],
      },
      'components no lista': {..._ok(), 'components': 'x'},
      'campo extra': {..._ok(), 'extra': 1},
    }.entries) {
      test('inválida: ${entry.key}', () {
        final result = parseAssistantResponse(entry.value);
        expect(result, isA<AssistantError>());
        expect(
          (result as AssistantError).failure,
          isA<AssistantInvalidResponse>(),
        );
      });
    }
  });

  group('errores', () {
    Future<AssistantResult> sendWith(Object error) {
      final repo = FinancialAssistantRepositoryImpl(
        FinancialAssistantFunctionsDataSource((_, _) async => throw error),
      );
      return repo.send(
        const AssistantRequest(
          message: 'q',
          locale: AssistantLocale.es,
          history: [],
        ),
      );
    }

    final cases = <String, Type>{
      'unauthenticated': AssistantUnauthenticated,
      'invalid-argument': AssistantInvalidArgument,
      'resource-exhausted': AssistantResourceExhausted,
      'unavailable': AssistantUnavailable,
      'deadline-exceeded': AssistantDeadlineExceeded,
      'internal': AssistantInternal,
      'otro-codigo': AssistantInternal,
    };
    for (final c in cases.entries) {
      test('código ${c.key}', () async {
        final result = await sendWith(
          FirebaseFunctionsException(code: c.key, message: 'detalle interno'),
        );
        expect((result as AssistantError).failure.runtimeType, c.value);
      });
    }

    test('excepción de red genérica', () async {
      final result = await sendWith(Exception('socket'));
      expect(
        (result as AssistantError).failure,
        isA<AssistantNetworkFailure>(),
      );
    });

    test('recuperabilidad', () {
      expect(const AssistantUnauthenticated().isRecoverable, isFalse);
      expect(const AssistantInvalidArgument().isRecoverable, isFalse);
      expect(const AssistantUnavailable().isRecoverable, isTrue);
      expect(const AssistantInvalidResponse().isRecoverable, isTrue);
    });
  });
}
