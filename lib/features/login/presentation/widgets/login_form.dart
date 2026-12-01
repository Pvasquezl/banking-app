import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/use_cases/sign_in_with_email.dart';
import '../state/login_notifier.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    ref
        .read(loginNotifierProvider.notifier)
        .submit(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginNotifierProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _emailController,
            enabled: !state.isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            decoration: InputDecoration(
              labelText: l10n.loginEmailLabel,
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: _emailMessage(l10n, state.emailError),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            focusNode: _passwordFocus,
            enabled: !state.isLoading,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.loginPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: _passwordMessage(l10n, state.passwordError),
              suffixIcon: IconButton(
                tooltip: _obscure
                    ? l10n.loginShowPassword
                    : l10n.loginHidePassword,
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          if (state.failure != null || state.blockedByPendingUnlink) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                state.blockedByPendingUnlink
                    ? l10n.loginBlockedPendingUnlink
                    : _failureMessage(l10n, state.failure!),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: state.isLoading ? null : _submit,
            child: state.isLoading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: l10n.commonLoading,
                    ),
                  )
                : Text(l10n.loginSubmit),
          ),
          const SizedBox(height: 8),
          // La recuperación de contraseña está fuera del alcance de esta historia.
          TextButton(onPressed: null, child: Text(l10n.loginForgotPassword)),
        ],
      ),
    );
  }
}

String? _emailMessage(AppLocalizations l10n, LoginFieldError? error) =>
    switch (error) {
      null => null,
      LoginFieldError.empty => l10n.loginEmailRequired,
      LoginFieldError.invalidFormat => l10n.loginEmailInvalid,
    };

String? _passwordMessage(AppLocalizations l10n, LoginFieldError? error) =>
    error == null ? null : l10n.loginPasswordRequired;

String _failureMessage(AppLocalizations l10n, AuthFailure failure) =>
    switch (failure) {
      InvalidCredentialsFailure() => l10n.loginInvalidCredentials,
      NetworkFailure() => l10n.loginNetworkError,
      UserDisabledFailure() => l10n.loginUserDisabled,
      TooManyRequestsFailure() => l10n.loginTooManyRequests,
      UnknownAuthFailure() => l10n.loginUnknownError,
    };
