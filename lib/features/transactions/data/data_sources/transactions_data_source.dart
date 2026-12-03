import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/network/firestore_snapshot.dart';
import '../../domain/repositories/transaction_repository.dart';

/// Escucha `users/{uid}/transactions`: una sola consulta por usuario, más recientes primero.
class TransactionsDataSource {
  TransactionsDataSource(this._watch);

  factory TransactionsDataSource.firebase([FirebaseFirestore? firestore]) {
    final db = firestore ?? FirebaseFirestore.instance;
    return TransactionsDataSource(
      (uid) => db
          .collection('users')
          .doc(uid)
          .collection('transactions')
          .orderBy('createdAt', descending: true)
          .limit(recentTransactionsLimit)
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) => snapshot.toRaw()),
    );
  }

  final Stream<RawSnapshot> Function(String uid) _watch;

  Stream<RawSnapshot> watchRecent(String uid) => _watch(uid);
}
