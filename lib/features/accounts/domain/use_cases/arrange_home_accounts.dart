import '../entities/account.dart';

/// Cuentas del Home repartidas entre los dos carruseles, sin duplicados.
class HomeAccountsLayout {
  const HomeAccountsLayout({required this.cards, required this.regular});

  /// Solo tarjetas; la principal (o la de menor `sortOrder`) va primero.
  final List<Account> cards;

  /// Solo cuentas `savings` y `monetary`, por `sortOrder`.
  final List<Account> regular;

  bool get isEmpty => cards.isEmpty && regular.isEmpty;

  /// Tarjeta destacada; `null` si no existe ninguna.
  Account? get featuredCard => cards.isEmpty ? null : cards.first;
}

/// Reparte las cuentas activas entre tarjetas y cuentas normales.
class ArrangeHomeAccounts {
  const ArrangeHomeAccounts();

  HomeAccountsLayout call(Iterable<Account> accounts) {
    final active = accounts.where((a) => a.status == AccountStatus.active);
    final cards = active.where((a) => a.type == AccountType.card).toList()
      ..sort((a, b) {
        if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
        return _bySortOrder(a, b);
      });
    final regular = active.where((a) => a.type != AccountType.card).toList()
      ..sort(_bySortOrder);
    return HomeAccountsLayout(cards: cards, regular: regular);
  }

  static int _bySortOrder(Account a, Account b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
  }
}
