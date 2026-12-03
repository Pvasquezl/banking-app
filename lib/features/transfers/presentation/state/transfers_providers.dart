import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:uuid/uuid.dart';

import '../../../../core/auth/accessible_user_provider.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/pending_transfer.dart';
import '../../domain/entities/transfer_result.dart';
import '../../domain/repositories/pending_transfer_store.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../../domain/use_cases/submit_transfer.dart';
import '../../domain/use_cases/transfer_eligibility.dart';

/// Se sobrescriben en la raíz de composición (`main.dart`).
final transferRepositoryProvider = Provider<TransferRepository>(
  (ref) =>
      throw UnimplementedError('transferRepositoryProvider no inicializado'),
);

final pendingTransferStoreProvider = Provider<PendingTransferStore>(
  (ref) =>
      throw UnimplementedError('pendingTransferStoreProvider no inicializado'),
);

/// Generador del `requestId`; las pruebas lo sustituyen por uno determinista.
final transferRequestIdProvider = Provider<String Function()>(
  (ref) => const Uuid().v4,
);

List<Override> transfersOverrides({
  required TransferRepository repository,
  required PendingTransferStore store,
}) => [
  transferRepositoryProvider.overrideWithValue(repository),
  pendingTransferStoreProvider.overrideWithValue(store),
];

final transferEligibilityProvider = Provider<TransferEligibility>(
  (ref) => const TransferEligibility(),
);

final submitTransferProvider = Provider<SubmitTransfer>(
  (ref) => SubmitTransfer(
    ref.watch(transferRepositoryProvider),
    ref.watch(pendingTransferStoreProvider),
    ref.watch(transferRequestIdProvider),
  ),
);

/// Beneficiarios del usuario [uid]; los reintentos son manuales.
final beneficiariesProvider = StreamProvider.autoDispose
    .family<List<Beneficiary>, String>(
      (ref, uid) =>
          ref.watch(transferRepositoryProvider).watchBeneficiaries(uid),
      retry: (_, _) => null,
    );

/// Estado de envío de las transferencias del usuario [uid].
class TransferFlowState {
  const TransferFlowState({
    this.loadingPending = true,
    this.loadFailed = false,
    this.pending,
    this.isSubmitting = false,
    this.error,
    this.notSent = false,
  });

  /// Se está leyendo el registro pendiente local.
  final bool loadingPending;

  /// No se pudo leer el registro: no se permite una nueva transferencia.
  final bool loadFailed;
  final PendingTransfer? pending;
  final bool isSubmitting;
  final TransferError? error;

  /// La operación no se envió porque no pudo guardarse el registro local.
  final bool notSent;

  /// Una nueva transferencia solo se permite sin envío, lectura ni pendiente.
  bool get canStartNew =>
      !loadingPending && !loadFailed && pending == null && !isSubmitting;

  TransferFlowState copyWith({
    bool? loadingPending,
    bool? loadFailed,
    Object? pending = _keep,
    bool? isSubmitting,
    Object? error = _keep,
    bool? notSent,
  }) => TransferFlowState(
    loadingPending: loadingPending ?? this.loadingPending,
    loadFailed: loadFailed ?? this.loadFailed,
    pending: identical(pending, _keep)
        ? this.pending
        : pending as PendingTransfer?,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    error: identical(error, _keep) ? this.error : error as TransferError?,
    notSent: notSent ?? this.notSent,
  );
}

const _keep = Object();

/// Coordina el envío para un UID concreto. Al estar indexado por UID, un cambio
/// de sesión descarta su estado y nunca aplica resultados al usuario nuevo.
class TransferFlow extends Notifier<TransferFlowState> {
  TransferFlow(this.uid);

  final String uid;

  @override
  TransferFlowState build() {
    Future.microtask(_load);
    return const TransferFlowState();
  }

  bool _isSessionCurrent() =>
      ref.mounted && ref.read(accessibleUidProvider) == uid;

  Future<void> reload() async {
    state = state.copyWith(loadingPending: true, loadFailed: false);
    await _load();
  }

  Future<void> _load() async {
    try {
      final pending = await ref.read(pendingTransferStoreProvider).read(uid);
      if (!ref.mounted) return;
      state = state.copyWith(loadingPending: false, pending: pending);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(loadingPending: false, loadFailed: true);
    }
  }

  /// Confirma y envía una transferencia nueva. Devuelve `null` si ya hay un
  /// envío o un pendiente (doble toque).
  Future<TransferSubmission?> submit({
    required String sourceAccountId,
    required String destinationAccountNumber,
    required int amountCents,
    required String description,
  }) async {
    if (!state.canStartNew) return null;
    state = state.copyWith(isSubmitting: true, error: null, notSent: false);
    final submission = await ref
        .read(submitTransferProvider)
        .start(
          uid: uid,
          sourceAccountId: sourceAccountId,
          destinationAccountNumber: destinationAccountNumber,
          amountCents: amountCents,
          description: description,
          isSessionCurrent: _isSessionCurrent,
        );
    await _apply(submission);
    return submission;
  }

  /// Reintenta el pendiente con el mismo `requestId` y payload.
  Future<TransferSubmission?> retry() async {
    final pending = state.pending;
    if (pending == null || state.isSubmitting || pending.requiresReview) {
      return null;
    }
    state = state.copyWith(isSubmitting: true, error: null, notSent: false);
    final submission = await ref
        .read(submitTransferProvider)
        .retry(uid: uid, pending: pending, isSessionCurrent: _isSessionCurrent);
    await _apply(submission);
    return submission;
  }

  Future<void> _apply(TransferSubmission submission) async {
    if (!ref.mounted) return;
    switch (submission) {
      case SubmissionNotSent():
        state = state.copyWith(isSubmitting: false, notSent: true);
      case SubmissionCompleted(:final cleanupPending):
        state = state.copyWith(isSubmitting: false, pending: null);
        if (cleanupPending) await reload();
      case SubmissionRejected(:final error, :final cleanupPending):
        state = state.copyWith(
          isSubmitting: false,
          pending: null,
          error: error,
        );
        if (cleanupPending) await reload();
      case SubmissionPending(:final pending, :final error):
        state = state.copyWith(
          isSubmitting: false,
          pending: pending,
          error: error,
        );
    }
  }

  /// Agrega un beneficiario; el resultado solo debe aplicarse si la sesión
  /// sigue siendo la misma ([isCurrent]).
  Future<AddBeneficiaryResult> addBeneficiary(String accountNumber) =>
      ref.read(transferRepositoryProvider).addBeneficiary(accountNumber);

  bool get isCurrent => _isSessionCurrent();
}

final transferFlowProvider = NotifierProvider.autoDispose
    .family<TransferFlow, TransferFlowState, String>(TransferFlow.new);
