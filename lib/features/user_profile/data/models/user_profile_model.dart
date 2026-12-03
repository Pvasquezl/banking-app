import '../../../../core/network/firestore_snapshot.dart';
import '../../domain/entities/user_profile.dart';

/// Convierte la lectura de `users/{uid}` en un [UserProfileSnapshot].
///
/// [storageBucket] es el bucket configurado del proyecto; sin él ninguna foto se acepta.
UserProfileSnapshot profileFromSnapshot(
  RawDocumentSnapshot raw, {
  required String? storageBucket,
}) {
  final doc = raw.document;
  if (doc == null) return ProfileMissing(isFromCache: raw.isFromCache);

  final data = doc.data;
  final firstName = _text(data['firstName']);
  final lastName = _text(data['lastName']);
  if (firstName == null ||
      lastName == null ||
      data['createdAt'] is! DateTime ||
      data['updatedAt'] is! DateTime) {
    return ProfileInvalid(isFromCache: raw.isFromCache);
  }

  return ProfileAvailable(
    UserProfile(
      firstName: firstName,
      lastName: lastName,
      photoUrl: validPhotoUrl(data['photoUrl'], storageBucket: storageBucket),
    ),
    isFromCache: raw.isFromCache,
  );
}

/// Acepta solo URLs de descarga HTTPS de Firebase Storage del [storageBucket] del proyecto.
String? validPhotoUrl(Object? value, {required String? storageBucket}) {
  final bucket = storageBucket?.replaceFirst('gs://', '').trim();
  if (value is! String || bucket == null || bucket.isEmpty) return null;
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host != 'firebasestorage.googleapis.com' ||
      uri.userInfo.isNotEmpty ||
      (uri.hasPort && uri.port != 443)) {
    return null;
  }
  final segments = uri.pathSegments;
  if (segments.length < 5 ||
      segments[0] != 'v0' ||
      segments[1] != 'b' ||
      segments[2] != bucket ||
      segments[3] != 'o' ||
      segments[4].isEmpty) {
    return null;
  }
  return uri.toString();
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
