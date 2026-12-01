import 'dart:io';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/core/utils/quantity_parser.dart';
import 'package:cornucopia/features/ledger/data/finance_export_service.dart';
import 'package:cornucopia/features/ledger/data/ledger_repository.dart';
import 'package:cornucopia/features/pantry/data/pantry_repository.dart';
import 'package:cornucopia/features/recipes/data/recipe_repository.dart';
import 'package:cornucopia/features/scanner/data/receipt_parser.dart';
import 'package:cornucopia/features/settings/data/backup_service.dart';
import 'package:cornucopia/features/settings/data/sample_data_service.dart';
import 'package:cornucopia/features/shopping/data/shopping_repository.dart';
import 'package:cornucopia/features/shopping/domain/shopping_models.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  regressions();
  late AppDatabase db;
  late PantryRepository pantry;
  late RecipeRepository recipes;
  late ShoppingRepository shopping;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    pantry = PantryRepository(db);
    recipes = RecipeRepository(db, pantry);
    shopping = ShoppingRepository(db);
  });
  tearDown(() => db.close());

  Future<int> milk({bool auto = true}) => pantry.addItem(
        name: 'Whole Milk',
        pantrySection: 'Fridge',
        financeCategory: FinanceCategory.groceriesFood,
        baseUnit: BaseUnit.ml,
        minStockQty: 1000,
        autoRestock: auto,
        defaultRestockQty: 2000,
      );

  test('seeds the five supermarkets', () async {
    final stores = await db.allSupermarkets();
    expect(stores.map((s) => s.slug),
        ['continente', 'pingo_doce', 'lidl', 'mercadona', 'auchan']);
  });

  group('FIFO consumption', () {
    test('drains earliest-expiring batch first, NULL expiry last', () async {
      final id = await milk(auto: false);
      final now = DateTime.now();
      await pantry.addStockBatch(itemId: id, qty: 500, pricePaid: 1); // no expiry
      await pantry.addStockBatch(
          itemId: id, qty: 500, pricePaid: 1, expiresAt: now.add(const Duration(days: 9)));
      await pantry.addStockBatch(
          itemId: id, qty: 500, pricePaid: 1, expiresAt: now.add(const Duration(days: 2)));

      final taken = await pantry.consumeItemFifo(id, 700);
      expect(taken, 700);

      final rows = await (db.select(db.stockBatches)
            ..orderBy([(b) => OrderingTerm.asc(b.id)]))
          .get();
      expect(rows.map((b) => b.remainingQty), [500, 300, 0]);
    });

    test('over-consumption is capped at available stock', () async {
      final id = await milk(auto: false);
      await pantry.addStockBatch(itemId: id, qty: 300, pricePaid: 1);
      expect(await pantry.consumeItemFifo(id, 1000), 300);
      expect(await db.totalRemaining(id), 0);
    });

    test('falling below minimum queues one auto-restock row, priced from cheapest store',
        () async {
      final id = await milk();
      final lidl = (await db.allSupermarkets()).firstWhere((s) => s.slug == 'lidl');
      await db.recordPriceObservation(
          itemId: id, supermarketId: lidl.id, packQty: 2000, baseUnit: BaseUnit.ml, pricePaid: 1.70);
      await pantry.addStockBatch(itemId: id, qty: 1500, pricePaid: 1.5);

      await pantry.consumeItemFifo(id, 1000); // 500 left < 1000
      await pantry.consumeItemFifo(id, 100); // still low: must update, not duplicate

      final rows = await db.select(db.shoppingListItems).get();
      expect(rows, hasLength(1));
      expect(rows.single.source, ListSource.lowStockAuto);
      // deficit = max(1000 - 400, 2000) = 2000 ml -> 2000 * (1.70 / 2000)
      expect(rows.single.neededQty, 2000);
      expect(rows.single.estimatedPrice, closeTo(1.70, 1e-9));
    });

    test('no auto-restock when disabled or stock is sufficient', () async {
      final id = await milk(auto: false);
      await pantry.addStockBatch(itemId: id, qty: 1500, pricePaid: 1);
      await pantry.consumeItemFifo(id, 1400);
      expect(await db.select(db.shoppingListItems).get(), isEmpty);
    });
  });

  group('recipe matcher', () {
    test('ranks by match %, expiring, then prep time; computes cost & missing', () async {
      Future<int> item(String n, BaseUnit u) => pantry.addItem(
          name: n,
          pantrySection: 'Pantry',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: u);
      final rice = await item('Rice', BaseUnit.g);
      final mush = await item('Mushrooms', BaseUnit.g);
      final cheese = await item('Cheese', BaseUnit.g);

      await pantry.addStockBatch(itemId: rice, qty: 1000, pricePaid: 2.0);
      await pantry.addStockBatch(
          itemId: mush,
          qty: 250,
          pricePaid: 2.5,
          expiresAt: DateTime.now().add(const Duration(days: 2)));

      final full = await recipes.createRecipe(
        title: 'Risotto',
        prepMinutes: 30,
        servings: 2,
        steps: ['cook'],
        ingredients: [
          RecipeDraftIngredient(rice, 200),
          RecipeDraftIngredient(mush, 250),
        ],
      );
      final partial = await recipes.createRecipe(
        title: 'Cheesy rice',
        prepMinutes: 10,
        servings: 1,
        steps: [],
        ingredients: [
          RecipeDraftIngredient(rice, 100),
          RecipeDraftIngredient(cheese, 50),
        ],
      );

      final list = await recipes.watchCookableRecipes().first;
      expect(list.map((m) => m.recipe.id), [full, partial]);

      final risotto = list.first;
      expect(risotto.matchPercentage, 100);
      expect(risotto.usesExpiringSoon, isTrue);
      // rice 200 * 0.002 + mushrooms 250 * 0.01 = 0.4 + 2.5 = 2.9 -> /2 servings
      expect(risotto.costPerServing, closeTo(1.45, 1e-9));

      final cheesy = list.last;
      expect(cheesy.matchPercentage, 50);
      expect(cheesy.missingCount, 1);

      expect(await recipes.addMissingToShoppingList(partial), 1);
      expect(await recipes.addMissingToShoppingList(partial), 1); // idempotent
      final rows = await db.select(db.shoppingListItems).get();
      expect(rows, hasLength(1));
      expect(rows.single.source, ListSource.recipeMissing);
      expect(rows.single.neededQty, 50);
      expect(rows.single.recipeId, partial);

      await recipes.cook(full);
      expect(await db.totalRemaining(rice), 800);
      expect(await db.totalRemaining(mush), 0);
    });
  });

  group('cart comparison & checkout', () {
    test('finds cheapest store, savings vs runner-up and checks out atomically', () async {
      final sample = SampleDataService(db);
      await sample.load();
      final milkItem = await pantry.findByName('Whole Milk');
      final oil = await pantry.findByName('Extra Virgin Olive Oil');
      await shopping.addManual(milkItem!.id, 2000);
      await shopping.addManual(oil!.id, 750);

      final cart = await shopping.watchCartComparison().first;
      expect(cart.cheapest!.store.slug, 'lidl');
      // lidl: 1.70 + 6.99 ; continente: 1.98 + 7.99
      expect(cart.cheapest!.total, closeTo(8.69, 1e-9));
      expect(cart.runnerUp!.store.slug, 'continente');
      expect(cart.savings, closeTo(1.28, 1e-9));
      expect(cart.lines.first.bestStore!.slug, 'lidl');

      final lidl = cart.cheapest!.store;
      final before = await db.totalRemaining(milkItem.id);
      final logId = await shopping.checkoutAndLogPurchase(lidl.id, [
        for (final l in cart.lines)
          CheckoutLine(
              itemId: l.item.id,
              qty: l.row.neededQty,
              pricePaid: l.displayPrice!,
              shoppingItemId: l.row.id),
      ]);

      final log = await (db.select(db.purchaseLogs)..where((t) => t.id.equals(logId))).getSingle();
      expect(log.storeName, 'Lidl');
      expect(log.totalAmount, closeTo(8.69, 1e-9));
      expect(log.financeExported, isFalse);
      expect(await db.totalRemaining(milkItem.id), before + 2000);
      final left = await db.select(db.shoppingListItems).get();
      expect(left.every((r) => r.archivedAt != null && r.isChecked), isTrue);
      expect((await shopping.watchCartComparison().first).lines, isEmpty);
      expect(await shopping.watchArchived().first, hasLength(left.length));
      await shopping.unarchive(left.first.id);
      expect((await shopping.watchCartComparison().first).lines, hasLength(1));
      final batches = await (db.select(db.stockBatches)..where((b) => b.purchaseLogId.equals(logId))).get();
      expect(batches, hasLength(2));
    });
  });

  group('finance bridge', () {
    test('splits sum to the receipt total and export matches the v1 contract', () async {
      final food = await milk(auto: false);
      final soap = await pantry.addItem(
          name: 'Dish Soap',
          pantrySection: 'Household',
          financeCategory: FinanceCategory.householdCleaning,
          baseUnit: BaseUnit.ml);
      final conti = (await db.allSupermarkets()).first;
      final id = await shopping.logPurchase(
        storeName: 'Continente Modelo',
        supermarketId: conti.id,
        purchasedAt: DateTime.utc(2026, 11, 30, 10, 15),
        totalOverride: 42.85, // differs from line sum (8.50 + 34.00)
        lines: [
          CheckoutLine(itemId: food, qty: 2000, pricePaid: 34.00),
          CheckoutLine(itemId: soap, qty: 500, pricePaid: 8.50),
        ],
      );

      final export = FinanceExportService(db, LedgerRepository(db));
      final json = await export.buildPayload(now: DateTime.utc(2026, 11, 30, 22, 26));
      expect(json['schema_version'], '1.0');
      expect(json['source_app'], 'cornucopia');
      expect(json['exported_at'], '2026-11-30T22:26:00.000Z');
      final tx = (json['transactions'] as List).single as Map<String, dynamic>;
      expect(tx['external_id'], 'cornucopia_$id');
      expect(tx['merchant_name'], 'Continente Modelo');
      expect(tx['currency'], 'EUR');
      expect(tx['total_amount'], 42.85);
      final splits = tx['category_splits'] as List;
      final sum = splits.fold<double>(0, (s, e) => s + (e['amount'] as double));
      expect(sum, closeTo(42.85, 1e-9));
      expect(splits.map((e) => e['finance_category']).toSet(),
          {'groceries_food', 'household_cleaning'});
      expect(await export.pendingCount(), 1);
    });

    test('splitAmount falls back to groceries_food with no batches', () {
      expect(LedgerRepository.splitAmount(10, {}), {FinanceCategory.groceriesFood: 10});
    });
  });

  group('price pack import', () {
    test('imports, creates missing items, and is idempotent', () async {
      final backup = BackupService(db, pantry);
      final pack = {
        'type': 'cornucopia_price_pack',
        'observations': [
          {
            'barcode': '5601234567890',
            'item_name': 'Olive Oil',
            'supermarket': 'lidl',
            'pack_qty': 750,
            'base_unit': 'ml',
            'price_paid': 6.99,
            'observed_at': '2026-11-01T10:00:00Z',
          },
          {'supermarket': 'unknown_store', 'pack_qty': 1, 'base_unit': 'g', 'price_paid': 1, 'observed_at': '2026-11-01T10:00:00Z'},
        ],
      };
      final first = await backup.importPricePackJson(pack);
      expect((first.imported, first.skipped), (1, 1));
      final again = await backup.importPricePackJson(pack);
      expect((again.imported, again.skipped), (0, 2));
      final item = await pantry.findByBarcode('5601234567890');
      expect(item!.name, 'Olive Oil');
      final obs = await db.select(db.priceObservations).getSingle();
      expect(obs.unitPrice, closeTo(6.99 / 750, 1e-12));
    });
  });

  group('quantity parser', () {
    test('pack sizes normalise to base units', () {
      expect(parsePackSize('AZEITE VIRG EXT 0.75L')!.qty, 750);
      expect(parsePackSize('AZEITE VIRG EXT 0.75L')!.unit, BaseUnit.ml);
      expect(parsePackSize('Arroz 1kg')!.qty, 1000);
      expect(parsePackSize('cerveja 33cl')!.qty, 330);
      expect(parsePackSize('Queijo 500g')!.unit, BaseUnit.g);
      expect(parsePackSize('DETERG LOICA'), isNull);
    });
    test('multipliers', () {
      expect(parseMultiplier('LEITE M GORDO 1L x2'), 2);
      expect(parseMultiplier('2x Agua'), 2);
      expect(parseMultiplier('3 Banana'), 3);
      expect(parseMultiplier('LEITE 1L'), 1);
    });
  });

  group('receipt parser', () {
    final stores = [
      Supermarket(id: 1, slug: 'continente', displayName: 'Continente', logoColor: '#E30613'),
      Supermarket(id: 3, slug: 'lidl', displayName: 'Lidl', logoColor: '#0050AA'),
    ];
    final parser = ReceiptParser(
      supermarkets: stores,
      candidates: const [
        MatchCandidate('Azeite Virgem Extra', 10),
        MatchCandidate('Whole Milk', 11),
        MatchCandidate('leite m gordo', 11), // learned alias
        MatchCandidate('Dish Soap', 12),
      ],
    );

    test('extracts store, date, total and mapped line items', () {
      final r = parser.parse([
        'CONTINENTE MODELO',
        'NIF 502011475',
        'Fatura 30/11/2026 10:15',
        '1 AZEITE VIRG EXT 0.75L   7,99 A',
        'LEITE M GORDO 1L x2   2,30 B',
        'DETERG LOICA 500ML   3,45 A',
        'SUBTOTAL 13,74',
        'TOTAL   13,74',
        'MULTIBANCO VISA',
      ]);
      expect(r.supermarket!.slug, 'continente');
      expect(r.storeText, 'Continente Modelo');
      expect(r.date, DateTime(2026, 11, 30));
      expect(r.total, 13.74);
      expect(r.lines, hasLength(3));

      final oil = r.lines[0];
      expect(oil.price, 7.99);
      expect(oil.matchedItemId, 10);
      expect(oil.packQty, 750);

      final milk = r.lines[1];
      expect(milk.matchedItemId, 11); // via learned alias
      expect(milk.count, 2);
      expect(milk.totalQty, 2000);
      expect(milk.price, 2.30);
    });

    test('abbreviated tokens match by prefix', () {
      final r = parser.parse(['Lidl', 'AZEITE VIRG EXT 0.75L 6.99']);
      expect(ReceiptParser.similarity('virg ext olive', 'extra virgin olive oil'), greaterThan(0.5));
      expect(r.lines.single.price, 6.99);
    });

    test('abbreviations still match English names, but with low confidence', () {
      final p = ReceiptParser(
        supermarkets: stores,
        candidates: const [MatchCandidate('Extra Virgin Olive Oil', 10)],
      );
      final line = p.parse(['Lidl', 'AZEITE VIRG EXT 0.75L 6.99']).lines.single;
      expect(line.matchedItemId, 10);
      expect(line.matchScore, lessThan(0.7)); // flagged for the user to confirm
      expect(p.parse(['Lidl', 'DETERG LOICA 500ML 3.45']).lines.single.matchedItemId, isNull);
    });

    test('ignores totals, payment lines and priceless lines', () {
      final r = parser.parse(['Lidl', 'TOTAL 5,00', 'TROCO 0,00', 'Obrigado pela visita']);
      expect(r.lines, isEmpty);
      expect(r.total, 5.00);
    });
  });
}

// Appended regression tests -------------------------------------------------
void regressions() {
  late AppDatabase db;
  late PantryRepository pantry;
  late ShoppingRepository shopping;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    pantry = PantryRepository(db);
    shopping = ShoppingRepository(db);
  });
  tearDown(() => db.close());

  group('regressions', () {
    test('auto-restock row is cleared once stock is back above minimum', () async {
      final id = await pantry.addItem(
          name: 'Milk',
          pantrySection: 'Fridge',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: BaseUnit.ml,
          minStockQty: 1000,
          autoRestock: true,
          defaultRestockQty: 2000);
      await pantry.addStockBatch(itemId: id, qty: 1500, pricePaid: 1);
      await pantry.consumeItemFifo(id, 1000);
      expect(await db.select(db.shoppingListItems).get(), hasLength(1));
      await pantry.addStockBatch(itemId: id, qty: 2000, pricePaid: 1.7);
      expect(await db.select(db.shoppingListItems).get(), isEmpty);
    });

    test('checkout clears auto-restock row; removed rows can be restored', () async {
      final id = await pantry.addItem(
          name: 'Oil',
          pantrySection: 'Pantry',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: BaseUnit.ml,
          minStockQty: 500,
          autoRestock: true,
          defaultRestockQty: 750);
      await db.upsertShoppingEntry(itemId: id, qty: 750, source: ListSource.lowStockAuto);
      final row = (await db.select(db.shoppingListItems).get()).single;
      await shopping.remove(row.id);
      await shopping.restore(row);
      expect((await db.select(db.shoppingListItems).get()).single.id, row.id);
      await shopping.logPurchase(
          storeName: 'Lidl',
          lines: [CheckoutLine(itemId: id, qty: 750, pricePaid: 6.99, shoppingItemId: row.id)]);
      expect(await db.select(db.shoppingListItems).get(), isEmpty);
    });

    test('VACUUM INTO produces a restorable copy', () async {
      await pantry.addItem(
          name: 'Rice',
          pantrySection: 'Pantry',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: BaseUnit.g);
      final dir = Directory.systemTemp.createTempSync('cornucopia_bk');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/b.sqlite';
      await db.customStatement('VACUUM INTO ?', [path]);
      final copy = AppDatabase(NativeDatabase(File(path)));
      expect((await copy.select(copy.items).get()).single.name, 'Rice');
      await copy.close();
    });

    test('receipt parser keeps real products, skips payment lines', () {
      final p = ReceiptParser(supermarkets: const [], candidates: const []);
      final r = p.parse([
        'Cashew Nuts 1.99',
        'Barcode Reader 4.50',
        'CASH 20.00',
        'VISA 5.00',
        'Tax 0.30',
      ]);
      expect(r.lines.map((l) => l.description), ['Cashew Nuts', 'Barcode Reader']);
    });
  });
}
