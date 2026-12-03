import 'package:banking_app/app.dart';
import 'package:banking_app/features/login/presentation/state/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../device_management/device_harness.dart';
import '../home/home_fakes.dart';
import '../notifications/fakes.dart';
import 'fake_auth_repository.dart';

/// Monta la app con el fake y simula el idioma del dispositivo (español por defecto).
///
/// Por omisión Device Management no aplica (plataforma no soportada).
Future<void> pumpApp(
  WidgetTester tester,
  FakeAuthRepository repo, {
  Locale locale = const Locale('es'),
  DeviceHarness? device,
  NotificationsHarness? notifications,
  bool settle = true,
  HomeDataHarness? home,
  List<Override> extraOverrides = const [],
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...authProviderOverrides(repo),
        ...(device ?? DeviceHarness(supported: false)).overrides,
        ...(notifications ?? NotificationsHarness()).overrides,
        ...(home ?? HomeDataHarness()).overrides,
        ...extraOverrides,
      ],
      child: const BankingApp(),
    ),
  );
  // Con un indicador animado en pantalla, pumpAndSettle no terminaría.
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 50));
  }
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
