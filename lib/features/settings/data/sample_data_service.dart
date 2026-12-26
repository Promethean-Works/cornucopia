import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Inserts a small demo dataset (items, stock, prices, recipes) so the app can
/// be explored immediately. Existing items are left untouched.
class SampleDataService {
  SampleDataService(this._db);
  final AppDatabase _db;

  Future<bool> hasData() async {
    final n = _db.items.id.count();
    final row = await (_db.selectOnly(_db.items)..addColumns([n])).getSingle();
    return (row.read(n) ?? 0) > 0;
  }

  static const _firstRecipe = 'Creamy Mushroom Risotto';

  /// Returns false, changing nothing, when the demo data is already there.
  Future<bool> load() => _db.transaction(() async {
    final loaded =
        await (_db.select(_db.recipes)
              ..where((r) => r.title.equals(_firstRecipe))
              ..limit(1))
            .getSingleOrNull();
    if (loaded != null) return false;
    final stores = {for (final s in await _db.allSupermarkets()) s.slug: s.id};
    final now = DateTime.now();

    Future<int> item(
      String name,
      String section,
      FinanceCategory cat,
      BaseUnit unit, {
      double min = 0,
      bool auto = false,
      double restock = 1,
    }) async {
      final existing = await (_db.select(
        _db.items,
      )..where((i) => i.name.equals(name))).getSingleOrNull();
      if (existing != null) return existing.id;
      return _db
          .into(_db.items)
          .insert(
            ItemsCompanion.insert(
              name: name,
              pantrySection: section,
              financeCategory: cat,
              baseUnit: unit,
              minStockQty: Value(min),
              autoRestock: Value(auto),
              defaultRestockQty: Value(restock),
            ),
          );
    }

    Future<void> stock(
      int id,
      double qty,
      double price, {
      int? expiresInDays,
    }) => _db
        .into(_db.stockBatches)
        .insert(
          StockBatchesCompanion.insert(
            itemId: id,
            initialQty: qty,
            remainingQty: qty,
            pricePaid: price,
            expiresAt: Value(
              expiresInDays == null
                  ? null
                  : now.add(Duration(days: expiresInDays)),
            ),
          ),
        );

    Future<void> price(
      int id,
      String store,
      double qty,
      BaseUnit unit,
      double paid,
    ) => _db.recordPriceObservation(
      itemId: id,
      supermarketId: stores[store]!,
      packQty: qty,
      baseUnit: unit,
      pricePaid: paid,
    );

    final milk = await item(
      'Whole Milk',
      'Fridge',
      FinanceCategory.groceriesFood,
      BaseUnit.ml,
      min: 1000,
      auto: true,
      restock: 2000,
    );
    final chicken = await item(
      'Chicken Breast',
      'Fridge',
      FinanceCategory.groceriesFood,
      BaseUnit.g,
    );
    final oil = await item(
      'Extra Virgin Olive Oil',
      'Pantry',
      FinanceCategory.groceriesFood,
      BaseUnit.ml,
      min: 500,
      auto: true,
      restock: 750,
    );
    final rice = await item(
      'Arborio Rice',
      'Pantry',
      FinanceCategory.groceriesFood,
      BaseUnit.g,
    );
    final mushrooms = await item(
      'Cremini Mushrooms',
      'Fridge',
      FinanceCategory.groceriesFood,
      BaseUnit.g,
    );
    final parmesan = await item(
      'Parmesan Cheese',
      'Fridge',
      FinanceCategory.groceriesFood,
      BaseUnit.g,
    );
    await item(
      'Dish Soap',
      'Household',
      FinanceCategory.householdCleaning,
      BaseUnit.ml,
    );

    await stock(milk, 1000, 1.15, expiresInDays: 5);
    await stock(chicken, 500, 4.50, expiresInDays: 1);
    await stock(oil, 400, 7.99, expiresInDays: 14);
    await stock(rice, 1000, 2.10);
    await stock(mushrooms, 250, 2.20, expiresInDays: 2);

    await price(milk, 'lidl', 2000, BaseUnit.ml, 1.70);
    await price(milk, 'continente', 2000, BaseUnit.ml, 1.98);
    await price(oil, 'lidl', 750, BaseUnit.ml, 6.99);
    await price(oil, 'pingo_doce', 750, BaseUnit.ml, 7.49);
    await price(oil, 'continente', 750, BaseUnit.ml, 7.99);
    await price(chicken, 'pingo_doce', 1000, BaseUnit.g, 7.20);
    await price(chicken, 'continente', 1000, BaseUnit.g, 7.60);
    await price(parmesan, 'continente', 200, BaseUnit.g, 5.51);
    await price(parmesan, 'lidl', 200, BaseUnit.g, 5.20);

    final risotto = await _db
        .into(_db.recipes)
        .insert(
          RecipesCompanion.insert(
            title: _firstRecipe,
            prepMinutes: 25,
            servings: 2,
            instructionsJson: jsonEncode([
              'Warm 750 ml of stock in a pot and keep it at a low simmer.',
              'Sauté the sliced mushrooms in olive oil until golden; set aside.',
              'Toast the rice in the same pan for 2 minutes, then add stock a ladle at a time, stirring until creamy (about 18 minutes).',
              'Fold in the mushrooms and grated parmesan. Rest 2 minutes and serve.',
            ]),
          ),
        );
    for (final (id, qty) in [
      (rice, 200.0),
      (mushrooms, 250.0),
      (parmesan, 50.0),
      (oil, 20.0),
    ]) {
      await _db
          .into(_db.recipeIngredients)
          .insert(
            RecipeIngredientsCompanion.insert(
              recipeId: risotto,
              itemId: id,
              requiredQty: qty,
            ),
          );
    }

    final chickenRecipe = await _db
        .into(_db.recipes)
        .insert(
          RecipesCompanion.insert(
            title: 'Lemon Herb Chicken',
            prepMinutes: 35,
            servings: 2,
            instructionsJson: jsonEncode([
              'Heat the oven to 200 °C.',
              'Rub the chicken with olive oil, lemon zest and herbs.',
              'Roast for 25–30 minutes until cooked through; rest for 5 minutes.',
            ]),
          ),
        );
    for (final (id, qty) in [(chicken, 500.0), (oil, 30.0), (parmesan, 20.0)]) {
      await _db
          .into(_db.recipeIngredients)
          .insert(
            RecipeIngredientsCompanion.insert(
              recipeId: chickenRecipe,
              itemId: id,
              requiredQty: qty,
            ),
          );
    }
    return true;
  });
}
