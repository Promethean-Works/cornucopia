import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/pantry_models.dart';

class PantryRepository {
  PantryRepository(this._db);
  final AppDatabase _db;

  // ---- Streams -------------------------------------------------------------

  Stream<List<PantryEntry>> watchPantry() =>
      _db.watchComputed({_db.items, _db.stockBatches}, () async {
        final items = await (_db.select(
          _db.items,
        )..orderBy([(i) => OrderingTerm.asc(i.name)])).get();
        final batches =
            await (_db.select(_db.stockBatches)..orderBy([
                  (b) => OrderingTerm.desc(b.createdAt),
                  (b) => OrderingTerm.desc(b.id),
                ]))
                .get();
        final now = DateTime.now();
        return [
          for (final item in items)
            () {
              final mine = batches.where((b) => b.itemId == item.id).toList();
              final live = mine.where((b) => b.remainingQty > 0);
              final expiries =
                  live.map((b) => b.expiresAt).whereType<DateTime>().toList()
                    ..sort();
              return PantryEntry(
                item: item,
                totalQty: live.fold<double>(0, (s, b) => s + b.remainingQty),
                nextExpiry: expiries.isEmpty ? null : expiries.first,
                latestPrice: mine.isEmpty ? null : mine.first.pricePaid,
                now: now,
              );
            }(),
        ];
      });

  Stream<Item?> watchItem(int id) => (_db.select(
    _db.items,
  )..where((i) => i.id.equals(id))).watchSingleOrNull();

  /// Batches with stock left, in FIFO consumption order.
  Stream<List<StockBatch>> watchBatches(int itemId) =>
      (_db.select(_db.stockBatches)
            ..where(
              (b) =>
                  b.itemId.equals(itemId) & b.remainingQty.isBiggerThanValue(0),
            )
            ..orderBy(_fifoOrder))
          .watch();

  /// Latest price per supermarket, cheapest normalized unit price first.
  Stream<List<StorePrice>> watchStorePrices(int itemId) =>
      _db.watchComputed({_db.priceObservations, _db.supermarkets}, () async {
        final stores = {for (final s in await _db.allSupermarkets()) s.id: s};
        final latest = await _db.latestPricesFor(itemId);
        final list =
            [
              for (final o in latest.values)
                if (stores[o.supermarketId] != null)
                  StorePrice(stores[o.supermarketId]!, o),
            ]..sort(
              (a, b) =>
                  a.observation.unitPrice.compareTo(b.observation.unitPrice),
            );
        return list;
      });

  static final List<OrderingTerm Function($StockBatchesTable)> _fifoOrder = [
    (b) => OrderingTerm(
      expression: b.expiresAt,
      mode: OrderingMode.asc,
      nulls: NullsOrder.last,
    ),
    (b) => OrderingTerm.asc(b.createdAt),
    (b) => OrderingTerm.asc(b.id),
  ];

  // ---- Queries -------------------------------------------------------------

  Future<Item?> findByBarcode(String barcode) => (_db.select(
    _db.items,
  )..where((i) => i.barcode.equals(barcode))).getSingleOrNull();

  Future<Item?> findByName(String name) =>
      (_db.select(_db.items)
            ..where((i) => i.name.lower().equals(name.trim().toLowerCase())))
          .getSingleOrNull();

  Future<List<Item>> allItems() =>
      (_db.select(_db.items)..orderBy([(i) => OrderingTerm.asc(i.name)])).get();

  // ---- Commands ------------------------------------------------------------

  Future<int> addItem({
    required String name,
    required String pantrySection,
    required FinanceCategory financeCategory,
    required BaseUnit baseUnit,
    String? barcode,
    double minStockQty = 0,
    bool autoRestock = false,
    double defaultRestockQty = 1,
  }) => _db
      .into(_db.items)
      .insert(
        ItemsCompanion.insert(
          name: name.trim(),
          barcode: Value(barcode),
          pantrySection: pantrySection,
          financeCategory: financeCategory,
          baseUnit: baseUnit,
          minStockQty: Value(minStockQty),
          autoRestock: Value(autoRestock),
          defaultRestockQty: Value(defaultRestockQty),
        ),
      );

  Future<void> updateItem(Item item) => _db.update(_db.items).replace(item);

  Future<void> deleteItem(int id) =>
      (_db.delete(_db.items)..where((i) => i.id.equals(id))).go();

  Future<int> addStockBatch({
    required int itemId,
    required double qty,
    required double pricePaid,
    DateTime? expiresAt,
    int? purchaseLogId,
  }) => _db.transaction(() async {
    final id = await _db
        .into(_db.stockBatches)
        .insert(
          StockBatchesCompanion.insert(
            itemId: itemId,
            purchaseLogId: Value(purchaseLogId),
            initialQty: qty,
            remainingQty: qty,
            pricePaid: pricePaid,
            expiresAt: Value(expiresAt),
          ),
        );
    await _db.pruneAutoRestock(itemId);
    return id;
  });

  Future<void> logStorePrice({
    required int itemId,
    required int supermarketId,
    required double packQty,
    required double pricePaid,
    required BaseUnit baseUnit,
    bool isPromo = false,
    String? barcode,
  }) => _db.recordPriceObservation(
    itemId: itemId,
    supermarketId: supermarketId,
    packQty: packQty,
    baseUnit: baseUnit,
    pricePaid: pricePaid,
    isPromo: isPromo,
    barcode: barcode,
  );

  /// Deducts [qty] from the oldest-expiring batches first (FIFO), then queues an
  /// auto-restock shopping entry if the item fell below its minimum.
  ///
  /// Returns the quantity actually consumed (may be less than [qty] when the
  /// pantry runs out).
  Future<double> consumeItemFifo(int itemId, double qty) =>
      _db.transaction(() async {
        var remaining = qty;
        final batches =
            await (_db.select(_db.stockBatches)
                  ..where(
                    (b) =>
                        b.itemId.equals(itemId) &
                        b.remainingQty.isBiggerThanValue(0),
                  )
                  ..orderBy(_fifoOrder))
                .get();

        for (final batch in batches) {
          if (remaining <= 1e-9) break;
          final take = math.min(batch.remainingQty, remaining);
          final left = batch.remainingQty - take;
          await (_db.update(
            _db.stockBatches,
          )..where((b) => b.id.equals(batch.id))).write(
            StockBatchesCompanion(remainingQty: Value(left < 1e-9 ? 0 : left)),
          );
          remaining -= take;
        }

        final item = await (_db.select(
          _db.items,
        )..where((i) => i.id.equals(itemId))).getSingle();
        final totalRemaining = await _db.totalRemaining(itemId);
        if (item.autoRestock && totalRemaining < item.minStockQty) {
          final deficit = math.max(
            item.minStockQty - totalRemaining,
            item.defaultRestockQty,
          );
          await _db.upsertShoppingEntry(
            itemId: itemId,
            qty: deficit,
            source: ListSource.lowStockAuto,
          );
        }
        return qty - math.max(remaining, 0);
      });
}
