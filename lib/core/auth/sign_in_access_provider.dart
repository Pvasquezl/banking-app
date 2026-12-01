import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_session_provider.dart';
import 'entities/auth_user.dart';

/// Estado de la validación de acceso de un inicio de sesión recién hecho.
class SignInAccessState {
  const SignInAccessState({this.isValidating = false, this.deniedUid});

  /// Hay un inicio de sesión en curso; su cuenta aún no puede usar la app.
  final bool isValidating;

  /// Cuenta que el guard rechazó y cuya sesión no pudo cerrarse todavía.
  final String? deniedUid;
}

final signInAccessProvider =
    NotifierProvider<SignInAccessNotifier, SignInAccessState>(
      SignInAccessNotifier.new,
    );

class SignInAccessNotifier extends Notifier<SignInAccessState> {
  @override
  SignInAccessState build() => const SignInAccessState();

  /// Debe llamarse antes de autenticar: Firebase publica la sesión en cuanto
  /// el login termina, antes de que el guard responda.
  void begin() => state = const SignInAccessState(isValidating: true);

  /// Termina la validación. [deniedUid] solo se informa si la sesión rechazada
  /// sigue abierta (el cierre falló), para que no se exponga contenido.
  void end({String? deniedUid}) =>
      state = SignInAccessState(deniedUid: deniedUid);
}

/// Sesión utilizable por la app, derivada de [authSessionProvider].
///
/// No es una segunda fuente de verdad: oculta (`null`) la sesión mientras su
/// validación está en curso o si fue rechazada, de modo que ninguna pantalla
/// protegida ni operación de dispositivo la vea antes de tiempo. Una sesión
/// restaurada no pasa por la validación y se expone tal cual.
final accessibleSessionProvider = Provider<AsyncValue<AuthUser?>>((ref) {
  final session = ref.watch(authSessionProvider);
  final access = ref.watch(signInAccessProvider);
  final user = session.value;
  if (user == null) return session;
  if (access.isValidating || access.deniedUid == user.uid) {
    return const AsyncData(null);
  }
  return session;
});
