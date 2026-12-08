import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Supermarkets,
    Items,
    ProductTypes,
    PurchaseLogs,
    StockBatches,
    PriceObservations,
    Recipes,
    RecipeIngredients,
    ShoppingListItems,
    ProductCache,
    ReceiptAliases,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Use [AppDatabase.new] with a `NativeDatabase.memory()` in tests.
  AppDatabase(super.e);

  /// Opens the on-device database file at [path] (see [defaultPath]).
  AppDatabase.onDevice(String path)
      : super(
          driftDatabase(
            name: 'cornucopia',
            native: DriftNativeOptions(databasePath: () async => path),
          ),
        );

  static Future<String> defaultPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'cornucopia.sqlite');
  }

  @override
  int get schemaVersion => 5;

  static const _seedSupermarkets = <(String, String, String)>[
    ('continente', 'Continente', '#E30613'),
    ('pingo_doce', 'Pingo Doce', '#78BE20'),
    ('lidl', 'Lidl', '#0050AA'),
    ('mercadona', 'Mercadona', '#007A33'),
    ('auchan', 'Auchan', '#E2001A'),
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await batch((b) {
            b.insertAll(supermarkets, [
              for (final s in _seedSupermarkets)
                SupermarketsCompanion.insert(
                  slug: s.$1,
                  displayName: s.$2,
                  logoColor: s.$3,
                ),
            ]);
          });
        },
        onUpgrade: (m, from, to) async {
          // v2 briefly shipped multiple shopping lists; that was dropped, its
          // leftover table/column are harmless and left in place.
          if (from < 3) {
            await m.addColumn(
                shoppingListItems, shoppingListItems.archivedAt);
          }
          // v4: Add ProductTypes table and productTypeId column to Items.
          if (from < 4) {
            await m.addColumn(items, items.productTypeId);
            // ProductTypes table will be created by createAll() on fresh installs.
            // For existing DBs, we need to create it manually.
            await customStatement('''
              CREATE TABLE IF NOT EXISTS product_types (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL UNIQUE,
                pantry_section TEXT NOT NULL,
                base_unit TEXT NOT NULL,
                created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
              )
            ''');
          }
          // v5: Fix product_types created_at DEFAULT (was missing in v4 migration).
          if (from < 5) {
            // Recreate product_types table with proper DEFAULT for created_at.
            // SQLite doesn't support ALTER COLUMN to add DEFAULT, so we recreate.
            await customStatement('''
              CREATE TABLE product_types_new (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL UNIQUE,
                pantry_section TEXT NOT NULL,
                base_unit TEXT NOT NULL,
                created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
              )
            ''');
            await customStatement('''
              INSERT INTO product_types_new (id, name, pantry_section, base_unit, created_at)
              SELECT id, name, pantry_section, base_unit,
                     COALESCE(created_at, strftime('%s', 'now'))
              FROM product_types
            ''');
            await customStatement('DROP TABLE product_types');
            await customStatement('ALTER TABLE product_types_new RENAME TO product_types');
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // -------------------------------------------------------------------------
  // Reactive helper
  // -------------------------------------------------------------------------

  /// Re-runs [compute] every time any of [tables] changes (and once on listen).
  ///
  /// Lets repositories build rich aggregate streams in plain Dart on top of
  /// Drift's own table-update tracking.
  Stream<T> watchComputed<T>(
    Set<ResultSetImplementation<dynamic, dynamic>> tables,
    Future<T> Function() compute,
  ) {
    return customSelect('SELECT 1', readsFrom: tables)
        .watch()
        .asyncMap((_) => compute());
  }

  // -------------------------------------------------------------------------
  // Shared queries
  // -------------------------------------------------------------------------
  Future<List<Supermarket>> allSupermarkets() =>
      (select(supermarkets)..orderBy([(s) => OrderingTerm.asc(s.id)])).get();

  Stream<List<Supermarket>> watchSupermarkets() =>
      (select(supermarkets)..orderBy([(s) => OrderingTerm.asc(s.id)])).watch();

  Future<List<ProductType>> allProductTypes() =>
      (select(productTypes)..orderBy([(pt) => OrderingTerm.asc(pt.name)])).get();

  Future<double> totalRemaining(int itemId) async {
    final sum = stockBatches.remainingQty.sum();
    final row = await (selectOnly(stockBatches)
          ..addColumns([sum])
          ..where(stockBatches.itemId.equals(itemId)))
        .getSingle();
    return row.read(sum) ?? 0;
  }

  /// Latest observation for [itemId] at each supermarket, keyed by supermarket id.
  Future<Map<int, PriceObservation>> latestPricesFor(int itemId) async {
    final rows = await (select(priceObservations)
          ..where((o) => o.itemId.equals(itemId))
          ..orderBy([
            (o) => OrderingTerm.desc(o.observedAt),
            (o) => OrderingTerm.desc(o.id),
          ]))
        .get();
    final latest = <int, PriceObservation>{};
    for (final o in rows) {
      latest.putIfAbsent(o.supermarketId, () => o);
    }
    return latest;
  }

  /// Cheapest latest unit price (per base unit) for [itemId], if any is known.
  Future<double?> cheapestUnitPrice(int itemId) async {
    final latest = await latestPricesFor(itemId);
    if (latest.isEmpty) return null;
    return latest.values.map((o) => o.unitPrice).reduce((a, b) => a < b ? a : b);
  }

  /// Adds [qty] of [itemId] to the shopping list, merging into an existing
  /// unchecked row with the same source (and recipe) instead of duplicating.
  Future<void> upsertShoppingEntry({
    required int itemId,
    required double qty,
    required ListSource source,
    int? recipeId,
  }) async {
    final unit = await cheapestUnitPrice(itemId);
    final estimate = unit == null ? null : unit * qty;

    final existing = await (select(shoppingListItems)
          ..where((s) =>
              s.itemId.equals(itemId) &
              s.isChecked.equals(false) &
              s.source.equals(source.value) &
              (recipeId == null ? s.recipeId.isNull() : s.recipeId.equals(recipeId))))
        .getSingleOrNull();

    if (existing != null) {
      await (update(shoppingListItems)..where((s) => s.id.equals(existing.id)))
          .write(ShoppingListItemsCompanion(
        neededQty: Value(qty),
        estimatedPrice: Value(estimate),
      ));
    } else {
      await into(shoppingListItems).insert(ShoppingListItemsCompanion.insert(
        itemId: itemId,
        neededQty: qty,
        estimatedPrice: Value(estimate),
        source: source,
        recipeId: Value(recipeId),
      ));
    }
  }

  /// Drops unchecked auto-restock entries for [itemId] once stock is back at or
  /// above its minimum (e.g. after adding stock or checking out).
  Future<void> pruneAutoRestock(int itemId) async {
    final item = await (select(items)..where((i) => i.id.equals(itemId))).getSingleOrNull();
    if (item == null) return;
    if (await totalRemaining(itemId) >= item.minStockQty) {
      await (delete(shoppingListItems)
            ..where((s) =>
                s.itemId.equals(itemId) &
                s.isChecked.equals(false) &
                s.source.equals(ListSource.lowStockAuto.value)))
          .go();
    }
  }

  Future<void> recordPriceObservation({
    required int itemId,
    required int supermarketId,
    required double packQty,
    required BaseUnit baseUnit,
    required double pricePaid,
    String? barcode,
    bool isPromo = false,
    DateTime? observedAt,
  }) async {
    if (packQty <= 0) return;
    await into(priceObservations).insert(PriceObservationsCompanion.insert(
      itemId: Value(itemId),
      barcode: Value(barcode),
      supermarketId: supermarketId,
      packQty: packQty,
      baseUnit: baseUnit,
      pricePaid: pricePaid,
      unitPrice: pricePaid / packQty,
      isPromo: Value(isPromo),
      observedAt: Value(observedAt ?? DateTime.now()),
    ));
  }
}
