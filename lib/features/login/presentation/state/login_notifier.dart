import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/use_cases/sign_in_with_email.dart';
import 'auth_providers.dart';
import 'login_state.dart';

final loginNotifierProvider =
    NotifierProvider.autoDispose<LoginNotifier, LoginState>(LoginNotifier.new);

class LoginNotifier extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  /// Valida y envía las credenciales; ignora la llamada si ya hay una en curso.
  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    state = const LoginState(isLoading: true);

    final result = await ref
        .read(signInWithEmailProvider)
        .call(email: email, password: password);
    if (!ref.mounted) return;

    state = switch (result) {
      // La navegación la dispara el cambio de sesión.
      SignInSuccess() => const LoginState(),
      SignInInvalidInput(:final emailError, :final passwordError) => LoginState(
        emailError: emailError,
        passwordError: passwordError,
      ),
      SignInFailed(:final failure) => LoginState(failure: failure),
    };
  }
}
