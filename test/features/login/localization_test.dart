import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_repository.dart';
import 'test_helpers.dart';

const _en = Locale('en');

void main() {
  group('Login localizado', () {
    testWidgets('español', (tester) async {
      await pumpApp(tester, FakeAuthRepository());
      expect(find.text('Bienvenido'), findsOneWidget);
      expect(find.text('Correo electrónico'), findsOneWidget);
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
    });

    testWidgets('inglés', (tester) async {
      await pumpApp(tester, FakeAuthRepository(), locale: _en);
      expect(find.text('Welcome'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Forgot your password?'), findsOneWidget);
    });

    testWidgets('idioma no soportado usa español', (tester) async {
      await pumpApp(tester, FakeAuthRepository(), locale: const Locale('fr'));
      expect(find.text('Bienvenido'), findsOneWidget);
    });

    testWidgets('validaciones en inglés', (tester) async {
      await pumpApp(tester, FakeAuthRepository(), locale: _en);
      await fillAndSubmit(tester);
      expect(find.text('Enter your email'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);

      await fillAndSubmit(tester, email: 'abc', password: 'x');
      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('tooltip de contraseña localizado', (tester) async {
      await pumpApp(tester, FakeAuthRepository(), locale: _en);
      expect(find.byTooltip('Show password'), findsOneWidget);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });
  });

  group('Errores de autenticación localizados', () {
    const cases = <(AuthFailure, String, String)>[
      (
        InvalidCredentialsFailure(),
        'El correo o la contraseña no son válidos.',
        'The email or password is not valid.',
      ),
      (
        UserDisabledFailure(),
        'No puedes acceder con esta cuenta.',
        'You cannot sign in with this account.',
      ),
      (
        NetworkFailure(),
        'No fue posible completar la operación. Revisa tu conexión e inténtalo de nuevo.',
        'The operation could not be completed. Check your connection and try again.',
      ),
      (
        TooManyRequestsFailure(),
        'Demasiados intentos. Inténtalo de nuevo más tarde.',
        'Too many attempts. Please try again later.',
      ),
      (
        UnknownAuthFailure(),
        'Ocurrió un error inesperado. Inténtalo de nuevo más tarde.',
        'An unexpected error occurred. Please try again later.',
      ),
    ];

    for (final (failure, es, en) in cases) {
      for (final (locale, expected) in [(const Locale('es'), es), (_en, en)]) {
        testWidgets('${failure.runtimeType} (${locale.languageCode})', (
          tester,
        ) async {
          await pumpApp(
            tester,
            FakeAuthRepository(failure: failure),
            locale: locale,
          );
          await fillAndSubmit(tester, email: 'a@b.com', password: 'x');
          await tester.pumpAndSettle();
          expect(find.text(expected), findsOneWidget);
        });
      }
    }
  });

  group('Home localizado', () {
    testWidgets('español', (tester) async {
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: const AuthUser(uid: 'u')),
      );
      expect(find.text('Bienvenido de nuevo,'), findsOneWidget);
      expect(find.byTooltip('Cerrar sesión'), findsOneWidget);
    });

    testWidgets('inglés', (tester) async {
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: const AuthUser(uid: 'u')),
        locale: _en,
      );
      expect(find.text('Welcome back,'), findsOneWidget);
      expect(find.byTooltip('Sign out'), findsOneWidget);
    });
  });
}
