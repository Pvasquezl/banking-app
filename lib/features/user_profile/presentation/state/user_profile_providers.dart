import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../../../core/auth/accessible_user_provider.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';

/// Se sobrescribe en la raíz de composición (`main.dart`) con la implementación real.
final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) =>
      throw UnimplementedError('userProfileRepositoryProvider no inicializado'),
);

List<Override> userProfileOverrides(UserProfileRepository repository) => [
  userProfileRepositoryProvider.overrideWithValue(repository),
];

/// Perfil del usuario [uid]. Al estar indexado por UID, un cambio de sesión nunca
/// reutiliza datos de la anterior; sin oyentes la suscripción se cancela.
final userProfileProvider = StreamProvider.autoDispose
    .family<UserProfileSnapshot, String>(
      (ref, uid) => ref.watch(userProfileRepositoryProvider).watchProfile(uid),
      retry: (_, _) => null,
    );

/// Perfil de la sesión accesible, compartiendo una sola suscripción; `null` sin sesión.
final currentUserProfileProvider =
    Provider.autoDispose<AsyncValue<UserProfileSnapshot>?>((ref) {
      final uid = ref.watch(accessibleUidProvider);
      return uid == null ? null : ref.watch(userProfileProvider(uid));
    });
