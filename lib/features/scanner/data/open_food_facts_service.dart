import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/database/app_database.dart';
import '../../../core/utils/quantity_parser.dart';
import 'off_models.dart';

/// Keyless Open Food Facts v2 client with a local SQLite cache so repeated and
/// offline lookups of known barcodes work without network.
class OpenFoodFactsService {
  OpenFoodFactsService(this._db, {http.Client? client})
    : _client = client ?? http.Client();

  final AppDatabase _db;
  final http.Client _client;

  static const _fields =
      'code,product_name,generic_name,brands,quantity,product_quantity,product_quantity_unit,'
      'serving_size,nutriments,ingredients_text,ingredients_tags,allergens,allergens_tags,traces,traces_tags,'
      'additives,additives_tags,additives_n,labels,labels_tags,labels_fr,'
      'packaging,packaging_tags,packaging_materials,packaging_materials_tags,packaging_shapes,packaging_shapes_tags,packaging_recyclable,packaging_recyclable_tags,'
      'categories,categories_tags,categories_fr,main_category,main_category_fr,'
      'origins,origins_tags,manufacturing_places,manufacturing_places_tags,'
      'purchase_places,stores,stores_tags,countries,countries_tags,countries_fr,'
      'image_url,image_small_url,image_front_url,image_front_small_url,'
      'image_ingredients_url,image_ingredients_small_url,image_nutrition_url,image_nutrition_small_url,'
      'image_packaging_url,image_packaging_small_url,'
      'url,creator,created_t,created_datetime,last_modified_t,last_modified_datetime,'
      'no_nutriments,nutrition_grade_fr,nutrition-score-fr_100g,nutrition-score-uk_100g,'
      'nova_group,nova_group_tags,ecoscore_grade,ecoscore_score,'
      'fruits-vegetables-nuts_100g,carbon-footprint_100g,'
      'states,states_tags,ingredients_analysis_tags,'
      'ingredients_from_palm_oil_n,ingredients_from_palm_oil_tags,'
      'ingredients_that_may_be_from_palm_oil_n,ingredients_that_may_be_from_palm_oil_tags';

  /// Returns the product, or `null` when OFF doesn't know the barcode.
  /// Throws [OffNetworkException] when offline and not cached.
  Future<OffProduct?> lookup(String barcode) async {
    final cached = await (_db.select(
      _db.productCache,
    )..where((c) => c.barcode.equals(barcode))).getSingleOrNull();
    if (cached != null) {
      return OffProduct.fromCache(
        jsonDecode(cached.json) as Map<String, dynamic>,
      );
    }

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': _fields},
    );
    http.Response res;
    try {
      res = await _client
          .get(
            uri,
            headers: {'User-Agent': 'Cornucopia/1.0 (open-source pantry app)'},
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      throw const OffNetworkException('Could not reach Open Food Facts.');
    }
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      throw OffNetworkException('Open Food Facts returned ${res.statusCode}.');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['status'] != 1 || body['product'] is! Map) return null;
    final product = parseProduct(
      barcode,
      body['product'] as Map<String, dynamic>,
    );
    if (product == null) return null;

    await _db
        .into(_db.productCache)
        .insertOnConflictUpdate(
          ProductCacheCompanion.insert(
            barcode: barcode,
            json: jsonEncode(product.toJson()),
          ),
        );
    return product;
  }

  static OffProduct? parseProduct(String barcode, Map<String, dynamic> p) {
    final name = (p['product_name'] as String?)?.trim();
    if (name == null || name.isEmpty) return null;
    final quantityText = (p['quantity'] as String?)?.trim();

    double? qty;
    BaseUnit? unit;
    final pq = p['product_quantity'];
    final pqNum = pq is num ? pq.toDouble() : double.tryParse('${pq ?? ''}');
    if (pqNum != null && pqNum > 0) {
      final u = (p['product_quantity_unit'] as String?)?.toLowerCase();
      final fromText = quantityText == null
          ? null
          : parsePackSize(quantityText);
      unit = u == 'ml' || u == 'l' || u == 'cl'
          ? BaseUnit.ml
          : u == 'g' || u == 'kg'
          ? BaseUnit.g
          : fromText?.unit;
      qty = pqNum;
    }
    if (qty == null && quantityText != null) {
      final parsed = parsePackSize(quantityText);
      qty = parsed?.qty;
      unit = parsed?.unit;
    }

    final tags = ((p['categories_tags'] as List?) ?? const [])
        .join(' ')
        .toLowerCase();
    final category = _categoryFrom(tags);

    // Parse all available fields
    final nutrients = p['nutriments'] != null
        ? OffNutrients.fromJson(p['nutriments'] as Map<String, dynamic>)
        : null;

    final ingredientsText = p['ingredients_text'] as String?;
    final ingredientsTags = _asStringList(p['ingredients_tags']);
    final allergensText = p['allergens'] as String?;
    final allergensTags = _asStringList(p['allergens_tags']);
    final tracesText = p['traces'] as String?;
    final tracesTags = _asStringList(p['traces_tags']);
    final additivesText = p['additives'] as String?;
    final additivesTags = _asStringList(p['additives_tags']);
    final additivesN = _asInt(p['additives_n']);

    final labels = p['labels'] != null || p['labels_tags'] != null
        ? OffLabels(
            labelsText: p['labels'] as String?,
            labelsTags: _asStringList(p['labels_tags']),
            labelsFr: _asStringList(p['labels_fr']),
          )
        : null;

    final packaging = p['packaging'] != null || p['packaging_tags'] != null
        ? OffPackaging(
            packagingText: p['packaging'] as String?,
            packagingTags: _asStringList(p['packaging_tags']),
            packagingMaterials: _asStringList(p['packaging_materials']),
            packagingMaterialsTags: _asStringList(p['packaging_materials_tags']),
            packagingShapes: _asStringList(p['packaging_shapes']),
            packagingShapesTags: _asStringList(p['packaging_shapes_tags']),
            packagingRecyclable: _asStringList(p['packaging_recyclable']),
            packagingRecyclableTags: _asStringList(p['packaging_recyclable_tags']),
          )
        : null;

    final categories = p['categories'] != null || p['categories_tags'] != null
        ? OffCategories(
            categoriesText: p['categories'] as String?,
            categoriesTags: _asStringList(p['categories_tags']),
            categoriesFr: _asStringList(p['categories_fr']),
            mainCategory: p['main_category'] as String?,
            mainCategoryFr: p['main_category_fr'] as String?,
          )
        : null;

    final origins = p['origins'] != null || p['origins_tags'] != null
        ? OffOrigins(
            originsText: p['origins'] as String?,
            originsTags: _asStringList(p['origins_tags']),
          )
        : null;

    final manufacturingPlaces = p['manufacturing_places'] != null || p['manufacturing_places_tags'] != null
        ? OffManufacturingPlaces(
            manufacturingPlacesText: p['manufacturing_places'] as String?,
            manufacturingPlacesTags: _asStringList(p['manufacturing_places_tags']),
          )
        : null;

    final purchasePlaces = p['purchase_places'] != null || p['stores'] != null
        ? OffPurchasePlaces(
            purchasePlacesText: p['purchase_places'] as String?,
            storesText: p['stores'] as String?,
            storesTags: _asStringList(p['stores_tags']),
            countriesText: p['countries'] as String?,
            countriesTags: _asStringList(p['countries_tags']),
            countriesFr: _asStringList(p['countries_fr']),
          )
        : null;

    final images = OffImages(
      imageUrl: p['image_url'] as String?,
      imageSmallUrl: p['image_small_url'] as String?,
      imageFrontUrl: p['image_front_url'] as String?,
      imageFrontSmallUrl: p['image_front_small_url'] as String?,
      imageIngredientsUrl: p['image_ingredients_url'] as String?,
      imageIngredientsSmallUrl: p['image_ingredients_small_url'] as String?,
      imageNutritionUrl: p['image_nutrition_url'] as String?,
      imageNutritionSmallUrl: p['image_nutrition_small_url'] as String?,
      imagePackagingUrl: p['image_packaging_url'] as String?,
      imagePackagingSmallUrl: p['image_packaging_small_url'] as String?,
    );

    final metadata = OffMetadata(
      code: p['code'] as String?,
      url: p['url'] as String?,
      creator: p['creator'] as String?,
      createdT: _asInt(p['created_t']),
      createdDatetime: p['created_datetime'] as String?,
      lastModifiedT: _asInt(p['last_modified_t']),
      lastModifiedDatetime: p['last_modified_datetime'] as String?,
      genericName: p['generic_name'] as String?,
      servingSize: p['serving_size'] as String?,
      noNutriments: p['no_nutriments'] as String?,
      additivesN: _asInt(p['additives_n']),
      ingredientsFromPalmOilN: _asInt(p['ingredients_from_palm_oil_n']),
      ingredientsFromPalmOilTags: _asStringList(p['ingredients_from_palm_oil_tags']),
      ingredientsThatMayBeFromPalmOilN: _asInt(p['ingredients_that_may_be_from_palm_oil_n']),
      ingredientsThatMayBeFromPalmOilTags: _asStringList(p['ingredients_that_may_be_from_palm_oil_tags']),
      nutritionGradeFr: p['nutrition_grade_fr'] as String?,
      nutritionScoreFr100g: _asDouble(p['nutrition-score-fr_100g']),
      nutritionScoreUk100g: _asDouble(p['nutrition-score-uk_100g']),
      novaGroup: _asInt(p['nova_group']),
      novaGroupTags: _asStringList(p['nova_group_tags']),
      ecoscoreGrade: p['ecoscore_grade'] as String?,
      ecoscoreScore: _asDouble(p['ecoscore_score']),
      fruitsVegetablesNuts100g: _asDouble(p['fruits-vegetables-nuts_100g']),
      carbonFootprint100g: _asDouble(p['carbon-footprint_100g']),
      states: _asStringList(p['states']),
      statesTags: _asStringList(p['states_tags']),
      ingredientsAnalysisTags: _asStringList(p['ingredients_analysis_tags']),
    );

    return OffProduct(
      barcode: barcode,
      name: name,
      brand: (p['brands'] as String?)?.trim(),
      quantityText: quantityText,
      packQty: qty,
      baseUnit: unit,
      financeCategory: category,
      pantrySection: _sectionFrom(tags, category),
      imageUrl: p['image_front_small_url'] as String?,
      genericName: p['generic_name'] as String?,
      servingSize: p['serving_size'] as String?,
      nutrients: nutrients,
      ingredientsText: ingredientsText,
      ingredientsTags: ingredientsTags,
      allergensText: allergensText,
      allergensTags: allergensTags,
      tracesText: tracesText,
      tracesTags: tracesTags,
      additivesText: additivesText,
      additivesTags: additivesTags,
      additivesN: additivesN,
      labels: labels,
      packaging: packaging,
      categories: categories,
      origins: origins,
      manufacturingPlaces: manufacturingPlaces,
      purchasePlaces: purchasePlaces,
      images: images,
      metadata: metadata,
      nutritionGradeFr: p['nutrition_grade_fr'] as String?,
      nutritionScoreFr: _asDouble(p['nutrition-score-fr_100g']),
      nutritionScoreUk: _asDouble(p['nutrition-score-uk_100g']),
      novaGroup: _asInt(p['nova_group']),
      ecoscoreGrade: p['ecoscore_grade'] as String?,
      ecoscoreScore: _asDouble(p['ecoscore_score']),
    );
  }

  static List<String>? _asStringList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString());
  }

  static double? _asDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  static FinanceCategory _categoryFrom(String tags) {
    // OFF lists every ancestor category, so sodas, juices and waters all carry
    // `en:non-alcoholic-beverages` (which contains "alcoholic-beverages"), and
    // alcohol-free beers carry `en:non-alcoholic-beers` and often `en:beers`.
    final nonAlcoholic = tags.contains('non-alcoholic');
    if (!nonAlcoholic &&
        (tags.contains('alcoholic-beverages') ||
            tags.contains('beers') ||
            tags.contains('wines') ||
            tags.contains('spirits'))) {
      return FinanceCategory.alcohol;
    }
    if (tags.contains('snacks') ||
        tags.contains('sweet-snacks') ||
        tags.contains('candies') ||
        tags.contains('confectioneries') ||
        tags.contains('chocolates') ||
        tags.contains('biscuits') ||
        tags.contains('chips') ||
        tags.contains('sodas')) {
      return FinanceCategory.snacksTreats;
    }
    if (tags.contains('beverages') ||
        tags.contains('waters') ||
        tags.contains('juices')) {
      return FinanceCategory.groceriesBeverages;
    }
    if (tags.contains('cleaning') ||
        tags.contains('household') ||
        tags.contains('detergent')) {
      return FinanceCategory.householdCleaning;
    }
    if (tags.contains('pet-food') || tags.contains('pet-foods')) {
      return FinanceCategory.petSupplies;
    }
    if (tags.contains('hygiene') ||
        tags.contains('cosmetics') ||
        tags.contains('personal-care')) {
      return FinanceCategory.personalCare;
    }
    return FinanceCategory.groceriesFood;
  }

  static String _sectionFrom(String tags, FinanceCategory category) {
    if (category == FinanceCategory.householdCleaning ||
        category == FinanceCategory.personalCare ||
        category == FinanceCategory.petSupplies) {
      return 'Household';
    }
    if (tags.contains('frozen')) return 'Freezer';
    if (tags.contains('dairies') ||
        tags.contains('meats') ||
        tags.contains('fresh') ||
        tags.contains('cheeses') ||
        tags.contains('yogurts')) {
      return 'Fridge';
    }
    return 'Pantry';
  }
}
