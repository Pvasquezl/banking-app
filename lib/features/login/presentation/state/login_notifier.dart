import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/sign_in_access_provider.dart';
import '../../domain/use_cases/sign_in_with_email.dart';
import 'auth_providers.dart';
import 'login_state.dart';

final loginNotifierProvider =
    NotifierProvider.autoDispose<LoginNotifier, LoginState>(LoginNotifier.new);

class LoginNotifier extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  /// Valida y envía las credenciales; ignora la llamada si ya hay una en curso.
  ///
  /// Mientras el guard decide, la sesión recién abierta permanece oculta y el
  /// usuario sigue en Login (ver [accessibleSessionProvider]).
  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    state = const LoginState(isLoading: true);

    final access = ref.read(signInAccessProvider.notifier);
    final signIn = ref.read(signInWithEmailProvider);
    access.begin();
    String? deniedUid;
    final SignInResult result;
    try {
      result = await signIn(email: email, password: password);
      // Se oculta siempre: tras cerrar la sesión, Firebase publica el cambio
      // de forma asíncrona y la cuenta rechazada seguiría visible un instante.
      if (result case SignInBlockedByPendingUnlink(:final uid)) {
        deniedUid = uid;
      }
    } finally {
      // Siempre se libera: una espera infinita dejaría la app sin acceso.
      access.end(deniedUid: deniedUid);
    }
    if (!ref.mounted) return;

    state = switch (result) {
      // La navegación la dispara el cambio de sesión.
      SignInSuccess() => const LoginState(),
      SignInInvalidInput(:final emailError, :final passwordError) => LoginState(
        emailError: emailError,
        passwordError: passwordError,
      ),
      SignInFailed(:final failure) => LoginState(failure: failure),
      SignInBlockedByPendingUnlink() => const LoginState(
        blockedByPendingUnlink: true,
      ),
    };
  }
}
