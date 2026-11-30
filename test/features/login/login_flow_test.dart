import 'dart:async';

import 'package:banking_app/app.dart';
import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:banking_app/features/login/domain/entities/auth_user.dart';
import 'package:banking_app/features/login/presentation/state/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';

Future<void> pumpApp(WidgetTester tester, FakeAuthRepository repo) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: const BankingApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fillAndSubmit(
  WidgetTester tester, {
  String email = '',
  String password = '',
}) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pump();
}

void main() {
  testWidgets('CA-07: sin sesión muestra Login', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Pantalla principal'), findsNothing);
  });

  testWidgets('CA-06: con sesión existente va a Home sin pedir credenciales', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository(initialUser: const AuthUser(uid: 'u')),
    );
    expect(find.text('Pantalla principal'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsNothing);
  });

  testWidgets('CA-03: campos vacíos muestran validaciones y no llaman', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, repo);
    await fillAndSubmit(tester);
    expect(find.text('Ingresa tu correo electrónico'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
    expect(repo.signInCalls, 0);
  });

  testWidgets('CA-04: correo inválido muestra mensaje y no llama', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, repo);
    await fillAndSubmit(tester, email: 'abc', password: '123456');
    expect(find.text('Ingresa un correo electrónico válido'), findsOneWidget);
    expect(repo.signInCalls, 0);
  });

  testWidgets('CA-01: credenciales válidas llevan a Home', (tester) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, repo);
    await fillAndSubmit(tester, email: 'a@b.com', password: '123456');
    await tester.pumpAndSettle();
    expect(repo.signInCalls, 1);
    expect(find.text('Pantalla principal'), findsOneWidget);
  });

  testWidgets('CA-02: credenciales incorrectas permanecen en Login', (
    tester,
  ) async {
    final repo = FakeAuthRepository(failure: const InvalidCredentialsFailure());
    await pumpApp(tester, repo);
    await fillAndSubmit(tester, email: 'a@b.com', password: 'mala');
    await tester.pumpAndSettle();
    expect(
      find.text('El correo o la contraseña no son válidos.'),
      findsOneWidget,
    );
    expect(find.text('Bienvenido'), findsOneWidget);
  });

  testWidgets('CA-08: error de red informa y permite reintentar', (
    tester,
  ) async {
    final repo = FakeAuthRepository(failure: const NetworkFailure());
    await pumpApp(tester, repo);
    await fillAndSubmit(tester, email: 'a@b.com', password: '123456');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No fue posible completar la operación'),
      findsOneWidget,
    );

    repo.failure = null;
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla principal'), findsOneWidget);
  });

  testWidgets('CA-05: muestra carga, deshabilita el botón y evita duplicados', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repo = FakeAuthRepository(delay: gate);
    await pumpApp(tester, repo);
    await fillAndSubmit(tester, email: 'a@b.com', password: '123456');

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(repo.signInCalls, 1);

    gate.complete();
    await tester.pumpAndSettle();
    expect(repo.signInCalls, 1);
  });

  testWidgets('la contraseña está oculta y puede mostrarse', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    EditableText field() =>
        tester.widget<EditableText>(find.byType(EditableText).at(1));
    expect(field().obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(field().obscureText, isFalse);
  });
}
