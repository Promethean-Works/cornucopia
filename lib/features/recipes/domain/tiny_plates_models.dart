// Tiny Plates recipe objects, as documented at
// https://www.tinyplates.dev/docs/recipe-object. Only the fields the app uses
// are read. Media and nutrition are left out on purpose: showing a recipe's
// images needs its publisher's permission, and nutrition data carries an
// attribution requirement.

/// The allergen features Tiny Plates reports, with the ids `/search` accepts
/// in `without` and that key a recipe's `allergens` object.
enum TinyPlatesAllergen {
  celery('celery', 'Celery'),
  crustaceans('crustaceans', 'Crustaceans'),
  eggs('eggs', 'Eggs'),
  fish('fish', 'Fish'),
  glutenCereals('gluten-cereals', 'Gluten (cereals)'),
  lupin('lupin', 'Lupin'),
  milk('milk', 'Milk'),
  molluscs('molluscs', 'Molluscs'),
  mustard('mustard', 'Mustard'),
  nutsEu('nuts-eu', 'Tree nuts (EU)'),
  peanuts('peanuts', 'Peanuts'),
  sesame('sesame', 'Sesame'),
  soy('soy', 'Soy'),
  sulphites('sulphites', 'Sulphites'),
  treeNutsUs('tree-nuts-us', 'Tree nuts (US)'),
  wheat('wheat', 'Wheat');

  const TinyPlatesAllergen(this.id, this.label);

  /// The feature id used by the API.
  final String id;

  /// Shown in the app.
  final String label;

  static TinyPlatesAllergen? fromId(String id) {
    for (final a in values) {
      if (a.id == id) return a;
    }
    return null;
  }
}

/// A recipe, from `GET /recipes/{id}` (wrapped in `recipe`) or from the
/// `results` of `GET /search` (which also carry a `score`).
class TinyPlatesRecipe {
  const TinyPlatesRecipe({
    required this.id,
    required this.title,
    this.description,
    this.score,
    this.cuisines = const [],
    this.courses = const [],
    this.allergens = const {},
    this.allergenDisclaimer,
    this.dietary = const {},
    this.ingredients = const [],
    this.instructions = const [],
    this.language = 'en',
    this.prepSeconds,
    this.cookSeconds,
    this.totalSeconds,
    this.servings,
    this.sourceUrl,
    this.authorName,
  });

  final String id;
  final String title;
  final String? description;

  /// Search rank; only comparable within one response.
  final double? score;
  final List<String> cuisines;
  final List<String> courses;

  /// Allergen feature id to whether the recipe contains it. A missing key
  /// means unknown, not absent.
  final Map<String, bool> allergens;

  /// Must be shown wherever allergen results are shown.
  final String? allergenDisclaimer;

  /// For example `vegetarian`, `glutenFree`. A missing flag means unknown.
  final Map<String, bool> dietary;
  final List<TinyPlatesIngredient> ingredients;
  final List<TinyPlatesInstruction> instructions;
  final String language;
  final int? prepSeconds;
  final int? cookSeconds;
  final int? totalSeconds;
  final int? servings;

  /// The page the recipe was read from.
  final String? sourceUrl;
  final String? authorName;

  factory TinyPlatesRecipe.fromJson(Map<String, dynamic> json) {
    final r = json['recipe'] is Map<String, dynamic>
        ? json['recipe'] as Map<String, dynamic>
        : json;
    final times = _map(r['times']);
    final allergensJson = _map(r['allergens']);
    return TinyPlatesRecipe(
      id: r['id'] as String,
      title: r['title'] as String? ?? '',
      description: r['description'] as String?,
      score: (r['score'] as num?)?.toDouble(),
      cuisines: _strings(r['cuisines']),
      courses: _strings(r['courses']),
      allergens: _flags(allergensJson),
      allergenDisclaimer: allergensJson['disclaimer'] as String?,
      dietary: _flags(_map(r['dietary'])),
      ingredients: [
        for (final e in r['ingredients'] as List? ?? const [])
          if (e is Map<String, dynamic>) TinyPlatesIngredient.fromJson(e),
      ],
      instructions: [
        for (final e in r['instructions'] as List? ?? const [])
          if (e is Map<String, dynamic>) TinyPlatesInstruction.fromJson(e),
      ]..sort((a, b) => a.step.compareTo(b.step)),
      language: r['language'] as String? ?? 'en',
      prepSeconds: _seconds(times['prep']),
      cookSeconds: _seconds(times['cook']),
      totalSeconds: _seconds(times['total']),
      servings: (_map(r['servings'])['quantity'] as num?)?.round(),
      sourceUrl: r['url'] as String?,
      authorName: _map(r['author'])['name'] as String?,
    );
  }

  /// Allergens the recipe is known to contain.
  List<TinyPlatesAllergen> get presentAllergens => [
    for (final a in TinyPlatesAllergen.values)
      if (allergens[a.id] == true) a,
  ];

  /// Total time, else prep plus cook; null when neither is known.
  int? get totalTimeSeconds {
    if (totalSeconds != null) return totalSeconds;
    if (prepSeconds == null && cookSeconds == null) return null;
    return (prepSeconds ?? 0) + (cookSeconds ?? 0);
  }

  /// Whole minutes of [totalTimeSeconds], rounded up; 0 when unknown.
  int get totalMinutes => ((totalTimeSeconds ?? 0) / 60).ceil();
}

/// One ingredient line of a recipe.
class TinyPlatesIngredient {
  const TinyPlatesIngredient({
    required this.name,
    required this.display,
    this.ingredientId,
    this.optional = false,
    this.quantity,
  });

  /// Canonical English name, e.g. "red onion".
  final String name;

  /// The line as it should be shown, e.g. "2 red onions, sliced".
  final String display;
  final String? ingredientId;
  final bool optional;
  final TinyPlatesQuantity? quantity;

  factory TinyPlatesIngredient.fromJson(Map<String, dynamic> json) {
    final q = json['quantity'];
    final name = json['name'] as String? ?? '';
    return TinyPlatesIngredient(
      name: name,
      display:
          json['display'] as String? ?? json['original'] as String? ?? name,
      ingredientId: json['ingredientId'] as String?,
      optional: json['optional'] as bool? ?? false,
      quantity: q is Map<String, dynamic> && q['value'] is num
          ? TinyPlatesQuantity.fromJson(q)
          : null,
    );
  }
}

/// An amount; a value with no unit is a count of pieces.
class TinyPlatesQuantity {
  const TinyPlatesQuantity({required this.value, this.unit, this.max});

  final double value;
  final String? unit;

  /// Top of a range ("2-3 cloves").
  final double? max;

  factory TinyPlatesQuantity.fromJson(Map<String, dynamic> json) =>
      TinyPlatesQuantity(
        value: (json['value'] as num).toDouble(),
        unit: json['unit'] as String?,
        max: (json['max'] as num?)?.toDouble(),
      );
}

/// One numbered step.
class TinyPlatesInstruction {
  const TinyPlatesInstruction({required this.step, required this.text});

  final int step;
  final String text;

  factory TinyPlatesInstruction.fromJson(Map<String, dynamic> json) =>
      TinyPlatesInstruction(
        step: (json['step'] as num?)?.toInt() ?? 0,
        text: json['text'] as String? ?? '',
      );
}

Map<String, dynamic> _map(Object? v) =>
    v is Map<String, dynamic> ? v : const {};

List<String> _strings(Object? v) =>
    v is List ? v.whereType<String>().toList() : const [];

/// The boolean entries of [json]; other values (such as `disclaimer`) are
/// skipped.
Map<String, bool> _flags(Map<String, dynamic> json) => {
  for (final e in json.entries)
    if (e.value is bool) e.key: e.value as bool,
};

int? _seconds(Object? v) => (_map(v)['seconds'] as num?)?.round();
