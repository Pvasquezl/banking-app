import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/network/firestore_snapshot.dart';

/// Escucha el documento `users/{uid}` (solo lectura).
class UserProfileDataSource {
  UserProfileDataSource(this._watch);

  factory UserProfileDataSource.firebase([FirebaseFirestore? firestore]) {
    final db = firestore ?? FirebaseFirestore.instance;
    return UserProfileDataSource(
      (uid) => db
          .collection('users')
          .doc(uid)
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) => snapshot.toRaw()),
    );
  }

  final Stream<RawDocumentSnapshot> Function(String uid) _watch;

  Stream<RawDocumentSnapshot> watch(String uid) => _watch(uid);
}
