import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/network/firestore_snapshot.dart';

/// Escucha `users/{uid}/accounts` (solo cuentas activas, por `sortOrder`).
///
/// Requiere el índice compuesto `status ASC, sortOrder ASC` de la colección `accounts`.
class AccountsDataSource {
  AccountsDataSource(this._watch);

  factory AccountsDataSource.firebase([FirebaseFirestore? firestore]) {
    final db = firestore ?? FirebaseFirestore.instance;
    return AccountsDataSource(
      (uid) => db
          .collection('users')
          .doc(uid)
          .collection('accounts')
          .where('status', isEqualTo: 'active')
          .orderBy('sortOrder')
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) => snapshot.toRaw()),
    );
  }

  final Stream<RawSnapshot> Function(String uid) _watch;

  Stream<RawSnapshot> watchActive(String uid) => _watch(uid);
}
