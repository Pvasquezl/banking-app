import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'core/auth/sign_in_access_provider.dart';
import 'features/financial_assistant/presentation/views/financial_assistant_view.dart';
import 'features/home/presentation/views/home_view.dart';
import 'features/user_profile/presentation/views/profile_view.dart';
import 'features/login/presentation/views/login_view.dart';
import 'features/transfers/presentation/views/transfer_view.dart';
import 'l10n/generated/app_localizations.dart';

const _splashPath = '/splash';
const _loginPath = '/login';
const _homePath = '/home';
const _assistantPath = '/assistant';
const _profilePath = '/profile';
const _allowedPaths = {
  _homePath,
  _assistantPath,
  _profilePath,
  transfersRoutePath,
};

/// Router único; redirige según la sesión de autenticación.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(accessibleSessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: _splashPath,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(accessibleSessionProvider);
      final location = state.matchedLocation;

      if (session.isLoading && !session.hasValue) return _splashPath;
      final isLoggedIn = session.value != null;
      if (!isLoggedIn) return location == _loginPath ? null : _loginPath;
      return _allowedPaths.contains(location) ? null : _homePath;
    },
    routes: [
      GoRoute(
        path: _splashPath,
        builder: (context, _) => Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              semanticsLabel: AppLocalizations.of(context).sessionRestoring,
            ),
          ),
        ),
      ),
      GoRoute(path: _loginPath, builder: (_, _) => const LoginView()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: _homePath, builder: (_, _) => const HomeView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: _assistantPath,
                builder: (_, _) => const FinancialAssistantView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: _profilePath,
                builder: (_, _) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: transfersRoutePath,
        builder: (_, _) => const TransferView(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
