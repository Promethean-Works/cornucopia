import '../../../core/database/app_database.dart';

class ShoppingLine {
  const ShoppingLine({
    required this.row,
    required this.item,
    required this.storeLinePrices,
    required this.bestStore,
  });

  final ShoppingListItem row;
  final Item item;

  /// supermarketId -> price for `neededQty` at that store (latest observation).
  final Map<int, double> storeLinePrices;
  final Supermarket? bestStore;

  double? get bestLinePrice =>
      bestStore == null ? null : storeLinePrices[bestStore!.id];

  /// What the row shows: the user's/auto estimate, else the cheapest store price.
  double? get displayPrice => row.estimatedPrice ?? bestLinePrice;

  /// Show the store badge only while the price still matches the store quote.
  bool get showStoreBadge =>
      bestStore != null &&
      (row.estimatedPrice == null ||
          (bestLinePrice != null &&
              (row.estimatedPrice! - bestLinePrice!).abs() < 0.005));
}

/// A bought/archived shopping row, newest first in the archive view.
class ArchivedLine {
  const ArchivedLine({required this.row, required this.item});

  final ShoppingListItem row;
  final Item item;
}

class StoreTotal {
  const StoreTotal({
    required this.store,
    required this.total,
    required this.estimatedLines,
  });

  final Supermarket store;
  final double total;

  /// Lines this store had no price for; they are filled with the average of
  /// the other stores' prices so totals stay comparable.
  final int estimatedLines;
}

class CartComparison {
  const CartComparison({required this.lines, required this.totals});

  final List<ShoppingLine> lines;

  /// Cheapest first.
  final List<StoreTotal> totals;

  StoreTotal? get cheapest => totals.isEmpty ? null : totals.first;
  StoreTotal? get runnerUp => totals.length < 2 ? null : totals[1];
  double? get savings =>
      runnerUp == null ? null : runnerUp!.total - cheapest!.total;

  double get estimatedTotal =>
      lines.fold<double>(0, (s, l) => s + (l.displayPrice ?? 0));
}

class CheckoutLine {
  const CheckoutLine({
    required this.itemId,
    required this.qty,
    required this.pricePaid,
    this.shoppingItemId,
    this.expiresAt,
  });

  final int itemId;
  final double qty;
  final double pricePaid;
  final int? shoppingItemId;
  final DateTime? expiresAt;
}
