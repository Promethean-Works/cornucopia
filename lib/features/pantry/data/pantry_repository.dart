import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/pantry_models.dart';

/// A scanned pack: size in the item's base unit and price per pack, if known.
typedef ScanPack = ({double qty, double? price});

class PantryRepository {
  PantryRepository(this._db);
  final AppDatabase _db;

  // ---- Product Type Methods --------------------------------------------------

  /// Creates a new product type or returns existing one with the same name.
  Future<int> getOrCreateProductType({
    required String name,
    required String pantrySection,
    required BaseUnit baseUnit,
  }) async {
    final existing = await (_db.select(
      _db.productTypes,
    )..where((pt) => pt.name.equals(name.trim()))).getSingleOrNull();
    if (existing != null) return existing.id;
    return _db
        .into(_db.productTypes)
        .insert(
          ProductTypesCompanion.insert(
            name: name.trim(),
            pantrySection: pantrySection,
            baseUnit: baseUnit,
          ),
        );
  }

  Future<List<ProductType>> allProductTypes() => (_db.select(
    _db.productTypes,
  )..orderBy([(pt) => OrderingTerm.asc(pt.name)])).get();

  Stream<List<ProductType>> watchProductTypes() => (_db.select(
    _db.productTypes,
  )..orderBy([(pt) => OrderingTerm.asc(pt.name)])).watch();

  Future<ProductType?> findProductTypeByName(String name) =>
      (_db.select(_db.productTypes)
            ..where((pt) => pt.name.lower().equals(name.trim().toLowerCase())))
          .getSingleOrNull();
  Future<ProductType?> findProductTypeById(int id) => (_db.select(
    _db.productTypes,
  )..where((pt) => pt.id.equals(id))).getSingleOrNull();

  Future<void> updateProductType(ProductType productType) =>
      _db.update(_db.productTypes).replace(productType);

  Future<void> deleteProductType(int id) =>
      (_db.delete(_db.productTypes)..where((pt) => pt.id.equals(id))).go();

  /// Adds an item with an optional product type, creating the product type if needed.
  Future<int> addItemWithProductType({
    required String name,
    required String pantrySection,
    required FinanceCategory financeCategory,
    required BaseUnit baseUnit,
    String? barcode,
    double minStockQty = 0,
    bool autoRestock = false,
    double defaultRestockQty = 1,
    String? productTypeName,
  }) async {
    int? productTypeId;
    if (productTypeName != null && productTypeName.trim().isNotEmpty) {
      productTypeId = await getOrCreateProductType(
        name: productTypeName.trim(),
        pantrySection: pantrySection,
        baseUnit: baseUnit,
      );
    }
    return _db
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
            productTypeId: Value(productTypeId),
          ),
        );
  }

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

  /// Aggregated pantry view grouped by product type.
  Stream<List<ProductTypeEntry>> watchPantryByProductType() => _db
      .watchComputed({_db.items, _db.stockBatches, _db.productTypes}, () async {
        final items = await (_db.select(
          _db.items,
        )..orderBy([(i) => OrderingTerm.asc(i.name)])).get();
        final batches =
            await (_db.select(_db.stockBatches)..orderBy([
                  (b) => OrderingTerm.desc(b.createdAt),
                  (b) => OrderingTerm.desc(b.id),
                ]))
                .get();
        final productTypes = await _db.allProductTypes();
        final productTypeMap = {for (final pt in productTypes) pt.id: pt};

        final now = DateTime.now();

        // Build pantry entries per item
        final Map<int, PantryEntry> entriesByItem = {};
        for (final item in items) {
          final mine = batches.where((b) => b.itemId == item.id).toList();
          final live = mine.where((b) => b.remainingQty > 0);
          final expiries =
              live.map((b) => b.expiresAt).whereType<DateTime>().toList()
                ..sort();
          entriesByItem[item.id] = PantryEntry(
            item: item,
            totalQty: live.fold<double>(0, (s, b) => s + b.remainingQty),
            nextExpiry: expiries.isEmpty ? null : expiries.first,
            latestPrice: mine.isEmpty ? null : mine.first.pricePaid,
            now: now,
          );
        }

        // Group by product type
        final Map<int, List<PantryEntry>> byProductType = {};
        final List<PantryEntry> ungrouped = [];

        for (final entry in entriesByItem.values) {
          final ptId = entry.item.productTypeId;
          if (ptId != null && productTypeMap.containsKey(ptId)) {
            byProductType.putIfAbsent(ptId, () => []).add(entry);
          } else {
            ungrouped.add(entry);
          }
        }

        // Build product type entries
        final List<ProductTypeEntry> result = [];

        for (final entry in byProductType.entries) {
          final ptId = entry.key;
          final itemEntries = entry.value;
          final pt = productTypeMap[ptId]!;
          final totalQty = itemEntries.fold<double>(
            0,
            (s, e) => s + e.totalQty,
          );
          final expiries =
              itemEntries
                  .map((e) => e.nextExpiry)
                  .whereType<DateTime>()
                  .toList()
                ..sort();
          result.add(
            ProductTypeEntry(
              productType: pt,
              totalQty: totalQty,
              nextExpiry: expiries.isEmpty ? null : expiries.first,
              items: itemEntries,
              now: now,
            ),
          );
        }

        // Add ungrouped items as "Other" pseudo-type
        if (ungrouped.isNotEmpty) {
          final totalQty = ungrouped.fold<double>(0, (s, e) => s + e.totalQty);
          final expiries =
              ungrouped.map((e) => e.nextExpiry).whereType<DateTime>().toList()
                ..sort();
          // Create a synthetic product type for ungrouped items
          result.add(
            ProductTypeEntry(
              productType: ProductType(
                id: -1,
                name: 'Other',
                pantrySection: 'Pantry',
                baseUnit: BaseUnit.pcs,
                createdAt: DateTime.now(),
              ),
              totalQty: totalQty,
              nextExpiry: expiries.isEmpty ? null : expiries.first,
              items: ungrouped,
              now: now,
            ),
          );
        }

        // Sort by name
        result.sort((a, b) => a.productType.name.compareTo(b.productType.name));
        return result;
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

  /// One scanned pack of [itemId]: its size in the item's base unit and, when
  /// known, what it cost. Both come from the price last logged for [barcode]
  /// (else for any of the item's barcodes); with no logged price, the size is
  /// that of the newest stock batch, else 1, and the price is unknown.
  Future<ScanPack> scanPack(int itemId, {String? barcode}) async {
    final observed = await _lastObservation(itemId, barcode);
    if (observed != null) {
      return (qty: observed.packQty, price: observed.pricePaid);
    }
    final newest =
        await (_db.select(_db.stockBatches)
              ..where(
                (b) =>
                    b.itemId.equals(itemId) & b.initialQty.isBiggerThanValue(0),
              )
              ..orderBy([
                (b) => OrderingTerm.desc(b.createdAt),
                (b) => OrderingTerm.desc(b.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    return (qty: newest?.initialQty ?? 1, price: null);
  }

  /// The price last logged for [barcode] of [itemId], else for any of its
  /// barcodes.
  Future<PriceObservation?> _lastObservation(
    int itemId,
    String? barcode,
  ) async {
    final observations =
        await (_db.select(_db.priceObservations)
              ..where(
                (o) => o.itemId.equals(itemId) & o.packQty.isBiggerThanValue(0),
              )
              ..orderBy([
                (o) => OrderingTerm.desc(o.observedAt),
                (o) => OrderingTerm.desc(o.id),
              ]))
            .get();
    return observations.where((o) => o.barcode == barcode).firstOrNull ??
        observations.firstOrNull;
  }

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

  /// Adds [packs] scanned packs of [itemId] as one stock batch, priced from
  /// [scanPack] to the cent, and logs that pack price again, at the same
  /// store, as a new observation for [barcode]: the purchase becomes the
  /// latest price. With no logged price the batch costs €0 and no price is
  /// logged. Returns the quantity added and its price.
  Future<ScanPack> addScannedPacks(
    int itemId, {
    required int packs,
    String? barcode,
  }) => _db.transaction(() async {
    final observed = await _lastObservation(itemId, barcode);
    final pack = await scanPack(itemId, barcode: barcode);
    final qty = pack.qty * packs;
    final price = pack.price == null
        ? null
        : (pack.price! * packs * 100).round() / 100;
    await addStockBatch(itemId: itemId, qty: qty, pricePaid: price ?? 0);
    if (observed != null) {
      await _db.recordPriceObservation(
        itemId: itemId,
        supermarketId: observed.supermarketId,
        packQty: observed.packQty,
        baseUnit: observed.baseUnit,
        pricePaid: observed.pricePaid,
        isPromo: observed.isPromo,
        barcode: barcode ?? observed.barcode,
      );
    }
    return (qty: qty, price: price);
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
