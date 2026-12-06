import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/database/app_database.dart';
import '../../../core/utils/quantity_parser.dart';

class OffProduct {
  const OffProduct({
    required this.barcode,
    required this.name,
    this.brand,
    this.quantityText,
    this.packQty,
    this.baseUnit,
    this.financeCategory = FinanceCategory.groceriesFood,
    this.pantrySection = 'Pantry',
    this.imageUrl,
  });

  final String barcode;
  final String name;
  final String? brand;
  final String? quantityText;
  final double? packQty;
  final BaseUnit? baseUnit;
  final FinanceCategory financeCategory;
  final String pantrySection;
  final String? imageUrl;

  String get displayName => [
    if (brand != null && brand!.isNotEmpty) brand!.split(',').first.trim(),
    name,
  ].join(' ');

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'name': name,
    'brand': brand,
    'quantityText': quantityText,
    'packQty': packQty,
    'baseUnit': baseUnit?.label,
    'financeCategory': financeCategory.value,
    'pantrySection': pantrySection,
    'imageUrl': imageUrl,
  };

  factory OffProduct.fromCache(Map<String, dynamic> j) => OffProduct(
    barcode: j['barcode'] as String,
    name: j['name'] as String,
    brand: j['brand'] as String?,
    quantityText: j['quantityText'] as String?,
    packQty: (j['packQty'] as num?)?.toDouble(),
    baseUnit: j['baseUnit'] == null
        ? null
        : const BaseUnitConverter().fromSql(j['baseUnit'] as String),
    financeCategory: FinanceCategory.fromValue(j['financeCategory'] as String),
    pantrySection: j['pantrySection'] as String,
    imageUrl: j['imageUrl'] as String?,
  );
}

class OffNetworkException implements Exception {
  const OffNetworkException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Keyless Open Food Facts v2 client with a local SQLite cache so repeated and
/// offline lookups of known barcodes work without network.
class OpenFoodFactsService {
  OpenFoodFactsService(this._db, {http.Client? client})
    : _client = client ?? http.Client();

  final AppDatabase _db;
  final http.Client _client;

  static const _fields =
      'product_name,brands,quantity,product_quantity,'
      'product_quantity_unit,categories_tags,image_front_small_url';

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
    );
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
