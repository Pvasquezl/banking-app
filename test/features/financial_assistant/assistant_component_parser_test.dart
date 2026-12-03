import 'package:banking_app/features/financial_assistant/data/data_sources/financial_assistant_functions_data_source.dart';
import 'package:banking_app/features/financial_assistant/data/models/assistant_component_parser.dart';
import 'package:banking_app/features/financial_assistant/data/models/assistant_response_parser.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_account.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_component.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_failure.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_request.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_result.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/chat_message.dart';
import 'package:banking_app/features/financial_assistant/domain/use_cases/build_assistant_request.dart';
import 'package:flutter_test/flutter_test.dart';

const _maxSafe = 9007199254740991;

Map<String, Object?> _account({
  String name = 'Cuenta',
  String type = 'monetary',
  String mask = '****1234',
  String currency = 'GTQ',
  Object? balance = 100.5,
  Object? isPrimary = false,
}) => {
  'name': name,
  'accountType': type,
  'accountNumberMasked': mask,
  'currency': currency,
  'balance': balance,
  'isPrimary': isPrimary,
};

Map<String, Object?> _total(String currency, Object? total) => {
  'currency': currency,
  'totalBalance': total,
};

Map<String, Object?> _summary(List<Object?> totals, List<Object?> accounts) => {
  'type': 'balance_summary',
  'data': {'totals': totals, 'accounts': accounts},
};

Map<String, Object?> _list(List<Object?> accounts) => {
  'type': 'account_list',
  'data': {'accounts': accounts},
};

Map<String, Object?> _response(Object? component, [String text = 'Hola']) => {
  'success': true,
  'message': text,
  'components': [component],
};

bool _invalid(Object? component) {
  final result = parseAssistantResponse(_response(component));
  return result is AssistantError && result.failure is AssistantInvalidResponse;
}

AssistantComponent _valid(Object? component) {
  final result = parseAssistantResponse(_response(component));
  expect(result, isA<AssistantReply>());
  return (result as AssistantReply).component!;
}

void main() {
  group('compatibilidad con la etapa 1', () {
    test('components vacío sigue siendo una respuesta educativa', () {
      final result = parseAssistantResponse({
        'success': true,
        'message': 'Texto',
        'components': <Object?>[],
      });
      expect(result, isA<AssistantReply>());
      expect((result as AssistantReply).component, isNull);
    });

    test('más de un componente se rechaza', () {
      final result = parseAssistantResponse({
        'success': true,
        'message': 'Texto',
        'components': [_list([]), _list([])],
      });
      expect(result, isA<AssistantError>());
    });

    test('el timeout del cliente es de 60 segundos', () {
      expect(
        FinancialAssistantFunctionsDataSource.clientTimeout,
        const Duration(seconds: 60),
      );
    });
  });

  group('account_list', () {
    test('válido conserva el orden recibido', () {
      final component = _valid(
        _list([
          _account(name: 'Zeta', currency: 'USD', isPrimary: true),
          _account(name: 'Alfa', type: 'card', balance: 0),
          _account(name: 'Beta', type: 'savings', balance: 7),
        ]),
      );
      final accounts = (component as AccountListComponent).accounts;
      expect(accounts.map((a) => a.name), ['Zeta', 'Alfa', 'Beta']);
      expect(accounts[0].currency, AssistantCurrency.usd);
      expect(accounts[0].isPrimary, isTrue);
      expect(accounts[0].balanceCents, 10050);
      expect(accounts[1].type, AssistantAccountType.card);
      expect(accounts[1].balanceCents, 0);
      expect(accounts[2].type, AssistantAccountType.savings);
      expect(accounts[2].balanceCents, 700);
    });

    test('lista vacía es válida', () {
      final component = _valid(_list([]));
      expect((component as AccountListComponent).accounts, isEmpty);
    });

    test('50 cuentas válidas y 51 inválidas', () {
      expect(
        _valid(_list([for (var i = 0; i < 50; i++) _account()])),
        isA<AccountListComponent>(),
      );
      expect(
        _invalid(_list([for (var i = 0; i < 51; i++) _account()])),
        isTrue,
      );
    });

    for (final entry in <String, Object?>{
      'tipo desconocido': {'type': 'chart', 'data': {}},
      'componente no mapa': 'x',
      'componente con campo extra': {..._list([]), 'extra': 1},
      'componente sin data': {'type': 'account_list'},
      'data con campo extra': {
        'type': 'account_list',
        'data': {'accounts': [], 'totals': []},
      },
      'accounts no lista': {
        'type': 'account_list',
        'data': {'accounts': 'x'},
      },
      'cuenta no mapa': _list([1]),
      'cuenta con campo extra': _list([
        {..._account(), 'id': 'x'},
      ]),
      'cuenta sin isPrimary': _list([_account()..remove('isPrimary')]),
      'isPrimary no booleano': _list([_account(isPrimary: 1)]),
      'nombre vacío': _list([_account(name: '')]),
      'nombre con espacios': _list([_account(name: ' Cuenta ')]),
      'nombre de 101': _list([_account(name: 'a' * 101)]),
      'nombre no texto': _list([_account()..['name'] = 5]),
      'máscara corta': _list([_account(mask: '***1234')]),
      'máscara con letras': _list([_account(mask: '****12a4')]),
      'máscara sin asteriscos': _list([_account(mask: '12345678')]),
      'tipo de cuenta desconocido': _list([_account(type: 'loan')]),
      'moneda desconocida': _list([_account(currency: 'EUR')]),
      'saldo negativo': _list([_account(balance: -1)]),
      'saldo NaN': _list([_account(balance: double.nan)]),
      'saldo infinito': _list([_account(balance: double.infinity)]),
      'saldo texto': _list([_account(balance: '10')]),
      'saldo nulo': _list([_account(balance: null)]),
      'tres decimales': _list([_account(balance: 1.005)]),
      'notación exponencial': _list([_account(balance: 1e21)]),
      'exponencial pequeña': _list([_account(balance: 1e-7)]),
    }.entries) {
      test(
        'inválido: ${entry.key}',
        () => expect(_invalid(entry.value), isTrue),
      );
    }
  });

  group('balance_summary', () {
    test('totales por moneda coinciden con la suma en centavos', () {
      final component = _valid(
        _summary(
          [_total('GTQ', 300.75), _total('USD', 20)],
          [
            _account(balance: 100.25),
            _account(balance: 200.5, isPrimary: true),
            _account(currency: 'USD', balance: 20),
            _account(balance: 0.0),
          ],
        ),
      );
      final summary = component as BalanceSummaryComponent;
      expect(summary.totals.map((t) => t.currency), [
        AssistantCurrency.gtq,
        AssistantCurrency.usd,
      ]);
      expect(summary.totals.map((t) => t.totalCents), [30075, 2000]);
      expect(summary.accounts, hasLength(4));
    });

    test('sin cuentas y sin totales es válido', () {
      final summary = _valid(_summary([], [])) as BalanceSummaryComponent;
      expect(summary.accounts, isEmpty);
      expect(summary.totals, isEmpty);
    });

    test('cuentas duplicadas no se rechazan', () {
      expect(
        _valid(
          _summary(
            [_total('GTQ', 20)],
            [_account(balance: 10), _account(balance: 10)],
          ),
        ),
        isA<BalanceSummaryComponent>(),
      );
    });

    for (final entry in <String, Object?>{
      'sin cuentas pero con totales': _summary([_total('GTQ', 0)], []),
      'total distinto de la suma': _summary(
        [_total('GTQ', 100.51)],
        [_account(balance: 100.5)],
      ),
      'moneda de totals ausente en accounts': _summary(
        [_total('GTQ', 10), _total('USD', 0)],
        [_account(balance: 10)],
      ),
      'moneda de accounts ausente en totals': _summary(
        [_total('GTQ', 10)],
        [_account(balance: 10), _account(currency: 'USD', balance: 5)],
      ),
      'monedas duplicadas en totals': _summary(
        [_total('GTQ', 5), _total('GTQ', 5)],
        [_account(balance: 10)],
      ),
      'más de dos totales': _summary(
        [_total('GTQ', 1), _total('USD', 1), _total('GTQ', 1)],
        [_account(balance: 1), _account(currency: 'USD', balance: 1)],
      ),
      'total negativo': _summary([_total('GTQ', -1)], [_account(balance: 0)]),
      'total con campo extra': _summary(
        [
          {..._total('GTQ', 10), 'x': 1},
        ],
        [_account(balance: 10)],
      ),
      'total sin totalBalance': _summary(
        [
          {'currency': 'GTQ'},
        ],
        [_account(balance: 10)],
      ),
      'sin totals': {
        'type': 'balance_summary',
        'data': {'accounts': []},
      },
      'moneda de total desconocida': _summary(
        [_total('EUR', 10)],
        [_account(balance: 10)],
      ),
    }.entries) {
      test(
        'inválido: ${entry.key}',
        () => expect(_invalid(entry.value), isTrue),
      );
    }

    test('desbordamiento al sumar el límite seguro se rechaza', () {
      // Cada saldo es representable; la suma supera 2^53 - 1 centavos.
      const half = 45035996273704.5; // 4503599627370450 centavos
      final accounts = [
        _account(balance: half),
        _account(balance: half),
        _account(balance: 0.92),
      ];
      expect(_invalid(_summary([_total('GTQ', 1)], accounts)), isTrue);
    });
  });

  group('paridad monetaria con money.ts', () {
    test('acepta enteros y decimales válidos', () {
      expect(toSafeCents(0), 0);
      expect(toSafeCents(0.0), 0);
      expect(toSafeCents(-0.0), 0);
      expect(toSafeCents(150), 15000);
      expect(toSafeCents(150.0), 15000);
      expect(toSafeCents(0.1), 10);
      expect(toSafeCents(0.07), 7);
      expect(toSafeCents(1234.5), 123450);
      expect(toSafeCents(19.99), 1999);
    });

    test('rechaza negativos, no finitos y tipos incorrectos', () {
      expect(toSafeCents(-1), isNull);
      expect(toSafeCents(-0.01), isNull);
      expect(toSafeCents(double.nan), isNull);
      expect(toSafeCents(double.infinity), isNull);
      expect(toSafeCents(double.negativeInfinity), isNull);
      expect(toSafeCents('1'), isNull);
      expect(toSafeCents(null), isNull);
      expect(toSafeCents(true), isNull);
    });

    test('rechaza más de dos decimales sin redondear', () {
      expect(toSafeCents(0.001), isNull);
      expect(toSafeCents(1.005), isNull);
      expect(toSafeCents(10.999), isNull);
    });

    test('rechaza notación exponencial', () {
      expect(toSafeCents(1e-7), isNull);
      expect(toSafeCents(1e21), isNull);
      expect(toSafeCents(1.5e-10), isNull);
    });

    test('límite de entero seguro de JavaScript', () {
      // Máximo en unidades: floor((2^53 - 1) / 100) = 90071992547409.
      expect(toSafeCents(90071992547409), 9007199254740900);
      expect(toSafeCents(90071992547410), isNull);
      expect(toSafeCents(90071992547409.9), 9007199254740990);
      expect(toSafeCents(90071992547409.92), isNull);
      expect(toSafeCents(_maxSafe), isNull);
    });

    test('ida y vuelta de centavos a unidades y de nuevo a centavos', () {
      for (final cents in [
        0,
        1,
        7,
        99,
        100,
        12345,
        99999999,
        9007199254740900,
      ]) {
        expect(toSafeCents(cents / 100), cents, reason: '$cents');
      }
    });

    test('un saldo en el límite exacto es válido en una lista', () {
      expect(
        _valid(_list([_account(balance: 90071992547409.91)])),
        isA<AccountListComponent>(),
      );
    });
  });

  group('inmutabilidad', () {
    test('las colecciones de los componentes no se pueden modificar', () {
      final summary = _valid(
        _summary([_total('GTQ', 10)], [_account(balance: 10)]),
      ) as BalanceSummaryComponent;
      expect(
        () => summary.accounts.add(summary.accounts.first),
        throwsUnsupportedError,
      );
      expect(() => summary.totals.clear(), throwsUnsupportedError);
      final list = _valid(_list([_account()])) as AccountListComponent;
      expect(() => list.accounts.removeLast(), throwsUnsupportedError);
    });

    test('copiar la lista de origen no altera el componente', () {
      final source = [
        const AssistantAccount(
          name: 'A',
          type: AssistantAccountType.card,
          maskedNumber: '****0000',
          currency: AssistantCurrency.gtq,
          balanceCents: 1,
          isPrimary: false,
        ),
      ];
      final component = AccountListComponent(accounts: source);
      source.clear();
      expect(component.accounts, hasLength(1));
    });
  });

  group('componentes y solicitud', () {
    test('no modifican el cuerpo enviado ni el historial', () {
      final component = AccountListComponent(accounts: const []);
      const build = BuildAssistantRequest();
      AssistantRequest? make(ChatMessage? assistant) => build(
        messages: [
          const ChatMessage(id: 0, role: ChatRole.user, text: 'q'),
          ?assistant,
        ],
        text: 'siguiente',
        locale: AssistantLocale.es,
      );
      final plain = make(
        const ChatMessage(id: 1, role: ChatRole.assistant, text: 'r'),
      )!;
      final withComponent = make(
        ChatMessage(
          id: 1,
          role: ChatRole.assistant,
          text: 'r',
          component: component,
        ),
      )!;
      expect(withComponent.message, plain.message);
      expect(withComponent.locale, plain.locale);
      expect(
        withComponent.history.map((e) => (e.role, e.text)).toList(),
        plain.history.map((e) => (e.role, e.text)).toList(),
      );
    });

    test('withStatus conserva el componente', () {
      final component = AccountListComponent(accounts: const []);
      final message = ChatMessage(
        id: 1,
        role: ChatRole.assistant,
        text: 'r',
        component: component,
      );
      expect(
        message.withStatus(ChatMessageStatus.sent).component,
        same(component),
      );
    });
  });
}
