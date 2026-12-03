import 'dart:async';

import 'package:banking_app/features/accounts/domain/entities/account.dart';
import 'package:banking_app/features/accounts/domain/repositories/account_repository.dart';
import 'package:banking_app/features/accounts/presentation/state/accounts_providers.dart';
import 'package:banking_app/features/transactions/domain/entities/bank_transaction.dart';
import 'package:banking_app/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:banking_app/features/transactions/presentation/state/transactions_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// Fake con un flujo por llamada; por omisión emite una lista vacía por UID.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({this.initial = const {}, this.emitInitial = true});

  final Map<String, AccountsSnapshot> initial;

  /// Si es `false`, los flujos permanecen en carga hasta llamar a [emit].
  final bool emitInitial;
  final watched = <String>[];
  final _controllers = <String, List<StreamController<AccountsSnapshot>>>{};

  @override
  Stream<AccountsSnapshot> watchActiveAccounts(String uid) {
    watched.add(uid);
    final controller = StreamController<AccountsSnapshot>();
    _controllers.putIfAbsent(uid, () => []).add(controller);
    if (emitInitial) {
      controller.add(initial[uid] ?? const AccountsSnapshot(accounts: []));
    }
    return controller.stream;
  }

  void emit(String uid, AccountsSnapshot snapshot) {
    for (final c in _controllers[uid] ?? []) {
      if (c.hasListener) c.add(snapshot);
    }
  }

  void emitError(String uid) {
    for (final c in _controllers[uid] ?? []) {
      if (c.hasListener) c.addError(StateError('fallo simulado'));
    }
  }
}

class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository({this.initial = const {}, this.emitInitial = true});

  final Map<String, TransactionsSnapshot> initial;
  final bool emitInitial;
  final watched = <String>[];
  final _controllers = <String, List<StreamController<TransactionsSnapshot>>>{};

  @override
  Stream<TransactionsSnapshot> watchRecent(String uid) {
    watched.add(uid);
    final controller = StreamController<TransactionsSnapshot>();
    _controllers.putIfAbsent(uid, () => []).add(controller);
    if (emitInitial) {
      controller.add(
        initial[uid] ?? const TransactionsSnapshot(transactions: []),
      );
    }
    return controller.stream;
  }

  void emit(String uid, TransactionsSnapshot snapshot) {
    for (final c in _controllers[uid] ?? []) {
      if (c.hasListener) c.add(snapshot);
    }
  }

  void emitError(String uid) {
    for (final c in _controllers[uid] ?? []) {
      if (c.hasListener) c.addError(StateError('fallo simulado'));
    }
  }
}

/// Repositorios fake de Accounts y Transactions para montar el Home.
class HomeDataHarness {
  HomeDataHarness({
    Map<String, AccountsSnapshot> accounts = const {},
    Map<String, TransactionsSnapshot> transactions = const {},
    bool emitInitial = true,
  }) : accountRepository = FakeAccountRepository(
         initial: accounts,
         emitInitial: emitInitial,
       ),
       transactionRepository = FakeTransactionRepository(
         initial: transactions,
         emitInitial: emitInitial,
       );

  final FakeAccountRepository accountRepository;
  final FakeTransactionRepository transactionRepository;

  List<Override> get overrides => [
    ...accountsOverrides(accountRepository),
    ...transactionsOverrides(transactionRepository),
  ];
}

Account fakeAccount(
  String id, {
  AccountType type = AccountType.monetary,
  String name = 'Cuenta',
  String currency = 'GTQ',
  double balance = 1000,
  String masked = '****6789',
  AccountStatus status = AccountStatus.active,
  bool isPrimary = false,
  int sortOrder = 1,
  CardDetails? card,
}) => Account(
  id: id,
  type: type,
  name: name,
  currency: currency,
  balance: balance,
  maskedNumber: masked,
  status: status,
  isPrimary: isPrimary,
  sortOrder: sortOrder,
  card:
      card ??
      (type == AccountType.card
          ? const CardDetails(
              brand: 'visa',
              last4: '7654',
              holderName: 'Jane Smith',
              expiryMonth: 11,
              expiryYear: 2030,
            )
          : null),
);

BankTransaction fakeTransaction(
  String id, {
  TransactionType type = TransactionType.purchase,
  TransactionStatus status = TransactionStatus.completed,
  double amount = 25.5,
  String currency = 'GTQ',
  String description = 'Compra Supermercado',
  DateTime? createdAt,
  String? fromAccountId,
  String? toAccountId,
}) => BankTransaction(
  id: id,
  type: type,
  status: status,
  amount: amount,
  currency: currency,
  description: description,
  createdAt: createdAt ?? DateTime(2026, 3, 5),
  fromAccountId: fromAccountId,
  toAccountId: toAccountId,
);
