import 'package:banking_app/core/network/firestore_snapshot.dart';
import 'package:banking_app/features/user_profile/data/data_sources/user_profile_data_source.dart';
import 'package:banking_app/features/user_profile/data/models/user_profile_model.dart';
import 'package:banking_app/features/user_profile/data/repositories/user_profile_repository_impl.dart';
import 'package:banking_app/features/user_profile/domain/entities/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

const _bucket = 'demo-bank.firebasestorage.app';
const _photo =
    'https://firebasestorage.googleapis.com/v0/b/$_bucket/o/users%2Fu%2Fme.jpg'
    '?alt=media&token=abc';

final _now = DateTime(2026, 3, 5);

RawDocumentSnapshot _doc(
  Map<String, Object?> overrides, {
  bool fromCache = false,
  List<String> remove = const [],
}) {
  final data = <String, Object?>{
    'firstName': 'Ana',
    'lastName': 'Pérez',
    'photoUrl': null,
    'createdAt': _now,
    'updatedAt': _now,
    ...overrides,
  };
  for (final key in remove) {
    data.remove(key);
  }
  return RawDocumentSnapshot(RawDocument('u', data), isFromCache: fromCache);
}

UserProfileSnapshot _parse(
  RawDocumentSnapshot raw, {
  String? bucket = _bucket,
}) => profileFromSnapshot(raw, storageBucket: bucket);

void main() {
  group('UserProfile', () {
    test('fullName normaliza espacios y conserva el texto', () {
      const profile = UserProfile(
        firstName: '  María   José ',
        lastName: ' de la  Cruz ',
      );
      expect(profile.fullName, 'María José de la Cruz');
    });

    test('initials: primera letra del nombre y del apellido en mayúscula', () {
      expect(
        const UserProfile(firstName: 'ana', lastName: 'pérez').initials,
        'AP',
      );
      expect(
        const UserProfile(firstName: 'Álvaro', lastName: 'Ñuñez').initials,
        'ÁÑ',
      );
      expect(
        const UserProfile(firstName: ' ', lastName: 'Gómez').initials,
        'G',
      );
      expect(const UserProfile(firstName: '', lastName: '').initials, '');
    });
  });

  group('profileFromSnapshot', () {
    test('perfil válido', () {
      final result = _parse(_doc({}));
      expect(result, isA<ProfileAvailable>());
      final profile = (result as ProfileAvailable).profile;
      expect(profile.firstName, 'Ana');
      expect(profile.lastName, 'Pérez');
      expect(profile.photoUrl, isNull);
      expect(result.isFromCache, isFalse);
    });

    test('recorta nombres y conserva la marca de caché', () {
      final result = _parse(
        _doc({'firstName': '  Ana ', 'lastName': ' Pérez  '}, fromCache: true),
      );
      expect(result.isFromCache, isTrue);
      expect((result as ProfileAvailable).profile.fullName, 'Ana Pérez');
    });

    test('documento inexistente', () {
      final result = _parse(const RawDocumentSnapshot(null, isFromCache: true));
      expect(result, isA<ProfileMissing>());
      expect(result.isFromCache, isTrue);
    });

    test('campos requeridos inválidos', () {
      final invalid = <RawDocumentSnapshot>[
        _doc({}, remove: ['firstName']),
        _doc({}, remove: ['lastName']),
        _doc({'firstName': '   '}),
        _doc({'lastName': ''}),
        _doc({'firstName': 42}),
        _doc({'lastName': null}),
      ];
      for (final raw in invalid) {
        expect(_parse(raw), isA<ProfileInvalid>());
      }
    });

    test('createdAt y updatedAt son obligatorios y deben ser fechas', () {
      expect(_parse(_doc({}, remove: ['createdAt'])), isA<ProfileInvalid>());
      expect(_parse(_doc({}, remove: ['updatedAt'])), isA<ProfileInvalid>());
      expect(_parse(_doc({'createdAt': 'ayer'})), isA<ProfileInvalid>());
      expect(_parse(_doc({'updatedAt': 1})), isA<ProfileInvalid>());
    });

    test('la fotografía es opcional y se acepta si es del bucket', () {
      expect(
        (_parse(
          _doc({}, remove: ['photoUrl']),
        ) as ProfileAvailable).profile.photoUrl,
        isNull,
      );
      final withPhoto = _parse(_doc({'photoUrl': _photo})) as ProfileAvailable;
      expect(withPhoto.profile.photoUrl, _photo);
    });

    test('una fotografía inválida no invalida el nombre', () {
      final result = _parse(_doc({'photoUrl': 'http://evil.test/x.jpg'}));
      expect(result, isA<ProfileAvailable>());
      final profile = (result as ProfileAvailable).profile;
      expect(profile.fullName, 'Ana Pérez');
      expect(profile.photoUrl, isNull);
    });
  });

  group('validPhotoUrl', () {
    String? check(Object? value, {String? bucket = _bucket}) =>
        validPhotoUrl(value, storageBucket: bucket);

    test('rechaza URLs que no son de descarga del bucket autorizado', () {
      final rejected = <Object?>[
        null,
        42,
        '',
        'no es una url',
        'http://firebasestorage.googleapis.com/v0/b/$_bucket/o/a.jpg',
        'https://example.com/v0/b/$_bucket/o/a.jpg',
        'https://firebasestorage.googleapis.com/v0/b/otro-bucket/o/a.jpg',
        'https://firebasestorage.googleapis.com/v0/b/$_bucket/o/',
        'https://firebasestorage.googleapis.com/v0/b/$_bucket',
        'https://firebasestorage.googleapis.com.evil.test/v0/b/$_bucket/o/a.jpg',
        'https://user@firebasestorage.googleapis.com/v0/b/$_bucket/o/a.jpg',
        'https://firebasestorage.googleapis.com:8443/v0/b/$_bucket/o/a.jpg',
        'https://storage.googleapis.com/$_bucket/a.jpg',
      ];
      for (final value in rejected) {
        expect(check(value), isNull, reason: '$value');
      }
    });

    test('sin bucket configurado no se acepta ninguna fotografía', () {
      expect(check(_photo, bucket: null), isNull);
      expect(check(_photo, bucket: ''), isNull);
    });

    test('acepta el bucket con prefijo gs://', () {
      expect(check(_photo, bucket: 'gs://$_bucket'), _photo);
    });
  });

  group('UserProfileRepositoryImpl', () {
    test('mapea los snapshots del data source y propaga errores', () async {
      final source = UserProfileDataSource(
        (uid) => Stream<RawDocumentSnapshot>.fromIterable([
          _doc({'firstName': uid}),
          const RawDocumentSnapshot(null, isFromCache: false),
        ]).concatWithError(),
      );
      final repository = UserProfileRepositoryImpl(source, _bucket);
      final events = <Object>[];
      await repository
          .watchProfile('Ana')
          .handleError(events.add)
          .forEach(events.add);
      expect(events[0], isA<ProfileAvailable>());
      expect(events[1], isA<ProfileMissing>());
      expect(events[2], isA<StateError>());
    });
  });
}

extension on Stream<RawDocumentSnapshot> {
  Stream<RawDocumentSnapshot> concatWithError() async* {
    yield* this;
    throw StateError('fallo simulado');
  }
}
