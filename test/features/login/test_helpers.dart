import 'package:banking_app/app.dart';
import 'package:banking_app/features/login/presentation/state/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';

/// Monta la app con el fake y simula el idioma del dispositivo (español por defecto).
Future<void> pumpApp(
  WidgetTester tester,
  FakeAuthRepository repo, {
  Locale locale = const Locale('es'),
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: const BankingApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Rellena el formulario y pulsa el botón de envío (por tipo, independiente del idioma).
Future<void> fillAndSubmit(
  WidgetTester tester, {
  String email = '',
  String password = '',
}) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.tap(find.byType(FilledButton));
  await tester.pump();
}
