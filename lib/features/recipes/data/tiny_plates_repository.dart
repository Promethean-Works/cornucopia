import 'package:string_similarity/string_similarity.dart';

import '../../../core/database/app_database.dart';
import '../../pantry/data/pantry_repository.dart';
import '../domain/tiny_plates_models.dart';
import 'recipe_repository.dart';
import 'tiny_plates_service.dart';

/// A Tiny Plates recipe scored against the pantry.
class TinyPlatesRecipeMatch {
  const TinyPlatesRecipeMatch({
    required this.recipe,
    required this.inStock,
    required this.missing,
  });

  final TinyPlatesRecipe recipe;

  /// Required ingredients matching a pantry item that has stock.
  final List<TinyPlatesIngredient> inStock;

  /// Required ingredients with no pantry item, or none in stock.
  final List<TinyPlatesIngredient> missing;

  int get total => inStock.length + missing.length;

  /// Share of required ingredients in stock, as a whole percent.
  int get matchPercentage =>
      total == 0 ? 0 : (inStock.length / total * 100).round();
}

/// The result of importing a Tiny Plates recipe.
class ImportedRecipe {
  const ImportedRecipe({
    required this.recipeId,
    required this.matchedItems,
    required this.createdItems,
    required this.checkQuantity,
  });

  /// The new local recipe.
  final int recipeId;

  /// Names of existing pantry items the recipe now uses.
  final List<String> matchedItems;

  /// Names of pantry items created for ingredients the pantry lacked.
  final List<String> createdItems;

  /// Names of items whose quantity could not be converted to the item's unit
  /// (say cups of flour for an item tracked in grams); check them in the
  /// recipe.
  final List<String> checkQuantity;
}

/// Finds Tiny Plates recipes, scores them against the pantry and imports them
/// as local recipes. Matching happens on the device: nothing about the
/// pantry is sent.
class TinyPlatesRepository {
  TinyPlatesRepository(this._db, this._pantry, this._recipes, this._service);

  final AppDatabase _db;
  final PantryRepository _pantry;
  final RecipeRepository _recipes;
  final TinyPlatesService _service;

  /// Names closer than this (string similarity, 0 to 1) count as the same
  /// item.
  static const matchThreshold = 0.75;

  /// Searches Tiny Plates (one request, or none if cached) and scores each
  /// result against the pantry, best match first.
  Future<List<TinyPlatesRecipeMatch>> searchAndMatch({
    required String query,
    int limit = 10,
    List<TinyPlatesAllergen> without = const [],
  }) async {
    final recipes = await _service.search(
      query: query,
      limit: limit,
      without: without,
    );
    final items = await _db.select(_db.items).get();
    final stock = await _stockByItem();
    final matches = [for (final r in recipes) _score(r, items, stock)]
      ..sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return matches;
  }

  /// Imports [recipe] as a local recipe. Ingredients matching a pantry item
  /// use it; the rest become new pantry items (with a product type), with
  /// no stock. Quantities are converted to each item's base unit where
  /// possible. Images are not imported: showing them needs the publisher's
  /// permission.
  Future<ImportedRecipe> importRecipe(
    TinyPlatesRecipe recipe,
  ) => _db.transaction(() async {
    final items = await _db.select(_db.items).get();
    final qtyByItem = <int, double>{};
    final matched = <String>[];
    final created = <String>[];
    final check = <String>{};

    for (final ing in recipe.ingredients) {
      if (ing.optional || ing.name.trim().isEmpty) continue;
      final amount = convertQuantity(ing.quantity);
      var item = matchItem(ing.name, items);
      if (item == null) {
        final name = _capitalise(ing.name.trim());
        final id = await _pantry.addItemWithProductType(
          name: name,
          pantrySection: guessPantrySection(ing.name),
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: amount.unit,
          productTypeName: name,
        );
        item = await (_db.select(
          _db.items,
        )..where((i) => i.id.equals(id))).getSingle();
        items.add(item);
        created.add(item.name);
      } else if (!matched.contains(item.name) && !created.contains(item.name)) {
        matched.add(item.name);
      }
      if (item.baseUnit != amount.unit) check.add(item.name);
      qtyByItem[item.id] = (qtyByItem[item.id] ?? 0) + amount.qty;
    }

    final steps = [
      for (final s in recipe.instructions)
        if (s.text.trim().isNotEmpty) s.text.trim(),
      if (recipe.sourceUrl != null)
        'Source: ${recipe.authorName != null ? '${recipe.authorName}, ' : ''}'
            '${recipe.sourceUrl}',
    ];
    final recipeId = await _recipes.createRecipe(
      title: recipe.title.trim().isEmpty ? 'Untitled recipe' : recipe.title,
      prepMinutes: recipe.totalMinutes,
      servings: recipe.servings ?? 1,
      steps: steps,
      ingredients: [
        for (final e in qtyByItem.entries)
          RecipeDraftIngredient(e.key, e.value),
      ],
    );
    return ImportedRecipe(
      recipeId: recipeId,
      matchedItems: matched,
      createdItems: created,
      checkQuantity: check.toList(),
    );
  });

  // ---------------------------------------------------------------------------

  Future<Map<int, double>> _stockByItem() async {
    final batches = await _db.select(_db.stockBatches).get();
    final byItem = <int, double>{};
    for (final b in batches) {
      byItem[b.itemId] = (byItem[b.itemId] ?? 0) + b.remainingQty;
    }
    return byItem;
  }

  TinyPlatesRecipeMatch _score(
    TinyPlatesRecipe recipe,
    List<Item> items,
    Map<int, double> stock,
  ) {
    final inStock = <TinyPlatesIngredient>[];
    final missing = <TinyPlatesIngredient>[];
    for (final ing in recipe.ingredients) {
      if (ing.optional || ing.name.trim().isEmpty) continue;
      final item = matchItem(ing.name, items);
      // Units differ too often (cups against grams) to compare amounts, so
      // any stock of a matching item counts.
      if (item != null && (stock[item.id] ?? 0) > 0) {
        inStock.add(ing);
      } else {
        missing.add(ing);
      }
    }
    return TinyPlatesRecipeMatch(
      recipe: recipe,
      inStock: inStock,
      missing: missing,
    );
  }

  /// The pantry item for an ingredient [name]: an exact match ignoring case,
  /// else the most similar name above [matchThreshold].
  static Item? matchItem(String name, List<Item> items) {
    final wanted = name.trim().toLowerCase();
    if (wanted.isEmpty) return null;
    for (final item in items) {
      if (item.name.trim().toLowerCase() == wanted) return item;
    }
    Item? best;
    var bestScore = matchThreshold;
    for (final item in items) {
      final score = wanted.similarityTo(item.name.trim().toLowerCase());
      if (score > bestScore) {
        bestScore = score;
        best = item;
      }
    }
    return best;
  }

  /// [q] in a base unit. No quantity counts as one piece; a value with no
  /// unit is a count of pieces (per the Tiny Plates docs); units with no
  /// fixed size (clove, pinch, can) are kept as pieces.
  static ({double qty, BaseUnit unit}) convertQuantity(TinyPlatesQuantity? q) {
    if (q == null) return (qty: 1, unit: BaseUnit.pcs);
    final unit = q.unit?.trim().toLowerCase();
    final factor = unit == null ? null : _toBase[unit];
    if (factor == null) return (qty: q.value, unit: BaseUnit.pcs);
    return (qty: q.value * factor.$1, unit: factor.$2);
  }

  static const _toBase = <String, (double, BaseUnit)>{
    'mg': (0.001, BaseUnit.g),
    'g': (1, BaseUnit.g),
    'kg': (1000, BaseUnit.g),
    'oz': (28.3495, BaseUnit.g),
    'lb': (453.592, BaseUnit.g),
    'ml': (1, BaseUnit.ml),
    'cl': (10, BaseUnit.ml),
    'dl': (100, BaseUnit.ml),
    'l': (1000, BaseUnit.ml),
    'tsp': (5, BaseUnit.ml),
    'tbsp': (15, BaseUnit.ml),
    'cup': (240, BaseUnit.ml),
    'fl oz': (29.5735, BaseUnit.ml),
    'pint': (473.176, BaseUnit.ml),
    'quart': (946.353, BaseUnit.ml),
  };

  /// Where a new item is probably kept (one of `pantrySections`): fresh
  /// meat, fish and dairy in the fridge, everything else in the pantry. The
  /// user can move it.
  static String guessPantrySection(String name) {
    const fridge = [
      'chicken',
      'beef',
      'pork',
      'lamb',
      'fish',
      'salmon',
      'shrimp',
      'prawn',
      'bacon',
      'sausage',
      'turkey',
      'mince',
      'milk',
      'cheese',
      'butter',
      'yogurt',
      'yoghurt',
      'cream',
      'egg',
      'tofu',
      'lettuce',
      'spinach',
    ];
    final n = name.toLowerCase();
    return fridge.any(n.contains) ? 'Fridge' : 'Pantry';
  }

  static String _capitalise(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
