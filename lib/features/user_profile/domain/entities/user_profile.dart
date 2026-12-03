/// Datos de identidad del usuario autenticado (`users/{uid}`).
class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    this.photoUrl,
  });

  final String firstName;
  final String lastName;

  /// URL de la fotografía ya validada por Data; `null` si no hay una utilizable.
  final String? photoUrl;

  /// Nombre y apellidos tal como se almacenaron, con espacios normalizados.
  String get fullName =>
      '${_collapse(firstName)} ${_collapse(lastName)}'.trim();

  /// Inicial del primer nombre y del primer apellido, en mayúscula.
  String get initials => _initialOf(firstName) + _initialOf(lastName);

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.firstName == firstName &&
      other.lastName == lastName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(firstName, lastName, photoUrl);
}

String _collapse(String value) => value.trim().split(RegExp(r'\s+')).join(' ');

String _initialOf(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  return String.fromCharCode(trimmed.runes.first).toUpperCase();
}

/// Resultado de leer el perfil; los metadatos de caché se conservan.
sealed class UserProfileSnapshot {
  const UserProfileSnapshot({this.isFromCache = false});

  /// Los datos proceden de la caché local y pueden no estar sincronizados.
  final bool isFromCache;
}

final class ProfileAvailable extends UserProfileSnapshot {
  const ProfileAvailable(this.profile, {super.isFromCache});

  final UserProfile profile;
}

/// El documento no existe.
final class ProfileMissing extends UserProfileSnapshot {
  const ProfileMissing({super.isFromCache});
}

/// El documento existe pero incumple el contrato (campos requeridos).
final class ProfileInvalid extends UserProfileSnapshot {
  const ProfileInvalid({super.isFromCache});
}
