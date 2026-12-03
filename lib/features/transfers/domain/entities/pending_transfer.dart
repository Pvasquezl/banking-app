/// Operación confirmada por el usuario. Su [requestId] y su contenido son
/// inmutables: cualquier reintento reutiliza exactamente los mismos valores.
class PendingTransfer {
  const PendingTransfer({
    required this.requestId,
    required this.sourceAccountId,
    required this.destinationAccountNumber,
    required this.amountCents,
    required this.description,
    this.requiresReview = false,
  });

  final String requestId;
  final String sourceAccountId;
  final String destinationAccountNumber;

  /// Monto en centavos enteros (sin redondeos de punto flotante).
  final int amountCents;
  final String description;

  /// El servidor reportó un conflicto de `requestId`: no se reintenta ni se
  /// descarta; requiere revisión.
  final bool requiresReview;

  PendingTransfer markForReview() => PendingTransfer(
    requestId: requestId,
    sourceAccountId: sourceAccountId,
    destinationAccountNumber: destinationAccountNumber,
    amountCents: amountCents,
    description: description,
    requiresReview: true,
  );
}
