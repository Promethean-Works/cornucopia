import 'package:drift/drift.dart';

// ---------------------------------------------------------------------------
// Enums (stored as TEXT through type converters)
// ---------------------------------------------------------------------------

enum BaseUnit {
  g('g'),
  ml('ml'),
  pcs('pcs');

  const BaseUnit(this.label);
  final String label;
}

enum FinanceCategory {
  groceriesFood('groceries_food', 'Groceries Food'),
  groceriesBeverages('groceries_beverages', 'Beverages'),
  householdCleaning('household_cleaning', 'Household'),
  personalCare('personal_care', 'Personal Care'),
  petSupplies('pet_supplies', 'Pet Supplies'),
  healthPharmacy('health_pharmacy', 'Health & Pharmacy'),
  snacksTreats('snacks_treats', 'Snacks & Treats', essential: false),
  alcohol('alcohol', 'Alcohol', essential: false),
  other('other', 'Other', essential: false);

  const FinanceCategory(this.value, this.label, {this.essential = true});

  /// `true` for needs, `false` for wants/luxuries (candy, alcohol, ...).
  final bool essential;

  /// Stable identifier used in the DB and in the finance JSON contract.
  final String value;
  final String label;

  static FinanceCategory fromValue(String v) =>
      values.firstWhere((c) => c.value == v, orElse: () => groceriesFood);
}

enum ListSource {
  manual('manual'),
  lowStockAuto('low_stock_auto'),
  recipeMissing('recipe_missing');

  const ListSource(this.value);
  final String value;

  static ListSource fromValue(String v) =>
      values.firstWhere((c) => c.value == v, orElse: () => manual);
}

class BaseUnitConverter extends TypeConverter<BaseUnit, String> {
  const BaseUnitConverter();
  @override
  BaseUnit fromSql(String fromDb) =>
      BaseUnit.values.firstWhere((u) => u.label == fromDb, orElse: () => BaseUnit.pcs);
  @override
  String toSql(BaseUnit value) => value.label;
}

class FinanceCategoryConverter extends TypeConverter<FinanceCategory, String> {
  const FinanceCategoryConverter();
  @override
  FinanceCategory fromSql(String fromDb) => FinanceCategory.fromValue(fromDb);
  @override
  String toSql(FinanceCategory value) => value.value;
}

class ListSourceConverter extends TypeConverter<ListSource, String> {
  const ListSourceConverter();
  @override
  ListSource fromSql(String fromDb) => ListSource.fromValue(fromDb);
  @override
  String toSql(ListSource value) => value.value;
}

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

@DataClassName('Supermarket')
class Supermarkets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slug => text().unique()();
  TextColumn get displayName => text()();
  TextColumn get logoColor => text()();
}
/// Canonical product catalog, standardised to base metric units.
@DataClassName('Item')
@TableIndex(name: 'idx_items_barcode', columns: {#barcode})
@TableIndex(name: 'idx_items_product_type', columns: {#productTypeId})
class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get barcode => text().nullable()();
  TextColumn get pantrySection => text()();
  TextColumn get financeCategory => text().map(const FinanceCategoryConverter())();
  TextColumn get baseUnit => text().map(const BaseUnitConverter())();
  RealColumn get minStockQty => real().withDefault(const Constant(0))();
  BoolColumn get autoRestock => boolean().withDefault(const Constant(false))();
  RealColumn get defaultRestockQty => real().withDefault(const Constant(1))();
  IntColumn get productTypeId => integer().nullable().references(ProductTypes, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Product type grouping (e.g., "Long-grain Rice", "Whole Milk", "All-purpose Flour").
/// Multiple items (different brands) can belong to the same product type.
@DataClassName('ProductType')
class ProductTypes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get pantrySection => text()();
  TextColumn get baseUnit => text().map(const BaseUnitConverter())();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Immutable financial receipt ledger.
@DataClassName('PurchaseLog')
@TableIndex(name: 'idx_purchase_logs_date', columns: {#purchasedAt})
class PurchaseLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get storeName => text()();
  RealColumn get totalAmount => real()();
  TextColumn get currency => text().withDefault(const Constant('EUR'))();
  DateTimeColumn get purchasedAt => dateTime()();
  BoolColumn get financeExported => boolean().withDefault(const Constant(false))();
}

/// Physical FIFO inventory: batches differ by expiration and price paid.
@DataClassName('StockBatch')
@TableIndex(name: 'idx_stock_batches_item', columns: {#itemId})
class StockBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId =>
      integer().references(Items, #id, onDelete: KeyAction.cascade)();
  IntColumn get purchaseLogId => integer()
      .nullable()
      .references(PurchaseLogs, #id, onDelete: KeyAction.setNull)();
  RealColumn get initialQty => real()();
  RealColumn get remainingQty => real()();
  RealColumn get pricePaid => real()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Normalised unit-price history (ready for community JSON price packs).
@DataClassName('PriceObservation')
@TableIndex(name: 'idx_price_obs_item', columns: {#itemId, #supermarketId})
class PriceObservations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId => integer()
      .nullable()
      .references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get barcode => text().nullable()();
  IntColumn get supermarketId => integer().references(Supermarkets, #id)();
  RealColumn get packQty => real()();
  TextColumn get baseUnit => text().map(const BaseUnitConverter())();
  RealColumn get pricePaid => real()();

  /// `pricePaid / packQty`, per base unit.
  RealColumn get unitPrice => real()();
  BoolColumn get isPromo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get observedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Recipe')
class Recipes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get prepMinutes => integer()();
  IntColumn get servings => integer()();

  /// JSON list of step strings.
  TextColumn get instructionsJson => text()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('RecipeIngredient')
@TableIndex(name: 'idx_recipe_ingredients_recipe', columns: {#recipeId})
class RecipeIngredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recipeId =>
      integer().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemId => integer().references(Items, #id)();
  RealColumn get requiredQty => real()();
}

@DataClassName('ShoppingListItem')
class ShoppingListItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId =>
      integer().references(Items, #id, onDelete: KeyAction.cascade)();
  RealColumn get neededQty => real()();
  RealColumn get estimatedPrice => real().nullable()();
  IntColumn get preferredSupermarketId =>
      integer().nullable().references(Supermarkets, #id)();
  TextColumn get source => text().map(const ListSourceConverter())();
  IntColumn get recipeId => integer()
      .nullable()
      .references(Recipes, #id, onDelete: KeyAction.cascade)();
  BoolColumn get isChecked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Set when the row was bought/archived; null while it is on the active list.
  DateTimeColumn get archivedAt => dateTime().nullable()();
}

/// Local cache of Open Food Facts responses (offline lookups).
@DataClassName('CachedProduct')
class ProductCache extends Table {
  TextColumn get barcode => text()();
  TextColumn get json => text()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {barcode};
}

/// Local cache of Tiny Plates recipe responses (offline lookups, quota saving).
@DataClassName('CachedTinyPlatesResponse')
class TinyPlatesCache extends Table {
  TextColumn get key => text()(); // "recipe:<id>", plus "?<query>" if any
  TextColumn get json => text()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get expiresAt => integer()(); // Unix timestamp for cache expiry

  @override
  Set<Column> get primaryKey => {key};
}

/// Raw receipt text -> item mappings learned from user confirmations.
@DataClassName('ReceiptAlias')
class ReceiptAliases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get alias => text().unique()();
  IntColumn get itemId =>
      integer().references(Items, #id, onDelete: KeyAction.cascade)();
}
