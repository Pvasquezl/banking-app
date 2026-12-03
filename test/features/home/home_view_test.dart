import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/home/presentation/widgets/section_states.dart';
import 'package:banking_app/features/transactions/domain/entities/bank_transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';
import 'home_fakes.dart';

const _user = AuthUser(uid: 'u', email: 'ana@example.com');

AccountsSnapshot _accounts(List<Account> list, {bool fromCache = false}) =>
    AccountsSnapshot(accounts: list, isFromCache: fromCache);

TransactionsSnapshot _txs(
  List<BankTransaction> list, {
  bool fromCache = false,
}) => TransactionsSnapshot(transactions: list, isFromCache: fromCache);

Future<void> _pumpHome(
  WidgetTester tester,
  HomeDataHarness home, {
  FakeAuthRepository? auth,
  Locale locale = const Locale('es'),
}) async {
  tester.view.physicalSize = const Size(420, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth ?? FakeAuthRepository(initialUser: _user),
    home: home,
    locale: locale,
  );
}

final _card = fakeAccount(
  'card1',
  type: AccountType.card,
  name: 'Visa Oro',
  balance: 250.5,
  isPrimary: true,
);
final _checking = fakeAccount(
  'chk',
  name: 'Cuenta Corriente',
  balance: 1000,
  sortOrder: 2,
);
final _savings = fakeAccount(
  'sav',
  type: AccountType.savings,
  name: 'Ahorro Meta',
  currency: 'USD',
  balance: 75.25,
  sortOrder: 3,
);

void main() {
  group('Home con tarjeta', () {
    testWidgets('muestra tarjeta, acciones, cuentas y transacciones', (
      tester,
    ) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([_card, _checking, _savings]),
        },
        transactions: {
          'u': _txs([fakeTransaction('t1', fromAccountId: 'chk')]),
        },
      );
      await _pumpHome(tester, home);

      expect(find.text('VISA'), findsOneWidget);
      expect(find.text('•••• 7654'), findsOneWidget);
      expect(find.text('Jane Smith'), findsOneWidget);
      expect(find.text('11/30'), findsOneWidget);
      expect(find.text('GTQ 250,50'), findsOneWidget);
      expect(find.text('Enviar'), findsOneWidget);
      expect(find.text('Recibir'), findsOneWidget);
      expect(find.text('Movimientos'), findsOneWidget);
      expect(find.text('Cuentas'), findsOneWidget);
      expect(find.text('Cuenta Corriente'), findsOneWidget);
      expect(find.text('Visa Oro'), findsOneWidget, reason: 'sin duplicar');
      expect(find.text('Transacciones'), findsOneWidget);
      expect(find.text('Compra Supermercado'), findsOneWidget);
      expect(find.text('-GTQ 25,50'), findsOneWidget);
    });

    testWidgets('varias tarjetas: indicador de posición', (tester) async {
      final second = fakeAccount(
        'card2',
        type: AccountType.card,
        name: 'Mastercard',
        sortOrder: 5,
      );
      final handle = tester.ensureSemantics();
      await _pumpHome(
        tester,
        HomeDataHarness(
          accounts: {
            'u': _accounts([_card, second]),
          },
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Elemento 1 de 2',
        ),
        findsOneWidget,
      );
      // Solo tarjetas: no hay carrusel inferior.
      expect(find.text('Cuentas'), findsNothing);
      handle.dispose();
    });
  });

  group('Home sin tarjeta', () {
    testWidgets('muestra cuentas normales y solo Enviar y Movimientos', (
      tester,
    ) async {
      await _pumpHome(
        tester,
        HomeDataHarness(
          accounts: {
            'u': _accounts([_checking, _savings]),
          },
        ),
      );
      expect(find.text('Cuentas'), findsOneWidget);
      expect(find.text('Cuenta Corriente'), findsOneWidget);
      expect(find.text('****6789 · Monetaria'), findsOneWidget);
      expect(find.text('GTQ 1.000,00'), findsOneWidget);
      expect(find.text('Activa'), findsWidgets);
      expect(find.text('VISA'), findsNothing);
      expect(find.text('Enviar'), findsOneWidget);
      expect(find.text('Movimientos'), findsOneWidget);
      expect(find.text('Recibir'), findsNothing);
    });

    testWidgets('sin cuentas muestra estado vacío', (tester) async {
      await _pumpHome(tester, HomeDataHarness());
      expect(find.text('Aún no tienes cuentas activas'), findsOneWidget);
      expect(find.text('Enviar'), findsNothing);
    });

    testWidgets('sin transacciones muestra estado vacío', (tester) async {
      await _pumpHome(tester, HomeDataHarness());
      expect(find.text('Aún no hay transacciones recientes.'), findsOneWidget);
    });
  });

  group('Estados independientes', () {
    testWidgets('carga: marcadores y luego contenido', (tester) async {
      final home = HomeDataHarness(emitInitial: false);
      await _pumpHome(tester, home);
      expect(find.byType(SectionSkeleton), findsNWidgets(2));

      home.accountRepository.emit('u', _accounts([_checking]));
      await tester.pumpAndSettle();
      expect(find.text('Cuenta Corriente'), findsOneWidget);
      expect(find.byType(SectionSkeleton), findsOneWidget);
    });

    testWidgets(
      'error de cuentas no oculta transacciones y permite reintentar',
      (tester) async {
        final home = HomeDataHarness(
          transactions: {
            'u': _txs([fakeTransaction('t1')]),
          },
        );
        await _pumpHome(tester, home);
        home.accountRepository.emitError('u');
        await tester.pumpAndSettle();

        expect(find.text('No pudimos cargar tus cuentas.'), findsOneWidget);
        expect(find.text('Compra Supermercado'), findsOneWidget);

        await tester.tap(find.text('Reintentar'));
        await tester.pumpAndSettle();
        expect(home.accountRepository.watched, ['u', 'u']);
        expect(find.text('No pudimos cargar tus cuentas.'), findsNothing);
      },
    );

    testWidgets('error de transacciones no oculta cuentas', (tester) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([_checking]),
        },
      );
      await _pumpHome(tester, home);
      home.transactionRepository.emitError('u');
      await tester.pumpAndSettle();

      expect(find.text('No pudimos cargar tus transacciones.'), findsOneWidget);
      expect(find.text('Cuenta Corriente'), findsOneWidget);
    });

    testWidgets('actualiza al emitir nuevos datos', (tester) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([_checking]),
        },
      );
      await _pumpHome(tester, home);
      home.accountRepository.emit('u', _accounts([_savings]));
      home.transactionRepository.emit(
        'u',
        _txs([fakeTransaction('n', description: 'Nuevo pago')]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cuenta Corriente'), findsNothing);
      expect(find.text('Ahorro Meta'), findsOneWidget);
      expect(find.text('Nuevo pago'), findsOneWidget);
    });

    testWidgets('avisa cuando los datos vienen de la caché', (tester) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([_checking], fromCache: true),
        },
      );
      await _pumpHome(tester, home);
      expect(find.textContaining('datos guardados'), findsOneWidget);

      home.accountRepository.emit('u', _accounts([_checking]));
      await tester.pumpAndSettle();
      expect(find.textContaining('datos guardados'), findsNothing);
    });
  });

  group('Transacciones', () {
    testWidgets('sentido, estado y fecha localizados (es)', (tester) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([_checking, _savings]),
        },
        transactions: {
          'u': _txs([
            fakeTransaction('in', toAccountId: 'chk', description: 'Sueldo'),
            fakeTransaction(
              'int',
              type: TransactionType.transfer,
              fromAccountId: 'chk',
              toAccountId: 'sav',
              description: 'Ahorro mensual',
            ),
            fakeTransaction(
              'pen',
              status: TransactionStatus.pending,
              fromAccountId: 'chk',
              description: 'Pago pendiente',
            ),
          ]),
        },
      );
      await _pumpHome(tester, home);
      expect(find.text('+GTQ 25,50'), findsOneWidget);
      expect(find.text('GTQ 25,50'), findsOneWidget);
      expect(find.text('-GTQ 25,50'), findsOneWidget);
      expect(find.textContaining('5 mar 2026 · Pendiente'), findsOneWidget);
      expect(find.text('5 mar 2026'), findsNWidgets(2));
    });

    testWidgets('formato en inglés', (tester) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([_checking]),
        },
        transactions: {
          'u': _txs([
            fakeTransaction(
              't',
              status: TransactionStatus.failed,
              amount: 1234.5,
              fromAccountId: 'chk',
            ),
          ]),
        },
      );
      await _pumpHome(tester, home, locale: const Locale('en'));
      expect(find.text('Transactions'), findsOneWidget);
      expect(find.text('-GTQ 1,234.50'), findsOneWidget);
      expect(find.text('Mar 5, 2026 · Failed'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });
  });

  group('Encabezado y sesión', () {
    testWidgets('nombre visible: perfil, luego correo', (tester) async {
      await _pumpHome(
        tester,
        HomeDataHarness(),
        auth: FakeAuthRepository(
          initialUser: const AuthUser(
            uid: 'u',
            email: 'ana@example.com',
            displayName: 'Ana Pérez',
          ),
        ),
      );
      expect(find.text('Ana Pérez'), findsOneWidget);
    });

    testWidgets('sin perfil usa el correo', (tester) async {
      await _pumpHome(tester, HomeDataHarness());
      expect(find.text('ana'), findsOneWidget);
    });

    testWidgets('cambiar de usuario no muestra datos de la sesión anterior', (
      tester,
    ) async {
      final home = HomeDataHarness(
        accounts: {
          'u': _accounts([fakeAccount('a', name: 'Cuenta de U')]),
          'uid': _accounts([fakeAccount('b', name: 'Cuenta Nueva')]),
        },
        transactions: {
          'u': _txs([fakeTransaction('x', description: 'Movimiento de U')]),
        },
      );
      await _pumpHome(tester, home);
      expect(find.text('Cuenta de U'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Cuenta de U'), findsNothing);

      await fillAndSubmit(tester, email: 'otra@example.com', password: 'x');
      await tester.pumpAndSettle();
      expect(find.text('Cuenta Nueva'), findsOneWidget);
      expect(find.text('Cuenta de U'), findsNothing);
      expect(find.text('Movimiento de U'), findsNothing);
    });

    testWidgets('el botón de cerrar sesión usa el flujo existente', (
      tester,
    ) async {
      final auth = FakeAuthRepository(initialUser: _user);
      await _pumpHome(tester, HomeDataHarness(), auth: auth);
      final button = find.widgetWithIcon(IconButton, Icons.logout);
      expect(button, findsOneWidget);
      expect(
        tester.getSize(button).shortestSide,
        greaterThanOrEqualTo(48),
        reason: 'área táctil mínima',
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 1);
    });
  });
}
