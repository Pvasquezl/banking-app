import 'dart:async';

import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';
import 'test_helpers.dart';

const _user = AuthUser(uid: 'u');

void main() {
  testWidgets('CA-09: cerrar sesión redirige a Login', (tester) async {
    final repo = FakeAuthRepository(initialUser: _user);
    await pumpApp(tester, repo);
    expect(find.text('Bienvenido de nuevo,'), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(repo.signOutCalls, 1);
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Bienvenido de nuevo,'), findsNothing);
  });

  testWidgets('tras cerrar sesión una nueva apertura inicia en Login', (
    tester,
  ) async {
    final repo = FakeAuthRepository(initialUser: _user);
    await pumpApp(tester, repo);
    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();

    // Reabrir la app: el repositorio conserva el estado "sin sesión".
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, repo);
    expect(find.text('Bienvenido'), findsOneWidget);
  });

  testWidgets('el botón aparece en inglés', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository(initialUser: _user),
      locale: const Locale('en'),
    );
    expect(find.byTooltip('Sign out'), findsOneWidget);
  });

  testWidgets('muestra carga, deshabilita y evita duplicados', (tester) async {
    final gate = Completer<void>();
    final repo = FakeAuthRepository(initialUser: _user, signOutDelay: gate);
    await pumpApp(tester, repo);

    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(IconButton), warnIfMissed: false);
    await tester.pump();
    expect(repo.signOutCalls, 1);

    gate.complete();
    await tester.pumpAndSettle();
    expect(repo.signOutCalls, 1);
    expect(find.text('Bienvenido'), findsOneWidget);
  });

  testWidgets('error: mensaje localizado, sigue en Home y permite reintentar', (
    tester,
  ) async {
    final repo = FakeAuthRepository(
      initialUser: _user,
      signOutFailure: const UnknownAuthFailure(),
    );
    await pumpApp(tester, repo, locale: const Locale('en'));

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Could not sign out. Please try again.'), findsOneWidget);
    expect(find.text('Welcome back,'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );

    repo.signOutFailure = null;
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(repo.signOutCalls, 2);
    expect(find.text('Welcome'), findsOneWidget);
  });

  testWidgets('mensaje de error en español', (tester) async {
    final repo = FakeAuthRepository(
      initialUser: _user,
      signOutFailure: const NetworkFailure(),
    );
    await pumpApp(tester, repo);
    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(
      find.text('No fue posible cerrar la sesión. Inténtalo de nuevo.'),
      findsOneWidget,
    );
  });
}
