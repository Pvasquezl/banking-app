import 'dart:async';

import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/entities/pending_sign_out.dart';
import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';
import 'device_harness.dart';

const _user = AuthUser(uid: 'uid', email: 'a@b.co');

const _primary =
    'Este dispositivo es el principal para recibir notificaciones.';
const _secondary = 'Este dispositivo es secundario.';
const _dialogTitle = '¿Usar este dispositivo como principal?';
const _confirm = 'Convertir en principal';
const _decline = 'Mantener como secundario';
const _signOut = 'Cerrar sesión';
const _retry = 'Reintentar';

Future<void> _signOutTap(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_signOut));
  await tester.pumpAndSettle();
}

void main() {
  group('Registro', () {
    testWidgets('al restaurar una sesión registra una sola vez', (
      tester,
    ) async {
      final device = DeviceHarness();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      expect(device.repository.registerCalls, hasLength(1));
      expect(device.repository.registerCalls.single.platform, 'android');
      expect(find.text(_primary), findsOneWidget);
    });

    testWidgets('tras un login exitoso registra una sola vez', (tester) async {
      final device = DeviceHarness();
      await pumpApp(tester, FakeAuthRepository(), device: device);
      expect(device.repository.registerCalls, isEmpty);

      await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
      await tester.pumpAndSettle();

      expect(device.repository.registerCalls, hasLength(1));
      expect(find.text(_primary), findsOneWidget);
    });

    testWidgets('los rebuilds no duplican el registro', (tester) async {
      final device = DeviceHarness();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      tester.platformDispatcher.localesTestValue = [const Locale('en')];
      await tester.pumpAndSettle();
      tester.platformDispatcher.localesTestValue = [const Locale('es')];
      await tester.pumpAndSettle();

      expect(device.repository.registerCalls, hasLength(1));
    });

    testWidgets('en plataformas no soportadas no ejecuta nada', (tester) async {
      final device = DeviceHarness(supported: false);
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      expect(device.repository.registerCalls, isEmpty);
      expect(device.push.permissionCalls, 0);
      expect(device.push.tokenCalls, 0);
      expect(device.push.refreshSubscriptions, 0);
      expect(device.keyValues.values, isEmpty);
      expect(find.text(_primary), findsNothing);
      expect(find.byTooltip(_signOut), findsOneWidget);
    });

    testWidgets('muestra el indicador mientras registra', (tester) async {
      final device = DeviceHarness();
      final gate = Completer<void>();
      device.repository.registerGates.add(gate);
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Registrando este dispositivo'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(_primary), findsOneWidget);
    });

    testWidgets('si el registro falla no cierra la sesión ni reintenta solo', (
      tester,
    ) async {
      final device = DeviceHarness();
      device.repository.registerFailure = const DeviceUnavailable();
      final auth = FakeAuthRepository(initialUser: _user);
      await pumpApp(tester, auth, device: device);

      expect(find.textContaining('No fue posible comunicarse'), findsOneWidget);
      expect(find.byTooltip(_signOut), findsOneWidget);
      await tester.pump(const Duration(minutes: 5));
      expect(device.repository.registerCalls, hasLength(1));
      expect(auth.signOutCalls, 0);

      device.repository.registerFailure = null;
      await tester.tap(find.text(_retry));
      await tester.pumpAndSettle();
      expect(device.repository.registerCalls, hasLength(2));
      expect(find.text(_primary), findsOneWidget);
    });

    testWidgets('la renovación del token actualiza sin cambiar el principal', (
      tester,
    ) async {
      final device = DeviceHarness();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      device.push.refresh.add('token-1');
      await tester.pumpAndSettle();

      expect(device.repository.registerCalls, hasLength(2));
      expect(device.repository.registerCalls.last.fcmToken, 'token-1');
      expect(device.repository.setPrimaryCalls, isEmpty);
      expect(find.text(_primary), findsOneWidget);
    });
  });

  group('Confirmación de dispositivo principal', () {
    DeviceHarness secondaryDevice() =>
        DeviceHarness()..repository.isPrimaryFor = (_) => false;

    testWidgets('aceptar ejecuta setPrimaryDevice', (tester) async {
      final device = secondaryDevice();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      expect(find.text(_dialogTitle), findsOneWidget);
      await tester.tap(find.text(_confirm));
      await tester.pumpAndSettle();

      expect(device.repository.setPrimaryCalls, hasLength(1));
      expect(find.text(_dialogTitle), findsNothing);
      expect(find.text(_primary), findsOneWidget);
    });

    testWidgets('rechazar conserva el secundario y no repite el diálogo', (
      tester,
    ) async {
      final device = secondaryDevice();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      await tester.tap(find.text(_decline));
      await tester.pumpAndSettle();
      expect(device.repository.setPrimaryCalls, isEmpty);
      expect(find.text(_secondary), findsOneWidget);

      // Una renovación del token vuelve a pedir confirmación al backend,
      // pero el rechazo de la sesión se recuerda.
      device.push.refresh.add('token-1');
      await tester.pumpAndSettle();
      expect(device.repository.registerCalls, hasLength(2));
      expect(find.text(_dialogTitle), findsNothing);
      expect(find.text(_secondary), findsOneWidget);
    });

    testWidgets('si setPrimaryDevice falla permite reintentar sin diálogo', (
      tester,
    ) async {
      final device = secondaryDevice();
      device.repository.setPrimaryFailure = const DeviceUnavailable();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
      );

      await tester.tap(find.text(_confirm));
      await tester.pumpAndSettle();
      expect(
        find.text('No fue posible cambiar el dispositivo principal.'),
        findsOneWidget,
      );
      expect(find.text(_dialogTitle), findsNothing);

      device.repository.setPrimaryFailure = null;
      await tester.tap(find.text(_retry));
      await tester.pumpAndSettle();
      expect(device.repository.setPrimaryCalls, hasLength(2));
      expect(find.text(_primary), findsOneWidget);
    });

    testWidgets('el diálogo se muestra en inglés', (tester) async {
      final device = secondaryDevice();
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
        locale: const Locale('en'),
      );
      expect(find.text('Use this device as primary?'), findsOneWidget);
      expect(find.text('Keep as secondary'), findsOneWidget);
    });
  });

  group('Logout y recuperación', () {
    testWidgets('desasocia antes de cerrar Firebase Auth', (tester) async {
      final device = DeviceHarness();
      final gate = Completer<void>();
      final auth = FakeAuthRepository(initialUser: _user);
      await pumpApp(tester, auth, device: device);
      device.repository.unregisterGates.add(gate);

      await tester.tap(find.byTooltip(_signOut));
      await tester.pump(const Duration(milliseconds: 50));
      expect(device.repository.unregisterCalls, hasLength(1));
      expect(auth.signOutCalls, 0);

      gate.complete();
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 1);
      expect(find.text('Bienvenido'), findsOneWidget);
      expect(await device.pending, isNull);
    });

    testWidgets('si falla la desasociación la sesión sigue abierta', (
      tester,
    ) async {
      final device = DeviceHarness();
      final auth = FakeAuthRepository(initialUser: _user);
      await pumpApp(tester, auth, device: device);
      device.repository.unregisterFailure = const DeviceUnavailable();

      await _signOutTap(tester);
      expect(auth.signOutCalls, 0);
      expect(
        find.textContaining('No se pudo desasociar este dispositivo'),
        findsOneWidget,
      );
      expect((await device.pending)?.phase, SignOutPhase.unregisterPending);

      device.repository.unregisterFailure = null;
      await _signOutTap(tester);
      expect(device.repository.unregisterCalls, hasLength(2));
      expect(auth.signOutCalls, 1);
      expect(find.text('Bienvenido'), findsOneWidget);
    });

    testWidgets(
      'si falla Auth tras desasociar, el reintento no repite la Callable',
      (tester) async {
        final device = DeviceHarness();
        final auth = FakeAuthRepository(
          initialUser: _user,
          signOutFailure: const NetworkFailure(),
        );
        await pumpApp(tester, auth, device: device);

        await _signOutTap(tester);
        expect(device.repository.unregisterCalls, hasLength(1));
        expect(find.textContaining('ya fue desasociado'), findsOneWidget);
        expect((await device.pending)?.phase, SignOutPhase.authSignOutPending);

        auth.signOutFailure = null;
        await _signOutTap(tester);
        expect(device.repository.unregisterCalls, hasLength(1));
        expect(auth.signOutCalls, 2);
        expect(find.text('Bienvenido'), findsOneWidget);
        expect(await device.pending, isNull);
      },
    );

    testWidgets(
      'al reiniciar con authSignOutPending bloquea y permite cerrar',
      (tester) async {
        final device = DeviceHarness();
        await device.seedPending('uid', SignOutPhase.authSignOutPending);
        final auth = FakeAuthRepository(initialUser: _user);
        await pumpApp(tester, auth, device: device);

        expect(device.repository.registerCalls, isEmpty);
        expect(find.textContaining('desasociación pendiente'), findsOneWidget);

        await _signOutTap(tester);
        expect(device.repository.unregisterCalls, isEmpty);
        expect(auth.signOutCalls, 1);
        expect(find.text('Bienvenido'), findsOneWidget);
      },
    );

    testWidgets(
      'al reiniciar con unregisterPending reintenta la desasociación',
      (tester) async {
        final device = DeviceHarness();
        await device.seedPending('uid', SignOutPhase.unregisterPending);
        final auth = FakeAuthRepository(initialUser: _user);
        await pumpApp(tester, auth, device: device);
        expect(device.repository.registerCalls, isEmpty);

        await _signOutTap(tester);
        expect(device.repository.unregisterCalls, hasLength(1));
        expect(auth.signOutCalls, 1);
      },
    );

    testWidgets(
      'otra cuenta queda bloqueada mientras hay desasociación pendiente',
      (tester) async {
        final device = DeviceHarness();
        await device.seedPending('otra-cuenta', SignOutPhase.unregisterPending);
        final auth = FakeAuthRepository();
        await pumpApp(tester, auth, device: device);

        await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
        await tester.pumpAndSettle();

        expect(
          find.textContaining('desasociación pendiente de otra cuenta'),
          findsOneWidget,
        );
        expect(find.text('Bienvenido'), findsOneWidget);
        expect(device.repository.unregisterCalls, isEmpty);
        expect(device.repository.registerCalls, isEmpty);
        expect((await device.pending)?.uid, 'otra-cuenta');
      },
    );

    testWidgets('en plataformas no soportadas el logout es normal', (
      tester,
    ) async {
      final device = DeviceHarness(supported: false);
      final auth = FakeAuthRepository(initialUser: _user);
      await pumpApp(tester, auth, device: device);

      await _signOutTap(tester);
      expect(device.repository.unregisterCalls, isEmpty);
      expect(auth.signOutCalls, 1);
      expect(find.text('Bienvenido'), findsOneWidget);
    });
  });
}
