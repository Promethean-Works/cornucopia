import 'dart:io';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/core/utils/quantity_parser.dart';
import 'package:cornucopia/features/ledger/data/finance_export_service.dart';
import 'package:cornucopia/features/ledger/data/ledger_repository.dart';
import 'package:cornucopia/features/pantry/data/pantry_repository.dart';
import 'package:cornucopia/features/recipes/data/recipe_repository.dart';
import 'package:cornucopia/features/scanner/data/multi_open_food_facts_service.dart';
import 'package:cornucopia/features/scanner/data/off_models.dart';
import 'package:cornucopia/features/scanner/data/open_food_facts_config.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:cornucopia/features/scanner/data/receipt_ocr_service.dart';
import 'package:cornucopia/features/scanner/data/receipt_parser.dart';
import 'package:cornucopia/features/settings/data/backup_service.dart';
import 'package:cornucopia/features/settings/data/sample_data_service.dart';
import 'package:cornucopia/features/shopping/data/shopping_repository.dart';
import 'package:cornucopia/features/shopping/domain/shopping_models.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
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

  // These suites run under the setUp above, so they reuse its database instead
  // of opening a second one per test.
  regressions(() => db);
  ocrEnhancement();

  Future<int> milk({bool auto = true}) => pantry.addItem(
    name: 'Whole Milk',
    pantrySection: 'Fridge',
    financeCategory: FinanceCategory.groceriesFood,
    baseUnit: BaseUnit.ml,
    minStockQty: 1000,
    autoRestock: auto,
    defaultRestockQty: 2000,
  );

  test('scan pack takes size and price from the barcode, then any price, then a batch', () async {
    final id = await milk();
    expect(await pantry.scanPack(id, barcode: '560'), (qty: 1, price: null));
    await pantry.addStockBatch(itemId: id, qty: 750, pricePaid: 1);
    // A batch gives the size, but its price isn't a logged price.
    expect(await pantry.scanPack(id, barcode: '560'), (qty: 750, price: null));
    final store = (await db.allSupermarkets()).first.id;
    await pantry.logStorePrice(
      itemId: id,
      supermarketId: store,
      packQty: 1000,
      pricePaid: 1.29,
      baseUnit: BaseUnit.ml,
      barcode: '560',
    );
    await pantry.logStorePrice(
      itemId: id,
      supermarketId: store,
      packQty: 500,
      pricePaid: 0.79,
      baseUnit: BaseUnit.ml,
      barcode: '999',
    );
    expect(await pantry.scanPack(id, barcode: '560'), (qty: 1000, price: 1.29));
    expect(await pantry.scanPack(id, barcode: '999'), (qty: 500, price: 0.79));
    // newest
    expect(await pantry.scanPack(id, barcode: 'other'), (
      qty: 500,
      price: 0.79,
    ));
  });

  test(
    'adding scanned packs prices the batch and logs the price again',
    () async {
      final id = await milk();
      final stores = await db.allSupermarkets();
      await pantry.logStorePrice(
        itemId: id,
        supermarketId: stores[2].id,
        packQty: 1000,
        pricePaid: 0.333,
        baseUnit: BaseUnit.ml,
        isPromo: true,
        barcode: '560',
      );
      final added = await pantry.addScannedPacks(id, packs: 3, barcode: '560');
      // 3 × 0.333 = 0.999, kept to the cent.
      expect(added, (qty: 3000, price: 1.0));
      final batch = await db.select(db.stockBatches).getSingle();
      expect((batch.initialQty, batch.pricePaid), (3000, 1.0));
      final logged = await (db.select(
        db.priceObservations,
      )..orderBy([(o) => OrderingTerm.desc(o.id)])).get();
      expect(logged, hasLength(2));
      final o = logged.first;
      // One observation per pack, at the same store and promo flag.
      expect(
        (
          o.itemId,
          o.supermarketId,
          o.packQty,
          o.pricePaid,
          o.isPromo,
          o.barcode,
        ),
        (id, stores[2].id, 1000, 0.333, true, '560'),
      );
    },
  );

  test(
    'adding scanned packs with no logged price adds at €0, logs nothing',
    () async {
      final id = await milk();
      expect(await pantry.addScannedPacks(id, packs: 2, barcode: '560'), (
        qty: 2,
        price: null,
      ));
      expect((await db.select(db.stockBatches).getSingle()).pricePaid, 0);
      expect(await db.select(db.priceObservations).get(), isEmpty);
    },
  );

  test(
    'scanning under a new barcode logs the price for that barcode',
    () async {
      final id = await milk();
      final store = (await db.allSupermarkets()).first.id;
      await pantry.logStorePrice(
        itemId: id,
        supermarketId: store,
        packQty: 1000,
        pricePaid: 1.29,
        baseUnit: BaseUnit.ml,
        barcode: '560',
      );
      await pantry.addScannedPacks(id, packs: 1, barcode: '777');
      expect(await pantry.scanPack(id, barcode: '777'), (
        qty: 1000,
        price: 1.29,
      ));
      final newest =
          await (db.select(db.priceObservations)
                ..orderBy([(o) => OrderingTerm.desc(o.id)])
                ..limit(1))
              .getSingle();
      expect(newest.barcode, '777');
    },
  );

  test('seeds the five supermarkets', () async {
    final stores = await db.allSupermarkets();
    expect(stores.map((s) => s.slug), [
      'continente',
      'pingo_doce',
      'lidl',
      'mercadona',
      'auchan',
    ]);
  });

  group('FIFO consumption', () {
    test('drains earliest-expiring batch first, NULL expiry last', () async {
      final id = await milk(auto: false);
      final now = DateTime.now();
      await pantry.addStockBatch(
        itemId: id,
        qty: 500,
        pricePaid: 1,
      ); // no expiry
      await pantry.addStockBatch(
        itemId: id,
        qty: 500,
        pricePaid: 1,
        expiresAt: now.add(const Duration(days: 9)),
      );
      await pantry.addStockBatch(
        itemId: id,
        qty: 500,
        pricePaid: 1,
        expiresAt: now.add(const Duration(days: 2)),
      );

      final taken = await pantry.consumeItemFifo(id, 700);
      expect(taken, 700);

      final rows = await (db.select(
        db.stockBatches,
      )..orderBy([(b) => OrderingTerm.asc(b.id)])).get();
      expect(rows.map((b) => b.remainingQty), [500, 300, 0]);
    });

    test('over-consumption is capped at available stock', () async {
      final id = await milk(auto: false);
      await pantry.addStockBatch(itemId: id, qty: 300, pricePaid: 1);
      expect(await pantry.consumeItemFifo(id, 1000), 300);
      expect(await db.totalRemaining(id), 0);
    });

    test('falling below minimum queues one auto-restock row, priced from cheapest store', () async {
      final id = await milk();
      final lidl = (await db.allSupermarkets()).firstWhere(
        (s) => s.slug == 'lidl',
      );
      await db.recordPriceObservation(
        itemId: id,
        supermarketId: lidl.id,
        packQty: 2000,
        baseUnit: BaseUnit.ml,
        pricePaid: 1.70,
      );
      await pantry.addStockBatch(itemId: id, qty: 1500, pricePaid: 1.5);

      await pantry.consumeItemFifo(id, 1000); // 500 left < 1000
      await pantry.consumeItemFifo(
        id,
        100,
      ); // still low: must update, not duplicate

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
    test(
      'ranks by match %, expiring, then prep time; computes cost & missing',
      () async {
        Future<int> item(String n, BaseUnit u) => pantry.addItem(
          name: n,
          pantrySection: 'Pantry',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: u,
        );
        final rice = await item('Rice', BaseUnit.g);
        final mush = await item('Mushrooms', BaseUnit.g);
        final cheese = await item('Cheese', BaseUnit.g);

        await pantry.addStockBatch(itemId: rice, qty: 1000, pricePaid: 2.0);
        await pantry.addStockBatch(
          itemId: mush,
          qty: 250,
          pricePaid: 2.5,
          expiresAt: DateTime.now().add(const Duration(days: 2)),
        );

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
        expect(
          await recipes.addMissingToShoppingList(partial),
          1,
        ); // idempotent
        final rows = await db.select(db.shoppingListItems).get();
        expect(rows, hasLength(1));
        expect(rows.single.source, ListSource.recipeMissing);
        expect(rows.single.neededQty, 50);
        expect(rows.single.recipeId, partial);

        await recipes.cook(full);
        expect(await db.totalRemaining(rice), 800);
        expect(await db.totalRemaining(mush), 0);
      },
    );
  });

  test(
    'a failed product lookup is not reported as an unknown barcode',
    () async {
      for (final client in [
        MockClient((_) async => throw http.ClientException('offline')),
        MockClient((_) async => http.Response('<html>', 200)),
      ]) {
        final off = MultiOpenFoodFactsService(
          db,
          OpenFoodFactsConfig.defaultConfig,
          client: client,
        );
        await expectLater(
          off.lookup('5601234567890'),
          throwsA(isA<OffNetworkException>()),
        );
      }
    },
  );

  test('a failing region does not stop the others being tried', () async {
    var calls = 0;
    final off = MultiOpenFoodFactsService(
      db,
      OpenFoodFactsConfig.defaultConfig,
      client: MockClient((_) async {
        if (++calls == 1) throw http.ClientException('timed out');
        return http.Response(
          '{"status": 1, "product": {"product_name": "Oat Drink"}}',
          200,
        );
      }),
    );
    expect((await off.lookup('5601234567890'))?.name, 'Oat Drink');
  });

  test('a date in the future is not taken as the purchase date', () {
    final parsed = ReceiptParser(
      supermarkets: const [],
      candidates: const [],
    ).parse(['Return by 31/12/2099', 'MILK 1,00']);
    expect(parsed.date, isNull);
  });

  test('accented names match whatever their case', () async {
    await pantry.addItem(
      name: 'Água',
      pantrySection: 'Pantry',
      financeCategory: FinanceCategory.groceriesBeverages,
      baseUnit: BaseUnit.ml,
    );
    expect((await pantry.findByName('água'))?.name, 'Água');
  });

  group('shopping list', () {
    Future<List<ShoppingListItem>> rows() =>
        db.select(db.shoppingListItems).get();

    // All computed streams run `SELECT ?`; Drift used to hand the second one
    // the first one's stream, so the list never refreshed once Pantry was open.
    test('refreshes while another screen is already watching', () async {
      final id = await milk();
      Future<void> wait() =>
          Future<void>.delayed(const Duration(milliseconds: 50));
      final pantrySub = pantry.watchPantry().listen((_) {});
      await wait();
      CartComparison? cart;
      final cartSub = shopping.watchCartComparison().listen((c) => cart = c);
      await wait();
      await shopping.addManual(id, 1);
      await wait();
      expect(cart!.lines, hasLength(1));
      await shopping.setChecked(cart!.lines.single.row.id, true);
      await wait();
      expect(cart!.lines.single.row.isChecked, isTrue);
      await pantrySub.cancel();
      await cartSub.cancel();
    });

    test('adding again works after an older row is unticked', () async {
      final id = await milk();
      Future<void> add() => db.upsertShoppingEntry(
        itemId: id,
        qty: 500,
        source: ListSource.recipeMissing,
      );
      await add();
      final first = (await rows()).single.id;
      await shopping.setChecked(first, true);
      await add();
      await shopping.setChecked(first, false);
      await add();
      expect(await rows(), hasLength(2));
    });

    test('changing the quantity scales the estimate', () async {
      final id = await milk();
      await shopping.addManual(id, 1);
      final row = (await rows()).single;
      await shopping.setEstimatedPrice(row.id, 1.5);
      await shopping.setQty(row.id, 3);
      expect((await rows()).single.estimatedPrice, closeTo(4.5, 1e-9));
    });

    test('restock rules apply as soon as they are saved', () async {
      final id = await milk(auto: false);
      Future<Item> item() =>
          (db.select(db.items)..where((i) => i.id.equals(id))).getSingle();
      await pantry.updateItem((await item()).copyWith(autoRestock: true));
      expect((await rows()).single.neededQty, 2000);
      await pantry.updateItem((await item()).copyWith(autoRestock: false));
      expect(await rows(), isEmpty);
    });
  });

  group('cart comparison & checkout', () {
    test(
      'finds cheapest store, savings vs runner-up and checks out atomically',
      () async {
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
              shoppingItemId: l.row.id,
            ),
        ]);

        final log = await (db.select(
          db.purchaseLogs,
        )..where((t) => t.id.equals(logId))).getSingle();
        expect(log.storeName, 'Lidl');
        expect(log.totalAmount, closeTo(8.69, 1e-9));
        expect(log.financeExported, isFalse);
        expect(await db.totalRemaining(milkItem.id), before + 2000);
        final left = await db.select(db.shoppingListItems).get();
        expect(left.every((r) => r.archivedAt != null && r.isChecked), isTrue);
        expect((await shopping.watchCartComparison().first).lines, isEmpty);
        expect(await shopping.watchArchived().first, hasLength(left.length));
        await shopping.unarchive(left.first.id);
        expect(
          (await shopping.watchCartComparison().first).lines,
          hasLength(1),
        );
        final batches = await (db.select(
          db.stockBatches,
        )..where((b) => b.purchaseLogId.equals(logId))).get();
        expect(batches, hasLength(2));
      },
    );
  });

  group('finance bridge', () {
    test(
      'splits sum to the receipt total and export matches the v1 contract',
      () async {
        final food = await milk(auto: false);
        final soap = await pantry.addItem(
          name: 'Dish Soap',
          pantrySection: 'Household',
          financeCategory: FinanceCategory.householdCleaning,
          baseUnit: BaseUnit.ml,
        );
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
        final json = await export.buildPayload(
          now: DateTime.utc(2026, 11, 30, 22, 26),
        );
        expect(json['schema_version'], '1.0');
        expect(json['source_app'], 'cornucopia');
        expect(json['exported_at'], '2026-11-30T22:26:00.000Z');
        final tx =
            (json['transactions'] as List).single as Map<String, dynamic>;
        expect(tx['external_id'], 'cornucopia_$id');
        expect(tx['merchant_name'], 'Continente Modelo');
        expect(tx['currency'], 'EUR');
        expect(tx['total_amount'], 42.85);
        final splits = tx['category_splits'] as List;
        final sum = splits.fold<double>(
          0,
          (s, e) => s + (e['amount'] as double),
        );
        expect(sum, closeTo(42.85, 1e-9));
        expect(splits.map((e) => e['finance_category']).toSet(), {
          'groceries_food',
          'household_cleaning',
        });
        expect(await export.pendingCount(), 1);
      },
    );

    test('splitAmount falls back to groceries_food with no batches', () {
      expect(LedgerRepository.splitAmount(10, {}), {
        FinanceCategory.groceriesFood: 10,
      });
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
          {
            'supermarket': 'unknown_store',
            'pack_qty': 1,
            'base_unit': 'g',
            'price_paid': 1,
            'observed_at': '2026-11-01T10:00:00Z',
          },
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
      Supermarket(
        id: 1,
        slug: 'continente',
        displayName: 'Continente',
        logoColor: '#E30613',
      ),
      Supermarket(
        id: 3,
        slug: 'lidl',
        displayName: 'Lidl',
        logoColor: '#0050AA',
      ),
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
      expect(
        ReceiptParser.similarity('virg ext olive', 'extra virgin olive oil'),
        greaterThan(0.5),
      );
      expect(r.lines.single.price, 6.99);
    });

    test(
      'abbreviations still match English names, but with low confidence',
      () {
        final p = ReceiptParser(
          supermarkets: stores,
          candidates: const [MatchCandidate('Extra Virgin Olive Oil', 10)],
        );
        final line = p
            .parse(['Lidl', 'AZEITE VIRG EXT 0.75L 6.99'])
            .lines
            .single;
        expect(line.matchedItemId, 10);
        expect(
          line.matchScore,
          lessThan(0.7),
        ); // flagged for the user to confirm
        expect(
          p
              .parse(['Lidl', 'DETERG LOICA 500ML 3.45'])
              .lines
              .single
              .matchedItemId,
          isNull,
        );
      },
    );

    test('ignores totals, payment lines and priceless lines', () {
      final r = parser.parse([
        'Lidl',
        'TOTAL 5,00',
        'TROCO 0,00',
        'Obrigado pela visita',
      ]);
      expect(r.lines, isEmpty);
      expect(r.total, 5.00);
    });

    test('summary rows are not line items, whatever the language', () {
      final r = parser.parse([
        'Lidl',
        'LEITE M GORDO 1L   2,30',
        'SUBTOTAL 2,30',
        'TOTAL 2,30',
        'TOTALE 2,30',
        'SUMME 2,30',
        'A PAGAR 2,30',
        'MULTIBANCO VISA',
      ]);
      expect(r.lines, hasLength(1));
      expect(r.lines.single.description, 'LEITE M GORDO');
      expect(r.total, 2.30);
    });

    test('a product whose name starts with a summary word is kept', () {
      final r = parser.parse(['Lidl', 'TOTAL CLEAN 500ML 3,45']);
      expect(r.lines.single.description, 'TOTAL CLEAN');
    });

    test('count and pack size written after the price are still read', () {
      final line = parser.parse(['Lidl', 'LEITE M GORDO 2,30 x2']).lines.single;
      expect(line.count, 2);
      expect(line.description, 'LEITE M GORDO');
    });

    test('overlapping photos of one receipt do not duplicate lines', () {
      final first = parser.parse(['Lidl', 'LEITE M GORDO 1L 2,30', 'PAO 1,10']);
      final second = parser.parse([
        'Lidl',
        'LEITE M GORDO 1L 2,30',
        'PAO 1,10',
        'QUEIJO 4,00',
      ]);
      final merged = ReceiptParser.dedupeAcrossImages([
        first.lines,
        second.lines,
      ]);
      expect(merged.map((l) => l.description), [
        'LEITE M GORDO',
        'PAO',
        'QUEIJO',
      ]);
    });

    test('the same product listed twice in one photo is kept twice', () {
      final r = parser.parse([
        'Lidl',
        'LEITE M GORDO 1L 2,30',
        'LEITE M GORDO 1L 2,30',
      ]);
      expect(ReceiptParser.dedupeAcrossImages([r.lines]), hasLength(2));
    });
    group('tabular invoice (Fatura/Recibo)', () {
      // code, description, qty, unit ex-VAT, value ex-VAT, VAT %, unit incl.
      const rows = <(String, String, String, String, String, String, String)>[
        (
          '362.1',
          'SALS IZIDORO AVES FAM FGO 5UN',
          '1,000',
          '1,84',
          '1,84',
          '23,0',
          '2,26',
        ),
        (
          '117108.1',
          'CEVADA AMANH 200GR',
          '1,000',
          '1,59',
          '1,59',
          '23,0',
          '1,96',
        ),
        (
          '123330.1',
          'PAO FORMA FAMILIAR B',
          '1,000',
          '2,10',
          '2,10',
          '6,0',
          '2,23',
        ),
        (
          '123559.1',
          'TORTILLAS MILHO MEXICAN ZANUY',
          '2,000',
          '1,60',
          '3,20',
          '23,0',
          '1,97',
        ),
        (
          '230381.1',
          'MACA ROYAL GALA CAL65/70',
          '0,498',
          '0,79',
          '0,39',
          '6,0',
          '0,84',
        ),
        (
          '254205.1',
          'BOVINO AGULHA DA PA ANGUS BEST',
          '2,866',
          '11,49',
          '32,93',
          '6,0',
          '12,18',
        ),
        (
          '271866.1',
          'LEITE UHT MG AMANH S/TAMPA 1L',
          '6,000',
          '0,61',
          '3,66',
          '6,0',
          '0,65',
        ),
        (
          '414902.1',
          'ESF KARINA GRANDE',
          '18,000',
          '0,39',
          '7,02',
          '23,0',
          '0,48',
        ),
        (
          '888879.0',
          'VALOR DEPOSITO UNIDADE',
          '6,000',
          '0,10',
          '0,60',
          '',
          '0,10',
        ),
      ];
      const expected = {
        'SALS IZIDORO AVES FAM FGO': 2.26,
        'CEVADA AMANH': 1.96,
        'PAO FORMA FAMILIAR B': 2.23,
        'TORTILLAS MILHO MEXICAN ZANUY': 3.94,
        'MACA ROYAL GALA CAL65/70': 0.42,
        'BOVINO AGULHA DA PA ANGUS BEST': 34.91,
        'LEITE UHT MG AMANH S/TAMPA':
            3.88, // 3,66 ex-VAT × 1.06 (6 × 0,65 = 3,90)
        'ESF KARINA GRANDE': 8.64,
        'VALOR DEPOSITO UNIDADE': 0.60,
      };

      List<String> sameRow() => [
        'Fatura/Recibo',
        '2026-11-20',
        'Codigo Descricao',
        for (final r in rows)
          '${r.$1} ${r.$2}  ${r.$3}  ${r.$4}  ${r.$5}  ${r.$6}  ${r.$7}',
        'Total Volumes: 54',
        'TOTAL: 259,62',
      ];

      // The quantity row printed under the article.
      List<String> splitRows() => [
        'Fatura/Recibo',
        for (final r in rows) ...[
          '${r.$1} ${r.$2}',
          r.$3,
          '${r.$4}  ${r.$5}  ${r.$6}  ${r.$7}',
          if (r.$2.startsWith('BOVINO')) ...[
            'Cod.Id.Animal......17321',
            'Abate em.......PORTUGAL PT 130 CE',
          ],
        ],
        'Total Volumes: 54',
      ];

      void check(List<String> text) {
        final r = parser.parse(text);
        expect(r.lines, hasLength(rows.length));
        for (final l in r.lines) {
          expect(
            l.price,
            closeTo(expected[l.description]!, 0.011),
            reason: l.description,
          );
        }
      }

      test('reads qty × unit price incl. VAT on one printed row', () {
        check(sameRow());
        final r = parser.parse(sameRow());
        expect(r.total, 259.62);
        expect(r.date, DateTime(2026, 11, 20));
      });

      test('reads articles whose columns are split over two rows', () {
        check(splitRows());
      });

      test('weighed goods keep the weight, counted goods the count', () {
        final lines = {
          for (final l in parser.parse(sameRow()).lines) l.description: l,
        };
        expect(lines['MACA ROYAL GALA CAL65/70']!.packQty, closeTo(498, 0.01));
        expect(lines['MACA ROYAL GALA CAL65/70']!.count, 1);
        expect(lines['LEITE UHT MG AMANH S/TAMPA']!.count, 6);
        expect(lines['LEITE UHT MG AMANH S/TAMPA']!.totalQty, 6000);
        expect(lines['ESF KARINA GRANDE']!.count, 18);
      });
    });

    group('other receipt layouts (the parser is not tied to one receipt)', () {
      test('tabular invoice with German VAT rates (7 % and 19 %)', () {
        final r = parser.parse([
          '4001234 MILCH 1L  6,000  0,89  5,34  7,0  0,95',
          '4002001 SHAMPOO  1,000  3,36  3,36  19,0  4,00',
          '4003310 BROT  2,000  1,05  2,10  7,0  1,12',
          'SUMME  11,96',
        ]);
        expect(r.lines.map((l) => l.count), [6, 1, 2]);
        expect(r.lines[0].price, closeTo(5.71, 0.011));
        expect(r.lines[1].price, closeTo(4.00, 0.011));
        expect(r.lines[2].price, closeTo(2.25, 0.011));
        expect(r.total, 11.96);
      });

      test('tabular invoice with French VAT rates (5,5 % and 20 %)', () {
        final r = parser.parse([
          '3017620 PAIN  1,000  1,90  1,90  5,5  2,00',
          '3017621 SAVON  2,000  1,50  3,00  20,0  1,80',
          '3017622 LAIT 1L  1,000  0,95  0,95  5,5  1,00',
        ]);
        expect(r.lines.map((l) => l.price), [
          closeTo(2.00, 0.011),
          closeTo(3.60, 0.011),
          closeTo(1.00, 0.011),
        ]);
        expect(r.lines[1].count, 2);
      });

      test(
        'short product codes with one price per row read as plain lines',
        () {
          final r = parser.parse([
            '10234 MLEKO 2% 1L   3,49',
            '10235 CHLEB   4,20',
            '10236 MASLO 200G  7,99',
            'RAZEM  15,68',
          ]);
          expect(r.lines.map((l) => l.price), [3.49, 4.20, 7.99]);
          expect(r.lines.every((l) => l.count == 1), isTrue);
          expect(r.total, 15.68);
        },
      );

      test('total rows in other languages are not items', () {
        for (final word in ['RAZEM', 'TOTAAL', 'GESAMT', 'CELKEM', 'SOMME']) {
          final r = parser.parse(['MLEKO  3,49', 'CHLEB  4,20', '$word  7,69']);
          expect(r.lines, hasLength(2), reason: word);
          expect(r.total, 7.69, reason: word);
        }
      });

      test('a receipt with no codes at all uses the plain reader', () {
        final r = parser.parse([
          'MILCH 1,5% 1L   1,09 B',
          'BROT   2,49 A',
          'SUMME  3,58',
        ]);
        expect(r.lines.map((l) => l.price), [1.09, 2.49]);
        expect(r.total, 3.58);
      });

      test('long barcode-led rows do not trigger the invoice reader', () {
        final r = parser.parse([
          '4006381333931 STABILO BOSS  1,99',
          '4006381333948 STABILO PEN  2,49',
          '4006381333955 STABILO PAD  3,99',
        ]);
        expect(r.lines.map((l) => l.price), [1.99, 2.49, 3.99]);
      });
    });

    group('real OCR of a Fatura/Recibo at 4K (two overlapping photos)', () {
      // Rows exactly as ML Kit returned them on a phone, noise included.
      const photoA = [
        'Artigos',
        'Codigo Descricao',
        'CARRO NO.',
        '117108.1 CEVADA AKANH 206R',
        '1,000  1,59  1,59 23,0  1,96',
        '17115.į CEVÀDA ANANHECER SACO 2506',
        '1,000  0,61  0,61 23,0  0,75',
        '123330.1 PA0 FORNA FANILTAR B',
        '1.000  2,10 6,0  2,23',
        '12359.1 TORŤILLAS MILHO HEXTCAN ZANUY"',
        '1,60  3,20 23,0  1,97',
        '124351.į KETĜHUP ANANH TÖP',
        '1  1,000 0,93  0,93 23,0  1,14',
        '126142.į OREĞAOS FOLHA JANOTA SAD. 1506Ř',
        '1,000  4.01  4,01 6,0  4.25',
        '212575.1 BACON HORECA PORAINHO FT 1,2K6  1.000  1,29  7,29 23,0  8,97',
        '230381.1 HACA ROYAL GALA GALE5/70  0,498  0,79  0,39 6,0  0,84',
        '230615.1 TMA TE B8 67/82 1 CAM  0,872  1,79  1,56  6,0  1,90',
        '243743.0 HAMGURGUER MAX PŠT SC 3606  2,000  0,95  1,90 23,0  1,17',
        '243822.0 CROĪSSANTS PST S6 3006  2  2,000  15  2,30 23,0  1,41  A',
        '254205.0 BOVINO AGULHA DA PA ANGUS BEST  2,866  11,49  32,93 6,0  12, 18',
        '1',
        'Cod. ld.Aninal...17321',
        'Abate en. ........ POR TUĞAL PT 130 CE',
      ];
      // The same rows photographed again, garbled differently.
      const photoB = [
        'Artigos',
        'x CARRO NO.',
        'l17108.1 CEVÂDA ANANH 2006R  1,84 23,0  2,26',
        '1 1,000  1,59',
        '117115.] CEVẬDA ANANHECER SACO 250G  1,59 23,0  1,96',
        '123330.1 PAO FORHA FANTLIÁR B  1.000  0,61  0,61 23,0',
        '0,75',
        '124351.1 KEIČHUP ANANH TỔP DOWN 560GR  2,000  1,60  3,20 23,0  1,97',
        '126142.1 OREGAOS FOLHA JANOTA SAQ. 150GR  1,000  0,93 23,0  1,14',
        '212575.1 BACON HORECA PORKINHO FT 1,2KG  1,000  ,23  8,23 23,0  10, 12',
        '230381.1 MACA ROVAL GALA ČAL65/70',
        '0,498  0,79  0,39 6,0  0,84',
        '243743.0 HAMBURGUER MAX PST SC 3606',
        '2  2,000  0,95  1,90 23,0  1,17  V',
        '254205.0 B0VİNO AGULHA DÃ PA ANGUS BEST',
        '2,866 11,49  32,93 6,0  12,18',
      ];

      test('a row whose unit price was misread is rebuilt from its value+VAT', () {
        // "ESF KARINA": unit incl. VAT column unreadable, value 7,02 @ 23 %.
        final r = parser.parse([
          '414902.0 ESF KARINA GRANDE',
          '18 18,000  0,39  7,02 23,0',
          '418473.1 BLOCO WC BREF LIMAO PROM PK4  1,000  3,22  3,22 23,0  3,96',
          '425732.1 ESC DENTES JORDAN STEP2  1,000  1,23  1,23 23,0  1,51',
        ]);
        expect(r.lines.first.price, closeTo(8.63, 0.011));
      });

      test('garbled article codes still open a record', () {
        final r = parser.parse(photoA);
        // 17115.į (cevada amanhecer) must be its own row, not glued to the
        // previous product.
        final cevada = r.lines.where((l) => l.code == '17115');
        expect(cevada, hasLength(1));
        expect(cevada.single.price, closeTo(0.75, 0.011));
      });

      test(
        'a code with a dropped digit and the same price is the same article',
        () {
          final a = parser.parse([
            '233671.1 CEBOLINHO 100G  1,000  2,49  2,49 6,0  2,64',
            '243743.0 HAMBURGUER MAX  2,000  0,95  1,90 23,0  1,17',
            '254205.0 BOVINO AGULHA  2,866  11,49  32,93 6,0  12,18',
          ]).lines;
          final b = parser.parse([
            '23671.1 CEB L TNHO 106  1,000  2,49  2,49 6,0  2,64',
            '243743.0 HAMBURGUER MAX  2,000  0,95  1,90 23,0  1,17',
            '254205.0 BOVINO AGULHA  2,866  11,49  32,93 6,0  12,18',
          ]).lines;
          expect(ReceiptParser.dedupeAcrossImages([a, b]), hasLength(3));
        },
      );

      test('a first row whose code is buried in junk is still read', () {
        final r = parser.parse([
          '1. -662.1 SALS 1ZIDORO AVES FAM FCO 9UN',
          '1,000  1,84  1,84 23,0  2,26',
          '117108.1 CEVADA AMANH 2006R  1,000  1,59  1,59 23,0  1,96',
          '117115.1 CEVADA AMANHECER SACO  1,000  0,61  0,61 23,0  0,75',
        ]);
        expect(r.lines, hasLength(3));
        expect(r.lines.first.price, closeTo(2.26, 0.011));
      });

      test('a misread quantity token loses to the row arithmetic', () {
        // CEBOLINHO: qty column OCR'd as 10,000 but value/unit say one pack.
        final one = parser.parse([
          '233671.1 CEBOLINHO 100G  10,000  2,49  2,49 6,0  2,64',
          '243743.0 HAMBURGUER MAX  2,000  0,95  1,90 23,0  1,17',
          '254205.0 BOVINO AGULHA  2,866  11,49  32,93 6,0  12,18',
        ]).lines;
        expect(one.first.count, 1);
        expect(one.first.price, closeTo(2.64, 0.011));
        // quantity column missing altogether
        final none = parser.parse([
          '233671.1 CEBOLINHO 100G  2,49  2,49 6,0  2,64',
          '243743.0 HAMBURGUER MAX  2,000  0,95  1,90 23,0  1,17',
          '254205.0 BOVINO AGULHA  2,866  11,49  32,93 6,0  12,18',
        ]).lines;
        expect(none.first.count, 1);
        expect(none.first.price, closeTo(2.64, 0.011));
      });

      test(
        'lines expose qty, unit price and total as the receipt prints them',
        () {
          final lines = parser.parse([
            '123559.1 TORTILLAS MILHO  2,000  1,60  3,20 23,0  1,97',
            '230381.1 MACA ROYAL GALA  0,498  0,79  0,39 6,0  0,84',
            '271866.1 LEITE UHT 1L  6,000  0,61  3,66 6,0  0,65',
          ]).lines;
          final tortillas = lines[0], maca = lines[1], leite = lines[2];
          expect(tortillas.receiptQty, 2);
          expect(tortillas.displayUnitPrice, 1.97);
          expect(tortillas.price, closeTo(3.94, 0.011));
          expect(tortillas.weighed, isFalse);
          expect(maca.weighed, isTrue);
          expect(maca.receiptQty, closeTo(0.498, 0.0005)); // kg
          expect(maca.displayUnitPrice, 0.84); // per kg
          expect(leite.receiptQty, 6);
          expect(leite.displayUnitPrice, 0.65);
        },
      );

      test('overlapping photos merge by article code', () {
        final a = parser.parse(photoA).lines;
        final b = parser.parse(photoB).lines;
        expect(a, hasLength(12));
        final merged = ReceiptParser.dedupeAcrossImages([a, b]);
        // every product once, though names and prices were read differently
        expect(merged, hasLength(a.length));
        final prices = {for (final l in merged) l.code: l.price};
        expect(prices['123330'], closeTo(2.23, 0.011));
        expect(prices['12359'], closeTo(3.94, 0.011)); // tortillas, qty 2
        // photo B pairs the tortillas numbers with the ketchup row; the first,
        // cleaner reading is kept
        expect(prices['124351'], closeTo(1.14, 0.011));
        expect(prices['254205'], closeTo(34.91, 0.011));
      });
    });
  });
}

// Appended regression tests -------------------------------------------------
void regressions(AppDatabase Function() database) {
  late AppDatabase db;
  late PantryRepository pantry;
  late ShoppingRepository shopping;

  group('regressions', () {
    setUp(() {
      db = database();
      pantry = PantryRepository(db);
      shopping = ShoppingRepository(db);
    });

    test(
      'auto-restock row is cleared once stock is back above minimum',
      () async {
        final id = await pantry.addItem(
          name: 'Milk',
          pantrySection: 'Fridge',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: BaseUnit.ml,
          minStockQty: 1000,
          autoRestock: true,
          defaultRestockQty: 2000,
        );
        await pantry.addStockBatch(itemId: id, qty: 1500, pricePaid: 1);
        await pantry.consumeItemFifo(id, 1000);
        expect(await db.select(db.shoppingListItems).get(), hasLength(1));
        await pantry.addStockBatch(itemId: id, qty: 2000, pricePaid: 1.7);
        expect(await db.select(db.shoppingListItems).get(), isEmpty);
      },
    );

    test(
      'checkout clears auto-restock row; removed rows can be restored',
      () async {
        final id = await pantry.addItem(
          name: 'Oil',
          pantrySection: 'Pantry',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: BaseUnit.ml,
          minStockQty: 500,
          autoRestock: true,
          defaultRestockQty: 750,
        );
        await db.upsertShoppingEntry(
          itemId: id,
          qty: 750,
          source: ListSource.lowStockAuto,
        );
        final row = (await db.select(db.shoppingListItems).get()).single;
        await shopping.remove(row.id);
        await shopping.restore(row);
        expect((await db.select(db.shoppingListItems).get()).single.id, row.id);
        await shopping.logPurchase(
          storeName: 'Lidl',
          lines: [
            CheckoutLine(
              itemId: id,
              qty: 750,
              pricePaid: 6.99,
              shoppingItemId: row.id,
            ),
          ],
        );
        expect(await db.select(db.shoppingListItems).get(), isEmpty);
      },
    );

    test('VACUUM INTO produces a restorable copy', () async {
      await pantry.addItem(
        name: 'Rice',
        pantrySection: 'Pantry',
        financeCategory: FinanceCategory.groceriesFood,
        baseUnit: BaseUnit.g,
      );
      final dir = Directory.systemTemp.createTempSync('cornucopia_bk');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/b.sqlite';
      await db.customStatement('VACUUM INTO ?', [path]);
      // Checked with raw SQLite: a second AppDatabase while [db] is open is
      // what drift warns about. backup_test.dart reopens a copy with drift.
      BackupService.validateBackupFile(
        path,
        appSchemaVersion: db.schemaVersion,
      );
      final copy = sqlite.sqlite3.open(path, mode: sqlite.OpenMode.readOnly);
      addTearDown(copy.close);
      expect(copy.userVersion, db.schemaVersion);
      expect(copy.select('SELECT name FROM items').single['name'], 'Rice');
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
      expect(r.lines.map((l) => l.description), [
        'Cashew Nuts',
        'Barcode Reader',
      ]);
    });
  });
}

void ocrEnhancement() {
  group('ocr image enhancement', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('cornucopia_img'));
    tearDown(() => dir.deleteSync(recursive: true));

    Future<String> write(int w, int h) async {
      final path = '${dir.path}/$w.png';
      final image = img.Image(width: w, height: h);
      img.fillRect(
        image,
        x1: 0,
        y1: 0,
        x2: w,
        y2: h,
        color: img.ColorRgb8(235, 235, 235),
      );
      img.fillRect(
        image,
        x1: 10,
        y1: 10,
        x2: w ~/ 3,
        y2: 16,
        color: img.ColorRgb8(20, 20, 20),
      );
      await img.encodePngFile(path, image);
      return path;
    }

    Future<img.Image> decode(String path) async =>
        (await img.decodeImageFile(path))!;

    test('upscales a small photo to a readable width', () async {
      final out = await ReceiptOcrService.enhanceForOcr(
        await write(240, 120),
        '${dir.path}/small.png',
      );
      expect((await decode(out)).width, 1000);
    });

    test('downscales a huge photo', () async {
      final out = await ReceiptOcrService.enhanceForOcr(
        await write(2600, 1200),
        '${dir.path}/huge.png',
      );
      expect((await decode(out)).width, 2000);
    });

    test('outputs grayscale pixels', () async {
      final out = await ReceiptOcrService.enhanceForOcr(
        await write(300, 200),
        '${dir.path}/gray.png',
      );
      final pixel = (await decode(out)).getPixel(0, 0);
      expect(pixel.r, pixel.g);
      expect(pixel.g, pixel.b);
    });

    test(
      'falls back to the original when the bytes cannot be decoded',
      () async {
        final bad = '${dir.path}/bad.png';
        File(bad).writeAsStringSync('not an image');
        final out = await ReceiptOcrService.enhanceForOcr(
          bad,
          '${dir.path}/fallback.png',
        );
        expect(out, bad);
      },
    );
  });
}
