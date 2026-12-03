import 'dart:async';

import 'package:banking_app/core/auth/entities/auth_user.dart';
import 'package:banking_app/core/auth/sign_in_guard.dart';
import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/user_profile/domain/entities/user_profile.dart';
import 'package:banking_app/features/user_profile/presentation/widgets/user_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../device_management/device_harness.dart';
import '../home/home_fakes.dart';
import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';

const _user = AuthUser(uid: 'u', email: 'ana@example.com');
const _ana = ProfileAvailable(UserProfile(firstName: 'Ana', lastName: 'Pérez'));
const _badPhoto = ProfileAvailable(
  UserProfile(
    firstName: 'Ana',
    lastName: 'Pérez',
    photoUrl:
        'https://firebasestorage.googleapis.com/v0/b/b/o/me.jpg?alt=media',
  ),
);

class _Guard implements SignInGuard {
  _Guard({this.gate, this.allowed = true});

  final Completer<void>? gate;
  final bool allowed;

  @override
  Future<bool> isAllowed(String uid) async {
    await gate?.future;
    return allowed;
  }
}

Future<void> _pump(
  WidgetTester tester,
  HomeDataHarness home, {
  FakeAuthRepository? auth,
  Locale locale = const Locale('es'),
  Size size = const Size(420, 2000),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpApp(
    tester,
    auth ?? FakeAuthRepository(initialUser: _user),
    home: home,
    locale: locale,
  );
}

void main() {
  group('Encabezado con perfil', () {
    testWidgets('muestra nombre completo e iniciales sin foto', (tester) async {
      await _pump(tester, HomeDataHarness(profiles: {'u': _ana}));
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('AP'), findsOneWidget);
      expect(find.text('Bienvenido de nuevo,'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsNothing);
    });

    testWidgets('el nombre no se traduce y el saludo sí', (tester) async {
      await _pump(
        tester,
        HomeDataHarness(profiles: {'u': _ana}),
        locale: const Locale('en'),
      );
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('Welcome back,'), findsOneWidget);
    });

    testWidgets('etiqueta de accesibilidad del avatar en es y en', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, HomeDataHarness(profiles: {'u': _ana}));
      expect(
        tester.getSemantics(find.byType(UserAvatar)).label,
        startsWith('Foto de perfil de Ana Pérez'),
      );
      handle.dispose();
    });

    testWidgets('etiqueta de accesibilidad en inglés', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        HomeDataHarness(profiles: {'u': _ana}),
        locale: const Locale('en'),
      );
      expect(
        tester.getSemantics(find.byType(UserAvatar)).label,
        startsWith('Profile picture of Ana Pérez'),
      );
      handle.dispose();
    });

    testWidgets('durante la carga conserva la identidad actual', (
      tester,
    ) async {
      final home = HomeDataHarness(emitInitial: false);
      await _pump(tester, home);
      expect(find.text('ana'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);

      home.profileRepository.emit('u', _ana);
      await tester.pumpAndSettle();
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('ana'), findsNothing);
    });

    testWidgets('se actualiza al emitir un nuevo perfil por el stream', (
      tester,
    ) async {
      final home = HomeDataHarness(profiles: {'u': _ana});
      await _pump(tester, home);
      home.profileRepository.emit(
        'u',
        const ProfileAvailable(
          UserProfile(firstName: 'Luisa', lastName: 'Gómez'),
          isFromCache: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Luisa Gómez'), findsOneWidget);
      expect(find.text('LG'), findsOneWidget);
      expect(find.text('Ana Pérez'), findsNothing);
    });

    testWidgets('perfil inexistente o inválido conserva el encabezado actual', (
      tester,
    ) async {
      final home = HomeDataHarness(profiles: {'u': const ProfileMissing()});
      await _pump(tester, home);
      expect(find.text('ana'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);

      home.profileRepository.emit('u', const ProfileInvalid());
      await tester.pumpAndSettle();
      expect(find.text('ana'), findsOneWidget);
    });

    testWidgets('error de lectura no bloquea Home ni cierra la sesión', (
      tester,
    ) async {
      final auth = FakeAuthRepository(initialUser: _user);
      final home = HomeDataHarness(
        accounts: {
          'u': AccountsSnapshot(
            accounts: [fakeAccount('a', name: 'Cuenta Uno')],
          ),
        },
      );
      await _pump(tester, home, auth: auth);
      home.profileRepository.emitError('u');
      await tester.pumpAndSettle();

      expect(find.text('ana'), findsOneWidget);
      expect(find.text('Cuenta Uno'), findsOneWidget);
      expect(find.text('No pudimos cargar tus cuentas.'), findsNothing);
      expect(auth.signOutCalls, 0);
    });

    testWidgets(
      'fallo al cargar la foto muestra iniciales y conserva el nombre',
      (tester) async {
        await _pump(tester, HomeDataHarness(profiles: {'u': _badPhoto}));
        await tester.pumpAndSettle();
        expect(find.text('Ana Pérez'), findsOneWidget);
        expect(find.text('AP'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('nombres largos en pantalla pequeña no desbordan', (
      tester,
    ) async {
      const long = ProfileAvailable(
        UserProfile(
          firstName: 'María Guadalupe Fernanda del Carmen',
          lastName: 'Hernández de la Concepción Rodríguez Villalobos',
        ),
      );
      await _pump(
        tester,
        HomeDataHarness(profiles: {'u': long}),
        size: const Size(320, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final logout = find.widgetWithIcon(IconButton, Icons.logout);
      expect(logout, findsOneWidget);
      expect(tester.getRect(logout).right, lessThanOrEqualTo(320));
    });

    testWidgets('el logout conserva su flujo con perfil cargado', (
      tester,
    ) async {
      final auth = FakeAuthRepository(initialUser: _user);
      await _pump(tester, HomeDataHarness(profiles: {'u': _ana}), auth: auth);
      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 1);
    });
  });

  group('Sesión y suscripciones', () {
    testWidgets(
      'una sola suscripción al perfil y se cancela al cerrar sesión',
      (tester) async {
        final home = HomeDataHarness(profiles: {'u': _ana});
        await _pump(tester, home);
        expect(home.profileRepository.watched, ['u']);
        expect(home.accountRepository.watched, ['u']);
        expect(home.transactionRepository.watched, ['u']);

        await tester.tap(find.byTooltip('Cerrar sesión'));
        await tester.pumpAndSettle();
        expect(home.profileRepository.cancelled, 1);
        expect(home.accountRepository.cancelled, 1);
        expect(home.transactionRepository.cancelled, 1);
        expect(find.text('Ana Pérez'), findsNothing);
      },
    );

    testWidgets('cambiar de usuario no muestra la identidad anterior', (
      tester,
    ) async {
      final home = HomeDataHarness(profiles: {'u': _ana});
      await _pump(tester, home);
      expect(find.text('Ana Pérez'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pumpAndSettle();
      await fillAndSubmit(tester, email: 'otra@example.com', password: 'x');
      await tester.pumpAndSettle();

      expect(find.text('otra'), findsOneWidget);
      expect(find.text('Ana Pérez'), findsNothing);
      expect(find.text('AP'), findsNothing);
      expect(home.profileRepository.watched, ['u', 'uid']);
    });

    testWidgets('sin lecturas mientras el acceso está en validación', (
      tester,
    ) async {
      final gate = Completer<void>();
      final home = HomeDataHarness();
      final device = DeviceHarness(decorateGuard: (_) => _Guard(gate: gate));
      await pumpApp(tester, FakeAuthRepository(), device: device, home: home);

      await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(home.profileRepository.watched, isEmpty);
      expect(home.accountRepository.watched, isEmpty);
      expect(home.transactionRepository.watched, isEmpty);

      gate.complete();
      await tester.pumpAndSettle();
      expect(home.profileRepository.watched, ['uid']);
      expect(home.accountRepository.watched, ['uid']);
      expect(home.transactionRepository.watched, ['uid']);
    });

    testWidgets('sin lecturas cuando el acceso es rechazado', (tester) async {
      final home = HomeDataHarness();
      final device = DeviceHarness(
        decorateGuard: (_) => _Guard(allowed: false),
      );
      await pumpApp(tester, FakeAuthRepository(), device: device, home: home);

      await fillAndSubmit(tester, email: 'a@b.co', password: 'x');
      await tester.pumpAndSettle();
      expect(home.profileRepository.watched, isEmpty);
      expect(home.accountRepository.watched, isEmpty);
      expect(home.transactionRepository.watched, isEmpty);
    });
  });
}
