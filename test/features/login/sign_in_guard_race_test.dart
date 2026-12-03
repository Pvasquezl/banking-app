import 'dart:async';

import 'package:banking_app/core/auth/sign_in_guard.dart';
import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../device_management/device_harness.dart';
import 'fake_auth_repository.dart';
import 'test_helpers.dart';

const _home = 'Bienvenido de nuevo,';
const _blocked =
    'Este dispositivo tiene una desasociación pendiente de otra cuenta. '
    'Inicia sesión con esa cuenta para completarla.';

class _Guard implements SignInGuard {
  _Guard({this.gate, this.allowed = true, this.error});

  final Completer<void>? gate;
  final bool allowed;
  final Object? error;
  final calls = <String>[];

  @override
  Future<bool> isAllowed(String uid) async {
    calls.add(uid);
    await gate?.future;
    if (error != null) throw error!;
    return allowed;
  }
}

Future<void> _submit(WidgetTester tester) async {
  await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_home), findsNothing, reason: 'Home expuesto');
  }
}

void main() {
  testWidgets('guard lento y cuenta permitida: Home solo tras validar', (
    tester,
  ) async {
    final gate = Completer<void>();
    final device = DeviceHarness(decorateGuard: (_) => _Guard(gate: gate));
    await pumpApp(tester, FakeAuthRepository(), device: device);

    await _submit(tester);
    expect(device.repository.registerCalls, isEmpty);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(_home), findsOneWidget);
    expect(device.repository.registerCalls, hasLength(1));
  });

  testWidgets('guard lento y cuenta bloqueada: nunca aparece Home', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final gate = Completer<void>();
    final device = DeviceHarness(
      decorateGuard: (_) => _Guard(gate: gate, allowed: false),
    );
    await pumpApp(tester, repo, device: device);

    await _submit(tester);
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text(_home), findsNothing);
    expect(find.text(_blocked), findsOneWidget);
    expect(repo.signOutCalls, 1);
    expect(device.repository.registerCalls, isEmpty);
  });

  testWidgets('si el guard falla se bloquea sin esperas infinitas', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final device = DeviceHarness(
      decorateGuard: (_) => _Guard(error: StateError('x')),
    );
    await pumpApp(tester, repo, device: device);

    await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
    await tester.pumpAndSettle();

    expect(find.text(_home), findsNothing);
    expect(find.text(_blocked), findsOneWidget);
    expect(repo.signOutCalls, 1);
  });

  testWidgets('si el cierre de la sesión bloqueada falla, Home no se expone', (
    tester,
  ) async {
    final repo = FakeAuthRepository(signOutFailure: const NetworkFailure());
    final device = DeviceHarness(decorateGuard: (_) => _Guard(allowed: false));
    await pumpApp(tester, repo, device: device);

    await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
    await tester.pumpAndSettle();

    expect(find.text(_home), findsNothing);
    expect(find.text(_blocked), findsOneWidget);
    expect(device.repository.registerCalls, isEmpty);
  });
}
