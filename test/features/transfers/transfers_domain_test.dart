import 'package:banking_app/core/network/firestore_snapshot.dart';
import 'package:banking_app/features/accounts/data/models/account_model.dart';
import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/transactions/data/models/transaction_model.dart';
import 'package:banking_app/features/transactions/domain/use_cases/resolve_transaction_direction.dart';
import 'package:banking_app/features/transfers/data/data_sources/beneficiaries_data_source.dart';
import 'package:banking_app/features/transfers/data/data_sources/transfers_functions_data_source.dart';
import 'package:banking_app/features/transfers/data/models/beneficiary_model.dart';
import 'package:banking_app/features/transfers/data/models/pending_transfer_model.dart';
import 'package:banking_app/features/transfers/data/repositories/pending_transfer_store_impl.dart';
import 'package:banking_app/features/transfers/data/repositories/transfer_repository_impl.dart';
import 'package:banking_app/features/transfers/domain/entities/transfer_result.dart';
import 'package:banking_app/features/transfers/domain/use_cases/submit_transfer.dart';
import 'package:banking_app/features/transfers/domain/use_cases/transfer_eligibility.dart';
import 'package:banking_app/features/transfers/domain/use_cases/validate_transfer_input.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../home/home_fakes.dart';
import 'transfers_fakes.dart';

Map<String, Object?> _accountDoc([Map<String, Object?> extra = const {}]) => {
  'accountType': 'monetary',
  'name': 'Cuenta',
  'currency': 'GTQ',
  'balance': 10,
  'accountNumberMasked': '****6789',
  'status': 'active',
  'isPrimary': false,
  'sortOrder': 1,
  ...extra,
};

Map<String, Object?> _txDoc([Map<String, Object?> extra = const {}]) => {
  'type': 'transfer',
  'status': 'completed',
  'amount': 5,
  'currency': 'GTQ',
  'description': 'x',
  'createdAt': DateTime(2026, 3, 5),
  ...extra,
};

Map<String, Object?> _completed({Object? amount = 10.5, String id = 't-1'}) => {
  'success': true,
  'status': 'completed',
  'currency': 'GTQ',
  'transferId': id,
  'amount': amount,
};

FirebaseFunctionsException _fnError(String code, [String? reason]) =>
    FirebaseFunctionsException(
      message: 'backend text',
      code: code,
      details: reason == null ? null : {'reason': reason},
    );

TransferRepositoryImpl _repo(TransferCallableInvoker invoke) =>
    TransferRepositoryImpl(
      TransfersFunctionsDataSource(invoke),
      BeneficiariesDataSource((_) => const Stream.empty()),
    );

void main() {
  group('validación de entradas', () {
    test('monto en centavos sin redondeos', () {
      expect(parseAmountCents('10'), 1000);
      expect(parseAmountCents('10.5'), 1050);
      expect(parseAmountCents('10,05'), 1005);
      expect(parseAmountCents('0.01'), 1);
      expect(parseAmountCents('0'), isNull);
      expect(parseAmountCents('0.00'), isNull);
      expect(parseAmountCents('-5'), isNull);
      expect(parseAmountCents('1.234'), isNull);
      expect(parseAmountCents('1,000.50'), isNull);
      expect(parseAmountCents(''), isNull);
      expect(parseAmountCents('abc'), isNull);
    });

    test('descripción y número de cuenta', () {
      expect(normalizeDescription('  Pago  '), 'Pago');
      expect(normalizeDescription('   '), isNull);
      expect(normalizeDescription('a' * 150), isNotNull);
      expect(normalizeDescription('a' * 151), isNull);
      expect(normalizeAccountNumber(' 1234567890 '), '1234567890');
      expect(normalizeAccountNumber('123456789'), isNull);
      expect(normalizeAccountNumber('12345678a0'), isNull);
      expect(normalizeAccountNumber('١٢٣٤٥٦٧٨٩٠'), isNull);
    });
  });

  group('elegibilidad', () {
    const eligibility = TransferEligibility();
    final accounts = [
      fakeAccount('a', accountNumber: '1000000001'),
      fakeAccount('b', type: AccountType.savings, accountNumber: '1000000002'),
      fakeAccount('c', type: AccountType.card, accountNumber: '1000000003'),
      fakeAccount('usd', currency: 'USD', accountNumber: '1000000004'),
      fakeAccount('off', status: AccountStatus.blocked),
      fakeAccount('nonum'),
    ];

    test('orígenes: activas GTQ monetary, savings y card', () {
      expect(eligibility.sources(accounts).map((a) => a.id), [
        'a',
        'b',
        'c',
        'nonum',
      ]);
    });

    test('destinos propios: requieren número y excluyen el origen', () {
      final own = eligibility.ownDestinations(accounts, 'a');
      expect(own.map((d) => d.accountNumber), ['1000000002', '1000000003']);
      expect(own.every((d) => d.isOwn && d.balance != null), isTrue);
    });

    test('beneficiarios sin duplicados ni cuentas propias', () {
      final result = eligibility.beneficiaryDestinations(
        [
          fakeBeneficiary(),
          fakeBeneficiary(),
          fakeBeneficiary(number: '1000000001'),
          fakeBeneficiary(number: '2000000002', currency: 'USD'),
        ],
        {'1000000001'},
      );
      expect(result.map((d) => d.accountNumber), ['2000000001']);
      expect(result.single.balance, isNull);
    });
  });

  group('compatibilidad de modelos', () {
    test('accountNumber opcional y válido solo con diez dígitos', () {
      Account? parse(Map<String, Object?> d) =>
          accountFromDocument(RawDocument('a', d));
      expect(parse(_accountDoc())!.accountNumber, isNull);
      expect(
        parse(_accountDoc({'accountNumber': '1234567890'}))!.accountNumber,
        '1234567890',
      );
      expect(
        parse(_accountDoc({'accountNumber': '12345'}))!.accountNumber,
        isNull,
      );
      expect(parse(_accountDoc({'accountNumber': 5}))!.accountNumber, isNull);
    });

    test('direction y transferId opcionales', () {
      final old = transactionFromDocument(RawDocument('t', _txDoc()))!;
      expect(old.direction, isNull);
      expect(old.transferId, isNull);
      final tx = transactionFromDocument(
        RawDocument('t', _txDoc({'direction': 'internal', 'transferId': 'x'})),
      )!;
      expect(tx.direction, TransactionDirection.internal);
      expect(tx.transferId, 'x');
      final invalid = transactionFromDocument(
        RawDocument('t', _txDoc({'direction': 'sideways'})),
      )!;
      expect(invalid.direction, isNull);
    });

    test('direction tiene prioridad y se conserva la inferencia anterior', () {
      const resolve = ResolveTransactionDirection();
      final tx = fakeTransaction(
        't',
        fromAccountId: 'a',
        toAccountId: 'b',
        direction: TransactionDirection.incoming,
      );
      expect(resolve(tx, {'a', 'b'}), TransactionDirection.incoming);
      final legacy = fakeTransaction('t', fromAccountId: 'a', toAccountId: 'b');
      expect(resolve(legacy, {'a', 'b'}), TransactionDirection.internal);
      expect(resolve(legacy, {'a'}), TransactionDirection.outgoing);
    });

    test('beneficiario: createdAt opcional y número inválido descartado', () {
      final data = {
        'accountNumber': '2000000001',
        'accountNumberMasked': '****0001',
        'holderName': ' Ana ',
        'accountType': 'savings',
        'currency': 'GTQ',
      };
      final b = beneficiaryFromMap(data)!;
      expect(b.holderName, 'Ana');
      expect(b.createdAt, isNull);
      expect(beneficiaryFromMap({...data, 'accountNumber': '1'}), isNull);
      expect(beneficiaryFromMap({...data, 'accountType': 'loan'}), isNull);
    });
  });

  group('repositorio y Callables', () {
    test('createTransfer envía exactamente los cinco campos', () async {
      String? name;
      Map<String, Object?>? payload;
      final repo = _repo((n, d) async {
        name = n;
        payload = d;
        return _completed();
      });
      final result = await repo.createTransfer(fakePending());
      expect(result, isA<TransferCompleted>());
      expect(name, 'createTransfer');
      expect(payload, {
        'sourceAccountId': 'chk',
        'destinationAccountNumber': '2000000001',
        'amount': 10.5,
        'description': 'Pago',
        'requestId': 'req-1',
      });
    });

    test('monto entero se envía como entero', () async {
      Map<String, Object?>? payload;
      final repo = _repo((n, d) async {
        payload = d;
        return _completed(amount: 10);
      });
      await repo.createTransfer(fakePending(cents: 1000));
      expect(payload!['amount'], 10);
      expect(payload!['amount'], isA<int>());
    });

    test('respuestas fuera de contrato son inciertas', () async {
      for (final body in <Object?>[
        null,
        'ok',
        {'success': true},
        {..._completed(), 'status': 'pending'},
        {..._completed(), 'currency': 'USD'},
        _completed(id: ''),
        _completed(amount: 99),
      ]) {
        final repo = _repo((n, d) async => body);
        final result = await repo.createTransfer(fakePending());
        expect(
          result,
          isA<TransferFailed>().having(
            (f) => f.error,
            'error',
            TransferError.uncertain,
          ),
          reason: '$body',
        );
      }
    });

    test('mapeo de errores de createTransfer', () async {
      final cases = <(String, String?, TransferError)>[
        ('unauthenticated', null, TransferError.unauthenticated),
        ('invalid-argument', null, TransferError.invalidArgument),
        ('not-found', null, TransferError.notFound),
        (
          'failed-precondition',
          'INSUFFICIENT_FUNDS',
          TransferError.insufficientFunds,
        ),
        ('failed-precondition', 'SAME_ACCOUNT', TransferError.sameAccount),
        (
          'failed-precondition',
          'BENEFICIARY_REQUIRED',
          TransferError.beneficiaryRequired,
        ),
        (
          'failed-precondition',
          'REQUEST_ID_CONFLICT',
          TransferError.requestIdConflict,
        ),
        ('failed-precondition', 'OTHER', TransferError.preconditionFailed),
        ('failed-precondition', null, TransferError.preconditionFailed),
        ('unavailable', null, TransferError.uncertain),
        ('deadline-exceeded', null, TransferError.uncertain),
        ('internal', null, TransferError.uncertain),
        ('weird', null, TransferError.uncertain),
      ];
      for (final (code, reason, expected) in cases) {
        final repo = _repo((n, d) async => throw _fnError(code, reason));
        final result = await repo.createTransfer(fakePending());
        expect(
          (result as TransferFailed).error,
          expected,
          reason: '$code/$reason',
        );
      }
    });

    test('addBeneficiary: payload, éxito y errores', () async {
      Map<String, Object?>? payload;
      var repo = _repo((n, d) async {
        payload = d;
        return {
          'success': true,
          'beneficiary': {
            'accountNumber': '2000000001',
            'accountNumberMasked': '****0001',
            'holderName': 'Ana',
            'accountType': 'monetary',
            'currency': 'GTQ',
          },
        };
      });
      final ok = await repo.addBeneficiary('2000000001');
      expect(ok, isA<BeneficiaryAdded>());
      expect(payload, {'accountNumber': '2000000001'});

      final bad = await repo.addBeneficiary('2000000009');
      expect(
        (bad as AddBeneficiaryFailed).error,
        AddBeneficiaryError.unexpected,
      );

      final cases = {
        'unauthenticated': AddBeneficiaryError.unauthenticated,
        'invalid-argument': AddBeneficiaryError.invalidAccountNumber,
        'not-found': AddBeneficiaryError.notFound,
        'failed-precondition': AddBeneficiaryError.notPossible,
        'unavailable': AddBeneficiaryError.unavailable,
        'internal': AddBeneficiaryError.unexpected,
        'weird': AddBeneficiaryError.unexpected,
      };
      for (final entry in cases.entries) {
        repo = _repo((n, d) async => throw _fnError(entry.key));
        final r = await repo.addBeneficiary('2000000001');
        expect((r as AddBeneficiaryFailed).error, entry.value);
      }
    });
  });

  group('almacén de pendientes', () {
    test('aislado por UID y ciclo escritura/lectura/limpieza', () async {
      final backing = MemoryKeyValueStore();
      final store = PendingTransferStoreImpl(backing);
      await store.write('u1', fakePending());
      expect(await store.read('u2'), isNull);
      final read = (await store.read('u1'))!;
      expect(read.requestId, 'req-1');
      expect(read.amountCents, 1050);
      await store.clear('u1');
      expect(await store.read('u1'), isNull);
    });

    test('registro de otro UID o dañado se ignora', () async {
      final backing = MemoryKeyValueStore();
      final store = PendingTransferStoreImpl(backing);
      backing.values[PendingTransferStoreImpl.keyFor('u2')] =
          encodePendingTransfer('u1', fakePending());
      backing.values[PendingTransferStoreImpl.keyFor('u3')] = '{no json';
      expect(await store.read('u2'), isNull);
      expect(await store.read('u3'), isNull);
    });

    test('recupera tras reiniciar con la bandera de revisión', () async {
      final backing = MemoryKeyValueStore();
      await PendingTransferStoreImpl(backing)
          .write('u1', fakePending(requiresReview: true));
      final restored = await PendingTransferStoreImpl(backing).read('u1');
      expect(restored!.requiresReview, isTrue);
      expect(restored.requestId, 'req-1');
    });
  });

  group('SubmitTransfer', () {
    late FakeTransferRepository repo;
    late FakePendingTransferStore store;
    late SubmitTransfer submit;
    var ids = 0;

    setUp(() {
      ids = 0;
      repo = FakeTransferRepository();
      store = FakePendingTransferStore();
      submit = SubmitTransfer(repo, store, () => 'id-${++ids}');
    });

    Future<TransferSubmission> start({bool Function()? current}) =>
        submit.start(
          uid: 'u',
          sourceAccountId: 'chk',
          destinationAccountNumber: '2000000001',
          amountCents: 1050,
          description: 'Pago',
          isSessionCurrent: current ?? () => true,
        );

    test('persiste antes de enviar y limpia en éxito', () async {
      final result = await start();
      expect(result, isA<SubmissionCompleted>());
      expect(store.writes.single.requestId, 'id-1');
      expect(repo.sent.single.requestId, 'id-1');
      expect(store.records, isEmpty);
    });

    test('si falla la persistencia no envía', () async {
      store.failWrite = true;
      expect(await start(), isA<SubmissionNotSent>());
      expect(repo.sent, isEmpty);
    });

    test('resultado incierto conserva el registro y reutiliza el id', () async {
      repo.transferResult = const TransferFailed(TransferError.uncertain);
      final first = await start() as SubmissionPending;
      expect(store.records['u']!.requestId, 'id-1');

      repo.transferResult = const TransferCompleted('t');
      final second = await submit.retry(
        uid: 'u',
        pending: first.pending,
        isSessionCurrent: () => true,
      );
      expect(second, isA<SubmissionCompleted>());
      expect(repo.sent.map((t) => t.requestId), ['id-1', 'id-1']);
      expect(repo.sent[0].amountCents, repo.sent[1].amountCents);
      expect(ids, 1);
      expect(store.records, isEmpty);
    });

    test('rechazo inequívoco limpia el registro', () async {
      repo.transferResult = const TransferFailed(
        TransferError.insufficientFunds,
      );
      final result = await start();
      expect(result, isA<SubmissionRejected>());
      expect(store.records, isEmpty);
    });

    test('fallo de limpieza tras éxito se informa', () async {
      store.failClear = true;
      final result = await start() as SubmissionCompleted;
      expect(result.cleanupPending, isTrue);
      expect(store.records['u'], isNotNull);
    });

    test('REQUEST_ID_CONFLICT marca revisión y bloquea reintentos', () async {
      repo.transferResult = const TransferFailed(
        TransferError.requestIdConflict,
      );
      final result = await start() as SubmissionPending;
      expect(result.pending.requiresReview, isTrue);
      expect(store.records['u']!.requiresReview, isTrue);
      final retry = await submit.retry(
        uid: 'u',
        pending: result.pending,
        isSessionCurrent: () => true,
      );
      expect(retry, isA<SubmissionPending>());
      expect(repo.sent, hasLength(1));
    });

    test('sesión distinta antes de enviar: no envía y conserva', () async {
      final result = await start(current: () => false);
      expect(result, isA<SubmissionPending>());
      expect(repo.sent, isEmpty);
      expect(store.records['u'], isNotNull);
    });

    test('unauthenticated conserva el pendiente', () async {
      repo.transferResult = const TransferFailed(TransferError.unauthenticated);
      expect(await start(), isA<SubmissionPending>());
      expect(store.records['u'], isNotNull);
    });
  });
}
