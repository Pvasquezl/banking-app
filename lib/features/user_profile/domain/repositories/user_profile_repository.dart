import '../entities/user_profile.dart';

abstract interface class UserProfileRepository {
  /// Perfil de [uid]; emite ante cada cambio. Los fallos de lectura llegan como error del flujo.
  Stream<UserProfileSnapshot> watchProfile(String uid);
}
