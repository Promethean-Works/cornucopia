import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:string_similarity/string_similarity.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/format.dart';
import '../../pantry/data/pantry_repository.dart';
import '../domain/recipe_models.dart';
import '../domain/tiny_plates_models.dart';
import 'tiny_plates_service.dart';

/// Result of importing a Tiny Plates recipe.
class ImportedRecipe {
  const ImportedRecipe({
    required this.recipeId,
    required this.tinyPlatesId,
    required this.matchedIngredients,
    required this.newIngredients,
    required this.unmatchedIngredients,
  });

  final int recipeId;
  final String tinyPlatesId;
  final List<MatchedIngredient> matchedIngredients;
  final List<NewIngredient> newIngredients;
  final List<UnmatchedIngredient> unmatchedIngredients;

  int get totalIngredients =>
      matchedIngredients.length + newIngredients.length + unmatchedIngredients.length;
  int get matchedCount => matchedIngredients.length;
}

/// An ingredient that matched an existing pantry item.
class MatchedIngredient {
  const MatchedIngredient({
    required this.tinyPlatesIngredient,
    required this.item,
    required this.confidence,
  });

  final TinyPlatesIngredient tinyPlatesIngredient;
  final Item item;
  final double confidence; // 0.0 to 1.0
}

/// A new ingredient that will create a new pantry item.
class NewIngredient {
  const NewIngredient({
    required this.tinyPlatesIngredient,
    required this.suggestedItemName,
    required this.suggestedBaseUnit,
    required this.suggestedPantrySection,
    required this.suggestedFinanceCategory,
  });

  final TinyPlatesIngredient tinyPlatesIngredient;
  final String suggestedItemName;
  final BaseUnit suggestedBaseUnit;
  final String suggestedPantrySection;
  final FinanceCategory suggestedFinanceCategory;
}

/// An ingredient that couldn't be matched or created.
class UnmatchedIngredient {
  const UnmatchedIngredient({required this.tinyPlatesIngredient, this.reason});

  final TinyPlatesIngredient tinyPlatesIngredient;
  final String? reason;
}

/// Repository for Tiny Plates recipe integration.
class TinyPlatesRepository {
  TinyPlatesRepository(this._db, this._pantry, this._service);

  final AppDatabase _db;
  final PantryRepository _pantry;
  final TinyPlatesService _service;

  /// Search recipes and compute pantry match percentage for each.
  Future<List<TinyPlatesRecipeMatch>> searchAndMatch({
    required String query,
    int limit = 10,
    List<TinyPlatesAllergen> withoutAllergens = const [],
  }) async {
    final summaries = await _service.search(
      query: query,
      limit: limit,
      withoutAllergens: withoutAllergens,
    );

    // Get all pantry items for matching
    final items = await _db.select(_db.items).get();
    final itemMap = {for (final i in items) i.id: i};

    final matches = <TinyPlatesRecipeMatch>[];
    for (final summary in summaries) {
      // Fetch full recipe to get ingredients
      final recipe = await _service.getRecipe(summary.id);
      if (recipe == null) continue;

      final match = await _computePantryMatch(recipe, itemMap);
      matches.add(TinyPlatesRecipeMatch(
        summary: summary,
        match: match,
        fullRecipe: recipe,
      ));
    }

    // Sort by match percentage desc
    matches.sort((a, b) => b.match.matchPercentage.compareTo(a.match.matchPercentage));
    return matches;
  }

  /// Compute pantry match for a Tiny Plates recipe.
  Future<RecipeMatch> _computePantryMatch(
      TinyPlatesRecipe recipe, Map<int, Item> itemMap) async {
    final lines = <IngredientLine>[];
    var usesExpiring = false;
    var cost = 0.0;

    // Get stock batches for available quantities
    final batches = await _db.select(_db.stockBatches).get();
    final byItem = <int, List<StockBatch>>{};
    for (final b in batches) {
      byItem.putIfAbsent(b.itemId, () => []).add(b);
    }

    // Compute unit costs
    final unitCost = <int, double>{};
    for (final e in byItem.entries) {
      final qty = e.value.fold<double>(0, (s, b) => s + b.initialQty);
      final paid = e.value.fold<double>(0, (s, b) => s + b.pricePaid);
      if (qty > 0) unitCost[e.key] = paid / qty;
    }

    final now = DateTime.now();
    final soon = now.add(const Duration(days: 3));

    for (final ing in recipe.ingredients) {
      // Try to match to existing item
      final match = _matchIngredientToItem(ing, itemMap);
      final item = match?.item;
      final confidence = match?.confidence ?? 0.0;

      if (item == null) {
        // No match - create a placeholder ingredient line
        lines.add(
          IngredientLine(
            item: Item(
              id: -1,
              name: ing.name,
              barcode: null,
              pantrySection: 'Other',
              financeCategory: FinanceCategory.groceriesFood,
              baseUnit: BaseUnit.g,
              minStockQty: 0,
              autoRestock: false,
              defaultRestockQty: 1,
              createdAt: DateTime.now(),
            ),
            requiredQty: _extractQuantity(ing),
            availableQty: 0,
            soonestExpiryDays: null,
          ),
        );
        continue;
      }

      final live = (byItem[item.id] ?? const <StockBatch>[])
          .where((b) => b.remainingQty > 0)
          .toList();
      final available = live.fold<double>(0, (s, b) => s + b.remainingQty);
      final expiries =
          live.map((b) => b.expiresAt).whereType<DateTime>().toList()..sort();

      if (available > 0 &&
          expiries.isNotEmpty &&
          !expiries.first.isAfter(soon)) {
        usesExpiring = true;
      }

      var unit = unitCost[item.id];
      unit ??= await _db.cheapestUnitPrice(item.id);
      cost += (unit ?? 0) * _extractQuantity(ing);

      lines.add(
        IngredientLine(
          item: item,
          requiredQty: _extractQuantity(ing),
          availableQty: available,
          soonestExpiryDays: expiries.isEmpty
              ? null
              : daysUntil(expiries.first, now),
        ),
      );
    }

    return RecipeMatch(
      recipe: Recipe(
        id: 0, // Temporary, will be set on import
        title: recipe.title,
        prepMinutes: ((recipe.prepTimeSeconds ?? 0) / 60).round(),
        servings: recipe.servings ?? 4,
        instructionsJson: jsonEncode(recipe.instructions.map((i) => i.text).toList()),
        imagePath: Value(recipe.media.firstWhere(
          (m) => m.role == 'hero',
          orElse: () => recipe.media.firstOrNull,
        )?.url),
        createdAt: DateTime.now(),
      ),
      ingredients: lines,
      costPerServing: recipe.servings != null && recipe.servings! > 0
          ? cost / recipe.servings!
          : cost,
      usesExpiringSoon: usesExpiring,
    );
  }

  /// Match a Tiny Plates ingredient to an existing pantry item using fuzzy matching.
  MatchedIngredient? _matchIngredientToItem(
      TinyPlatesIngredient ing, Map<int, Item> itemMap) {
    if (itemMap.isEmpty) return null;

    // Use ingredientId if available for exact matching
    // For now, use name-based fuzzy matching
    String searchName = ing.ingredientId ?? ing.name;

    Item? bestMatch;
    double bestScore = 0.0;

    for (final item in itemMap.values) {
      final score = searchName.similarityTo(item.name);
      if (score > bestScore && score > 0.6) { // Threshold for matching
        bestScore = score;
        bestMatch = item;
      }
    }

    if (bestMatch != null) {
      return MatchedIngredient(
        tinyPlatesIngredient: ing,
        item: bestMatch,
        confidence: bestScore,
      );
    }

    return null;
  }

  /// Extract quantity from Tiny Plates ingredient.
  double _extractQuantity(TinyPlatesIngredient ing) {
    if (ing.quantity == null) return 1.0; // Default to 1 piece
    return ing.quantity!.value;
  }

  /// Import a Tiny Plates recipe into the local database.
  /// Returns the local recipe ID and matching info.
  Future<ImportedRecipe> importRecipe(
    String tinyPlatesId, {
    int? servings,
  }) async {
    final recipe = await _service.getRecipe(tinyPlatesId, servings: servings);
    if (recipe == null) {
      throw TinyPlatesException('Recipe not found: $tinyPlatesId');
    }

    return _db.transaction(() async {
      // Match ingredients to existing items or create new ones
      final items = await _db.select(_db.items).get();
      final itemMap = {for (final i in items) i.id: i};

      final matched = <MatchedIngredient>[];
      final newIngredients = <NewIngredient>[];
      final unmatched = <UnmatchedIngredient>[];

      final ingredientCompanions = <RecipeIngredientsCompanion>[];

      for (final ing in recipe.ingredients) {
        final match = _matchIngredientToItem(ing, itemMap);
        final qty = _extractQuantity(ing);

        if (match != null) {
          matched.add(match);
          ingredientCompanions.add(
            RecipeIngredientsCompanion.insert(
              recipeId: 0, // Will be updated after recipe insert
              itemId: match.item.id,
              requiredQty: qty,
            ),
          );
        } else {
          // Create new item
          final suggested = _suggestItemDetails(ing);
          newIngredients.add(
            NewIngredient(
              tinyPlatesIngredient: ing,
              suggestedItemName: suggested.$1,
              suggestedBaseUnit: suggested.$2,
              suggestedPantrySection: suggested.$3,
              suggestedFinanceCategory: suggested.$4,
            ),
          );

          // Create the item
          final itemId = await _createItemFromSuggestion(suggested);
          itemMap[itemId] = Item(
            id: itemId,
            name: suggested.$1,
            barcode: null,
            pantrySection: suggested.$3,
            financeCategory: suggested.$4,
            baseUnit: suggested.$2,
            minStockQty: 0,
            autoRestock: false,
            defaultRestockQty: 1,
            createdAt: DateTime.now(),
          );

          ingredientCompanions.add(
            RecipeIngredientsCompanion.insert(
              recipeId: 0,
              itemId: itemId,
              requiredQty: qty,
            ),
          );
        }
      }

      // Create the recipe
      final recipeId = await _db.into(_db.recipes).insert(
        RecipesCompanion.insert(
          title: recipe.title,
          prepMinutes: ((recipe.prepTimeSeconds ?? 0) / 60).round(),
          servings: recipe.servings ?? 4,
          instructionsJson: jsonEncode(recipe.instructions.map((i) => i.text).toList()),
          imagePath: Value(recipe.media.firstWhere(
            (m) => m.role == 'hero',
            orElse: () => recipe.media.firstOrNull,
          )?.url),
        ),
      );

      // Update ingredient companions with recipe ID and insert
      for (final companion in ingredientCompanions) {
        await _db.into(_db.recipeIngredients).insert(
          RecipeIngredientsCompanion(
            recipeId: Value(recipeId),
            itemId: companion.itemId,
            requiredQty: companion.requiredQty,
          ),
        );
      }

      return ImportedRecipe(
        recipeId: recipeId,
        tinyPlatesId: tinyPlatesId,
        matchedIngredients: matched,
        newIngredients: newIngredients,
        unmatchedIngredients: unmatched,
      );
    });
  }

  /// Suggest item details from a Tiny Plates ingredient.
  (String, BaseUnit, String, FinanceCategory) _suggestItemDetails(
      TinyPlatesIngredient ing) {
    // Determine base unit from quantity unit
    BaseUnit baseUnit = BaseUnit.g;
    if (ing.quantity?.unit != null) {
      final unit = ing.quantity!.unit!.toLowerCase();
      if (['ml', 'l', 'liter', 'litre', 'cup', 'tbsp', 'tsp', 'tablespoon', 'teaspoon']
          .contains(unit)) {
        baseUnit = BaseUnit.ml;
      } else if (['pcs', 'piece', 'pieces', 'count', 'each', 'whole'].contains(unit)) {
        baseUnit = BaseUnit.pcs;
      }
    }

    // Determine pantry section from ingredient name/category
    String pantrySection = _guessPantrySection(ing.name);
    FinanceCategory financeCategory = _guessFinanceCategory(ing.name);

    return (ing.name, baseUnit, pantrySection, financeCategory);
  }

  String _guessPantrySection(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('meat') || lower.contains('chicken') || lower.contains('beef') ||
        lower.contains('pork') || lower.contains('fish') || lower.contains('seafood')) {
      return 'Meat & Seafood';
    }
    if (lower.contains('vegetable') || lower.contains('carrot') || lower.contains('onion') ||
        lower.contains('pepper') || lower.contains('tomato') || lower.contains('lettuce') ||
        lower.contains('spinach') || lower.contains('broccoli') || lower.contains('potato')) {
      return 'Produce';
    }
    if (lower.contains('fruit') || lower.contains('apple') || lower.contains('banana') ||
        lower.contains('lemon') || lower.contains('lime') || lower.contains('orange')) {
      return 'Produce';
    }
    if (lower.contains('milk') || lower.contains('cheese') || lower.contains('butter') ||
        lower.contains('yogurt') || lower.contains('cream') || lower.contains('dairy')) {
      return 'Dairy';
    }
    if (lower.contains('flour') || lower.contains('sugar') || lower.contains('salt') ||
        lower.contains('pepper') || lower.contains('spice') || lower.contains('herb') ||
        lower.contains('oil') || lower.contains('vinegar') || lower.contains('sauce')) {
      return 'Pantry';
    }
    if (lower.contains('rice') || lower.contains('pasta') || lower.contains('noodle') ||
        lower.contains('grain') || lower.contains('quinoa') || lower.contains('cereal')) {
      return 'Grains & Pasta';
    }
    if (lower.contains('bean') || lower.contains('lentil') || lower.contains('chickpea') ||
        lower.contains('legume')) {
      return 'Canned & Dry Goods';
    }
    return 'Other';
  }

  FinanceCategory _guessFinanceCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('meat') || lower.contains('chicken') || lower.contains('beef') ||
        lower.contains('pork') || lower.contains('fish') || lower.contains('seafood')) {
      return FinanceCategory.groceriesFood;
    }
    if (lower.contains('vegetable') || lower.contains('fruit') ||
        lower.contains('carrot') || lower.contains('onion') || lower.contains('pepper') ||
        lower.contains('tomato') || lower.contains('lettuce') || lower.contains('spinach') ||
        lower.contains('broccoli') || lower.contains('potato') || lower.contains('apple') ||
        lower.contains('banana') || lower.contains('lemon') || lower.contains('lime') ||
        lower.contains('orange')) {
      return FinanceCategory.groceriesFood;
    }
    if (lower.contains('milk') || lower.contains('cheese') || lower.contains('butter') ||
        lower.contains('yogurt') || lower.contains('cream') || lower.contains('dairy')) {
      return FinanceCategory.groceriesFood;
    }
    if (lower.contains('flour') || lower.contains('sugar') || lower.contains('salt') ||
        lower.contains('pepper') || lower.contains('spice') || lower.contains('herb') ||
        lower.contains('oil') || lower.contains('vinegar') || lower.contains('sauce') ||
        lower.contains('rice') || lower.contains('pasta') || lower.contains('noodle') ||
        lower.contains('grain') || lower.contains('quinoa') || lower.contains('cereal') ||
        lower.contains('bean') || lower.contains('lentil') || lower.contains('chickpea') ||
        lower.contains('legume')) {
      return FinanceCategory.groceriesFood;
    }
    return FinanceCategory.groceriesFood;
  }

  /// Create a new pantry item from suggestion.
  Future<int> _createItemFromSuggestion(
      (String, BaseUnit, String, FinanceCategory) suggestion) async {
    final (name, baseUnit, pantrySection, financeCategory) = suggestion;

    // Create item
    return await _db.into(_db.items).insert(
      ItemsCompanion.insert(
        name: name,
        pantrySection: pantrySection,
        financeCategory: financeCategory,
        baseUnit: baseUnit,
      ),
    );
  }

  /// Get a stream of online recipe matches (for UI).
  Stream<List<TinyPlatesRecipeMatch>> watchOnlineRecipes({
    required String query,
    int limit = 10,
    List<TinyPlatesAllergen> withoutAllergens = const [],
  }) {
    // This would need to be implemented with a periodic timer or manual refresh
    // For now, return an empty stream - the UI will call searchAndMatch directly
    return Stream.value([]);
  }
}

/// Combined Tiny Plates summary + pantry match.
class TinyPlatesRecipeMatch {
  const TinyPlatesRecipeMatch({
    required this.summary,
    required this.match,
    required this.fullRecipe,
  });

  final TinyPlatesRecipeSummary summary;
  final RecipeMatch match;
  final TinyPlatesRecipe fullRecipe;

  String get title => summary.title;
  String get id => summary.id;
  int get matchPercentage => match.matchPercentage;
  List<IngredientLine> get ingredients => match.ingredients;
  bool get usesExpiringSoon => match.usesExpiringSoon;
  String? get imageUrl => summary.imageUrl;
  String? get totalTimeFormatted => summary.totalTimeFormatted;
  List<TinyPlatesAllergen> get presentAllergens => summary.presentAllergens;
  TinyPlatesDietaryFlags? get dietary => summary.dietary;
}