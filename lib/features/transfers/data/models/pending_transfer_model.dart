import 'dart:convert';

import '../../domain/entities/pending_transfer.dart';

/// Serializa la operación pendiente; incluye el [uid] para verificar el
/// aislamiento al leer. No contiene tokens ni datos adicionales.
String encodePendingTransfer(String uid, PendingTransfer transfer) =>
    jsonEncode({
      'uid': uid,
      'requestId': transfer.requestId,
      'sourceAccountId': transfer.sourceAccountId,
      'destinationAccountNumber': transfer.destinationAccountNumber,
      'amountCents': transfer.amountCents,
      'description': transfer.description,
      'requiresReview': transfer.requiresReview,
    });

/// `null` si el registro está dañado o pertenece a otro UID.
PendingTransfer? decodePendingTransfer(String uid, String raw) {
  try {
    final data = jsonDecode(raw);
    if (data is! Map || data['uid'] != uid) return null;
    final requestId = data['requestId'];
    final source = data['sourceAccountId'];
    final destination = data['destinationAccountNumber'];
    final cents = data['amountCents'];
    final description = data['description'];
    if (requestId is! String ||
        requestId.isEmpty ||
        source is! String ||
        destination is! String ||
        cents is! int ||
        description is! String) {
      return null;
    }
    return PendingTransfer(
      requestId: requestId,
      sourceAccountId: source,
      destinationAccountNumber: destination,
      amountCents: cents,
      description: description,
      requiresReview: data['requiresReview'] == true,
    );
  } on FormatException {
    return null;
  }
}
