import '../../domain/entities/auth_failure.dart';
import '../../domain/use_cases/sign_in_with_email.dart';

/// Estado inmutable de la pantalla de login.
class LoginState {
  const LoginState({
    this.isLoading = false,
    this.emailError,
    this.passwordError,
    this.failure,
  });

  final bool isLoading;
  final LoginFieldError? emailError;
  final LoginFieldError? passwordError;
  final AuthFailure? failure;
}
