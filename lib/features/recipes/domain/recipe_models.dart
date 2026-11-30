import 'dart:convert';

import '../../../core/database/app_database.dart';

enum IngredientStatus { inStock, expiring, missing }

class IngredientLine {
  const IngredientLine({
    required this.item,
    required this.requiredQty,
    required this.availableQty,
    required this.soonestExpiryDays,
  });

  final Item item;
  final double requiredQty;
  final double availableQty;

  /// Days until the soonest-expiring batch with stock (null when none expires).
  final int? soonestExpiryDays;

  bool get hasEnough => availableQty + 1e-9 >= requiredQty;
  double get deficit => hasEnough ? 0 : requiredQty - availableQty;

  IngredientStatus get status {
    if (!hasEnough) return IngredientStatus.missing;
    if (soonestExpiryDays != null && soonestExpiryDays! <= 3) {
      return IngredientStatus.expiring;
    }
    return IngredientStatus.inStock;
  }
}

class RecipeMatch {
  const RecipeMatch({
    required this.recipe,
    required this.ingredients,
    required this.costPerServing,
    required this.usesExpiringSoon,
  });

  final Recipe recipe;
  final List<IngredientLine> ingredients;
  final double costPerServing;
  final bool usesExpiringSoon;

  int get totalIngredients => ingredients.length;
  int get inStockIngredients => ingredients.where((i) => i.hasEnough).length;
  int get missingCount => totalIngredients - inStockIngredients;
  int get matchPercentage => totalIngredients == 0
      ? 0
      : (inStockIngredients / totalIngredients * 100).round();

  List<String> get steps {
    try {
      final decoded = jsonDecode(recipe.instructionsJson);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {}
    return const [];
  }
}
