import 'dart:async';

import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/device_management/data/data_sources/string_key_value_store.dart';
import 'package:banking_app/features/transfers/domain/entities/beneficiary.dart';
import 'package:banking_app/features/transfers/domain/entities/pending_transfer.dart';
import 'package:banking_app/features/transfers/domain/entities/transfer_result.dart';
import 'package:banking_app/features/transfers/domain/repositories/pending_transfer_store.dart';
import 'package:banking_app/features/transfers/domain/repositories/transfer_repository.dart';

Beneficiary fakeBeneficiary({
  String number = '2000000001',
  String masked = '****0001',
  String holder = 'Carlos Pérez',
  AccountType type = AccountType.monetary,
  String currency = 'GTQ',
  DateTime? createdAt,
}) => Beneficiary(
  accountNumber: number,
  accountNumberMasked: masked,
  holderName: holder,
  accountType: type,
  currency: currency,
  createdAt: createdAt,
);

PendingTransfer fakePending({
  String requestId = 'req-1',
  int cents = 1050,
  bool requiresReview = false,
}) => PendingTransfer(
  requestId: requestId,
  sourceAccountId: 'chk',
  destinationAccountNumber: '2000000001',
  amountCents: cents,
  description: 'Pago',
  requiresReview: requiresReview,
);

/// Repositorio fake: registra las llamadas y permite retener las respuestas.
class FakeTransferRepository implements TransferRepository {
  FakeTransferRepository({this.beneficiaries = const []});

  List<Beneficiary> beneficiaries;
  final sent = <PendingTransfer>[];
  final addCalls = <String>[];
  var cancelled = 0;
  TransferResult transferResult = const TransferCompleted('t-1');
  AddBeneficiaryResult? addResult;

  /// Si no es `null`, las respuestas esperan a que se complete.
  Completer<void>? transferGate;
  Completer<void>? addGate;
  final _controllers = <StreamController<List<Beneficiary>>>[];

  @override
  Stream<List<Beneficiary>> watchBeneficiaries(String uid) {
    final controller = StreamController<List<Beneficiary>>(
      onCancel: () => cancelled++,
    )..add(beneficiaries);
    _controllers.add(controller);
    return controller.stream;
  }

  void emitBeneficiaries(List<Beneficiary> list) {
    beneficiaries = list;
    for (final c in _controllers) {
      if (c.hasListener) c.add(list);
    }
  }

  @override
  Future<AddBeneficiaryResult> addBeneficiary(String accountNumber) async {
    addCalls.add(accountNumber);
    await addGate?.future;
    return addResult ??
        BeneficiaryAdded(fakeBeneficiary(number: accountNumber));
  }

  @override
  Future<TransferResult> createTransfer(PendingTransfer transfer) async {
    sent.add(transfer);
    await transferGate?.future;
    return transferResult;
  }
}

/// Almacén fake en memoria con fallos configurables.
class FakePendingTransferStore implements PendingTransferStore {
  final records = <String, PendingTransfer>{};
  var failWrite = false;
  var failClear = false;
  var failRead = false;
  final writes = <PendingTransfer>[];

  @override
  Future<PendingTransfer?> read(String uid) async {
    if (failRead) throw StateError('lectura');
    return records[uid];
  }

  @override
  Future<void> write(String uid, PendingTransfer transfer) async {
    if (failWrite) throw StateError('escritura');
    writes.add(transfer);
    records[uid] = transfer;
  }

  @override
  Future<void> clear(String uid) async {
    if (failClear) throw StateError('limpieza');
    records.remove(uid);
  }
}

class MemoryKeyValueStore implements StringKeyValueStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
