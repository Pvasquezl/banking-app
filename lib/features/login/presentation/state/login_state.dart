import '../../domain/entities/auth_failure.dart';
import '../../domain/use_cases/sign_in_with_email.dart';

/// Estado inmutable de la pantalla de login.
class LoginState {
  const LoginState({
    this.isLoading = false,
    this.emailError,
    this.passwordError,
    this.failure,
    this.blockedByPendingUnlink = false,
  });

  final bool isLoading;
  final LoginFieldError? emailError;
  final LoginFieldError? passwordError;
  final AuthFailure? failure;

  /// Otra cuenta tiene una desvinculación pendiente en esta instalación.
  final bool blockedByPendingUnlink;
}
