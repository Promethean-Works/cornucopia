
/// Canonical Tiny Plates allergen identifiers (from /vocabularies endpoint).
/// These are the 16 EU/US regulated allergens.
enum TinyPlatesAllergen {
  glutenCereals('gluten-cereals'),
  crustaceans('crustaceans'),
  eggs('eggs'),
  fish('fish'),
  peanuts('peanuts'),
  soybeans('soybeans'),
  milk('milk'),
  nuts('nuts'),
  celery('celery'),
  mustard('mustard'),
  sesame('sesame'),
  sulphurDioxide('sulphur-dioxide'),
  lupin('lupin'),
  molluscs('molluscs'),
  barley('barley'),
  oats('oats');

  const TinyPlatesAllergen(this.id);
  final String id;

  static TinyPlatesAllergen? fromId(String id) {
    try {
      return TinyPlatesAllergen.values.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}

/// Summary of a recipe from search results.
class TinyPlatesRecipeSummary {
  const TinyPlatesRecipeSummary({
    required this.id,
    required this.title,
    required this.score,
    this.description,
    this.cuisines = const [],
    this.courses = const [],
    this.categories = const [],
    this.dietary,
    this.allergens = const {},
    this.prepTimeSeconds,
    this.cookTimeSeconds,
    this.totalTimeSeconds,
    this.servings,
    this.imageUrl,
    this.language = 'en',
    this.createdAt,
  });

  final String id;
  final String title;
  final double score;
  final String? description;
  final List<String> cuisines;
  final List<String> courses;
  final List<String> categories;
  final TinyPlatesDietaryFlags? dietary;
  final Map<String, bool> allergens;
  final int? prepTimeSeconds;
  final int? cookTimeSeconds;
  final int? totalTimeSeconds;
  final int? servings;
  final String? imageUrl;
  final String language;
  final DateTime? createdAt;

  factory TinyPlatesRecipeSummary.fromJson(Map<String, dynamic> json) {
    return TinyPlatesRecipeSummary(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String?,
      cuisines: (json['cuisines'] as List?)?.cast<String>() ?? [],
      courses: (json['courses'] as List?)?.cast<String>() ?? [],
      categories: (json['categories'] as List?)?.cast<String>() ?? [],
      dietary: json['dietary'] != null
          ? TinyPlatesDietaryFlags.fromJson(json['dietary'] as Map<String, dynamic>)
          : null,
      allergens: (json['allergens'] as Map?)?.map(
            (k, v) => MapEntry(k as String, v as bool),
          ) ??
          {},
      prepTimeSeconds: json['prep_time_seconds'] as int?,
      cookTimeSeconds: json['cook_time_seconds'] as int?,
      totalTimeSeconds: json['total_time_seconds'] as int?,
      servings: json['servings'] as int?,
      imageUrl: json['image_url'] as String? ?? json['hero_image_url'] as String?,
      language: json['language'] as String? ?? 'en',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'score': score,
        'description': description,
        'cuisines': cuisines,
        'courses': courses,
        'categories': categories,
        'dietary': dietary?.toJson(),
        'allergens': allergens,
        'prep_time_seconds': prepTimeSeconds,
        'cook_time_seconds': cookTimeSeconds,
        'total_time_seconds': totalTimeSeconds,
        'servings': servings,
        'image_url': imageUrl,
        'language': language,
        'created_at': createdAt?.toIso8601String(),
      };

  List<TinyPlatesAllergen> get presentAllergens => allergens.entries
      .where((e) => e.value)
      .map((e) => TinyPlatesAllergen.fromId(e.key))
      .whereType<TinyPlatesAllergen>()
      .toList();

  String get totalTimeFormatted {
    final total = totalTimeSeconds ?? (prepTimeSeconds ?? 0) + (cookTimeSeconds ?? 0);
    if (total <= 0) return '';
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}

/// Dietary flags from Tiny Plates.
class TinyPlatesDietaryFlags {
  const TinyPlatesDietaryFlags({
    this.vegetarian,
    this.vegan,
    this.glutenFree,
    this.dairyFree,
    this.keto,
    this.paleo,
    this.lowFodmap,
  });

  final bool? vegetarian;
  final bool? vegan;
  final bool? glutenFree;
  final bool? dairyFree;
  final bool? keto;
  final bool? paleo;
  final bool? lowFodmap;

  factory TinyPlatesDietaryFlags.fromJson(Map<String, dynamic> json) {
    return TinyPlatesDietaryFlags(
      vegetarian: json['vegetarian'] as bool?,
      vegan: json['vegan'] as bool?,
      glutenFree: json['glutenFree'] as bool?,
      dairyFree: json['dairyFree'] as bool?,
      keto: json['keto'] as bool?,
      paleo: json['paleo'] as bool?,
      lowFodmap: json['lowFodmap'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
        'vegetarian': vegetarian,
        'vegan': vegan,
        'glutenFree': glutenFree,
        'dairyFree': dairyFree,
        'keto': keto,
        'paleo': paleo,
        'lowFodmap': lowFodmap,
      };
}

/// Full recipe from Tiny Plates /recipes/{id} endpoint.
class TinyPlatesRecipe {
  const TinyPlatesRecipe({
    required this.id,
    required this.title,
    this.description,
    this.cuisines = const [],
    this.courses = const [],
    this.categories = const [],
    this.dietary,
    this.allergens = const {},
    this.equipment = const [],
    this.groups = const [],
    this.ingredients = const [],
    this.instructions = const [],
    this.language = 'en',
    this.media = const [],
    this.notes = const [],
    this.nutrition,
    this.prepTimeSeconds,
    this.cookTimeSeconds,
    this.totalTimeSeconds,
    this.servings,
    this.sourceUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? description;
  final List<String> cuisines;
  final List<String> courses;
  final List<String> categories;
  final TinyPlatesDietaryFlags? dietary;
  final Map<String, bool> allergens;
  final List<String> equipment;
  final List<String> groups;
  final List<TinyPlatesIngredient> ingredients;
  final List<TinyPlatesInstruction> instructions;
  final String language;
  final List<TinyPlatesMedia> media;
  final List<String> notes;
  final TinyPlatesNutrition? nutrition;
  final int? prepTimeSeconds;
  final int? cookTimeSeconds;
  final int? totalTimeSeconds;
  final int? servings;
  final String? sourceUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory TinyPlatesRecipe.fromJson(Map<String, dynamic> json) {
    final recipeJson = json['recipe'] as Map<String, dynamic>? ?? json;
    return TinyPlatesRecipe(
      id: recipeJson['id'] as String,
      title: recipeJson['title'] as String? ?? '',
      description: recipeJson['description'] as String?,
      cuisines: (recipeJson['cuisines'] as List?)?.cast<String>() ?? [],
      courses: (recipeJson['courses'] as List?)?.cast<String>() ?? [],
      categories: (recipeJson['categories'] as List?)?.cast<String>() ?? [],
      dietary: recipeJson['dietary'] != null
          ? TinyPlatesDietaryFlags.fromJson(
              recipeJson['dietary'] as Map<String, dynamic>)
          : null,
      allergens: (recipeJson['allergens'] as Map?)?.map(
            (k, v) => MapEntry(k as String, v as bool),
          ) ??
          {},
      equipment: (recipeJson['equipment'] as List?)?.cast<String>() ?? [],
      groups: (recipeJson['groups'] as List?)?.cast<String>() ?? [],
      ingredients: (recipeJson['ingredients'] as List?)
              ?.map((e) => TinyPlatesIngredient.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      instructions: (recipeJson['instructions'] as List?)
              ?.map((e) => TinyPlatesInstruction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      language: recipeJson['language'] as String? ?? 'en',
      media: (recipeJson['media'] as List?)
              ?.map((e) => TinyPlatesMedia.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      notes: (recipeJson['notes'] as List?)?.cast<String>() ?? [],
      nutrition: recipeJson['nutrition'] != null
          ? TinyPlatesNutrition.fromJson(recipeJson['nutrition'] as Map<String, dynamic>)
          : null,
      prepTimeSeconds: recipeJson['prep_time_seconds'] as int?,
      cookTimeSeconds: recipeJson['cook_time_seconds'] as int?,
      totalTimeSeconds: recipeJson['total_time_seconds'] as int?,
      servings: recipeJson['servings'] as int?,
      sourceUrl: recipeJson['url'] as String? ?? recipeJson['source_url'] as String?,
      createdAt: recipeJson['created_at'] != null
          ? DateTime.tryParse(recipeJson['created_at'] as String)
          : null,
      updatedAt: recipeJson['updated_at'] != null
          ? DateTime.tryParse(recipeJson['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'cuisines': cuisines,
        'courses': courses,
        'categories': categories,
        'dietary': dietary?.toJson(),
        'allergens': allergens,
        'equipment': equipment,
        'groups': groups,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'instructions': instructions.map((e) => e.toJson()).toList(),
        'language': language,
        'media': media.map((e) => e.toJson()).toList(),
        'notes': notes,
        'nutrition': nutrition?.toJson(),
        'prep_time_seconds': prepTimeSeconds,
        'cook_time_seconds': cookTimeSeconds,
        'total_time_seconds': totalTimeSeconds,
        'servings': servings,
        'source_url': sourceUrl,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  List<TinyPlatesAllergen> get presentAllergens => allergens.entries
      .where((e) => e.value)
      .map((e) => TinyPlatesAllergen.fromId(e.key))
      .whereType<TinyPlatesAllergen>()
      .toList();

  String get totalTimeFormatted {
    final total = totalTimeSeconds ?? (prepTimeSeconds ?? 0) + (cookTimeSeconds ?? 0);
    if (total <= 0) return '';
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}

/// Structured ingredient from Tiny Plates.
class TinyPlatesIngredient {
  const TinyPlatesIngredient({
    required this.display,
    this.group,
    this.ingredientId,
    this.localName,
    this.localPreparation,
    required this.name,
    this.note,
    this.optional = false,
    required this.original,
    this.preparation,
    this.quantity,
    this.size,
  });

  final String display;
  final String? group;
  final String? ingredientId;
  final String? localName;
  final String? localPreparation;
  final String name;
  final String? note;
  final bool optional;
  final String original;
  final String? preparation;
  final TinyPlatesQuantity? quantity;
  final String? size;

  factory TinyPlatesIngredient.fromJson(Map<String, dynamic> json) {
    return TinyPlatesIngredient(
      display: json['display'] as String? ?? '',
      group: json['group'] as String?,
      ingredientId: json['ingredient_id'] as String?,
      localName: json['local_name'] as String?,
      localPreparation: json['local_preparation'] as String?,
      name: json['name'] as String? ?? '',
      note: json['note'] as String?,
      optional: json['optional'] as bool? ?? false,
      original: json['original'] as String? ?? '',
      preparation: json['preparation'] as String?,
      quantity: json['quantity'] != null
          ? TinyPlatesQuantity.fromJson(json['quantity'] as Map<String, dynamic>)
          : null,
      size: json['size'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'display': display,
        'group': group,
        'ingredient_id': ingredientId,
        'local_name': localName,
        'local_preparation': localPreparation,
        'name': name,
        'note': note,
        'optional': optional,
        'original': original,
        'preparation': preparation,
        'quantity': quantity?.toJson(),
        'size': size,
      };
}

/// Quantity with unit from Tiny Plates.
class TinyPlatesQuantity {
  const TinyPlatesQuantity({
    this.max,
    this.unit,
    required this.value,
  });

  final double? max;
  final String? unit;
  final double value;

  factory TinyPlatesQuantity.fromJson(Map<String, dynamic> json) {
    return TinyPlatesQuantity(
      max: (json['max'] as num?)?.toDouble(),
      unit: json['unit'] as String?,
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'max': max,
        'unit': unit,
        'value': value,
      };
}

/// Numbered instruction step from Tiny Plates.
class TinyPlatesInstruction {
  const TinyPlatesInstruction({
    this.durationSeconds,
    this.equipment = const [],
    this.group,
    this.ingredients = const [],
    required this.step,
    this.techniques = const [],
    this.temperatureCelsius,
    this.temperatureFahrenheit,
    required this.text,
  });

  final int? durationSeconds;
  final List<String> equipment;
  final String? group;
  final List<String> ingredients;
  final int step;
  final List<String> techniques;
  final int? temperatureCelsius;
  final int? temperatureFahrenheit;
  final String text;

  factory TinyPlatesInstruction.fromJson(Map<String, dynamic> json) {
    return TinyPlatesInstruction(
      durationSeconds: json['duration']?['seconds'] as int?,
      equipment: (json['equipment'] as List?)?.cast<String>() ?? [],
      group: json['group'] as String?,
      ingredients: (json['ingredients'] as List?)?.cast<String>() ?? [],
      step: json['step'] as int,
      techniques: (json['techniques'] as List?)?.cast<String>() ?? [],
      temperatureCelsius: json['temperature']?['celsius'] as int?,
      temperatureFahrenheit: json['temperature']?['fahrenheit'] as int?,
      text: json['text'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'duration': durationSeconds != null ? {'seconds': durationSeconds} : null,
        'equipment': equipment,
        'group': group,
        'ingredients': ingredients,
        'step': step,
        'techniques': techniques,
        'temperature': temperatureCelsius != null
            ? {'celsius': temperatureCelsius}
            : temperatureFahrenheit != null
                ? {'fahrenheit': temperatureFahrenheit}
                : null,
        'text': text,
      };
}

/// Media (image/video) from Tiny Plates.
class TinyPlatesMedia {
  const TinyPlatesMedia({
    this.alt,
    this.caption,
    required this.id,
    required this.role,
    this.step,
    required this.type,
    required this.url,
    this.variants = const [],
  });

  final String? alt;
  final String? caption;
  final String id;
  final String role; // hero, gallery, step, thumbnail
  final int? step;
  final String type; // image, video
  final String url;
  final List<TinyPlatesMediaVariant> variants;

  factory TinyPlatesMedia.fromJson(Map<String, dynamic> json) {
    return TinyPlatesMedia(
      alt: json['alt'] as String?,
      caption: json['caption'] as String?,
      id: json['id'] as String,
      role: json['role'] as String? ?? 'gallery',
      step: json['step'] as int?,
      type: json['type'] as String? ?? 'image',
      url: json['url'] as String? ?? '',
      variants: (json['variants'] as List?)
              ?.map((e) => TinyPlatesMediaVariant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'alt': alt,
        'caption': caption,
        'id': id,
        'role': role,
        'step': step,
        'type': type,
        'url': url,
        'variants': variants.map((e) => e.toJson()).toList(),
      };
}

/// Media variant (different sizes/crops).
class TinyPlatesMediaVariant {
  const TinyPlatesMediaVariant({
    required this.type,
    required this.url,
  });

  final String type;
  final String url;

  factory TinyPlatesMediaVariant.fromJson(Map<String, dynamic> json) {
    return TinyPlatesMediaVariant(
      type: json['type'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'url': url,
      };
}

/// Nutrition information from Tiny Plates.
class TinyPlatesNutrition {
  const TinyPlatesNutrition({
    this.incomplete = const [],
    this.per100g,
    this.perRecipe,
    this.perServing,
  });

  final List<String> incomplete;
  final TinyPlatesNutrientSet? per100g;
  final TinyPlatesNutrientSet? perRecipe;
  final TinyPlatesNutrientSet? perServing;

  factory TinyPlatesNutrition.fromJson(Map<String, dynamic> json) {
    return TinyPlatesNutrition(
      incomplete: (json['incomplete'] as List?)?.cast<String>() ?? [],
      per100g: json['per_100g'] != null
          ? TinyPlatesNutrientSet.fromJson(json['per_100g'] as Map<String, dynamic>)
          : null,
      perRecipe: json['per_recipe'] != null
          ? TinyPlatesNutrientSet.fromJson(json['per_recipe'] as Map<String, dynamic>)
          : null,
      perServing: json['per_serving'] != null
          ? TinyPlatesNutrientSet.fromJson(json['per_serving'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'incomplete': incomplete,
        'per_100g': per100g?.toJson(),
        'per_recipe': perRecipe?.toJson(),
        'per_serving': perServing?.toJson(),
      };
}

/// Set of nutrients.
class TinyPlatesNutrientSet {
  const TinyPlatesNutrientSet({
    this.calories,
    this.carbohydrates,
    this.cholesterol,
    this.energyKj,
    this.fat,
    this.fiber,
    this.micronutrients = const {},
    this.protein,
    this.salt,
    this.saturatedFat,
    this.sodium,
    this.sugar,
  });

  final TinyPlatesNutrient? calories;
  final TinyPlatesNutrient? carbohydrates;
  final TinyPlatesNutrient? cholesterol;
  final TinyPlatesNutrient? energyKj;
  final TinyPlatesNutrient? fat;
  final TinyPlatesNutrient? fiber;
  final Map<String, TinyPlatesNutrient> micronutrients;
  final TinyPlatesNutrient? protein;
  final TinyPlatesNutrient? salt;
  final TinyPlatesNutrient? saturatedFat;
  final TinyPlatesNutrient? sodium;
  final TinyPlatesNutrient? sugar;

  factory TinyPlatesNutrientSet.fromJson(Map<String, dynamic> json) {
    return TinyPlatesNutrientSet(
      calories: json['calories'] != null
          ? TinyPlatesNutrient.fromJson(json['calories'] as Map<String, dynamic>)
          : null,
      carbohydrates: json['carbohydrates'] != null
          ? TinyPlatesNutrient.fromJson(json['carbohydrates'] as Map<String, dynamic>)
          : null,
      cholesterol: json['cholesterol'] != null
          ? TinyPlatesNutrient.fromJson(json['cholesterol'] as Map<String, dynamic>)
          : null,
      energyKj: json['energy'] != null
          ? TinyPlatesNutrient.fromJson(json['energy'] as Map<String, dynamic>)
          : null,
      fat: json['fat'] != null
          ? TinyPlatesNutrient.fromJson(json['fat'] as Map<String, dynamic>)
          : null,
      fiber: json['fiber'] != null
          ? TinyPlatesNutrient.fromJson(json['fiber'] as Map<String, dynamic>)
          : null,
      micronutrients: (json['micronutrients'] as Map?)?.map(
            (k, v) =>
                MapEntry(k as String, TinyPlatesNutrient.fromJson(v as Map<String, dynamic>)),
          ) ??
          {},
      protein: json['protein'] != null
          ? TinyPlatesNutrient.fromJson(json['protein'] as Map<String, dynamic>)
          : null,
      salt: json['salt'] != null
          ? TinyPlatesNutrient.fromJson(json['salt'] as Map<String, dynamic>)
          : null,
      saturatedFat: json['saturated_fat'] != null
          ? TinyPlatesNutrient.fromJson(json['saturated_fat'] as Map<String, dynamic>)
          : null,
      sodium: json['sodium'] != null
          ? TinyPlatesNutrient.fromJson(json['sodium'] as Map<String, dynamic>)
          : null,
      sugar: json['sugar'] != null
          ? TinyPlatesNutrient.fromJson(json['sugar'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'calories': calories?.toJson(),
        'carbohydrates': carbohydrates?.toJson(),
        'cholesterol': cholesterol?.toJson(),
        'energy': energyKj?.toJson(),
        'fat': fat?.toJson(),
        'fiber': fiber?.toJson(),
        'micronutrients': micronutrients.map((k, v) => MapEntry(k, v.toJson())),
        'protein': protein?.toJson(),
        'salt': salt?.toJson(),
        'saturated_fat': saturatedFat?.toJson(),
        'sodium': sodium?.toJson(),
        'sugar': sugar?.toJson(),
      };
}

/// Single nutrient with value and unit.
class TinyPlatesNutrient {
  const TinyPlatesNutrient({
    required this.unit,
    required this.value,
  });

  final String unit;
  final double value;

  factory TinyPlatesNutrient.fromJson(Map<String, dynamic> json) {
    return TinyPlatesNutrient(
      unit: json['unit'] as String? ?? '',
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'unit': unit,
        'value': value,
      };
}