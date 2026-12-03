import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/network/firestore_snapshot.dart';

/// Escucha `users/{uid}/beneficiaries` (solo del UID indicado).
class BeneficiariesDataSource {
  BeneficiariesDataSource(this._watch);

  factory BeneficiariesDataSource.firebase([FirebaseFirestore? firestore]) {
    final db = firestore ?? FirebaseFirestore.instance;
    return BeneficiariesDataSource(
      (uid) => db
          .collection('users')
          .doc(uid)
          .collection('beneficiaries')
          .snapshots()
          .map((snapshot) => snapshot.toRaw()),
    );
  }

  final Stream<RawSnapshot> Function(String uid) _watch;

  Stream<RawSnapshot> watch(String uid) => _watch(uid);
}
