import 'dart:async';

import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/transfers/domain/entities/transfer_result.dart';
import 'package:banking_app/features/transfers/presentation/state/transfers_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../home/home_fakes.dart';
import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';
import 'transfers_fakes.dart';

const _user = AuthUser(uid: 'u', email: 'ana@example.com');

final _accounts = AccountsSnapshot(
  accounts: [
    fakeAccount(
      'chk',
      name: 'Cuenta Corriente',
      balance: 1000,
      accountNumber: '1000000001',
      masked: '****0001',
    ),
    fakeAccount(
      'sav',
      type: AccountType.savings,
      name: 'Ahorro Meta',
      balance: 75.25,
      sortOrder: 2,
      accountNumber: '1000000002',
      masked: '****0002',
    ),
    fakeAccount(
      'usd',
      name: 'Cuenta Dólares',
      currency: 'USD',
      sortOrder: 3,
      accountNumber: '1000000003',
    ),
    fakeAccount('old', name: 'Cuenta Antigua', sortOrder: 4),
  ],
);

class _Env {
  _Env()
    : repo = FakeTransferRepository(
        beneficiaries: [fakeBeneficiary(holder: 'Carlos Pérez')],
      ),
      store = FakePendingTransferStore(),
      auth = FakeAuthRepository(initialUser: _user),
      home = HomeDataHarness(accounts: {'u': _accounts});

  final FakeTransferRepository repo;
  final FakePendingTransferStore store;
  final FakeAuthRepository auth;
  final HomeDataHarness home;
  var ids = 0;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('es'),
    Size size = const Size(420, 2000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      auth,
      home: home,
      locale: locale,
      extraOverrides: [
        ...transfersOverrides(repository: repo, store: store),
        transferRequestIdProvider.overrideWithValue(() => 'uuid-${++ids}'),
      ],
    );
  }
}

Future<void> _openTransfers(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_upward));
  await tester.pumpAndSettle();
}

Future<void> _pickSource(WidgetTester tester, String name) async {
  await tester.tap(find.text('Selecciona la cuenta de origen'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _pickDestination(WidgetTester tester, String name) async {
  await tester.tap(find.text('Selecciona el destino'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, {String amount = '10.50'}) async {
  await tester.enterText(find.byType(TextFormField).at(0), amount);
  await tester.enterText(find.byType(TextFormField).at(1), 'Pago');
  await tester.pump();
}

Finder get _dialogField => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(TextField),
);

Finder get _submitButton => find.widgetWithText(FilledButton, 'Transferir');

Future<void> _fillAll(WidgetTester tester) async {
  await _pickSource(tester, 'Cuenta Corriente');
  await _pickDestination(tester, 'Ahorro Meta');
  await _fill(tester);
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(_submitButton);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Confirmar'));
  await tester.pump();
}

void main() {
  group('acceso y navegación', () {
    testWidgets('Home abre Transferencias y Atrás regresa', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      expect(find.text('Selecciona la cuenta de origen'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Enviar'), findsOneWidget);
      expect(find.text('Selecciona la cuenta de origen'), findsNothing);
    });

    testWidgets('sin sesión no se accede a Transferencias', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await env.auth.signOut();
      await tester.pumpAndSettle();
      expect(find.text('Selecciona la cuenta de origen'), findsNothing);
      expect(env.repo.sent, isEmpty);
    });

    testWidgets('cerrar sesión en Transferencias sale de la pantalla', (
      tester,
    ) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      await env.auth.signOut();
      await tester.pumpAndSettle();
      expect(find.text('Selecciona la cuenta de origen'), findsNothing);
    });
  });

  group('selección', () {
    testWidgets('origen elegible y saldo disponible', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      await tester.tap(find.text('Selecciona la cuenta de origen'));
      await tester.pumpAndSettle();
      expect(find.text('Cuenta Corriente'), findsWidgets);
      expect(find.text('Ahorro Meta'), findsWidgets);
      expect(find.text('Cuenta Dólares'), findsNothing);
      await tester.tap(find.text('Cuenta Corriente').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Saldo disponible'), findsOneWidget);
    });

    testWidgets('destinos agrupados, sin origen ni cuentas sin número', (
      tester,
    ) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      await _pickSource(tester, 'Cuenta Corriente');
      await tester.tap(find.text('Selecciona el destino'));
      await tester.pumpAndSettle();
      expect(find.text('Mis cuentas'), findsOneWidget);
      expect(find.text('Beneficiarios'), findsOneWidget);
      expect(find.text('Agregar cuenta'), findsOneWidget);
      expect(find.text('Ahorro Meta'), findsWidgets);
      expect(find.text('Carlos Pérez'), findsOneWidget);
      expect(find.text('Cuenta Antigua'), findsNothing);
      expect(find.text('Cuenta Dólares'), findsNothing);
    });

    testWidgets('el botón se habilita solo con datos válidos', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      expect(tester.widget<FilledButton>(_submitButton).onPressed, isNull);
      await _fillAll(tester);
      expect(tester.widget<FilledButton>(_submitButton).onPressed, isNotNull);
      await _fill(tester, amount: '1.234');
      expect(tester.widget<FilledButton>(_submitButton).onPressed, isNull);
      expect(find.textContaining('máximo dos decimales'), findsOneWidget);
    });
  });

  group('agregar cuenta', () {
    Future<void> openDialog(WidgetTester tester) async {
      await _pickSource(tester, 'Cuenta Corriente');
      await tester.tap(find.text('Selecciona el destino'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agregar cuenta'));
      await tester.pumpAndSettle();
    }

    testWidgets('éxito selecciona el beneficiario agregado', (tester) async {
      final env = _Env();
      env.repo.addResult = BeneficiaryAdded(
        fakeBeneficiary(number: '2000000009', holder: 'Nuevo Titular'),
      );
      await env.pump(tester);
      await _openTransfers(tester);
      await openDialog(tester);
      await tester.enterText(_dialogField, '2000000009');
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      expect(env.repo.addCalls, ['2000000009']);
      expect(find.text('Nuevo Titular'), findsOneWidget);
    });

    testWidgets('beneficiario existente no genera duplicado', (tester) async {
      final env = _Env();
      env.repo.addResult = BeneficiaryAdded(fakeBeneficiary());
      await env.pump(tester);
      await _openTransfers(tester);
      await openDialog(tester);
      await tester.enterText(_dialogField, '2000000001');
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No fue posible'), findsNothing);
      await tester.tap(find.text('Carlos Pérez'));
      await tester.pumpAndSettle();
      expect(find.text('Carlos Pérez'), findsNWidgets(2));
      expect(find.text('Beneficiarios'), findsOneWidget);
    });

    testWidgets('número inválido no llama al backend', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      await openDialog(tester);
      await tester.enterText(_dialogField, '123');
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      expect(
        find.text('Ingresa un número de cuenta de 10 dígitos.'),
        findsOneWidget,
      );
      expect(env.repo.addCalls, isEmpty);
    });

    testWidgets('failed-precondition muestra mensaje genérico', (tester) async {
      final env = _Env();
      env.repo.addResult = const AddBeneficiaryFailed(
        AddBeneficiaryError.notPossible,
      );
      await env.pump(tester);
      await _openTransfers(tester);
      await openDialog(tester);
      await tester.enterText(_dialogField, '2000000009');
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      expect(find.text('No fue posible agregar la cuenta.'), findsOneWidget);
    });

    testWidgets('doble toque envía una sola solicitud', (tester) async {
      final env = _Env();
      env.repo.addGate = Completer<void>();
      await env.pump(tester);
      await _openTransfers(tester);
      await openDialog(tester);
      await tester.enterText(_dialogField, '2000000009');
      await tester.tap(find.text('Agregar'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton).last, warnIfMissed: false);
      await tester.pump();
      expect(env.repo.addCalls, hasLength(1));
      env.repo.addGate!.complete();
      await tester.pumpAndSettle();
    });
  });

  group('transferir', () {
    testWidgets('confirmar envía el payload y regresa al Home', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await tester.tap(_submitButton);
      await tester.pumpAndSettle();
      expect(find.text('Confirmar transferencia'), findsOneWidget);
      expect(env.repo.sent, isEmpty);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      final sent = env.repo.sent.single;
      expect(sent.requestId, 'uuid-1');
      expect(sent.sourceAccountId, 'chk');
      expect(sent.destinationAccountNumber, '1000000002');
      expect(sent.amountCents, 1050);
      expect(sent.description, 'Pago');
      expect(env.store.writes.single.requestId, 'uuid-1');
      expect(env.store.records, isEmpty);
      expect(
        find.text('Transferencia realizada correctamente.'),
        findsOneWidget,
      );
      expect(find.text('Selecciona la cuenta de origen'), findsNothing);
      expect(find.text('Enviar'), findsOneWidget);
    });

    testWidgets('cancelar la confirmación no envía', (tester) async {
      final env = _Env();
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await tester.tap(_submitButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(env.repo.sent, isEmpty);
      expect(env.store.writes, isEmpty);
    });

    testWidgets('bloquea envíos simultáneos', (tester) async {
      final env = _Env();
      env.repo.transferGate = Completer<void>();
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      expect(
        tester
            .widget<FilledButton>(find.byType(FilledButton).hitTestable())
            .onPressed,
        isNull,
      );
      expect(env.repo.sent, hasLength(1));
      env.repo.transferGate!.complete();
      await tester.pumpAndSettle();
      expect(env.repo.sent, hasLength(1));
    });

    testWidgets('rechazo definitivo muestra el error y permite editar', (
      tester,
    ) async {
      final env = _Env();
      env.repo.transferResult = const TransferFailed(
        TransferError.insufficientFunds,
      );
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('Saldo insuficiente para esta transferencia.'),
        findsOneWidget,
      );
      expect(env.store.records, isEmpty);
      expect(find.text('Transferencia pendiente'), findsNothing);
    });

    testWidgets('errores en inglés', (tester) async {
      final env = _Env();
      env.repo.transferResult = const TransferFailed(
        TransferError.insufficientFunds,
      );
      await env.pump(tester, locale: const Locale('en'));
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select the source account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cuenta Corriente').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select the destination'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ahorro Meta').last);
      await tester.pumpAndSettle();
      await _fill(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Transfer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(
        find.text('Insufficient funds for this transfer.'),
        findsOneWidget,
      );
    });

    testWidgets('si no se puede persistir no se envía', (tester) async {
      final env = _Env();
      env.store.failWrite = true;
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      await tester.pumpAndSettle();
      expect(env.repo.sent, isEmpty);
      expect(
        find.textContaining('no se pudo guardar en este dispositivo'),
        findsOneWidget,
      );
    });
  });

  group('pendientes e idempotencia', () {
    testWidgets('resultado incierto: reintenta con el mismo requestId', (
      tester,
    ) async {
      final env = _Env();
      env.repo.transferResult = const TransferFailed(TransferError.uncertain);
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      await tester.pumpAndSettle();
      expect(find.text('Transferencia pendiente'), findsOneWidget);
      expect(env.store.records['u']!.requestId, 'uuid-1');
      expect(tester.widget<FilledButton>(_submitButton).onPressed, isNull);

      env.repo.transferResult = const TransferCompleted('t-9');
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(env.repo.sent.map((t) => t.requestId), ['uuid-1', 'uuid-1']);
      expect(env.ids, 1);
      expect(env.store.records, isEmpty);
      expect(
        find.text('Transferencia realizada correctamente.'),
        findsOneWidget,
      );
    });

    testWidgets('se recupera un pendiente al reiniciar', (tester) async {
      final env = _Env();
      env.store.records['u'] = fakePending(requestId: 'old-req');
      await env.pump(tester);
      await _openTransfers(tester);
      expect(find.text('Transferencia pendiente'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(env.repo.sent.single.requestId, 'old-req');
    });

    testWidgets('el pendiente de otro UID no se muestra', (tester) async {
      final env = _Env();
      env.store.records['otro'] = fakePending();
      await env.pump(tester);
      await _openTransfers(tester);
      expect(find.text('Transferencia pendiente'), findsNothing);
    });

    testWidgets('se puede salir con un pendiente', (tester) async {
      final env = _Env();
      env.store.records['u'] = fakePending();
      await env.pump(tester);
      await _openTransfers(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Enviar'), findsOneWidget);
    });

    testWidgets('REQUEST_ID_CONFLICT: sin reintento y registro conservado', (
      tester,
    ) async {
      final env = _Env();
      env.repo.transferResult = const TransferFailed(
        TransferError.requestIdConflict,
      );
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('requiere revisión'), findsOneWidget);
      expect(find.text('Reintentar'), findsNothing);
      expect(env.store.records['u']!.requiresReview, isTrue);
      expect(env.repo.sent, hasLength(1));
    });

    testWidgets('error al leer el pendiente bloquea nuevas transferencias', (
      tester,
    ) async {
      final env = _Env();
      env.store.failRead = true;
      await env.pump(tester);
      await _openTransfers(tester);
      expect(
        find.text(
          'No pudimos revisar tus operaciones pendientes. Inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      await _fillAll(tester);
      expect(tester.widget<FilledButton>(_submitButton).onPressed, isNull);
    });

    testWidgets('fallo de limpieza tras éxito mantiene la protección', (
      tester,
    ) async {
      final env = _Env();
      env.store.failClear = true;
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      await tester.pumpAndSettle();
      expect(env.store.records['u'], isNotNull);
      expect(env.repo.sent, hasLength(1));
    });
  });

  group('cambio de sesión durante la solicitud', () {
    testWidgets('no aplica el resultado al nuevo contexto', (tester) async {
      final env = _Env();
      env.repo.transferGate = Completer<void>();
      await env.pump(tester);
      await _openTransfers(tester);
      await _fillAll(tester);
      await _confirm(tester);
      expect(env.repo.sent, hasLength(1));

      await env.auth.signOut();
      await tester.pumpAndSettle();
      env.repo.transferGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('Transferencia realizada correctamente.'), findsNothing);
      expect(find.text('Selecciona la cuenta de origen'), findsNothing);
      // La operación fue procesada y limpiada solo para el UID original.
      expect(env.store.records, isEmpty);
    });

    testWidgets('sesión perdida antes de enviar conserva el pendiente', (
      tester,
    ) async {
      final env = _Env();
      env.store.records['u'] = fakePending();
      await env.pump(tester);
      await _openTransfers(tester);
      await env.auth.signOut();
      await tester.pumpAndSettle();
      expect(env.repo.sent, isEmpty);
      expect(env.store.records['u'], isNotNull);
    });
  });

  group('pantallas pequeñas', () {
    testWidgets('nombres largos sin overflow', (tester) async {
      final env = _Env();
      env.repo.beneficiaries = [
        fakeBeneficiary(holder: 'Nombre Muy Largo ' * 8),
      ];
      await env.pump(tester, size: const Size(320, 640));
      await _openTransfers(tester);
      await _pickSource(tester, 'Cuenta Corriente');
      await tester.tap(find.text('Selecciona el destino'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
