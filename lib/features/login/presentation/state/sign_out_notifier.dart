import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_session_provider.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/use_cases/sign_out.dart';
import 'auth_providers.dart';

/// Estado inmutable del cierre de sesión.
class SignOutState {
  const SignOutState({
    this.isLoading = false,
    this.failure,
    this.preconditionConfirmed = false,
    this.blockedByPrecondition = false,
  });

  final bool isLoading;
  final AuthFailure? failure;

  /// El cierre de Auth falló aunque el paso previo ya estaba confirmado.
  final bool preconditionConfirmed;

  /// El paso previo no se confirmó; la sesión sigue abierta.
  final bool blockedByPrecondition;
}

final signOutNotifierProvider =
    NotifierProvider.autoDispose<SignOutNotifier, SignOutState>(
      SignOutNotifier.new,
    );

class SignOutNotifier extends Notifier<SignOutState> {
  @override
  SignOutState build() => const SignOutState();

  /// Cierra la sesión; ignora la llamada si ya hay una en curso.
  /// La redirección a Login ocurre por el cambio real de sesión, no aquí.
  Future<void> submit() async {
    if (state.isLoading) return;
    state = const SignOutState(isLoading: true);

    final uid = ref.read(authSessionProvider).value?.uid;
    final result = await ref.read(signOutProvider).call(uid: uid);
    if (!ref.mounted) return;

    state = switch (result) {
      SignOutSuccess() => const SignOutState(),
      SignOutFailed(:final failure, :final preconditionConfirmed) =>
        SignOutState(
          failure: failure,
          preconditionConfirmed: preconditionConfirmed,
        ),
      SignOutBlockedByPrecondition() => const SignOutState(
        blockedByPrecondition: true,
      ),
    };
  }
}
