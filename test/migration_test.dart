// Schema migration tests.
//
// `drift_schemas/` holds a JSON snapshot of every released schema and
// `test/generated_migrations/` is generated from it. After bumping
// `schemaVersion`, dump the new schema and regenerate (see
// docs/data-model.md), then add a data test below for the new step.

import 'package:cornucopia/core/database/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;
  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  const current = 5;

  test('the latest schema snapshot is the app schema version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, current);
    expect(
      GeneratedHelper.versions.last,
      current,
      reason: 'Run `dart run drift_dev schema dump` after bumping the schema.',
    );
  });

  test('a fresh install matches the generated schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.validateDatabaseSchema();
  });

  for (final from in GeneratedHelper.versions.where((v) => v < current)) {
    test('v$from upgrades to v$current with the expected schema', () async {
      final db = AppDatabase(await verifier.startAt(from));
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, current);
    });
  }

  test('v1 data survives the upgrade to the current schema', () async {
    final schema = await verifier.schemaAt(1);
    // 2026-12-01T00:00:00Z; drift stores DateTime as unix seconds.
    const created = 1764547200;
    schema.rawDatabase
      ..execute(
        "INSERT INTO supermarkets (id, slug, display_name, logo_color) "
        "VALUES (1, 'lidl', 'Lidl', '#0050AA')",
      )
      ..execute(
        'INSERT INTO items (id, name, barcode, pantry_section, '
        'finance_category, base_unit, min_stock_qty, auto_restock, '
        'default_restock_qty, created_at) '
        "VALUES (1, 'Rice', '5601234567890', 'Pantry', 'groceries_food', "
        "'g', 500, 1, 1000, $created)",
      )
      ..execute(
        'INSERT INTO stock_batches (id, item_id, purchase_log_id, initial_qty, '
        'remaining_qty, price_paid, expires_at, created_at) '
        'VALUES (1, 1, NULL, 1000, 750, 1.29, NULL, $created)',
      )
      ..execute(
        'INSERT INTO shopping_list_items (id, item_id, needed_qty, '
        'estimated_price, preferred_supermarket_id, source, recipe_id, '
        'is_checked, created_at) '
        "VALUES (1, 1, 1000, 1.29, 1, 'low_stock_auto', NULL, 1, $created)",
      );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, current);

    final item = await db.select(db.items).getSingle();
    expect(item.name, 'Rice');
    expect(item.barcode, '5601234567890');
    expect(item.baseUnit, BaseUnit.g);
    expect(item.financeCategory, FinanceCategory.groceriesFood);
    expect(item.minStockQty, 500);
    expect(item.autoRestock, isTrue);

    final batch = await db.select(db.stockBatches).getSingle();
    expect(batch.remainingQty, 750);
    expect(batch.pricePaid, 1.29);

    final row = await db.select(db.shoppingListItems).getSingle();
    expect(row.neededQty, 1000);
    expect(row.source, ListSource.lowStockAuto);
    expect(row.isChecked, isTrue);
    expect(row.archivedAt, isNull);
    expect(
      row.createdAt.toUtc(),
      DateTime.fromMillisecondsSinceEpoch(created * 1000, isUtc: true),
    );

    // The bare v1 schema has only the store inserted above; guards against a
    // future onUpgrade that re-seeds and duplicates the user's stores.
    expect((await db.allSupermarkets()).map((s) => s.slug), ['lidl']);
  });
  test('v3 items survive the upgrade to v4 and can join a product type',
      () async {
    final schema = await verifier.schemaAt(3);
    const created = 1764547200;
    schema.rawDatabase.execute(
      'INSERT INTO items (id, name, barcode, pantry_section, '
      'finance_category, base_unit, min_stock_qty, auto_restock, '
      'default_restock_qty, created_at) '
      "VALUES (1, 'Rice', '5601234567890', 'Pantry', 'groceries_food', "
      "'g', 500, 1, 1000, $created)",
    );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 4);

    final item = await db.select(db.items).getSingle();
    expect(item.name, 'Rice');
    expect(item.minStockQty, 500);
    expect(item.productTypeId, isNull);

    final typeId = await db.into(db.productTypes).insert(
          ProductTypesCompanion.insert(
            name: 'Long-grain Rice',
            pantrySection: 'Pantry',
            baseUnit: BaseUnit.g,
          ),
        );
    await (db.update(db.items)..where((i) => i.id.equals(1)))
        .write(ItemsCompanion(productTypeId: Value(typeId)));
    expect((await db.select(db.items).getSingle()).productTypeId, typeId);
    expect((await db.select(db.productTypes).getSingle()).createdAt,
        isA<DateTime>());

    // Deleting the type unlinks the item rather than deleting it.
    await db.delete(db.productTypes).go();
    expect((await db.select(db.items).getSingle()).productTypeId, isNull);
  });
  test('v4 data survives the upgrade to v5, which adds tiny_plates_cache',
      () async {
    final schema = await verifier.schemaAt(4);
    const created = 1764547200;
    schema.rawDatabase
      ..execute(
        'INSERT INTO product_types (id, name, pantry_section, base_unit, '
        "created_at) VALUES (1, 'Long-grain Rice', 'Pantry', 'g', $created)",
      )
      ..execute(
        'INSERT INTO items (id, name, barcode, pantry_section, '
        'finance_category, base_unit, min_stock_qty, auto_restock, '
        'default_restock_qty, product_type_id, created_at) '
        "VALUES (1, 'Rice', '5601234567890', 'Pantry', 'groceries_food', "
        "'g', 500, 1, 1000, 1, $created)",
      )
      ..execute(
        'INSERT INTO product_cache (barcode, json, fetched_at) '
        "VALUES ('5601234567890', '{}', $created)",
      );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, current);

    final item = await db.select(db.items).getSingle();
    expect(item.name, 'Rice');
    expect(item.productTypeId, 1);
    expect((await db.select(db.productTypes).getSingle()).name,
        'Long-grain Rice');
    expect(await db.select(db.productCache).get(), hasLength(1));

    // The new table starts empty and accepts rows.
    expect(await db.select(db.tinyPlatesCache).get(), isEmpty);
    await db.into(db.tinyPlatesCache).insert(
          TinyPlatesCacheCompanion.insert(
            key: 'recipe:1',
            json: '{}',
            expiresAt: created + 86400,
          ),
        );
    expect(
      (await db.select(db.tinyPlatesCache).getSingle()).key,
      'recipe:1',
    );
  });
}
