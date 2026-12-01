import 'dart:async';

import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:banking_app/features/device_management/domain/entities/device_failure.dart';
import 'package:banking_app/features/device_management/domain/repositories/push_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';
import 'device_harness.dart';

const _user = AuthUser(uid: 'uid', email: 'a@b.co');

const _title = 'Activar notificaciones';
const _continue = 'Continuar';
const _later = 'Ahora no';
const _enable = 'Solicitar permiso de nuevo';
const _disabledPrimary =
    'Este es tu dispositivo principal, pero tiene las notificaciones '
    'desactivadas: no mostrará las alertas de tu cuenta hasta que las actives.';
const _settings = 'Para activarlas, abre Ajustes de Android';
const _primaryDialog = '¿Usar este dispositivo como principal?';
const _decline = 'Mantener como secundario';

DeviceHarness _device(
  PushPermission permission, {
  PushPermission? afterRequest,
}) {
  final device = DeviceHarness();
  device.push
    ..permissionValue = permission
    ..requestResult = afterRequest;
  return device;
}

Future<void> _open(WidgetTester tester, DeviceHarness device) =>
    pumpApp(tester, FakeAuthRepository(initialUser: _user), device: device);

Future<void> _resume(WidgetTester tester) async {
  final binding = tester.binding;
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  group('Solicitud contextual del permiso', () {
    testWidgets('no se pide al arrancar ni antes de terminar el registro', (
      tester,
    ) async {
      final device = _device(PushPermission.notDetermined);
      final gate = Completer<void>();
      device.repository.registerGates.add(gate);
      await pumpApp(
        tester,
        FakeAuthRepository(initialUser: _user),
        device: device,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(_title), findsNothing);
      expect(device.push.requestCalls, 0);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
      expect(device.push.requestCalls, 0, reason: 'primero se explica');
    });

    testWidgets('si el registro falla no se explica ni se pide', (
      tester,
    ) async {
      final device = _device(PushPermission.notDetermined);
      device.repository.registerFailure = const DeviceUnavailable();
      await _open(tester, device);

      expect(find.text(_title), findsNothing);
      expect(device.push.requestCalls, 0);
    });

    testWidgets('aceptar la explicación pide el permiso sin re-registrar', (
      tester,
    ) async {
      final device = _device(
        PushPermission.notDetermined,
        afterRequest: PushPermission.granted,
      );
      await _open(tester, device);

      await tester.tap(find.text(_continue));
      await tester.pumpAndSettle();

      expect(device.push.requestCalls, 1);
      expect(device.repository.registerCalls, hasLength(1));
      expect(device.repository.setPrimaryCalls, isEmpty);
      expect(find.text(_disabledPrimary), findsNothing);
    });

    testWidgets('posponer no pide el permiso y no repite la explicación', (
      tester,
    ) async {
      final device = _device(PushPermission.notDetermined);
      await _open(tester, device);

      await tester.tap(find.text(_later));
      await tester.pumpAndSettle();
      device.push.refresh.add('token-1');
      await tester.pumpAndSettle();
      await _resume(tester);

      expect(device.push.requestCalls, 0);
      expect(find.text(_title), findsNothing);
      expect(device.repository.registerCalls, hasLength(2));
    });

    testWidgets('con el permiso ya resuelto no se explica ni se pide', (
      tester,
    ) async {
      final device = _device(PushPermission.granted);
      await _open(tester, device);

      expect(find.text(_title), findsNothing);
      expect(device.push.requestCalls, 0);
    });

    testWidgets('tras la confirmación de principal llega la explicación', (
      tester,
    ) async {
      final device = _device(PushPermission.notDetermined)
        ..repository.isPrimaryFor = (_) => false;
      await _open(tester, device);

      expect(find.text(_primaryDialog), findsOneWidget);
      expect(find.text(_title), findsNothing);

      await tester.tap(find.text(_decline));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
      expect(device.repository.setPrimaryCalls, isEmpty);
    });

    testWidgets('en plataformas no soportadas no ejecuta lógica de permisos', (
      tester,
    ) async {
      final device = DeviceHarness(supported: false);
      device.push.permissionValue = PushPermission.notDetermined;
      await _open(tester, device);
      await _resume(tester);

      expect(device.push.permissionCalls, 0);
      expect(device.push.requestCalls, 0);
      expect(find.text(_title), findsNothing);
    });
  });

  group('Permiso denegado', () {
    testWidgets('rechazar conserva el registro y el principal, e informa', (
      tester,
    ) async {
      final device = _device(
        PushPermission.notDetermined,
        afterRequest: PushPermission.denied,
      );
      await _open(tester, device);

      await tester.tap(find.text(_continue));
      await tester.pumpAndSettle();

      expect(find.text(_disabledPrimary), findsOneWidget);
      expect(find.text(_enable), findsOneWidget);
      expect(device.repository.registerCalls, hasLength(1));
      expect(device.repository.setPrimaryCalls, isEmpty);
      expect(
        device.repository.registerCalls.single.fcmToken,
        'token-0',
        reason: 'el token no depende del permiso',
      );
    });

    testWidgets('denegado de forma permanente explica los ajustes', (
      tester,
    ) async {
      final device = _device(PushPermission.deniedPermanently);
      await _open(tester, device);

      expect(find.text(_disabledPrimary), findsOneWidget);
      expect(find.textContaining(_settings), findsOneWidget);
      expect(find.text(_enable), findsNothing);
      expect(find.text(_title), findsNothing);
      expect(device.push.requestCalls, 0);
    });

    testWidgets('el reintento manual que no concede remite a los ajustes', (
      tester,
    ) async {
      final device = _device(PushPermission.denied);
      await _open(tester, device);
      expect(find.text(_title), findsNothing, reason: 'ya fue denegado');

      await tester.tap(find.text(_enable));
      await tester.pumpAndSettle();

      expect(device.push.requestCalls, 1);
      expect(find.textContaining(_settings), findsOneWidget);
      expect(find.text(_enable), findsNothing);
    });

    testWidgets('el permiso concedido luego actualiza sin re-registrar', (
      tester,
    ) async {
      final device = _device(PushPermission.deniedPermanently)
        ..repository.isPrimaryFor = (_) => false;
      await _open(tester, device);
      await tester.tap(find.text(_decline));
      await tester.pumpAndSettle();
      expect(find.textContaining(_settings), findsOneWidget);

      device.push.permissionValue = PushPermission.granted;
      await _resume(tester);

      expect(find.textContaining(_settings), findsNothing);
      expect(device.push.requestCalls, 0);
      expect(device.repository.registerCalls, hasLength(1));
      expect(device.repository.setPrimaryCalls, isEmpty);
    });
  });
}
