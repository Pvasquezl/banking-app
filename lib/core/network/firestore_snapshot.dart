import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento de Firestore sin tipos del SDK (los `Timestamp` pasan a `DateTime`).
class RawDocument {
  const RawDocument(this.id, this.data);

  final String id;
  final Map<String, Object?> data;
}

/// Resultado de una consulta sin tipos del SDK.
class RawSnapshot {
  const RawSnapshot(this.documents, {required this.isFromCache});

  final List<RawDocument> documents;
  final bool isFromCache;
}

extension QuerySnapshotMapper on QuerySnapshot<Map<String, dynamic>> {
  RawSnapshot toRaw() => RawSnapshot([
    for (final doc in docs)
      RawDocument(doc.id, {
        for (final entry in doc.data().entries)
          entry.key: entry.value is Timestamp
              ? (entry.value as Timestamp).toDate()
              : entry.value,
      }),
  ], isFromCache: metadata.isFromCache);
}
