import 'dart:async';

import 'package:banking_app/core/network/firestore_snapshot.dart';
import 'package:banking_app/features/accounts/data/data_sources/accounts_data_source.dart';
import 'package:banking_app/features/accounts/data/models/account_model.dart';
import 'package:banking_app/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/accounts/domain/use_cases/arrange_home_accounts.dart';
import 'package:flutter_test/flutter_test.dart';

import '../home/home_fakes.dart';

Map<String, Object?> _doc({
  String type = 'monetary',
  Object? card,
  Map<String, Object?> overrides = const {},
}) => {
  'accountType': type,
  'name': 'Cuenta 1',
  'currency': 'USD',
  'balance': 1000,
  'accountNumberMasked': '****6789',
  'status': 'active',
  'isPrimary': false,
  'sortOrder': 1,
  'card': ?card,
  ...overrides,
};

const _card = {
  'brand': 'visa',
  'last4': '7654',
  'holderName': 'Jane Smith',
  'expiryMonth': 11,
  'expiryYear': 2030,
};

Account? _parse(Map<String, Object?> data) =>
    accountFromDocument(RawDocument('a1', data));

void main() {
  group('parseo de cuentas', () {
    test('savings y monetary', () {
      final savings = _parse(_doc(type: 'savings'))!;
      expect(savings.type, AccountType.savings);
      expect(savings.balance, 1000);
      expect(savings.currency, 'USD');
      expect(savings.maskedNumber, '****6789');
      expect(savings.card, isNull);
      expect(_parse(_doc())!.type, AccountType.monetary);
    });

    test('card con su objeto', () {
      final account = _parse(_doc(type: 'card', card: _card))!;
      expect(account.type, AccountType.card);
      expect(account.card!.brand, 'visa');
      expect(account.card!.last4, '7654');
      expect(account.card!.expiryMonth, 11);
      expect(account.card!.expiryYear, 2030);
    });

    test('vencimiento opcional o inválido se omite', () {
      final noExpiry = _parse(
        _doc(
          type: 'card',
          card: {'brand': 'visa', 'last4': '1111', 'holderName': 'A'},
        ),
      )!;
      expect(noExpiry.card!.expiryMonth, isNull);
      final badMonth = _parse(
        _doc(type: 'card', card: {..._card, 'expiryMonth': 13}),
      )!;
      expect(badMonth.card!.expiryMonth, isNull);
      expect(badMonth.card!.expiryYear, isNull);
    });

    test('documentos inválidos o incompletos devuelven null', () {
      expect(_parse(_doc(overrides: {'accountType': 'loan'})), isNull);
      expect(_parse(_doc(overrides: {'status': 'closed'})), isNull);
      expect(_parse(_doc(overrides: {'balance': '10'})), isNull);
      expect(_parse(_doc(overrides: {'name': ' '})), isNull);
      expect(_parse(_doc(overrides: {'sortOrder': null})), isNull);
      expect(_parse(_doc(type: 'card')), isNull);
      expect(
        _parse(_doc(type: 'card', card: {..._card, 'last4': '123456'})),
        isNull,
      );
      expect(_parse(const {}), isNull);
    });

    test('isPrimary ausente equivale a false', () {
      final data = _doc()..remove('isPrimary');
      expect(_parse(data)!.isPrimary, isFalse);
    });
  });

  group('ArrangeHomeAccounts', () {
    const arrange = ArrangeHomeAccounts();

    test('separa tarjetas y cuentas normales sin duplicar', () {
      final layout = arrange([
        fakeAccount('s', type: AccountType.savings, sortOrder: 3),
        fakeAccount('c', type: AccountType.card, sortOrder: 2),
        fakeAccount('m', sortOrder: 1),
      ]);
      expect(layout.cards.map((a) => a.id), ['c']);
      expect(layout.regular.map((a) => a.id), ['m', 's']);
    });

    test('la tarjeta principal va primero; si no, por sortOrder', () {
      final primary = arrange([
        fakeAccount('c1', type: AccountType.card, sortOrder: 1),
        fakeAccount(
          'c2',
          type: AccountType.card,
          sortOrder: 2,
          isPrimary: true,
        ),
      ]);
      expect(primary.featuredCard!.id, 'c2');
      expect(primary.cards.map((a) => a.id), ['c2', 'c1']);

      final fallback = arrange([
        fakeAccount('c2', type: AccountType.card, sortOrder: 2),
        fakeAccount('c1', type: AccountType.card, sortOrder: 1),
      ]);
      expect(fallback.featuredCard!.id, 'c1');
    });

    test('ignora cuentas no activas y maneja listas vacías', () {
      final layout = arrange([
        fakeAccount('x', status: AccountStatus.blocked),
        fakeAccount('y', status: AccountStatus.inactive),
      ]);
      expect(layout.isEmpty, isTrue);
      expect(layout.featuredCard, isNull);
    });
  });

  group('AccountRepositoryImpl', () {
    test(
      'descarta documentos inválidos y conserva el origen de caché',
      () async {
        final controller = StreamController<RawSnapshot>();
        final repository = AccountRepositoryImpl(
          AccountsDataSource((_) => controller.stream),
        );
        final future = repository.watchActiveAccounts('u').first;
        controller.add(
          RawSnapshot([
            RawDocument('ok', _doc()),
            RawDocument('bad', _doc(overrides: {'balance': null})),
          ], isFromCache: true),
        );
        final snapshot = await future;
        expect(snapshot.accounts.map((a) => a.id), ['ok']);
        expect(snapshot.isFromCache, isTrue);
        await controller.close();
      },
    );
  });
}
