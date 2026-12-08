import '../../../core/database/app_database.dart';
import '../../../core/utils/format.dart';

/// Days-left threshold for "Expiring Soon".
const expiringSoonDays = 3;

class PantryEntry {
  PantryEntry({
    required this.item,
    required this.totalQty,
    required this.nextExpiry,
    required this.latestPrice,
    DateTime? now,
  }) : daysLeft = nextExpiry == null ? null : daysUntil(nextExpiry, now);

  final Item item;
  final double totalQty;
  final DateTime? nextExpiry;

  /// Pack price of the most recently bought batch.
  final double? latestPrice;
  final int? daysLeft;

  bool get isLowStock => item.minStockQty > 0 && totalQty < item.minStockQty;
  bool get isExpiringSoon => daysLeft != null && daysLeft! <= expiringSoonDays;
}

/// Aggregated pantry entry by product type (e.g., "Long-grain Rice" = sum of all brands).
class ProductTypeEntry {
  ProductTypeEntry({
    required this.productType,
    required this.totalQty,
    required this.nextExpiry,
    required this.items,
    DateTime? now,
  }) : daysLeft = nextExpiry == null ? null : daysUntil(nextExpiry, now);

  final ProductType productType;
  final double totalQty;
  final DateTime? nextExpiry;
  final List<PantryEntry> items;
  final int? daysLeft;

  bool get isLowStock => items.any((e) => e.isLowStock);
  bool get isExpiringSoon => daysLeft != null && daysLeft! <= expiringSoonDays;
}

class StorePrice {
  const StorePrice(this.store, this.observation);
  final Supermarket store;
  final PriceObservation observation;
}
