import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/format.dart';
import '../../pantry/data/pantry_repository.dart';
import '../domain/recipe_models.dart';

class RecipeDraftIngredient {
  const RecipeDraftIngredient(this.itemId, this.qty);
  final int itemId;
  final double qty;
}

class RecipeRepository {
  RecipeRepository(this._db, this._pantry);
  final AppDatabase _db;
  final PantryRepository _pantry;

  static const _expiringWindow = Duration(days: 3);

  /// All recipes ranked by: match % desc, uses-expiring desc, prep time asc.
  Stream<List<RecipeMatch>> watchCookableRecipes() => _db.watchComputed({
    _db.recipes,
    _db.recipeIngredients,
    _db.items,
    _db.stockBatches,
    _db.priceObservations,
  }, _computeAll);

  Stream<RecipeMatch?> watchRecipe(int id) => watchCookableRecipes().map(
    (all) => all.where((m) => m.recipe.id == id).firstOrNull,
  );

  Future<List<RecipeMatch>> _computeAll() async {
    final recipes = await _db.select(_db.recipes).get();
    final ingredients = await _db.select(_db.recipeIngredients).get();
    final items = {for (final i in await _db.select(_db.items).get()) i.id: i};
    final batches = await _db.select(_db.stockBatches).get();
    final now = DateTime.now();
    final soon = now.add(_expiringWindow);

    // Weighted-average unit cost per item: sum(pricePaid) / sum(initialQty).
    final unitCost = <int, double>{};
    final byItem = <int, List<StockBatch>>{};
    for (final b in batches) {
      byItem.putIfAbsent(b.itemId, () => []).add(b);
    }
    for (final e in byItem.entries) {
      final qty = e.value.fold<double>(0, (s, b) => s + b.initialQty);
      final paid = e.value.fold<double>(0, (s, b) => s + b.pricePaid);
      if (qty > 0) unitCost[e.key] = paid / qty;
    }

    final matches = <RecipeMatch>[];
    for (final recipe in recipes) {
      final lines = <IngredientLine>[];
      var usesExpiring = false;
      var cost = 0.0;
      for (final ing in ingredients.where((i) => i.recipeId == recipe.id)) {
        final item = items[ing.itemId];
        if (item == null) continue;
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
        cost += (unit ?? 0) * ing.requiredQty;
        lines.add(
          IngredientLine(
            item: item,
            requiredQty: ing.requiredQty,
            availableQty: available,
            soonestExpiryDays: expiries.isEmpty
                ? null
                : daysUntil(expiries.first, now),
          ),
        );
      }
      matches.add(
        RecipeMatch(
          recipe: recipe,
          ingredients: lines,
          costPerServing: recipe.servings > 0 ? cost / recipe.servings : cost,
          usesExpiringSoon: usesExpiring,
        ),
      );
    }

    matches.sort((a, b) {
      final byMatch = b.matchPercentage.compareTo(a.matchPercentage);
      if (byMatch != 0) return byMatch;
      if (a.usesExpiringSoon != b.usesExpiringSoon) {
        return a.usesExpiringSoon ? -1 : 1;
      }
      return a.recipe.prepMinutes.compareTo(b.recipe.prepMinutes);
    });
    return matches;
  }

  /// Queues every deficit ingredient (`required - available`) of [recipeId].
  /// Returns how many shopping entries were created or updated.
  Future<int> addMissingToShoppingList(int recipeId) async {
    final match = (await _computeAll())
        .where((m) => m.recipe.id == recipeId)
        .firstOrNull;
    if (match == null) return 0;
    var count = 0;
    await _db.transaction(() async {
      for (final line in match.ingredients.where((l) => !l.hasEnough)) {
        await _db.upsertShoppingEntry(
          itemId: line.item.id,
          qty: line.deficit,
          source: ListSource.recipeMissing,
          recipeId: recipeId,
        );
        count++;
      }
    });
    return count;
  }

  /// "Cooked This": deducts every ingredient from stock via FIFO. Ingredients
  /// that are only partially available are consumed as far as stock allows.
  Future<void> cook(int recipeId) async {
    final match = (await _computeAll())
        .where((m) => m.recipe.id == recipeId)
        .firstOrNull;
    if (match == null) return;
    await _db.transaction(() async {
      for (final line in match.ingredients) {
        await _pantry.consumeItemFifo(line.item.id, line.requiredQty);
      }
    });
  }

  Future<int> createRecipe({
    required String title,
    required int prepMinutes,
    required int servings,
    required List<String> steps,
    required List<RecipeDraftIngredient> ingredients,
    String? imagePath,
  }) => _db.transaction(() async {
    final id = await _db
        .into(_db.recipes)
        .insert(
          RecipesCompanion.insert(
            title: title.trim(),
            prepMinutes: prepMinutes,
            servings: servings,
            instructionsJson: jsonEncode(steps),
            imagePath: Value(imagePath),
          ),
        );
    for (final ing in ingredients) {
      await _db
          .into(_db.recipeIngredients)
          .insert(
            RecipeIngredientsCompanion.insert(
              recipeId: id,
              itemId: ing.itemId,
              requiredQty: ing.qty,
            ),
          );
    }
    return id;
  });

  Future<void> deleteRecipe(int id) =>
      (_db.delete(_db.recipes)..where((r) => r.id.equals(id))).go();
}
