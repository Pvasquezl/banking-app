import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/login/data/data_sources/firebase_auth_data_source.dart';
import 'features/login/data/repositories/auth_repository_impl.dart';
import 'features/login/presentation/state/auth_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          AuthRepositoryImpl(FirebaseAuthDataSource(FirebaseAuth.instance)),
        ),
      ],
      child: const BankingApp(),
    ),
  );
}
