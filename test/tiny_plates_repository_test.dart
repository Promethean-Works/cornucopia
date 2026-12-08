// Tiny Plates recipes against the pantry: match scoring, quantity
// conversion and importing as a local recipe. The service is real, with a
// MockClient standing in for the network.

import 'dart:convert';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/features/pantry/data/pantry_repository.dart';
import 'package:cornucopia/features/recipes/data/recipe_repository.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_repository.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_service.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_usage.dart';
import 'package:cornucopia/features/recipes/domain/tiny_plates_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tiny_plates_service_test.dart' show documentedRecipe;

void main() {
  late AppDatabase db;
  late PantryRepository pantry;
  late RecipeRepository recipes;
  late TinyPlatesRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    pantry = PantryRepository(db);
    recipes = RecipeRepository(db, pantry);
    final service = TinyPlatesService(
      db,
      'rd_test',
      TinyPlatesUsage(await SharedPreferences.getInstance()),
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'results': [documentedRecipe()],
          }),
          200,
        ),
      ),
    );
    repo = TinyPlatesRepository(db, pantry, recipes, service);
  });

  tearDown(() => db.close());

  Future<int> addItem(String name, BaseUnit unit, {double stock = 0}) async {
    final id = await pantry.addItemWithProductType(
      name: name,
      pantrySection: 'Pantry',
      financeCategory: FinanceCategory.groceriesFood,
      baseUnit: unit,
    );
    if (stock > 0) {
      await db
          .into(db.stockBatches)
          .insert(
            StockBatchesCompanion.insert(
              itemId: id,
              initialQty: stock,
              remainingQty: stock,
              pricePaid: 1,
            ),
          );
    }
    return id;
  }

  test('match counts required ingredients with stock', () async {
    await addItem('Red lentil', BaseUnit.g, stock: 500);
    await addItem('Olive oil', BaseUnit.ml); // known, but none in stock
    final matches = await repo.searchAndMatch(query: 'lentil');

    final m = matches.single;
    // lentil, oil and salt count; optional parsley does not.
    expect(m.total, 3);
    expect(m.inStock.map((i) => i.name), ['red lentil']);
    expect(m.matchPercentage, 33);
  });

  test('importing reuses pantry items regardless of case', () async {
    // Regression: case-sensitive fuzzy matching scored "egg" against "Egg"
    // at 0.5, below the threshold, so the import tried to create a second
    // "Egg", broke the unique item name and aborted.
    final eggId = await addItem('Egg', BaseUnit.pcs);
    final json = documentedRecipe();
    (json['ingredients'] as List).add({
      'display': '2 eggs',
      'name': 'egg',
      'quantity': {'value': 2},
    });

    final result = await repo.importRecipe(TinyPlatesRecipe.fromJson(json));

    expect(result.matchedItems, ['Egg']);
    expect(result.createdItems, ['Red lentil', 'Olive oil', 'Salt']);
    final lines = await (db.select(
      db.recipeIngredients,
    )..where((l) => l.recipeId.equals(result.recipeId))).get();
    expect(lines.map((l) => l.itemId), contains(eggId));
    expect(lines, hasLength(4)); // optional parsley left out
  });

  test(
    'imported recipe keeps title, servings, time, steps and source',
    () async {
      final result = await repo.importRecipe(
        TinyPlatesRecipe.fromJson(documentedRecipe()),
      );
      final r = await (db.select(
        db.recipes,
      )..where((r) => r.id.equals(result.recipeId))).getSingle();
      expect(r.title, 'Lentil soup');
      expect(r.servings, 4);
      expect(r.prepMinutes, 35);
      expect(r.imagePath, isNull, reason: 'images need publisher permission');
      expect(jsonDecode(r.instructionsJson), [
        'Soften the onion in the oil.',
        'Simmer for 25 minutes.',
        'Source: A. Cook, https://example.com/lentil-soup',
      ]);
    },
  );

  test(
    'new items get a product type, a base unit and converted amounts',
    () async {
      final result = await repo.importRecipe(
        TinyPlatesRecipe.fromJson(documentedRecipe()),
      );
      final items = {
        for (final i in await db.select(db.items).get()) i.name: i,
      };
      expect(items['Olive oil']!.baseUnit, BaseUnit.ml);
      expect(items['Salt']!.baseUnit, BaseUnit.pcs);
      expect(items['Olive oil']!.productTypeId, isNotNull);

      final lines = await (db.select(
        db.recipeIngredients,
      )..where((l) => l.recipeId.equals(result.recipeId))).get();
      final qty = {for (final l in lines) l.itemId: l.requiredQty};
      expect(qty[items['Olive oil']!.id], 30); // 2 tbsp
      expect(qty[items['Red lentil']!.id], 200);
      expect(result.checkQuantity, isEmpty);
    },
  );

  test('a unit that cannot be converted is flagged for checking', () async {
    await addItem('Olive oil', BaseUnit.g); // tracked by weight
    final result = await repo.importRecipe(
      TinyPlatesRecipe.fromJson(documentedRecipe()),
    );
    expect(result.checkQuantity, ['Olive oil']);
  });

  test('repeated ingredients are merged into one line', () async {
    final json = documentedRecipe();
    (json['ingredients'] as List).add({
      'display': '100 g red lentils',
      'name': 'red lentil',
      'quantity': {'value': 100, 'unit': 'g'},
    });
    final result = await repo.importRecipe(TinyPlatesRecipe.fromJson(json));
    final lines = await (db.select(
      db.recipeIngredients,
    )..where((l) => l.recipeId.equals(result.recipeId))).get();
    expect(lines.map((l) => l.requiredQty), contains(300));
    expect(lines, hasLength(3));
  });

  group('convertQuantity', () {
    ({double qty, BaseUnit unit}) c(double v, [String? unit]) =>
        TinyPlatesRepository.convertQuantity(
          TinyPlatesQuantity(value: v, unit: unit),
        );

    test('metric and kitchen units become g or ml', () {
      expect(c(1.5, 'kg'), (qty: 1500.0, unit: BaseUnit.g));
      expect(c(2, 'tsp'), (qty: 10.0, unit: BaseUnit.ml));
      expect(c(1, 'cup'), (qty: 240.0, unit: BaseUnit.ml));
    });

    test('no unit, unknown units and no quantity are pieces', () {
      expect(c(3), (qty: 3.0, unit: BaseUnit.pcs));
      expect(c(2, 'clove'), (qty: 2.0, unit: BaseUnit.pcs));
      expect(TinyPlatesRepository.convertQuantity(null), (
        qty: 1.0,
        unit: BaseUnit.pcs,
      ));
    });
  });

  test(
    'matchItem prefers exact names and ignores weak fuzzy matches',
    () async {
      await addItem('Onion', BaseUnit.pcs);
      await addItem('Red onion', BaseUnit.pcs);
      final items = await db.select(db.items).get();
      expect(
        TinyPlatesRepository.matchItem('red onion', items)!.name,
        'Red onion',
      );
      expect(TinyPlatesRepository.matchItem('ONION', items)!.name, 'Onion');
      expect(TinyPlatesRepository.matchItem('salmon', items), isNull);
    },
  );
}
