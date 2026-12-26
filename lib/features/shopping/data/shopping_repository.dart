import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/format.dart';
import '../domain/shopping_models.dart';

class ShoppingRepository {
  ShoppingRepository(this._db);
  final AppDatabase _db;

  /// Shopping list with per-store basket totals and the cheapest store.
  Stream<CartComparison> watchCartComparison() => _db.watchComputed({
    _db.shoppingListItems,
    _db.items,
    _db.priceObservations,
    _db.supermarkets,
  }, _compute);

  Stream<List<ArchivedLine>> watchArchived() =>
      _db.watchComputed({_db.shoppingListItems, _db.items}, () async {
        final rows =
            await (_db.select(_db.shoppingListItems)
                  ..where((s) => s.archivedAt.isNotNull())
                  ..orderBy([(s) => OrderingTerm.desc(s.archivedAt)]))
                .get();
        final items = {
          for (final i in await _db.select(_db.items).get()) i.id: i,
        };
        return [
          for (final r in rows)
            if (items[r.itemId] != null)
              ArchivedLine(row: r, item: items[r.itemId]!),
        ];
      });

  Future<CartComparison> _compute() async {
    final rows =
        await (_db.select(_db.shoppingListItems)
              ..where((s) => s.archivedAt.isNull())
              ..orderBy([
              (s) => OrderingTerm.asc(s.createdAt),
              (s) => OrderingTerm.asc(s.id),
            ]))
            .get();
    final items = {for (final i in await _db.select(_db.items).get()) i.id: i};
    final stores = await _db.allSupermarkets();
    final storeById = {for (final s in stores) s.id: s};

    final lines = <ShoppingLine>[];
    for (final row in rows) {
      final item = items[row.itemId];
      if (item == null) continue;
      final latest = await _db.latestPricesFor(item.id);
      final linePrices = {
        for (final e in latest.entries)
          e.key: e.value.unitPrice * row.neededQty,
      };
      Supermarket? best;
      double? bestPrice;
      for (final e in linePrices.entries) {
        final store = storeById[e.key];
        if (store != null && (bestPrice == null || e.value < bestPrice)) {
          best = store;
          bestPrice = e.value;
        }
      }
      lines.add(
        ShoppingLine(
          row: row,
          item: item,
          storeLinePrices: linePrices,
          bestStore: best,
        ),
      );
    }

    // Basket total per store. Stores are only ranked if they priced at least
    // one line; a line a store has no price for is estimated with the average
    // of the prices other stores quoted for it.
    final totals = <StoreTotal>[];
    for (final store in stores) {
      var total = 0.0;
      var estimated = 0;
      var priced = 0;
      for (final line in lines) {
        final own = line.storeLinePrices[store.id];
        if (own != null) {
          total += own;
          priced++;
        } else if (line.storeLinePrices.isNotEmpty) {
          final prices = line.storeLinePrices.values;
          total += prices.reduce((a, b) => a + b) / prices.length;
          estimated++;
        }
      }
      if (priced > 0) {
        totals.add(
          StoreTotal(store: store, total: total, estimatedLines: estimated),
        );
      }
    }
    // Stores that priced every line outrank partial ones: an estimate should
    // never make a store look like the "runner-up" of a fully priced basket.
    totals.sort((a, b) {
      final partial =
          (a.estimatedLines > 0 ? 1 : 0) - (b.estimatedLines > 0 ? 1 : 0);
      return partial != 0 ? partial : a.total.compareTo(b.total);
    });
    return CartComparison(lines: lines, totals: totals);
  }

  // ---- Commands ------------------------------------------------------------

  Future<void> addManual(int itemId, double qty) async {
    final unit = await _db.cheapestUnitPrice(itemId);
    await _db
        .into(_db.shoppingListItems)
        .insert(
          ShoppingListItemsCompanion.insert(
            itemId: itemId,
            neededQty: qty,
            estimatedPrice: Value(unit == null ? null : unit * qty),
            source: ListSource.manual,
          ),
        );
  }

  Future<void> setChecked(int id, bool checked) =>
      (_db.update(_db.shoppingListItems)..where((s) => s.id.equals(id))).write(
        ShoppingListItemsCompanion(isChecked: Value(checked)),
      );

  Future<void> setEstimatedPrice(int id, double? price) =>
      (_db.update(_db.shoppingListItems)..where((s) => s.id.equals(id))).write(
        ShoppingListItemsCompanion(estimatedPrice: Value(price)),
      );

  /// Moves ticked (bought) rows off the active list into the archive.
  Future<int> archiveChecked() =>
      (_db.update(_db.shoppingListItems)..where(
            (s) => s.isChecked.equals(true) & s.archivedAt.isNull(),
          ))
          .write(ShoppingListItemsCompanion(archivedAt: Value(DateTime.now())));

  Future<void> archive(int id) =>
      (_db.update(_db.shoppingListItems)..where((s) => s.id.equals(id))).write(
        ShoppingListItemsCompanion(
          isChecked: const Value(true),
          archivedAt: Value(DateTime.now()),
        ),
      );

  Future<void> unarchive(int id) =>
      (_db.update(_db.shoppingListItems)..where((s) => s.id.equals(id))).write(
        const ShoppingListItemsCompanion(
          isChecked: Value(false),
          archivedAt: Value(null),
        ),
      );

  Future<void> clearArchive() => (_db.delete(
    _db.shoppingListItems,
  )..where((s) => s.archivedAt.isNotNull())).go();

  /// Changes the quantity; the estimate is for the whole row, so it scales.
  Future<void> setQty(int id, double qty) => _db.transaction(() async {
    final row = await (_db.select(
      _db.shoppingListItems,
    )..where((s) => s.id.equals(id))).getSingle();
    final price = row.estimatedPrice;
    await (_db.update(
      _db.shoppingListItems,
    )..where((s) => s.id.equals(id))).write(
      ShoppingListItemsCompanion(
        neededQty: Value(qty),
        estimatedPrice: Value(
          price == null || row.neededQty <= 0
              ? price
              : price * qty / row.neededQty,
        ),
      ),
    );
  });

  /// Re-inserts a removed row (undo), keeping its original id.
  Future<void> restore(ShoppingListItem row) =>
      _db.into(_db.shoppingListItems).insertOnConflictUpdate(row);

  Future<void> remove(int id) =>
      (_db.delete(_db.shoppingListItems)..where((s) => s.id.equals(id))).go();

  /// Atomically records a purchase: ledger row, FIFO stock batches, price
  /// observations (when [supermarketId] is known) and, for lines that came from
  /// the shopping list, removes them from it. Returns the purchase log id.
  Future<int> logPurchase({
    required String storeName,
    required List<CheckoutLine> lines,
    int? supermarketId,
    DateTime? purchasedAt,
    double? totalOverride,
  }) => _db.transaction(() async {
    final total = roundToCents(
      totalOverride ?? lines.fold<double>(0, (s, l) => s + l.pricePaid),
    );
    final logId = await _db
        .into(_db.purchaseLogs)
        .insert(
          PurchaseLogsCompanion.insert(
            storeName: storeName,
            totalAmount: total,
            purchasedAt: purchasedAt ?? DateTime.now(),
          ),
        );
    for (final line in lines) {
      final item = await (_db.select(
        _db.items,
      )..where((i) => i.id.equals(line.itemId))).getSingle();
      await _db
          .into(_db.stockBatches)
          .insert(
            StockBatchesCompanion.insert(
              itemId: line.itemId,
              purchaseLogId: Value(logId),
              initialQty: line.qty,
              remainingQty: line.qty,
              pricePaid: line.pricePaid,
              expiresAt: Value(line.expiresAt),
              createdAt: Value(purchasedAt ?? DateTime.now()),
            ),
          );
      await _db.pruneAutoRestock(line.itemId);
      if (supermarketId != null) {
        await _db.recordPriceObservation(
          itemId: item.id,
          supermarketId: supermarketId,
          packQty: line.qty,
          baseUnit: item.baseUnit,
          pricePaid: line.pricePaid,
          barcode: item.barcode,
          observedAt: purchasedAt,
        );
      }
      if (line.shoppingItemId != null) {
        await archive(line.shoppingItemId!);
      }
    }
    return logId;
  });

  /// Checkout of the shopping list at [storeId].
  Future<int> checkoutAndLogPurchase(
    int storeId,
    List<CheckoutLine> confirmedLines,
  ) async {
    final store = await (_db.select(
      _db.supermarkets,
    )..where((s) => s.id.equals(storeId))).getSingle();
    return logPurchase(
      storeName: store.displayName,
      supermarketId: storeId,
      lines: confirmedLines,
    );
  }
}
