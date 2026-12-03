import 'dart:async';

import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_account.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_component.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_failure.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_result.dart';
import 'package:banking_app/features/financial_assistant/presentation/state/financial_assistant_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';
import 'fakes.dart';

const _user = AuthUser(uid: 'u', email: 'ana@example.com');

Future<FakeAssistantRepository> _open(
  WidgetTester tester, {
  Locale locale = const Locale('es'),
  FakeAuthRepository? auth,
}) async {
  final repo = FakeAssistantRepository();
  await pumpApp(
    tester,
    auth ?? FakeAuthRepository(initialUser: _user),
    locale: locale,
    extraOverrides: financialAssistantOverrides(repo),
  );
  return repo;
}

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _send(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Enviar mensaje'));
  await tester.pump();
}

void main() {
  testWidgets('navegación inferior con tres destinos y Home por defecto', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in ['Inicio', 'Asistente', 'Perfil']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    expect(find.byTooltip('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('bienvenida, sugerencias y aviso de IA', (tester) async {
    await _open(tester);
    await _tab(tester, 'Asistente');
    expect(find.text('Asistente financiero'), findsOneWidget);
    expect(find.text('Hola, soy tu asistente financiero'), findsOneWidget);
    expect(find.text('¿Cuánto dinero tengo?'), findsOneWidget);
    expect(find.text('Muéstrame mis cuentas activas.'), findsOneWidget);
    expect(find.text('¿Cuánto tengo ahorrado?'), findsOneWidget);
    expect(find.text('¿Cómo puedo ahorrar más?'), findsOneWidget);
    expect(find.byType(ActionChip), findsNWidgets(4));
    expect(find.text('¿Cómo armo un presupuesto mensual?'), findsNothing);
    expect(
      find.text(
        'La IA puede cometer errores. Verifica la información importante.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('textos en inglés', (tester) async {
    await _open(tester, locale: const Locale('en'));
    await _tab(tester, 'Assistant');
    expect(find.text('Financial assistant'), findsOneWidget);
    expect(find.text("Hi, I'm your financial assistant"), findsOneWidget);
    expect(find.text('How much money do I have?'), findsOneWidget);
    expect(find.text('Show me my active accounts.'), findsOneWidget);
    expect(find.text('How much do I have in savings?'), findsOneWidget);
    expect(find.text('How can I save more money?'), findsOneWidget);
    expect(find.text('Type your question'), findsOneWidget);
  });

  testWidgets('el envío está deshabilitado con texto vacío', (tester) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, '   ');
    await _send(tester);
    expect(repo.calls, 0);
  });

  testWidgets('envía con locale es, muestra espera y la respuesta', (
    tester,
  ) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, '¿Qué es el interés?');
    await _send(tester);
    expect(repo.requests.single.locale.name, 'es');
    expect(find.text('¿Qué es el interés?'), findsOneWidget);
    expect(
      find.bySemanticsLabel('El asistente está escribiendo'),
      findsWidgets,
    );

    // Segunda pulsación durante la espera: sin solicitudes duplicadas.
    await _type(tester, 'otra');
    await _send(tester);
    expect(repo.calls, 1);

    repo.complete(0, const AssistantReply('Es el costo del dinero.'));
    await tester.pumpAndSettle();
    expect(find.text('Es el costo del dinero.'), findsOneWidget);
  });

  testWidgets('el chat se conserva al cambiar de pestaña', (tester) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, 'hola');
    await _send(tester);
    repo.complete(0, const AssistantReply('respuesta'));
    await tester.pumpAndSettle();

    await _tab(tester, 'Perfil');
    await _tab(tester, 'Inicio');
    await _tab(tester, 'Asistente');
    expect(find.text('hola'), findsOneWidget);
    expect(find.text('respuesta'), findsOneWidget);
  });

  testWidgets('el componente financiero se conserva al cambiar de pestaña', (
    tester,
  ) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, '¿Cuánto dinero tengo?');
    await _send(tester);
    repo.complete(
      0,
      AssistantReply(
        'Estas son tus cuentas.',
        component: AccountListComponent(
          accounts: const [
            AssistantAccount(
              name: 'Mi cuenta',
              type: AssistantAccountType.savings,
              maskedNumber: '****4321',
              currency: AssistantCurrency.usd,
              balanceCents: 2500,
              isPrimary: false,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saldo: USD 25,00'), findsOneWidget);

    await _tab(tester, 'Perfil');
    await _tab(tester, 'Asistente');
    expect(find.text('Mi cuenta'), findsOneWidget);
    expect(find.text('Saldo: USD 25,00'), findsOneWidget);
  });

  testWidgets('error recuperable: reintentar sin duplicar burbujas', (
    tester,
  ) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, 'hola');
    await _send(tester);
    repo.complete(0, const AssistantError(AssistantUnavailable()));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'El asistente no está disponible en este momento. Inténtalo de nuevo.',
      ),
      findsOneWidget,
    );
    expect(find.text('hola'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(repo.calls, 2);
    repo.complete(1, const AssistantReply('listo'));
    await tester.pumpAndSettle();
    expect(find.text('hola'), findsOneWidget);
    expect(find.text('listo'), findsOneWidget);
  });

  testWidgets('error no recuperable no ofrece reintento', (tester) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, 'hola');
    await _send(tester);
    repo.complete(0, const AssistantError(AssistantUnauthenticated()));
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsNothing);
  });

  testWidgets('nueva conversación limpia el chat tras confirmar', (
    tester,
  ) async {
    final repo = await _open(tester);
    await _tab(tester, 'Asistente');
    await _type(tester, 'hola');
    await _send(tester);
    repo.complete(0, const AssistantReply('respuesta'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nueva conversación'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle();
    expect(find.text('respuesta'), findsNothing);
    expect(find.text('Hola, soy tu asistente financiero'), findsOneWidget);
  });

  testWidgets('Atrás desde Asistente y Perfil vuelve a Inicio', (tester) async {
    await _open(tester);
    await _tab(tester, 'Asistente');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cerrar sesión'), findsOneWidget);

    await _tab(tester, 'Perfil');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('cerrar sesión desde Perfil limpia el chat del usuario', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialUser: _user);
    final repo = await _open(tester, auth: auth);
    await _tab(tester, 'Asistente');
    await _type(tester, 'secreto');
    await _send(tester);
    repo.complete(0, const AssistantReply('respuesta'));
    await tester.pumpAndSettle();

    await _tab(tester, 'Perfil');
    expect(find.text('ana@example.com'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 1);
    expect(find.byType(NavigationBar), findsNothing);

    await fillAndSubmit(tester, email: 'otra@example.com', password: 'x');
    await tester.pumpAndSettle();
    await _tab(tester, 'Asistente');
    expect(find.text('secreto'), findsNothing);
    expect(find.text('respuesta'), findsNothing);
  });

  testWidgets('cierre de sesión simultáneo Home/Perfil ejecuta una sola vez', (
    tester,
  ) async {
    final gate = Completer<void>();
    final auth = FakeAuthRepository(initialUser: _user, signOutDelay: gate);
    await _open(tester, auth: auth);
    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pump();
    await _tabNoSettle(tester, 'Perfil');
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Cerrar sesión'),
    );
    expect(button.onPressed, isNull);
    expect(auth.signOutCalls, 1);
    gate.complete();
    await tester.pumpAndSettle();
  });
}

Future<void> _tabNoSettle(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pump(const Duration(milliseconds: 400));
}
