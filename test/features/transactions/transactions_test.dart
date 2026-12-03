import 'dart:async';

import 'package:banking_app/core/formatting/money_format.dart';
import 'package:banking_app/core/network/firestore_snapshot.dart';
import 'package:banking_app/features/transactions/data/data_sources/transactions_data_source.dart';
import 'package:banking_app/features/transactions/data/models/transaction_model.dart';
import 'package:banking_app/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:banking_app/features/transactions/domain/entities/bank_transaction.dart';
import 'package:banking_app/features/transactions/domain/use_cases/resolve_transaction_direction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../home/home_fakes.dart';

Map<String, Object?> _doc({Map<String, Object?> overrides = const {}}) => {
  'type': 'purchase',
  'status': 'completed',
  'amount': 25.5,
  'currency': 'GTQ',
  'description': 'Compra',
  'createdAt': DateTime(2026, 3, 5),
  ...overrides,
};

BankTransaction? _parse(Map<String, Object?> data) =>
    transactionFromDocument(RawDocument('t1', data));

void main() {
  group('parseo de transacciones', () {
    test('todos los tipos y estados', () {
      for (final type in TransactionType.values) {
        expect(_parse(_doc(overrides: {'type': type.name}))!.type, type);
      }
      for (final status in TransactionStatus.values) {
        expect(
          _parse(_doc(overrides: {'status': status.name}))!.status,
          status,
        );
      }
    });

    test('campos opcionales y cuentas', () {
      final tx = _parse(
        _doc(
          overrides: {
            'fromAccountId': 'a',
            'toAccountId': 'b',
            'merchantName': 'Tienda',
            'category': 'food',
          },
        ),
      )!;
      expect([tx.fromAccountId, tx.toAccountId], ['a', 'b']);
      expect(tx.merchantName, 'Tienda');
      expect(_parse(_doc())!.fromAccountId, isNull);
    });

    test('datos inválidos devuelven null', () {
      expect(_parse(_doc(overrides: {'type': 'x'})), isNull);
      expect(_parse(_doc(overrides: {'status': 'x'})), isNull);
      expect(_parse(_doc(overrides: {'amount': -1})), isNull);
      expect(_parse(_doc(overrides: {'amount': 'x'})), isNull);
      expect(_parse(_doc(overrides: {'createdAt': null})), isNull);
      expect(_parse(_doc(overrides: {'description': ''})), isNull);
    });
  });

  group('ResolveTransactionDirection', () {
    const resolve = ResolveTransactionDirection();
    const own = {'a', 'b'};

    test('según origen y destino', () {
      expect(
        resolve(
          fakeTransaction('1', fromAccountId: 'a', toAccountId: 'ext'),
          own,
        ),
        TransactionDirection.outgoing,
      );
      expect(
        resolve(
          fakeTransaction('2', fromAccountId: 'ext', toAccountId: 'b'),
          own,
        ),
        TransactionDirection.incoming,
      );
    });

    test(
      'transferencia entre cuentas propias es un único movimiento interno',
      () {
        final tx = fakeTransaction(
          '3',
          type: TransactionType.transfer,
          fromAccountId: 'a',
          toAccountId: 'b',
        );
        expect(resolve(tx, own), TransactionDirection.internal);
      },
    );

    test('no se infiere solo por tipo cuando hay cuentas que coinciden', () {
      final tx = fakeTransaction(
        '4',
        type: TransactionType.deposit,
        fromAccountId: 'a',
      );
      expect(resolve(tx, own), TransactionDirection.outgoing);
    });

    test('sin coincidencias recurre al tipo', () {
      expect(
        resolve(fakeTransaction('5', type: TransactionType.deposit), const {}),
        TransactionDirection.incoming,
      );
      expect(
        resolve(fakeTransaction('6'), const {}),
        TransactionDirection.outgoing,
      );
    });
  });

  group('TransactionRepositoryImpl', () {
    test('ordena de más reciente a más antigua y limita a cinco', () async {
      final controller = StreamController<RawSnapshot>();
      final repository = TransactionRepositoryImpl(
        TransactionsDataSource((_) => controller.stream),
      );
      final future = repository.watchRecent('u').first;
      controller.add(
        RawSnapshot([
          for (var i = 0; i < 7; i++)
            RawDocument(
              't$i',
              _doc(overrides: {'createdAt': DateTime(2026, 1, 1 + i)}),
            ),
          RawDocument('bad', _doc(overrides: {'type': 'x'})),
        ], isFromCache: false),
      );
      final snapshot = await future;
      expect(snapshot.transactions.map((t) => t.id), [
        't6',
        't5',
        't4',
        't3',
        't2',
      ]);
      await controller.close();
    });
  });

  test('formatMoney respeta el locale y muestra la moneda', () {
    expect(formatMoney(1234.5, 'USD', 'en'), 'USD 1,234.50');
    expect(formatMoney(1234.5, 'GTQ', 'es'), contains('GTQ'));
    expect(formatMoney(1234.5, 'GTQ', 'es'), contains('234,50'));
  });
}
