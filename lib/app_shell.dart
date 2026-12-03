import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';

/// Contenedor de las pestañas Inicio, Asistente y Perfil.
///
/// Atrás desde Asistente o Perfil vuelve a Inicio; desde Inicio sigue el
/// comportamiento del sistema.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = navigationShell.currentIndex;
    // Con el teclado abierto la barra se oculta para no restar espacio útil.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: keyboardOpen
            ? null
            : NavigationBar(
                selectedIndex: index,
                onDestinationSelected: (target) => navigationShell.goBranch(
                  target,
                  initialLocation: target == index,
                ),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: l10n.navHome,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.auto_awesome_outlined),
                    selectedIcon: const Icon(Icons.auto_awesome),
                    label: l10n.navAssistant,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: l10n.navProfile,
                  ),
                ],
              ),
      ),
    );
  }
}
