import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'features/device_management/presentation/state/device_providers.dart';
import 'features/notifications/presentation/state/notifications_providers.dart';
import 'l10n/generated/app_localizations.dart';

/// Idioma usado cuando el del dispositivo no está soportado.
const _fallbackLocale = Locale('es');

/// Raíz de la aplicación; centraliza la configuración de localización.
class BankingApp extends ConsumerWidget {
  const BankingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mantiene vivo el coordinador, que sigue a la sesión (login y restauración).
    ref.watch(deviceSessionCoordinatorProvider);
    // Mantiene vivo el único listener de notificaciones en primer plano.
    ref.watch(foregroundNotificationServiceProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      routerConfig: ref.watch(routerProvider),
      // `delegates` incluye también los de Widgets y Cupertino.
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Sigue el idioma del dispositivo; si no está soportado, español.
      localeResolutionCallback: (locale, supportedLocales) {
        for (final supported in supportedLocales) {
          if (supported.languageCode == locale?.languageCode) return supported;
        }
        return _fallbackLocale;
      },
    );
  }
}
