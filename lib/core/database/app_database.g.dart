// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SupermarketsTable extends Supermarkets
    with TableInfo<$SupermarketsTable, Supermarket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupermarketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoColorMeta = const VerificationMeta(
    'logoColor',
  );
  @override
  late final GeneratedColumn<String> logoColor = GeneratedColumn<String>(
    'logo_color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, slug, displayName, logoColor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supermarkets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Supermarket> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('logo_color')) {
      context.handle(
        _logoColorMeta,
        logoColor.isAcceptableOrUnknown(data['logo_color']!, _logoColorMeta),
      );
    } else if (isInserting) {
      context.missing(_logoColorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supermarket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supermarket(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      logoColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo_color'],
      )!,
    );
  }

  @override
  $SupermarketsTable createAlias(String alias) {
    return $SupermarketsTable(attachedDatabase, alias);
  }
}

class Supermarket extends DataClass implements Insertable<Supermarket> {
  final int id;
  final String slug;
  final String displayName;
  final String logoColor;
  const Supermarket({
    required this.id,
    required this.slug,
    required this.displayName,
    required this.logoColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['display_name'] = Variable<String>(displayName);
    map['logo_color'] = Variable<String>(logoColor);
    return map;
  }

  SupermarketsCompanion toCompanion(bool nullToAbsent) {
    return SupermarketsCompanion(
      id: Value(id),
      slug: Value(slug),
      displayName: Value(displayName),
      logoColor: Value(logoColor),
    );
  }

  factory Supermarket.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supermarket(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      displayName: serializer.fromJson<String>(json['displayName']),
      logoColor: serializer.fromJson<String>(json['logoColor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'displayName': serializer.toJson<String>(displayName),
      'logoColor': serializer.toJson<String>(logoColor),
    };
  }

  Supermarket copyWith({
    int? id,
    String? slug,
    String? displayName,
    String? logoColor,
  }) => Supermarket(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    displayName: displayName ?? this.displayName,
    logoColor: logoColor ?? this.logoColor,
  );
  Supermarket copyWithCompanion(SupermarketsCompanion data) {
    return Supermarket(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      logoColor: data.logoColor.present ? data.logoColor.value : this.logoColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supermarket(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('displayName: $displayName, ')
          ..write('logoColor: $logoColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, slug, displayName, logoColor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supermarket &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.displayName == this.displayName &&
          other.logoColor == this.logoColor);
}

class SupermarketsCompanion extends UpdateCompanion<Supermarket> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> displayName;
  final Value<String> logoColor;
  const SupermarketsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.displayName = const Value.absent(),
    this.logoColor = const Value.absent(),
  });
  SupermarketsCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String displayName,
    required String logoColor,
  }) : slug = Value(slug),
       displayName = Value(displayName),
       logoColor = Value(logoColor);
  static Insertable<Supermarket> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? displayName,
    Expression<String>? logoColor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (displayName != null) 'display_name': displayName,
      if (logoColor != null) 'logo_color': logoColor,
    });
  }

  SupermarketsCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<String>? displayName,
    Value<String>? logoColor,
  }) {
    return SupermarketsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      displayName: displayName ?? this.displayName,
      logoColor: logoColor ?? this.logoColor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (logoColor.present) {
      map['logo_color'] = Variable<String>(logoColor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupermarketsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('displayName: $displayName, ')
          ..write('logoColor: $logoColor')
          ..write(')'))
        .toString();
  }
}

class $ProductTypesTable extends ProductTypes
    with TableInfo<$ProductTypesTable, ProductType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _pantrySectionMeta = const VerificationMeta(
    'pantrySection',
  );
  @override
  late final GeneratedColumn<String> pantrySection = GeneratedColumn<String>(
    'pantry_section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BaseUnit, String> baseUnit =
      GeneratedColumn<String>(
        'base_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BaseUnit>($ProductTypesTable.$converterbaseUnit);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    pantrySection,
    baseUnit,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('pantry_section')) {
      context.handle(
        _pantrySectionMeta,
        pantrySection.isAcceptableOrUnknown(
          data['pantry_section']!,
          _pantrySectionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pantrySectionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductType(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      pantrySection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pantry_section'],
      )!,
      baseUnit: $ProductTypesTable.$converterbaseUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}base_unit'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProductTypesTable createAlias(String alias) {
    return $ProductTypesTable(attachedDatabase, alias);
  }

  static TypeConverter<BaseUnit, String> $converterbaseUnit =
      const BaseUnitConverter();
}

class ProductType extends DataClass implements Insertable<ProductType> {
  final int id;
  final String name;
  final String pantrySection;
  final BaseUnit baseUnit;
  final DateTime createdAt;
  const ProductType({
    required this.id,
    required this.name,
    required this.pantrySection,
    required this.baseUnit,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['pantry_section'] = Variable<String>(pantrySection);
    {
      map['base_unit'] = Variable<String>(
        $ProductTypesTable.$converterbaseUnit.toSql(baseUnit),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProductTypesCompanion toCompanion(bool nullToAbsent) {
    return ProductTypesCompanion(
      id: Value(id),
      name: Value(name),
      pantrySection: Value(pantrySection),
      baseUnit: Value(baseUnit),
      createdAt: Value(createdAt),
    );
  }

  factory ProductType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductType(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      pantrySection: serializer.fromJson<String>(json['pantrySection']),
      baseUnit: serializer.fromJson<BaseUnit>(json['baseUnit']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'pantrySection': serializer.toJson<String>(pantrySection),
      'baseUnit': serializer.toJson<BaseUnit>(baseUnit),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ProductType copyWith({
    int? id,
    String? name,
    String? pantrySection,
    BaseUnit? baseUnit,
    DateTime? createdAt,
  }) => ProductType(
    id: id ?? this.id,
    name: name ?? this.name,
    pantrySection: pantrySection ?? this.pantrySection,
    baseUnit: baseUnit ?? this.baseUnit,
    createdAt: createdAt ?? this.createdAt,
  );
  ProductType copyWithCompanion(ProductTypesCompanion data) {
    return ProductType(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      pantrySection: data.pantrySection.present
          ? data.pantrySection.value
          : this.pantrySection,
      baseUnit: data.baseUnit.present ? data.baseUnit.value : this.baseUnit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductType(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pantrySection: $pantrySection, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, pantrySection, baseUnit, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductType &&
          other.id == this.id &&
          other.name == this.name &&
          other.pantrySection == this.pantrySection &&
          other.baseUnit == this.baseUnit &&
          other.createdAt == this.createdAt);
}

class ProductTypesCompanion extends UpdateCompanion<ProductType> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> pantrySection;
  final Value<BaseUnit> baseUnit;
  final Value<DateTime> createdAt;
  const ProductTypesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.pantrySection = const Value.absent(),
    this.baseUnit = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ProductTypesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String pantrySection,
    required BaseUnit baseUnit,
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       pantrySection = Value(pantrySection),
       baseUnit = Value(baseUnit);
  static Insertable<ProductType> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? pantrySection,
    Expression<String>? baseUnit,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (pantrySection != null) 'pantry_section': pantrySection,
      if (baseUnit != null) 'base_unit': baseUnit,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ProductTypesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? pantrySection,
    Value<BaseUnit>? baseUnit,
    Value<DateTime>? createdAt,
  }) {
    return ProductTypesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      pantrySection: pantrySection ?? this.pantrySection,
      baseUnit: baseUnit ?? this.baseUnit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (pantrySection.present) {
      map['pantry_section'] = Variable<String>(pantrySection.value);
    }
    if (baseUnit.present) {
      map['base_unit'] = Variable<String>(
        $ProductTypesTable.$converterbaseUnit.toSql(baseUnit.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductTypesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pantrySection: $pantrySection, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pantrySectionMeta = const VerificationMeta(
    'pantrySection',
  );
  @override
  late final GeneratedColumn<String> pantrySection = GeneratedColumn<String>(
    'pantry_section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FinanceCategory, String>
  financeCategory = GeneratedColumn<String>(
    'finance_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<FinanceCategory>($ItemsTable.$converterfinanceCategory);
  @override
  late final GeneratedColumnWithTypeConverter<BaseUnit, String> baseUnit =
      GeneratedColumn<String>(
        'base_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BaseUnit>($ItemsTable.$converterbaseUnit);
  static const VerificationMeta _minStockQtyMeta = const VerificationMeta(
    'minStockQty',
  );
  @override
  late final GeneratedColumn<double> minStockQty = GeneratedColumn<double>(
    'min_stock_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _autoRestockMeta = const VerificationMeta(
    'autoRestock',
  );
  @override
  late final GeneratedColumn<bool> autoRestock = GeneratedColumn<bool>(
    'auto_restock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_restock" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _defaultRestockQtyMeta = const VerificationMeta(
    'defaultRestockQty',
  );
  @override
  late final GeneratedColumn<double> defaultRestockQty =
      GeneratedColumn<double>(
        'default_restock_qty',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(1),
      );
  static const VerificationMeta _productTypeIdMeta = const VerificationMeta(
    'productTypeId',
  );
  @override
  late final GeneratedColumn<int> productTypeId = GeneratedColumn<int>(
    'product_type_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_types (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    barcode,
    pantrySection,
    financeCategory,
    baseUnit,
    minStockQty,
    autoRestock,
    defaultRestockQty,
    productTypeId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Item> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('pantry_section')) {
      context.handle(
        _pantrySectionMeta,
        pantrySection.isAcceptableOrUnknown(
          data['pantry_section']!,
          _pantrySectionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pantrySectionMeta);
    }
    if (data.containsKey('min_stock_qty')) {
      context.handle(
        _minStockQtyMeta,
        minStockQty.isAcceptableOrUnknown(
          data['min_stock_qty']!,
          _minStockQtyMeta,
        ),
      );
    }
    if (data.containsKey('auto_restock')) {
      context.handle(
        _autoRestockMeta,
        autoRestock.isAcceptableOrUnknown(
          data['auto_restock']!,
          _autoRestockMeta,
        ),
      );
    }
    if (data.containsKey('default_restock_qty')) {
      context.handle(
        _defaultRestockQtyMeta,
        defaultRestockQty.isAcceptableOrUnknown(
          data['default_restock_qty']!,
          _defaultRestockQtyMeta,
        ),
      );
    }
    if (data.containsKey('product_type_id')) {
      context.handle(
        _productTypeIdMeta,
        productTypeId.isAcceptableOrUnknown(
          data['product_type_id']!,
          _productTypeIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      pantrySection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pantry_section'],
      )!,
      financeCategory: $ItemsTable.$converterfinanceCategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}finance_category'],
        )!,
      ),
      baseUnit: $ItemsTable.$converterbaseUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}base_unit'],
        )!,
      ),
      minStockQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_stock_qty'],
      )!,
      autoRestock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_restock'],
      )!,
      defaultRestockQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_restock_qty'],
      )!,
      productTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_type_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<FinanceCategory, String> $converterfinanceCategory =
      const FinanceCategoryConverter();
  static TypeConverter<BaseUnit, String> $converterbaseUnit =
      const BaseUnitConverter();
}

class Item extends DataClass implements Insertable<Item> {
  final int id;
  final String name;
  final String? barcode;
  final String pantrySection;
  final FinanceCategory financeCategory;
  final BaseUnit baseUnit;
  final double minStockQty;
  final bool autoRestock;
  final double defaultRestockQty;
  final int? productTypeId;
  final DateTime createdAt;
  const Item({
    required this.id,
    required this.name,
    this.barcode,
    required this.pantrySection,
    required this.financeCategory,
    required this.baseUnit,
    required this.minStockQty,
    required this.autoRestock,
    required this.defaultRestockQty,
    this.productTypeId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['pantry_section'] = Variable<String>(pantrySection);
    {
      map['finance_category'] = Variable<String>(
        $ItemsTable.$converterfinanceCategory.toSql(financeCategory),
      );
    }
    {
      map['base_unit'] = Variable<String>(
        $ItemsTable.$converterbaseUnit.toSql(baseUnit),
      );
    }
    map['min_stock_qty'] = Variable<double>(minStockQty);
    map['auto_restock'] = Variable<bool>(autoRestock);
    map['default_restock_qty'] = Variable<double>(defaultRestockQty);
    if (!nullToAbsent || productTypeId != null) {
      map['product_type_id'] = Variable<int>(productTypeId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      name: Value(name),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      pantrySection: Value(pantrySection),
      financeCategory: Value(financeCategory),
      baseUnit: Value(baseUnit),
      minStockQty: Value(minStockQty),
      autoRestock: Value(autoRestock),
      defaultRestockQty: Value(defaultRestockQty),
      productTypeId: productTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(productTypeId),
      createdAt: Value(createdAt),
    );
  }

  factory Item.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      pantrySection: serializer.fromJson<String>(json['pantrySection']),
      financeCategory: serializer.fromJson<FinanceCategory>(
        json['financeCategory'],
      ),
      baseUnit: serializer.fromJson<BaseUnit>(json['baseUnit']),
      minStockQty: serializer.fromJson<double>(json['minStockQty']),
      autoRestock: serializer.fromJson<bool>(json['autoRestock']),
      defaultRestockQty: serializer.fromJson<double>(json['defaultRestockQty']),
      productTypeId: serializer.fromJson<int?>(json['productTypeId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'barcode': serializer.toJson<String?>(barcode),
      'pantrySection': serializer.toJson<String>(pantrySection),
      'financeCategory': serializer.toJson<FinanceCategory>(financeCategory),
      'baseUnit': serializer.toJson<BaseUnit>(baseUnit),
      'minStockQty': serializer.toJson<double>(minStockQty),
      'autoRestock': serializer.toJson<bool>(autoRestock),
      'defaultRestockQty': serializer.toJson<double>(defaultRestockQty),
      'productTypeId': serializer.toJson<int?>(productTypeId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Item copyWith({
    int? id,
    String? name,
    Value<String?> barcode = const Value.absent(),
    String? pantrySection,
    FinanceCategory? financeCategory,
    BaseUnit? baseUnit,
    double? minStockQty,
    bool? autoRestock,
    double? defaultRestockQty,
    Value<int?> productTypeId = const Value.absent(),
    DateTime? createdAt,
  }) => Item(
    id: id ?? this.id,
    name: name ?? this.name,
    barcode: barcode.present ? barcode.value : this.barcode,
    pantrySection: pantrySection ?? this.pantrySection,
    financeCategory: financeCategory ?? this.financeCategory,
    baseUnit: baseUnit ?? this.baseUnit,
    minStockQty: minStockQty ?? this.minStockQty,
    autoRestock: autoRestock ?? this.autoRestock,
    defaultRestockQty: defaultRestockQty ?? this.defaultRestockQty,
    productTypeId: productTypeId.present
        ? productTypeId.value
        : this.productTypeId,
    createdAt: createdAt ?? this.createdAt,
  );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      pantrySection: data.pantrySection.present
          ? data.pantrySection.value
          : this.pantrySection,
      financeCategory: data.financeCategory.present
          ? data.financeCategory.value
          : this.financeCategory,
      baseUnit: data.baseUnit.present ? data.baseUnit.value : this.baseUnit,
      minStockQty: data.minStockQty.present
          ? data.minStockQty.value
          : this.minStockQty,
      autoRestock: data.autoRestock.present
          ? data.autoRestock.value
          : this.autoRestock,
      defaultRestockQty: data.defaultRestockQty.present
          ? data.defaultRestockQty.value
          : this.defaultRestockQty,
      productTypeId: data.productTypeId.present
          ? data.productTypeId.value
          : this.productTypeId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('pantrySection: $pantrySection, ')
          ..write('financeCategory: $financeCategory, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('minStockQty: $minStockQty, ')
          ..write('autoRestock: $autoRestock, ')
          ..write('defaultRestockQty: $defaultRestockQty, ')
          ..write('productTypeId: $productTypeId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    barcode,
    pantrySection,
    financeCategory,
    baseUnit,
    minStockQty,
    autoRestock,
    defaultRestockQty,
    productTypeId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.name == this.name &&
          other.barcode == this.barcode &&
          other.pantrySection == this.pantrySection &&
          other.financeCategory == this.financeCategory &&
          other.baseUnit == this.baseUnit &&
          other.minStockQty == this.minStockQty &&
          other.autoRestock == this.autoRestock &&
          other.defaultRestockQty == this.defaultRestockQty &&
          other.productTypeId == this.productTypeId &&
          other.createdAt == this.createdAt);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> barcode;
  final Value<String> pantrySection;
  final Value<FinanceCategory> financeCategory;
  final Value<BaseUnit> baseUnit;
  final Value<double> minStockQty;
  final Value<bool> autoRestock;
  final Value<double> defaultRestockQty;
  final Value<int?> productTypeId;
  final Value<DateTime> createdAt;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.barcode = const Value.absent(),
    this.pantrySection = const Value.absent(),
    this.financeCategory = const Value.absent(),
    this.baseUnit = const Value.absent(),
    this.minStockQty = const Value.absent(),
    this.autoRestock = const Value.absent(),
    this.defaultRestockQty = const Value.absent(),
    this.productTypeId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.barcode = const Value.absent(),
    required String pantrySection,
    required FinanceCategory financeCategory,
    required BaseUnit baseUnit,
    this.minStockQty = const Value.absent(),
    this.autoRestock = const Value.absent(),
    this.defaultRestockQty = const Value.absent(),
    this.productTypeId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       pantrySection = Value(pantrySection),
       financeCategory = Value(financeCategory),
       baseUnit = Value(baseUnit);
  static Insertable<Item> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? barcode,
    Expression<String>? pantrySection,
    Expression<String>? financeCategory,
    Expression<String>? baseUnit,
    Expression<double>? minStockQty,
    Expression<bool>? autoRestock,
    Expression<double>? defaultRestockQty,
    Expression<int>? productTypeId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (barcode != null) 'barcode': barcode,
      if (pantrySection != null) 'pantry_section': pantrySection,
      if (financeCategory != null) 'finance_category': financeCategory,
      if (baseUnit != null) 'base_unit': baseUnit,
      if (minStockQty != null) 'min_stock_qty': minStockQty,
      if (autoRestock != null) 'auto_restock': autoRestock,
      if (defaultRestockQty != null) 'default_restock_qty': defaultRestockQty,
      if (productTypeId != null) 'product_type_id': productTypeId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? barcode,
    Value<String>? pantrySection,
    Value<FinanceCategory>? financeCategory,
    Value<BaseUnit>? baseUnit,
    Value<double>? minStockQty,
    Value<bool>? autoRestock,
    Value<double>? defaultRestockQty,
    Value<int?>? productTypeId,
    Value<DateTime>? createdAt,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      pantrySection: pantrySection ?? this.pantrySection,
      financeCategory: financeCategory ?? this.financeCategory,
      baseUnit: baseUnit ?? this.baseUnit,
      minStockQty: minStockQty ?? this.minStockQty,
      autoRestock: autoRestock ?? this.autoRestock,
      defaultRestockQty: defaultRestockQty ?? this.defaultRestockQty,
      productTypeId: productTypeId ?? this.productTypeId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (pantrySection.present) {
      map['pantry_section'] = Variable<String>(pantrySection.value);
    }
    if (financeCategory.present) {
      map['finance_category'] = Variable<String>(
        $ItemsTable.$converterfinanceCategory.toSql(financeCategory.value),
      );
    }
    if (baseUnit.present) {
      map['base_unit'] = Variable<String>(
        $ItemsTable.$converterbaseUnit.toSql(baseUnit.value),
      );
    }
    if (minStockQty.present) {
      map['min_stock_qty'] = Variable<double>(minStockQty.value);
    }
    if (autoRestock.present) {
      map['auto_restock'] = Variable<bool>(autoRestock.value);
    }
    if (defaultRestockQty.present) {
      map['default_restock_qty'] = Variable<double>(defaultRestockQty.value);
    }
    if (productTypeId.present) {
      map['product_type_id'] = Variable<int>(productTypeId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('pantrySection: $pantrySection, ')
          ..write('financeCategory: $financeCategory, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('minStockQty: $minStockQty, ')
          ..write('autoRestock: $autoRestock, ')
          ..write('defaultRestockQty: $defaultRestockQty, ')
          ..write('productTypeId: $productTypeId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PurchaseLogsTable extends PurchaseLogs
    with TableInfo<$PurchaseLogsTable, PurchaseLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _storeNameMeta = const VerificationMeta(
    'storeName',
  );
  @override
  late final GeneratedColumn<String> storeName = GeneratedColumn<String>(
    'store_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EUR'),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _financeExportedMeta = const VerificationMeta(
    'financeExported',
  );
  @override
  late final GeneratedColumn<bool> financeExported = GeneratedColumn<bool>(
    'finance_exported',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finance_exported" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeName,
    totalAmount,
    currency,
    purchasedAt,
    financeExported,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('store_name')) {
      context.handle(
        _storeNameMeta,
        storeName.isAcceptableOrUnknown(data['store_name']!, _storeNameMeta),
      );
    } else if (isInserting) {
      context.missing(_storeNameMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchasedAtMeta);
    }
    if (data.containsKey('finance_exported')) {
      context.handle(
        _financeExportedMeta,
        financeExported.isAcceptableOrUnknown(
          data['finance_exported']!,
          _financeExportedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      storeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_name'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      )!,
      financeExported: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finance_exported'],
      )!,
    );
  }

  @override
  $PurchaseLogsTable createAlias(String alias) {
    return $PurchaseLogsTable(attachedDatabase, alias);
  }
}

class PurchaseLog extends DataClass implements Insertable<PurchaseLog> {
  final int id;
  final String storeName;
  final double totalAmount;
  final String currency;
  final DateTime purchasedAt;
  final bool financeExported;
  const PurchaseLog({
    required this.id,
    required this.storeName,
    required this.totalAmount,
    required this.currency,
    required this.purchasedAt,
    required this.financeExported,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['store_name'] = Variable<String>(storeName);
    map['total_amount'] = Variable<double>(totalAmount);
    map['currency'] = Variable<String>(currency);
    map['purchased_at'] = Variable<DateTime>(purchasedAt);
    map['finance_exported'] = Variable<bool>(financeExported);
    return map;
  }

  PurchaseLogsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseLogsCompanion(
      id: Value(id),
      storeName: Value(storeName),
      totalAmount: Value(totalAmount),
      currency: Value(currency),
      purchasedAt: Value(purchasedAt),
      financeExported: Value(financeExported),
    );
  }

  factory PurchaseLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseLog(
      id: serializer.fromJson<int>(json['id']),
      storeName: serializer.fromJson<String>(json['storeName']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      purchasedAt: serializer.fromJson<DateTime>(json['purchasedAt']),
      financeExported: serializer.fromJson<bool>(json['financeExported']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storeName': serializer.toJson<String>(storeName),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'currency': serializer.toJson<String>(currency),
      'purchasedAt': serializer.toJson<DateTime>(purchasedAt),
      'financeExported': serializer.toJson<bool>(financeExported),
    };
  }

  PurchaseLog copyWith({
    int? id,
    String? storeName,
    double? totalAmount,
    String? currency,
    DateTime? purchasedAt,
    bool? financeExported,
  }) => PurchaseLog(
    id: id ?? this.id,
    storeName: storeName ?? this.storeName,
    totalAmount: totalAmount ?? this.totalAmount,
    currency: currency ?? this.currency,
    purchasedAt: purchasedAt ?? this.purchasedAt,
    financeExported: financeExported ?? this.financeExported,
  );
  PurchaseLog copyWithCompanion(PurchaseLogsCompanion data) {
    return PurchaseLog(
      id: data.id.present ? data.id.value : this.id,
      storeName: data.storeName.present ? data.storeName.value : this.storeName,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      financeExported: data.financeExported.present
          ? data.financeExported.value
          : this.financeExported,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLog(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('currency: $currency, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('financeExported: $financeExported')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeName,
    totalAmount,
    currency,
    purchasedAt,
    financeExported,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseLog &&
          other.id == this.id &&
          other.storeName == this.storeName &&
          other.totalAmount == this.totalAmount &&
          other.currency == this.currency &&
          other.purchasedAt == this.purchasedAt &&
          other.financeExported == this.financeExported);
}

class PurchaseLogsCompanion extends UpdateCompanion<PurchaseLog> {
  final Value<int> id;
  final Value<String> storeName;
  final Value<double> totalAmount;
  final Value<String> currency;
  final Value<DateTime> purchasedAt;
  final Value<bool> financeExported;
  const PurchaseLogsCompanion({
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.financeExported = const Value.absent(),
  });
  PurchaseLogsCompanion.insert({
    this.id = const Value.absent(),
    required String storeName,
    required double totalAmount,
    this.currency = const Value.absent(),
    required DateTime purchasedAt,
    this.financeExported = const Value.absent(),
  }) : storeName = Value(storeName),
       totalAmount = Value(totalAmount),
       purchasedAt = Value(purchasedAt);
  static Insertable<PurchaseLog> custom({
    Expression<int>? id,
    Expression<String>? storeName,
    Expression<double>? totalAmount,
    Expression<String>? currency,
    Expression<DateTime>? purchasedAt,
    Expression<bool>? financeExported,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeName != null) 'store_name': storeName,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (currency != null) 'currency': currency,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (financeExported != null) 'finance_exported': financeExported,
    });
  }

  PurchaseLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? storeName,
    Value<double>? totalAmount,
    Value<String>? currency,
    Value<DateTime>? purchasedAt,
    Value<bool>? financeExported,
  }) {
    return PurchaseLogsCompanion(
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      financeExported: financeExported ?? this.financeExported,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storeName.present) {
      map['store_name'] = Variable<String>(storeName.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    if (financeExported.present) {
      map['finance_exported'] = Variable<bool>(financeExported.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLogsCompanion(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('currency: $currency, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('financeExported: $financeExported')
          ..write(')'))
        .toString();
  }
}

class $StockBatchesTable extends StockBatches
    with TableInfo<$StockBatchesTable, StockBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _purchaseLogIdMeta = const VerificationMeta(
    'purchaseLogId',
  );
  @override
  late final GeneratedColumn<int> purchaseLogId = GeneratedColumn<int>(
    'purchase_log_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES purchase_logs (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _initialQtyMeta = const VerificationMeta(
    'initialQty',
  );
  @override
  late final GeneratedColumn<double> initialQty = GeneratedColumn<double>(
    'initial_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingQtyMeta = const VerificationMeta(
    'remainingQty',
  );
  @override
  late final GeneratedColumn<double> remainingQty = GeneratedColumn<double>(
    'remaining_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePaidMeta = const VerificationMeta(
    'pricePaid',
  );
  @override
  late final GeneratedColumn<double> pricePaid = GeneratedColumn<double>(
    'price_paid',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    purchaseLogId,
    initialQty,
    remainingQty,
    pricePaid,
    expiresAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('purchase_log_id')) {
      context.handle(
        _purchaseLogIdMeta,
        purchaseLogId.isAcceptableOrUnknown(
          data['purchase_log_id']!,
          _purchaseLogIdMeta,
        ),
      );
    }
    if (data.containsKey('initial_qty')) {
      context.handle(
        _initialQtyMeta,
        initialQty.isAcceptableOrUnknown(data['initial_qty']!, _initialQtyMeta),
      );
    } else if (isInserting) {
      context.missing(_initialQtyMeta);
    }
    if (data.containsKey('remaining_qty')) {
      context.handle(
        _remainingQtyMeta,
        remainingQty.isAcceptableOrUnknown(
          data['remaining_qty']!,
          _remainingQtyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingQtyMeta);
    }
    if (data.containsKey('price_paid')) {
      context.handle(
        _pricePaidMeta,
        pricePaid.isAcceptableOrUnknown(data['price_paid']!, _pricePaidMeta),
      );
    } else if (isInserting) {
      context.missing(_pricePaidMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      purchaseLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_log_id'],
      ),
      initialQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}initial_qty'],
      )!,
      remainingQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remaining_qty'],
      )!,
      pricePaid: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_paid'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockBatchesTable createAlias(String alias) {
    return $StockBatchesTable(attachedDatabase, alias);
  }
}

class StockBatch extends DataClass implements Insertable<StockBatch> {
  final int id;
  final int itemId;
  final int? purchaseLogId;
  final double initialQty;
  final double remainingQty;
  final double pricePaid;
  final DateTime? expiresAt;
  final DateTime createdAt;
  const StockBatch({
    required this.id,
    required this.itemId,
    this.purchaseLogId,
    required this.initialQty,
    required this.remainingQty,
    required this.pricePaid,
    this.expiresAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<int>(itemId);
    if (!nullToAbsent || purchaseLogId != null) {
      map['purchase_log_id'] = Variable<int>(purchaseLogId);
    }
    map['initial_qty'] = Variable<double>(initialQty);
    map['remaining_qty'] = Variable<double>(remainingQty);
    map['price_paid'] = Variable<double>(pricePaid);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockBatchesCompanion toCompanion(bool nullToAbsent) {
    return StockBatchesCompanion(
      id: Value(id),
      itemId: Value(itemId),
      purchaseLogId: purchaseLogId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseLogId),
      initialQty: Value(initialQty),
      remainingQty: Value(remainingQty),
      pricePaid: Value(pricePaid),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      createdAt: Value(createdAt),
    );
  }

  factory StockBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockBatch(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      purchaseLogId: serializer.fromJson<int?>(json['purchaseLogId']),
      initialQty: serializer.fromJson<double>(json['initialQty']),
      remainingQty: serializer.fromJson<double>(json['remainingQty']),
      pricePaid: serializer.fromJson<double>(json['pricePaid']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'purchaseLogId': serializer.toJson<int?>(purchaseLogId),
      'initialQty': serializer.toJson<double>(initialQty),
      'remainingQty': serializer.toJson<double>(remainingQty),
      'pricePaid': serializer.toJson<double>(pricePaid),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockBatch copyWith({
    int? id,
    int? itemId,
    Value<int?> purchaseLogId = const Value.absent(),
    double? initialQty,
    double? remainingQty,
    double? pricePaid,
    Value<DateTime?> expiresAt = const Value.absent(),
    DateTime? createdAt,
  }) => StockBatch(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    purchaseLogId: purchaseLogId.present
        ? purchaseLogId.value
        : this.purchaseLogId,
    initialQty: initialQty ?? this.initialQty,
    remainingQty: remainingQty ?? this.remainingQty,
    pricePaid: pricePaid ?? this.pricePaid,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    createdAt: createdAt ?? this.createdAt,
  );
  StockBatch copyWithCompanion(StockBatchesCompanion data) {
    return StockBatch(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      purchaseLogId: data.purchaseLogId.present
          ? data.purchaseLogId.value
          : this.purchaseLogId,
      initialQty: data.initialQty.present
          ? data.initialQty.value
          : this.initialQty,
      remainingQty: data.remainingQty.present
          ? data.remainingQty.value
          : this.remainingQty,
      pricePaid: data.pricePaid.present ? data.pricePaid.value : this.pricePaid,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockBatch(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('purchaseLogId: $purchaseLogId, ')
          ..write('initialQty: $initialQty, ')
          ..write('remainingQty: $remainingQty, ')
          ..write('pricePaid: $pricePaid, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    purchaseLogId,
    initialQty,
    remainingQty,
    pricePaid,
    expiresAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockBatch &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.purchaseLogId == this.purchaseLogId &&
          other.initialQty == this.initialQty &&
          other.remainingQty == this.remainingQty &&
          other.pricePaid == this.pricePaid &&
          other.expiresAt == this.expiresAt &&
          other.createdAt == this.createdAt);
}

class StockBatchesCompanion extends UpdateCompanion<StockBatch> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<int?> purchaseLogId;
  final Value<double> initialQty;
  final Value<double> remainingQty;
  final Value<double> pricePaid;
  final Value<DateTime?> expiresAt;
  final Value<DateTime> createdAt;
  const StockBatchesCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.purchaseLogId = const Value.absent(),
    this.initialQty = const Value.absent(),
    this.remainingQty = const Value.absent(),
    this.pricePaid = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StockBatchesCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    this.purchaseLogId = const Value.absent(),
    required double initialQty,
    required double remainingQty,
    required double pricePaid,
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : itemId = Value(itemId),
       initialQty = Value(initialQty),
       remainingQty = Value(remainingQty),
       pricePaid = Value(pricePaid);
  static Insertable<StockBatch> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<int>? purchaseLogId,
    Expression<double>? initialQty,
    Expression<double>? remainingQty,
    Expression<double>? pricePaid,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (purchaseLogId != null) 'purchase_log_id': purchaseLogId,
      if (initialQty != null) 'initial_qty': initialQty,
      if (remainingQty != null) 'remaining_qty': remainingQty,
      if (pricePaid != null) 'price_paid': pricePaid,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StockBatchesCompanion copyWith({
    Value<int>? id,
    Value<int>? itemId,
    Value<int?>? purchaseLogId,
    Value<double>? initialQty,
    Value<double>? remainingQty,
    Value<double>? pricePaid,
    Value<DateTime?>? expiresAt,
    Value<DateTime>? createdAt,
  }) {
    return StockBatchesCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      purchaseLogId: purchaseLogId ?? this.purchaseLogId,
      initialQty: initialQty ?? this.initialQty,
      remainingQty: remainingQty ?? this.remainingQty,
      pricePaid: pricePaid ?? this.pricePaid,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (purchaseLogId.present) {
      map['purchase_log_id'] = Variable<int>(purchaseLogId.value);
    }
    if (initialQty.present) {
      map['initial_qty'] = Variable<double>(initialQty.value);
    }
    if (remainingQty.present) {
      map['remaining_qty'] = Variable<double>(remainingQty.value);
    }
    if (pricePaid.present) {
      map['price_paid'] = Variable<double>(pricePaid.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockBatchesCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('purchaseLogId: $purchaseLogId, ')
          ..write('initialQty: $initialQty, ')
          ..write('remainingQty: $remainingQty, ')
          ..write('pricePaid: $pricePaid, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PriceObservationsTable extends PriceObservations
    with TableInfo<$PriceObservationsTable, PriceObservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supermarketIdMeta = const VerificationMeta(
    'supermarketId',
  );
  @override
  late final GeneratedColumn<int> supermarketId = GeneratedColumn<int>(
    'supermarket_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES supermarkets (id)',
    ),
  );
  static const VerificationMeta _packQtyMeta = const VerificationMeta(
    'packQty',
  );
  @override
  late final GeneratedColumn<double> packQty = GeneratedColumn<double>(
    'pack_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BaseUnit, String> baseUnit =
      GeneratedColumn<String>(
        'base_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BaseUnit>($PriceObservationsTable.$converterbaseUnit);
  static const VerificationMeta _pricePaidMeta = const VerificationMeta(
    'pricePaid',
  );
  @override
  late final GeneratedColumn<double> pricePaid = GeneratedColumn<double>(
    'price_paid',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPromoMeta = const VerificationMeta(
    'isPromo',
  );
  @override
  late final GeneratedColumn<bool> isPromo = GeneratedColumn<bool>(
    'is_promo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_promo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta(
    'observedAt',
  );
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
    'observed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    barcode,
    supermarketId,
    packQty,
    baseUnit,
    pricePaid,
    unitPrice,
    isPromo,
    observedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceObservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
        _supermarketIdMeta,
        supermarketId.isAcceptableOrUnknown(
          data['supermarket_id']!,
          _supermarketIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supermarketIdMeta);
    }
    if (data.containsKey('pack_qty')) {
      context.handle(
        _packQtyMeta,
        packQty.isAcceptableOrUnknown(data['pack_qty']!, _packQtyMeta),
      );
    } else if (isInserting) {
      context.missing(_packQtyMeta);
    }
    if (data.containsKey('price_paid')) {
      context.handle(
        _pricePaidMeta,
        pricePaid.isAcceptableOrUnknown(data['price_paid']!, _pricePaidMeta),
      );
    } else if (isInserting) {
      context.missing(_pricePaidMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('is_promo')) {
      context.handle(
        _isPromoMeta,
        isPromo.isAcceptableOrUnknown(data['is_promo']!, _isPromoMeta),
      );
    }
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceObservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceObservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      supermarketId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supermarket_id'],
      )!,
      packQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pack_qty'],
      )!,
      baseUnit: $PriceObservationsTable.$converterbaseUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}base_unit'],
        )!,
      ),
      pricePaid: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_paid'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      isPromo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_promo'],
      )!,
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}observed_at'],
      )!,
    );
  }

  @override
  $PriceObservationsTable createAlias(String alias) {
    return $PriceObservationsTable(attachedDatabase, alias);
  }

  static TypeConverter<BaseUnit, String> $converterbaseUnit =
      const BaseUnitConverter();
}

class PriceObservation extends DataClass
    implements Insertable<PriceObservation> {
  final int id;
  final int? itemId;
  final String? barcode;
  final int supermarketId;
  final double packQty;
  final BaseUnit baseUnit;
  final double pricePaid;

  /// `pricePaid / packQty`, per base unit.
  final double unitPrice;
  final bool isPromo;
  final DateTime observedAt;
  const PriceObservation({
    required this.id,
    this.itemId,
    this.barcode,
    required this.supermarketId,
    required this.packQty,
    required this.baseUnit,
    required this.pricePaid,
    required this.unitPrice,
    required this.isPromo,
    required this.observedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<int>(itemId);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['supermarket_id'] = Variable<int>(supermarketId);
    map['pack_qty'] = Variable<double>(packQty);
    {
      map['base_unit'] = Variable<String>(
        $PriceObservationsTable.$converterbaseUnit.toSql(baseUnit),
      );
    }
    map['price_paid'] = Variable<double>(pricePaid);
    map['unit_price'] = Variable<double>(unitPrice);
    map['is_promo'] = Variable<bool>(isPromo);
    map['observed_at'] = Variable<DateTime>(observedAt);
    return map;
  }

  PriceObservationsCompanion toCompanion(bool nullToAbsent) {
    return PriceObservationsCompanion(
      id: Value(id),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      supermarketId: Value(supermarketId),
      packQty: Value(packQty),
      baseUnit: Value(baseUnit),
      pricePaid: Value(pricePaid),
      unitPrice: Value(unitPrice),
      isPromo: Value(isPromo),
      observedAt: Value(observedAt),
    );
  }

  factory PriceObservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceObservation(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int?>(json['itemId']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      supermarketId: serializer.fromJson<int>(json['supermarketId']),
      packQty: serializer.fromJson<double>(json['packQty']),
      baseUnit: serializer.fromJson<BaseUnit>(json['baseUnit']),
      pricePaid: serializer.fromJson<double>(json['pricePaid']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      isPromo: serializer.fromJson<bool>(json['isPromo']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int?>(itemId),
      'barcode': serializer.toJson<String?>(barcode),
      'supermarketId': serializer.toJson<int>(supermarketId),
      'packQty': serializer.toJson<double>(packQty),
      'baseUnit': serializer.toJson<BaseUnit>(baseUnit),
      'pricePaid': serializer.toJson<double>(pricePaid),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'isPromo': serializer.toJson<bool>(isPromo),
      'observedAt': serializer.toJson<DateTime>(observedAt),
    };
  }

  PriceObservation copyWith({
    int? id,
    Value<int?> itemId = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    int? supermarketId,
    double? packQty,
    BaseUnit? baseUnit,
    double? pricePaid,
    double? unitPrice,
    bool? isPromo,
    DateTime? observedAt,
  }) => PriceObservation(
    id: id ?? this.id,
    itemId: itemId.present ? itemId.value : this.itemId,
    barcode: barcode.present ? barcode.value : this.barcode,
    supermarketId: supermarketId ?? this.supermarketId,
    packQty: packQty ?? this.packQty,
    baseUnit: baseUnit ?? this.baseUnit,
    pricePaid: pricePaid ?? this.pricePaid,
    unitPrice: unitPrice ?? this.unitPrice,
    isPromo: isPromo ?? this.isPromo,
    observedAt: observedAt ?? this.observedAt,
  );
  PriceObservation copyWithCompanion(PriceObservationsCompanion data) {
    return PriceObservation(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
      packQty: data.packQty.present ? data.packQty.value : this.packQty,
      baseUnit: data.baseUnit.present ? data.baseUnit.value : this.baseUnit,
      pricePaid: data.pricePaid.present ? data.pricePaid.value : this.pricePaid,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      isPromo: data.isPromo.present ? data.isPromo.value : this.isPromo,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceObservation(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('barcode: $barcode, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('packQty: $packQty, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('pricePaid: $pricePaid, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('isPromo: $isPromo, ')
          ..write('observedAt: $observedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    barcode,
    supermarketId,
    packQty,
    baseUnit,
    pricePaid,
    unitPrice,
    isPromo,
    observedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceObservation &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.barcode == this.barcode &&
          other.supermarketId == this.supermarketId &&
          other.packQty == this.packQty &&
          other.baseUnit == this.baseUnit &&
          other.pricePaid == this.pricePaid &&
          other.unitPrice == this.unitPrice &&
          other.isPromo == this.isPromo &&
          other.observedAt == this.observedAt);
}

class PriceObservationsCompanion extends UpdateCompanion<PriceObservation> {
  final Value<int> id;
  final Value<int?> itemId;
  final Value<String?> barcode;
  final Value<int> supermarketId;
  final Value<double> packQty;
  final Value<BaseUnit> baseUnit;
  final Value<double> pricePaid;
  final Value<double> unitPrice;
  final Value<bool> isPromo;
  final Value<DateTime> observedAt;
  const PriceObservationsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.supermarketId = const Value.absent(),
    this.packQty = const Value.absent(),
    this.baseUnit = const Value.absent(),
    this.pricePaid = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.isPromo = const Value.absent(),
    this.observedAt = const Value.absent(),
  });
  PriceObservationsCompanion.insert({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.barcode = const Value.absent(),
    required int supermarketId,
    required double packQty,
    required BaseUnit baseUnit,
    required double pricePaid,
    required double unitPrice,
    this.isPromo = const Value.absent(),
    this.observedAt = const Value.absent(),
  }) : supermarketId = Value(supermarketId),
       packQty = Value(packQty),
       baseUnit = Value(baseUnit),
       pricePaid = Value(pricePaid),
       unitPrice = Value(unitPrice);
  static Insertable<PriceObservation> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<String>? barcode,
    Expression<int>? supermarketId,
    Expression<double>? packQty,
    Expression<String>? baseUnit,
    Expression<double>? pricePaid,
    Expression<double>? unitPrice,
    Expression<bool>? isPromo,
    Expression<DateTime>? observedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (barcode != null) 'barcode': barcode,
      if (supermarketId != null) 'supermarket_id': supermarketId,
      if (packQty != null) 'pack_qty': packQty,
      if (baseUnit != null) 'base_unit': baseUnit,
      if (pricePaid != null) 'price_paid': pricePaid,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (isPromo != null) 'is_promo': isPromo,
      if (observedAt != null) 'observed_at': observedAt,
    });
  }

  PriceObservationsCompanion copyWith({
    Value<int>? id,
    Value<int?>? itemId,
    Value<String?>? barcode,
    Value<int>? supermarketId,
    Value<double>? packQty,
    Value<BaseUnit>? baseUnit,
    Value<double>? pricePaid,
    Value<double>? unitPrice,
    Value<bool>? isPromo,
    Value<DateTime>? observedAt,
  }) {
    return PriceObservationsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      barcode: barcode ?? this.barcode,
      supermarketId: supermarketId ?? this.supermarketId,
      packQty: packQty ?? this.packQty,
      baseUnit: baseUnit ?? this.baseUnit,
      pricePaid: pricePaid ?? this.pricePaid,
      unitPrice: unitPrice ?? this.unitPrice,
      isPromo: isPromo ?? this.isPromo,
      observedAt: observedAt ?? this.observedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<int>(supermarketId.value);
    }
    if (packQty.present) {
      map['pack_qty'] = Variable<double>(packQty.value);
    }
    if (baseUnit.present) {
      map['base_unit'] = Variable<String>(
        $PriceObservationsTable.$converterbaseUnit.toSql(baseUnit.value),
      );
    }
    if (pricePaid.present) {
      map['price_paid'] = Variable<double>(pricePaid.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (isPromo.present) {
      map['is_promo'] = Variable<bool>(isPromo.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceObservationsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('barcode: $barcode, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('packQty: $packQty, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('pricePaid: $pricePaid, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('isPromo: $isPromo, ')
          ..write('observedAt: $observedAt')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, Recipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prepMinutesMeta = const VerificationMeta(
    'prepMinutes',
  );
  @override
  late final GeneratedColumn<int> prepMinutes = GeneratedColumn<int>(
    'prep_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingsMeta = const VerificationMeta(
    'servings',
  );
  @override
  late final GeneratedColumn<int> servings = GeneratedColumn<int>(
    'servings',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsJsonMeta = const VerificationMeta(
    'instructionsJson',
  );
  @override
  late final GeneratedColumn<String> instructionsJson = GeneratedColumn<String>(
    'instructions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    prepMinutes,
    servings,
    instructionsJson,
    imagePath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('prep_minutes')) {
      context.handle(
        _prepMinutesMeta,
        prepMinutes.isAcceptableOrUnknown(
          data['prep_minutes']!,
          _prepMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prepMinutesMeta);
    }
    if (data.containsKey('servings')) {
      context.handle(
        _servingsMeta,
        servings.isAcceptableOrUnknown(data['servings']!, _servingsMeta),
      );
    } else if (isInserting) {
      context.missing(_servingsMeta);
    }
    if (data.containsKey('instructions_json')) {
      context.handle(
        _instructionsJsonMeta,
        instructionsJson.isAcceptableOrUnknown(
          data['instructions_json']!,
          _instructionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instructionsJsonMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      prepMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prep_minutes'],
      )!,
      servings: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}servings'],
      )!,
      instructionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions_json'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class Recipe extends DataClass implements Insertable<Recipe> {
  final int id;
  final String title;
  final int prepMinutes;
  final int servings;

  /// JSON list of step strings.
  final String instructionsJson;
  final String? imagePath;
  final DateTime createdAt;
  const Recipe({
    required this.id,
    required this.title,
    required this.prepMinutes,
    required this.servings,
    required this.instructionsJson,
    this.imagePath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['prep_minutes'] = Variable<int>(prepMinutes);
    map['servings'] = Variable<int>(servings);
    map['instructions_json'] = Variable<String>(instructionsJson);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      id: Value(id),
      title: Value(title),
      prepMinutes: Value(prepMinutes),
      servings: Value(servings),
      instructionsJson: Value(instructionsJson),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      createdAt: Value(createdAt),
    );
  }

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recipe(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      prepMinutes: serializer.fromJson<int>(json['prepMinutes']),
      servings: serializer.fromJson<int>(json['servings']),
      instructionsJson: serializer.fromJson<String>(json['instructionsJson']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'prepMinutes': serializer.toJson<int>(prepMinutes),
      'servings': serializer.toJson<int>(servings),
      'instructionsJson': serializer.toJson<String>(instructionsJson),
      'imagePath': serializer.toJson<String?>(imagePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Recipe copyWith({
    int? id,
    String? title,
    int? prepMinutes,
    int? servings,
    String? instructionsJson,
    Value<String?> imagePath = const Value.absent(),
    DateTime? createdAt,
  }) => Recipe(
    id: id ?? this.id,
    title: title ?? this.title,
    prepMinutes: prepMinutes ?? this.prepMinutes,
    servings: servings ?? this.servings,
    instructionsJson: instructionsJson ?? this.instructionsJson,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    createdAt: createdAt ?? this.createdAt,
  );
  Recipe copyWithCompanion(RecipesCompanion data) {
    return Recipe(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      prepMinutes: data.prepMinutes.present
          ? data.prepMinutes.value
          : this.prepMinutes,
      servings: data.servings.present ? data.servings.value : this.servings,
      instructionsJson: data.instructionsJson.present
          ? data.instructionsJson.value
          : this.instructionsJson,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recipe(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('prepMinutes: $prepMinutes, ')
          ..write('servings: $servings, ')
          ..write('instructionsJson: $instructionsJson, ')
          ..write('imagePath: $imagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    prepMinutes,
    servings,
    instructionsJson,
    imagePath,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recipe &&
          other.id == this.id &&
          other.title == this.title &&
          other.prepMinutes == this.prepMinutes &&
          other.servings == this.servings &&
          other.instructionsJson == this.instructionsJson &&
          other.imagePath == this.imagePath &&
          other.createdAt == this.createdAt);
}

class RecipesCompanion extends UpdateCompanion<Recipe> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> prepMinutes;
  final Value<int> servings;
  final Value<String> instructionsJson;
  final Value<String?> imagePath;
  final Value<DateTime> createdAt;
  const RecipesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.prepMinutes = const Value.absent(),
    this.servings = const Value.absent(),
    this.instructionsJson = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int prepMinutes,
    required int servings,
    required String instructionsJson,
    this.imagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       prepMinutes = Value(prepMinutes),
       servings = Value(servings),
       instructionsJson = Value(instructionsJson);
  static Insertable<Recipe> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? prepMinutes,
    Expression<int>? servings,
    Expression<String>? instructionsJson,
    Expression<String>? imagePath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (prepMinutes != null) 'prep_minutes': prepMinutes,
      if (servings != null) 'servings': servings,
      if (instructionsJson != null) 'instructions_json': instructionsJson,
      if (imagePath != null) 'image_path': imagePath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RecipesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? prepMinutes,
    Value<int>? servings,
    Value<String>? instructionsJson,
    Value<String?>? imagePath,
    Value<DateTime>? createdAt,
  }) {
    return RecipesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      servings: servings ?? this.servings,
      instructionsJson: instructionsJson ?? this.instructionsJson,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (prepMinutes.present) {
      map['prep_minutes'] = Variable<int>(prepMinutes.value);
    }
    if (servings.present) {
      map['servings'] = Variable<int>(servings.value);
    }
    if (instructionsJson.present) {
      map['instructions_json'] = Variable<String>(instructionsJson.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('prepMinutes: $prepMinutes, ')
          ..write('servings: $servings, ')
          ..write('instructionsJson: $instructionsJson, ')
          ..write('imagePath: $imagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RecipeIngredientsTable extends RecipeIngredients
    with TableInfo<$RecipeIngredientsTable, RecipeIngredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id)',
    ),
  );
  static const VerificationMeta _requiredQtyMeta = const VerificationMeta(
    'requiredQty',
  );
  @override
  late final GeneratedColumn<double> requiredQty = GeneratedColumn<double>(
    'required_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, recipeId, itemId, requiredQty];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeIngredient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('required_qty')) {
      context.handle(
        _requiredQtyMeta,
        requiredQty.isAcceptableOrUnknown(
          data['required_qty']!,
          _requiredQtyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requiredQtyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeIngredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeIngredient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      requiredQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}required_qty'],
      )!,
    );
  }

  @override
  $RecipeIngredientsTable createAlias(String alias) {
    return $RecipeIngredientsTable(attachedDatabase, alias);
  }
}

class RecipeIngredient extends DataClass
    implements Insertable<RecipeIngredient> {
  final int id;
  final int recipeId;
  final int itemId;
  final double requiredQty;
  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.itemId,
    required this.requiredQty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recipe_id'] = Variable<int>(recipeId);
    map['item_id'] = Variable<int>(itemId);
    map['required_qty'] = Variable<double>(requiredQty);
    return map;
  }

  RecipeIngredientsCompanion toCompanion(bool nullToAbsent) {
    return RecipeIngredientsCompanion(
      id: Value(id),
      recipeId: Value(recipeId),
      itemId: Value(itemId),
      requiredQty: Value(requiredQty),
    );
  }

  factory RecipeIngredient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeIngredient(
      id: serializer.fromJson<int>(json['id']),
      recipeId: serializer.fromJson<int>(json['recipeId']),
      itemId: serializer.fromJson<int>(json['itemId']),
      requiredQty: serializer.fromJson<double>(json['requiredQty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recipeId': serializer.toJson<int>(recipeId),
      'itemId': serializer.toJson<int>(itemId),
      'requiredQty': serializer.toJson<double>(requiredQty),
    };
  }

  RecipeIngredient copyWith({
    int? id,
    int? recipeId,
    int? itemId,
    double? requiredQty,
  }) => RecipeIngredient(
    id: id ?? this.id,
    recipeId: recipeId ?? this.recipeId,
    itemId: itemId ?? this.itemId,
    requiredQty: requiredQty ?? this.requiredQty,
  );
  RecipeIngredient copyWithCompanion(RecipeIngredientsCompanion data) {
    return RecipeIngredient(
      id: data.id.present ? data.id.value : this.id,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      requiredQty: data.requiredQty.present
          ? data.requiredQty.value
          : this.requiredQty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeIngredient(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('itemId: $itemId, ')
          ..write('requiredQty: $requiredQty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recipeId, itemId, requiredQty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeIngredient &&
          other.id == this.id &&
          other.recipeId == this.recipeId &&
          other.itemId == this.itemId &&
          other.requiredQty == this.requiredQty);
}

class RecipeIngredientsCompanion extends UpdateCompanion<RecipeIngredient> {
  final Value<int> id;
  final Value<int> recipeId;
  final Value<int> itemId;
  final Value<double> requiredQty;
  const RecipeIngredientsCompanion({
    this.id = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.requiredQty = const Value.absent(),
  });
  RecipeIngredientsCompanion.insert({
    this.id = const Value.absent(),
    required int recipeId,
    required int itemId,
    required double requiredQty,
  }) : recipeId = Value(recipeId),
       itemId = Value(itemId),
       requiredQty = Value(requiredQty);
  static Insertable<RecipeIngredient> custom({
    Expression<int>? id,
    Expression<int>? recipeId,
    Expression<int>? itemId,
    Expression<double>? requiredQty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipeId != null) 'recipe_id': recipeId,
      if (itemId != null) 'item_id': itemId,
      if (requiredQty != null) 'required_qty': requiredQty,
    });
  }

  RecipeIngredientsCompanion copyWith({
    Value<int>? id,
    Value<int>? recipeId,
    Value<int>? itemId,
    Value<double>? requiredQty,
  }) {
    return RecipeIngredientsCompanion(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      itemId: itemId ?? this.itemId,
      requiredQty: requiredQty ?? this.requiredQty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (requiredQty.present) {
      map['required_qty'] = Variable<double>(requiredQty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeIngredientsCompanion(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('itemId: $itemId, ')
          ..write('requiredQty: $requiredQty')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListItemsTable extends ShoppingListItems
    with TableInfo<$ShoppingListItemsTable, ShoppingListItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _neededQtyMeta = const VerificationMeta(
    'neededQty',
  );
  @override
  late final GeneratedColumn<double> neededQty = GeneratedColumn<double>(
    'needed_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estimatedPriceMeta = const VerificationMeta(
    'estimatedPrice',
  );
  @override
  late final GeneratedColumn<double> estimatedPrice = GeneratedColumn<double>(
    'estimated_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredSupermarketIdMeta =
      const VerificationMeta('preferredSupermarketId');
  @override
  late final GeneratedColumn<int> preferredSupermarketId = GeneratedColumn<int>(
    'preferred_supermarket_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES supermarkets (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ListSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ListSource>($ShoppingListItemsTable.$convertersource);
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _isCheckedMeta = const VerificationMeta(
    'isChecked',
  );
  @override
  late final GeneratedColumn<bool> isChecked = GeneratedColumn<bool>(
    'is_checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    neededQty,
    estimatedPrice,
    preferredSupermarketId,
    source,
    recipeId,
    isChecked,
    createdAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingListItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('needed_qty')) {
      context.handle(
        _neededQtyMeta,
        neededQty.isAcceptableOrUnknown(data['needed_qty']!, _neededQtyMeta),
      );
    } else if (isInserting) {
      context.missing(_neededQtyMeta);
    }
    if (data.containsKey('estimated_price')) {
      context.handle(
        _estimatedPriceMeta,
        estimatedPrice.isAcceptableOrUnknown(
          data['estimated_price']!,
          _estimatedPriceMeta,
        ),
      );
    }
    if (data.containsKey('preferred_supermarket_id')) {
      context.handle(
        _preferredSupermarketIdMeta,
        preferredSupermarketId.isAcceptableOrUnknown(
          data['preferred_supermarket_id']!,
          _preferredSupermarketIdMeta,
        ),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('is_checked')) {
      context.handle(
        _isCheckedMeta,
        isChecked.isAcceptableOrUnknown(data['is_checked']!, _isCheckedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingListItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingListItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      neededQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}needed_qty'],
      )!,
      estimatedPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}estimated_price'],
      ),
      preferredSupermarketId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_supermarket_id'],
      ),
      source: $ShoppingListItemsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      ),
      isChecked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_checked'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $ShoppingListItemsTable createAlias(String alias) {
    return $ShoppingListItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<ListSource, String> $convertersource =
      const ListSourceConverter();
}

class ShoppingListItem extends DataClass
    implements Insertable<ShoppingListItem> {
  final int id;
  final int itemId;
  final double neededQty;
  final double? estimatedPrice;
  final int? preferredSupermarketId;
  final ListSource source;
  final int? recipeId;
  final bool isChecked;
  final DateTime createdAt;

  /// Set when the row was bought/archived; null while it is on the active list.
  final DateTime? archivedAt;
  const ShoppingListItem({
    required this.id,
    required this.itemId,
    required this.neededQty,
    this.estimatedPrice,
    this.preferredSupermarketId,
    required this.source,
    this.recipeId,
    required this.isChecked,
    required this.createdAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<int>(itemId);
    map['needed_qty'] = Variable<double>(neededQty);
    if (!nullToAbsent || estimatedPrice != null) {
      map['estimated_price'] = Variable<double>(estimatedPrice);
    }
    if (!nullToAbsent || preferredSupermarketId != null) {
      map['preferred_supermarket_id'] = Variable<int>(preferredSupermarketId);
    }
    {
      map['source'] = Variable<String>(
        $ShoppingListItemsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<int>(recipeId);
    }
    map['is_checked'] = Variable<bool>(isChecked);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    return map;
  }

  ShoppingListItemsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListItemsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      neededQty: Value(neededQty),
      estimatedPrice: estimatedPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedPrice),
      preferredSupermarketId: preferredSupermarketId == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredSupermarketId),
      source: Value(source),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      isChecked: Value(isChecked),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory ShoppingListItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingListItem(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      neededQty: serializer.fromJson<double>(json['neededQty']),
      estimatedPrice: serializer.fromJson<double?>(json['estimatedPrice']),
      preferredSupermarketId: serializer.fromJson<int?>(
        json['preferredSupermarketId'],
      ),
      source: serializer.fromJson<ListSource>(json['source']),
      recipeId: serializer.fromJson<int?>(json['recipeId']),
      isChecked: serializer.fromJson<bool>(json['isChecked']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'neededQty': serializer.toJson<double>(neededQty),
      'estimatedPrice': serializer.toJson<double?>(estimatedPrice),
      'preferredSupermarketId': serializer.toJson<int?>(preferredSupermarketId),
      'source': serializer.toJson<ListSource>(source),
      'recipeId': serializer.toJson<int?>(recipeId),
      'isChecked': serializer.toJson<bool>(isChecked),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  ShoppingListItem copyWith({
    int? id,
    int? itemId,
    double? neededQty,
    Value<double?> estimatedPrice = const Value.absent(),
    Value<int?> preferredSupermarketId = const Value.absent(),
    ListSource? source,
    Value<int?> recipeId = const Value.absent(),
    bool? isChecked,
    DateTime? createdAt,
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => ShoppingListItem(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    neededQty: neededQty ?? this.neededQty,
    estimatedPrice: estimatedPrice.present
        ? estimatedPrice.value
        : this.estimatedPrice,
    preferredSupermarketId: preferredSupermarketId.present
        ? preferredSupermarketId.value
        : this.preferredSupermarketId,
    source: source ?? this.source,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    isChecked: isChecked ?? this.isChecked,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  ShoppingListItem copyWithCompanion(ShoppingListItemsCompanion data) {
    return ShoppingListItem(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      neededQty: data.neededQty.present ? data.neededQty.value : this.neededQty,
      estimatedPrice: data.estimatedPrice.present
          ? data.estimatedPrice.value
          : this.estimatedPrice,
      preferredSupermarketId: data.preferredSupermarketId.present
          ? data.preferredSupermarketId.value
          : this.preferredSupermarketId,
      source: data.source.present ? data.source.value : this.source,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      isChecked: data.isChecked.present ? data.isChecked.value : this.isChecked,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListItem(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('neededQty: $neededQty, ')
          ..write('estimatedPrice: $estimatedPrice, ')
          ..write('preferredSupermarketId: $preferredSupermarketId, ')
          ..write('source: $source, ')
          ..write('recipeId: $recipeId, ')
          ..write('isChecked: $isChecked, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    neededQty,
    estimatedPrice,
    preferredSupermarketId,
    source,
    recipeId,
    isChecked,
    createdAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingListItem &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.neededQty == this.neededQty &&
          other.estimatedPrice == this.estimatedPrice &&
          other.preferredSupermarketId == this.preferredSupermarketId &&
          other.source == this.source &&
          other.recipeId == this.recipeId &&
          other.isChecked == this.isChecked &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt);
}

class ShoppingListItemsCompanion extends UpdateCompanion<ShoppingListItem> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<double> neededQty;
  final Value<double?> estimatedPrice;
  final Value<int?> preferredSupermarketId;
  final Value<ListSource> source;
  final Value<int?> recipeId;
  final Value<bool> isChecked;
  final Value<DateTime> createdAt;
  final Value<DateTime?> archivedAt;
  const ShoppingListItemsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.neededQty = const Value.absent(),
    this.estimatedPrice = const Value.absent(),
    this.preferredSupermarketId = const Value.absent(),
    this.source = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.isChecked = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
  });
  ShoppingListItemsCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    required double neededQty,
    this.estimatedPrice = const Value.absent(),
    this.preferredSupermarketId = const Value.absent(),
    required ListSource source,
    this.recipeId = const Value.absent(),
    this.isChecked = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
  }) : itemId = Value(itemId),
       neededQty = Value(neededQty),
       source = Value(source);
  static Insertable<ShoppingListItem> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<double>? neededQty,
    Expression<double>? estimatedPrice,
    Expression<int>? preferredSupermarketId,
    Expression<String>? source,
    Expression<int>? recipeId,
    Expression<bool>? isChecked,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? archivedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (neededQty != null) 'needed_qty': neededQty,
      if (estimatedPrice != null) 'estimated_price': estimatedPrice,
      if (preferredSupermarketId != null)
        'preferred_supermarket_id': preferredSupermarketId,
      if (source != null) 'source': source,
      if (recipeId != null) 'recipe_id': recipeId,
      if (isChecked != null) 'is_checked': isChecked,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
    });
  }

  ShoppingListItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? itemId,
    Value<double>? neededQty,
    Value<double?>? estimatedPrice,
    Value<int?>? preferredSupermarketId,
    Value<ListSource>? source,
    Value<int?>? recipeId,
    Value<bool>? isChecked,
    Value<DateTime>? createdAt,
    Value<DateTime?>? archivedAt,
  }) {
    return ShoppingListItemsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      neededQty: neededQty ?? this.neededQty,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      preferredSupermarketId:
          preferredSupermarketId ?? this.preferredSupermarketId,
      source: source ?? this.source,
      recipeId: recipeId ?? this.recipeId,
      isChecked: isChecked ?? this.isChecked,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (neededQty.present) {
      map['needed_qty'] = Variable<double>(neededQty.value);
    }
    if (estimatedPrice.present) {
      map['estimated_price'] = Variable<double>(estimatedPrice.value);
    }
    if (preferredSupermarketId.present) {
      map['preferred_supermarket_id'] = Variable<int>(
        preferredSupermarketId.value,
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ShoppingListItemsTable.$convertersource.toSql(source.value),
      );
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (isChecked.present) {
      map['is_checked'] = Variable<bool>(isChecked.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListItemsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('neededQty: $neededQty, ')
          ..write('estimatedPrice: $estimatedPrice, ')
          ..write('preferredSupermarketId: $preferredSupermarketId, ')
          ..write('source: $source, ')
          ..write('recipeId: $recipeId, ')
          ..write('isChecked: $isChecked, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductCacheTable extends ProductCache
    with TableInfo<$ProductCacheTable, CachedProduct> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [barcode, json, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedProduct> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {barcode};
  @override
  CachedProduct map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedProduct(
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ProductCacheTable createAlias(String alias) {
    return $ProductCacheTable(attachedDatabase, alias);
  }
}

class CachedProduct extends DataClass implements Insertable<CachedProduct> {
  final String barcode;
  final String json;
  final DateTime fetchedAt;
  const CachedProduct({
    required this.barcode,
    required this.json,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['barcode'] = Variable<String>(barcode);
    map['json'] = Variable<String>(json);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ProductCacheCompanion toCompanion(bool nullToAbsent) {
    return ProductCacheCompanion(
      barcode: Value(barcode),
      json: Value(json),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedProduct.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedProduct(
      barcode: serializer.fromJson<String>(json['barcode']),
      json: serializer.fromJson<String>(json['json']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'barcode': serializer.toJson<String>(barcode),
      'json': serializer.toJson<String>(json),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedProduct copyWith({
    String? barcode,
    String? json,
    DateTime? fetchedAt,
  }) => CachedProduct(
    barcode: barcode ?? this.barcode,
    json: json ?? this.json,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedProduct copyWithCompanion(ProductCacheCompanion data) {
    return CachedProduct(
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      json: data.json.present ? data.json.value : this.json,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedProduct(')
          ..write('barcode: $barcode, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(barcode, json, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedProduct &&
          other.barcode == this.barcode &&
          other.json == this.json &&
          other.fetchedAt == this.fetchedAt);
}

class ProductCacheCompanion extends UpdateCompanion<CachedProduct> {
  final Value<String> barcode;
  final Value<String> json;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ProductCacheCompanion({
    this.barcode = const Value.absent(),
    this.json = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductCacheCompanion.insert({
    required String barcode,
    required String json,
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : barcode = Value(barcode),
       json = Value(json);
  static Insertable<CachedProduct> custom({
    Expression<String>? barcode,
    Expression<String>? json,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (barcode != null) 'barcode': barcode,
      if (json != null) 'json': json,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductCacheCompanion copyWith({
    Value<String>? barcode,
    Value<String>? json,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ProductCacheCompanion(
      barcode: barcode ?? this.barcode,
      json: json ?? this.json,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductCacheCompanion(')
          ..write('barcode: $barcode, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptAliasesTable extends ReceiptAliases
    with TableInfo<$ReceiptAliasesTable, ReceiptAlias> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, alias, itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptAlias> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReceiptAlias map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptAlias(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $ReceiptAliasesTable createAlias(String alias) {
    return $ReceiptAliasesTable(attachedDatabase, alias);
  }
}

class ReceiptAlias extends DataClass implements Insertable<ReceiptAlias> {
  final int id;
  final String alias;
  final int itemId;
  const ReceiptAlias({
    required this.id,
    required this.alias,
    required this.itemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['alias'] = Variable<String>(alias);
    map['item_id'] = Variable<int>(itemId);
    return map;
  }

  ReceiptAliasesCompanion toCompanion(bool nullToAbsent) {
    return ReceiptAliasesCompanion(
      id: Value(id),
      alias: Value(alias),
      itemId: Value(itemId),
    );
  }

  factory ReceiptAlias.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptAlias(
      id: serializer.fromJson<int>(json['id']),
      alias: serializer.fromJson<String>(json['alias']),
      itemId: serializer.fromJson<int>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'alias': serializer.toJson<String>(alias),
      'itemId': serializer.toJson<int>(itemId),
    };
  }

  ReceiptAlias copyWith({int? id, String? alias, int? itemId}) => ReceiptAlias(
    id: id ?? this.id,
    alias: alias ?? this.alias,
    itemId: itemId ?? this.itemId,
  );
  ReceiptAlias copyWithCompanion(ReceiptAliasesCompanion data) {
    return ReceiptAlias(
      id: data.id.present ? data.id.value : this.id,
      alias: data.alias.present ? data.alias.value : this.alias,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptAlias(')
          ..write('id: $id, ')
          ..write('alias: $alias, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, alias, itemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptAlias &&
          other.id == this.id &&
          other.alias == this.alias &&
          other.itemId == this.itemId);
}

class ReceiptAliasesCompanion extends UpdateCompanion<ReceiptAlias> {
  final Value<int> id;
  final Value<String> alias;
  final Value<int> itemId;
  const ReceiptAliasesCompanion({
    this.id = const Value.absent(),
    this.alias = const Value.absent(),
    this.itemId = const Value.absent(),
  });
  ReceiptAliasesCompanion.insert({
    this.id = const Value.absent(),
    required String alias,
    required int itemId,
  }) : alias = Value(alias),
       itemId = Value(itemId);
  static Insertable<ReceiptAlias> custom({
    Expression<int>? id,
    Expression<String>? alias,
    Expression<int>? itemId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (alias != null) 'alias': alias,
      if (itemId != null) 'item_id': itemId,
    });
  }

  ReceiptAliasesCompanion copyWith({
    Value<int>? id,
    Value<String>? alias,
    Value<int>? itemId,
  }) {
    return ReceiptAliasesCompanion(
      id: id ?? this.id,
      alias: alias ?? this.alias,
      itemId: itemId ?? this.itemId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptAliasesCompanion(')
          ..write('id: $id, ')
          ..write('alias: $alias, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }
}

class $TinyPlatesCacheTable extends TinyPlatesCache
    with TableInfo<$TinyPlatesCacheTable, CachedTinyPlatesResponse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TinyPlatesCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, json, fetchedAt, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tiny_plates_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTinyPlatesResponse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CachedTinyPlatesResponse map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTinyPlatesResponse(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
    );
  }

  @override
  $TinyPlatesCacheTable createAlias(String alias) {
    return $TinyPlatesCacheTable(attachedDatabase, alias);
  }
}

class CachedTinyPlatesResponse extends DataClass
    implements Insertable<CachedTinyPlatesResponse> {
  final String key;
  final String json;
  final DateTime fetchedAt;
  final int expiresAt;
  const CachedTinyPlatesResponse({
    required this.key,
    required this.json,
    required this.fetchedAt,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['json'] = Variable<String>(json);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    map['expires_at'] = Variable<int>(expiresAt);
    return map;
  }

  TinyPlatesCacheCompanion toCompanion(bool nullToAbsent) {
    return TinyPlatesCacheCompanion(
      key: Value(key),
      json: Value(json),
      fetchedAt: Value(fetchedAt),
      expiresAt: Value(expiresAt),
    );
  }

  factory CachedTinyPlatesResponse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTinyPlatesResponse(
      key: serializer.fromJson<String>(json['key']),
      json: serializer.fromJson<String>(json['json']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'json': serializer.toJson<String>(json),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  CachedTinyPlatesResponse copyWith({
    String? key,
    String? json,
    DateTime? fetchedAt,
    int? expiresAt,
  }) => CachedTinyPlatesResponse(
    key: key ?? this.key,
    json: json ?? this.json,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  CachedTinyPlatesResponse copyWithCompanion(TinyPlatesCacheCompanion data) {
    return CachedTinyPlatesResponse(
      key: data.key.present ? data.key.value : this.key,
      json: data.json.present ? data.json.value : this.json,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTinyPlatesResponse(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, json, fetchedAt, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTinyPlatesResponse &&
          other.key == this.key &&
          other.json == this.json &&
          other.fetchedAt == this.fetchedAt &&
          other.expiresAt == this.expiresAt);
}

class TinyPlatesCacheCompanion
    extends UpdateCompanion<CachedTinyPlatesResponse> {
  final Value<String> key;
  final Value<String> json;
  final Value<DateTime> fetchedAt;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const TinyPlatesCacheCompanion({
    this.key = const Value.absent(),
    this.json = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TinyPlatesCacheCompanion.insert({
    required String key,
    required String json,
    this.fetchedAt = const Value.absent(),
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       json = Value(json),
       expiresAt = Value(expiresAt);
  static Insertable<CachedTinyPlatesResponse> custom({
    Expression<String>? key,
    Expression<String>? json,
    Expression<DateTime>? fetchedAt,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (json != null) 'json': json,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TinyPlatesCacheCompanion copyWith({
    Value<String>? key,
    Value<String>? json,
    Value<DateTime>? fetchedAt,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return TinyPlatesCacheCompanion(
      key: key ?? this.key,
      json: json ?? this.json,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TinyPlatesCacheCompanion(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SupermarketsTable supermarkets = $SupermarketsTable(this);
  late final $ProductTypesTable productTypes = $ProductTypesTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $PurchaseLogsTable purchaseLogs = $PurchaseLogsTable(this);
  late final $StockBatchesTable stockBatches = $StockBatchesTable(this);
  late final $PriceObservationsTable priceObservations =
      $PriceObservationsTable(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $RecipeIngredientsTable recipeIngredients =
      $RecipeIngredientsTable(this);
  late final $ShoppingListItemsTable shoppingListItems =
      $ShoppingListItemsTable(this);
  late final $ProductCacheTable productCache = $ProductCacheTable(this);
  late final $ReceiptAliasesTable receiptAliases = $ReceiptAliasesTable(this);
  late final $TinyPlatesCacheTable tinyPlatesCache = $TinyPlatesCacheTable(
    this,
  );
  late final Index idxItemsBarcode = Index(
    'idx_items_barcode',
    'CREATE INDEX idx_items_barcode ON items (barcode)',
  );
  late final Index idxItemsProductType = Index(
    'idx_items_product_type',
    'CREATE INDEX idx_items_product_type ON items (product_type_id)',
  );
  late final Index idxPurchaseLogsDate = Index(
    'idx_purchase_logs_date',
    'CREATE INDEX idx_purchase_logs_date ON purchase_logs (purchased_at)',
  );
  late final Index idxStockBatchesItem = Index(
    'idx_stock_batches_item',
    'CREATE INDEX idx_stock_batches_item ON stock_batches (item_id)',
  );
  late final Index idxPriceObsItem = Index(
    'idx_price_obs_item',
    'CREATE INDEX idx_price_obs_item ON price_observations (item_id, supermarket_id)',
  );
  late final Index idxRecipeIngredientsRecipe = Index(
    'idx_recipe_ingredients_recipe',
    'CREATE INDEX idx_recipe_ingredients_recipe ON recipe_ingredients (recipe_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    supermarkets,
    productTypes,
    items,
    purchaseLogs,
    stockBatches,
    priceObservations,
    recipes,
    recipeIngredients,
    shoppingListItems,
    productCache,
    receiptAliases,
    tinyPlatesCache,
    idxItemsBarcode,
    idxItemsProductType,
    idxPurchaseLogsDate,
    idxStockBatchesItem,
    idxPriceObsItem,
    idxRecipeIngredientsRecipe,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_types',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('stock_batches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'purchase_logs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('stock_batches', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('price_observations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recipes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recipe_ingredients', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shopping_list_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recipes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shopping_list_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receipt_aliases', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SupermarketsTableCreateCompanionBuilder =
    SupermarketsCompanion Function({
      Value<int> id,
      required String slug,
      required String displayName,
      required String logoColor,
    });
typedef $$SupermarketsTableUpdateCompanionBuilder =
    SupermarketsCompanion Function({
      Value<int> id,
      Value<String> slug,
      Value<String> displayName,
      Value<String> logoColor,
    });

final class $$SupermarketsTableReferences
    extends BaseReferences<_$AppDatabase, $SupermarketsTable, Supermarket> {
  $$SupermarketsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PriceObservationsTable, List<PriceObservation>>
  _priceObservationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.priceObservations,
        aliasName: 'supermarkets__id__price_observations__supermarket_id',
      );

  $$PriceObservationsTableProcessedTableManager get priceObservationsRefs {
    final manager = $$PriceObservationsTableTableManager(
      $_db,
      $_db.priceObservations,
    ).filter((f) => f.supermarketId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _priceObservationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingListItem>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName:
            'supermarkets__id__shopping_list_items__preferred_supermarket_id',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager =
        $$ShoppingListItemsTableTableManager(
          $_db,
          $_db.shoppingListItems,
        ).filter(
          (f) =>
              f.preferredSupermarketId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SupermarketsTableFilterComposer
    extends Composer<_$AppDatabase, $SupermarketsTable> {
  $$SupermarketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logoColor => $composableBuilder(
    column: $table.logoColor,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> priceObservationsRefs(
    Expression<bool> Function($$PriceObservationsTableFilterComposer f) f,
  ) {
    final $$PriceObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceObservations,
      getReferencedColumn: (t) => t.supermarketId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceObservationsTableFilterComposer(
            $db: $db,
            $table: $db.priceObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.preferredSupermarketId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SupermarketsTableOrderingComposer
    extends Composer<_$AppDatabase, $SupermarketsTable> {
  $$SupermarketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logoColor => $composableBuilder(
    column: $table.logoColor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SupermarketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupermarketsTable> {
  $$SupermarketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logoColor =>
      $composableBuilder(column: $table.logoColor, builder: (column) => column);

  Expression<T> priceObservationsRefs<T extends Object>(
    Expression<T> Function($$PriceObservationsTableAnnotationComposer a) f,
  ) {
    final $$PriceObservationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.priceObservations,
          getReferencedColumn: (t) => t.supermarketId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PriceObservationsTableAnnotationComposer(
                $db: $db,
                $table: $db.priceObservations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.preferredSupermarketId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SupermarketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupermarketsTable,
          Supermarket,
          $$SupermarketsTableFilterComposer,
          $$SupermarketsTableOrderingComposer,
          $$SupermarketsTableAnnotationComposer,
          $$SupermarketsTableCreateCompanionBuilder,
          $$SupermarketsTableUpdateCompanionBuilder,
          (Supermarket, $$SupermarketsTableReferences),
          Supermarket,
          PrefetchHooks Function({
            bool priceObservationsRefs,
            bool shoppingListItemsRefs,
          })
        > {
  $$SupermarketsTableTableManager(_$AppDatabase db, $SupermarketsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupermarketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupermarketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupermarketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> logoColor = const Value.absent(),
              }) => SupermarketsCompanion(
                id: id,
                slug: slug,
                displayName: displayName,
                logoColor: logoColor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                required String displayName,
                required String logoColor,
              }) => SupermarketsCompanion.insert(
                id: id,
                slug: slug,
                displayName: displayName,
                logoColor: logoColor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SupermarketsTable, Supermarket>(table),
                  $$SupermarketsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({priceObservationsRefs = false, shoppingListItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (priceObservationsRefs) db.priceObservations,
                    if (shoppingListItemsRefs) db.shoppingListItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (priceObservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Supermarket,
                          $SupermarketsTable,
                          PriceObservation,
                          $PriceObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SupermarketsTableReferences
                              ._priceObservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SupermarketsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceObservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'supermarket_id',
                          typedResults: items,
                        ),
                      if (shoppingListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Supermarket,
                          $SupermarketsTable,
                          ShoppingListItem,
                          $ShoppingListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SupermarketsTableReferences
                              ._shoppingListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SupermarketsTableReferences(
                                db,
                                table,
                                p0,
                              ).shoppingListItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'preferred_supermarket_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SupermarketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupermarketsTable,
      Supermarket,
      $$SupermarketsTableFilterComposer,
      $$SupermarketsTableOrderingComposer,
      $$SupermarketsTableAnnotationComposer,
      $$SupermarketsTableCreateCompanionBuilder,
      $$SupermarketsTableUpdateCompanionBuilder,
      (Supermarket, $$SupermarketsTableReferences),
      Supermarket,
      PrefetchHooks Function({
        bool priceObservationsRefs,
        bool shoppingListItemsRefs,
      })
    >;
typedef $$ProductTypesTableCreateCompanionBuilder =
    ProductTypesCompanion Function({
      Value<int> id,
      required String name,
      required String pantrySection,
      required BaseUnit baseUnit,
      Value<DateTime> createdAt,
    });
typedef $$ProductTypesTableUpdateCompanionBuilder =
    ProductTypesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> pantrySection,
      Value<BaseUnit> baseUnit,
      Value<DateTime> createdAt,
    });

final class $$ProductTypesTableReferences
    extends BaseReferences<_$AppDatabase, $ProductTypesTable, ProductType> {
  $$ProductTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItemsTable, List<Item>> _itemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: 'product_types__id__items__product_type_id',
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.productTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductTypesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductTypesTable> {
  $$ProductTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pantrySection => $composableBuilder(
    column: $table.pantrySection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BaseUnit, BaseUnit, String> get baseUnit =>
      $composableBuilder(
        column: $table.baseUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.productTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductTypesTable> {
  $$ProductTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pantrySection => $composableBuilder(
    column: $table.pantrySection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductTypesTable> {
  $$ProductTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get pantrySection => $composableBuilder(
    column: $table.pantrySection,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BaseUnit, String> get baseUnit =>
      $composableBuilder(column: $table.baseUnit, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.productTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductTypesTable,
          ProductType,
          $$ProductTypesTableFilterComposer,
          $$ProductTypesTableOrderingComposer,
          $$ProductTypesTableAnnotationComposer,
          $$ProductTypesTableCreateCompanionBuilder,
          $$ProductTypesTableUpdateCompanionBuilder,
          (ProductType, $$ProductTypesTableReferences),
          ProductType,
          PrefetchHooks Function({bool itemsRefs})
        > {
  $$ProductTypesTableTableManager(_$AppDatabase db, $ProductTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> pantrySection = const Value.absent(),
                Value<BaseUnit> baseUnit = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProductTypesCompanion(
                id: id,
                name: name,
                pantrySection: pantrySection,
                baseUnit: baseUnit,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String pantrySection,
                required BaseUnit baseUnit,
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProductTypesCompanion.insert(
                id: id,
                name: name,
                pantrySection: pantrySection,
                baseUnit: baseUnit,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductTypesTable, ProductType>(table),
                  $$ProductTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsRefs) db.items],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsRefs)
                    await $_getPrefetchedDataByColumns<
                      ProductType,
                      $ProductTypesTable,
                      Item,
                      $ItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProductTypesTableReferences
                          ._itemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProductTypesTableReferences(
                            db,
                            table,
                            p0,
                          ).itemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'product_type_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProductTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductTypesTable,
      ProductType,
      $$ProductTypesTableFilterComposer,
      $$ProductTypesTableOrderingComposer,
      $$ProductTypesTableAnnotationComposer,
      $$ProductTypesTableCreateCompanionBuilder,
      $$ProductTypesTableUpdateCompanionBuilder,
      (ProductType, $$ProductTypesTableReferences),
      ProductType,
      PrefetchHooks Function({bool itemsRefs})
    >;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> barcode,
  required String pantrySection,
  required FinanceCategory financeCategory,
  required BaseUnit baseUnit,
  Value<double> minStockQty,
  Value<bool> autoRestock,
  Value<double> defaultRestockQty,
  Value<int?> productTypeId,
  Value<DateTime> createdAt,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> barcode,
  Value<String> pantrySection,
  Value<FinanceCategory> financeCategory,
  Value<BaseUnit> baseUnit,
  Value<double> minStockQty,
  Value<bool> autoRestock,
  Value<double> defaultRestockQty,
  Value<int?> productTypeId,
  Value<DateTime> createdAt,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Item> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductTypesTable _productTypeIdTable(_$AppDatabase db) =>
      db.productTypes.createAlias('items__product_type_id__product_types__id');

  $$ProductTypesTableProcessedTableManager? get productTypeId {
    final $_column = $_itemColumn<int>('product_type_id');
    if ($_column == null) return null;
    final manager = $$ProductTypesTableTableManager(
      $_db,
      $_db.productTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockBatchesTable, List<StockBatch>>
  _stockBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockBatches,
    aliasName: 'items__id__stock_batches__item_id',
  );

  $$StockBatchesTableProcessedTableManager get stockBatchesRefs {
    final manager = $$StockBatchesTableTableManager(
      $_db,
      $_db.stockBatches,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PriceObservationsTable, List<PriceObservation>>
  _priceObservationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.priceObservations,
        aliasName: 'items__id__price_observations__item_id',
      );

  $$PriceObservationsTableProcessedTableManager get priceObservationsRefs {
    final manager = $$PriceObservationsTableTableManager(
      $_db,
      $_db.priceObservations,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _priceObservationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipeIngredientsTable, List<RecipeIngredient>>
  _recipeIngredientsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recipeIngredients,
        aliasName: 'items__id__recipe_ingredients__item_id',
      );

  $$RecipeIngredientsTableProcessedTableManager get recipeIngredientsRefs {
    final manager = $$RecipeIngredientsTableTableManager(
      $_db,
      $_db.recipeIngredients,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recipeIngredientsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingListItem>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName: 'items__id__shopping_list_items__item_id',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager = $$ShoppingListItemsTableTableManager(
      $_db,
      $_db.shoppingListItems,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReceiptAliasesTable, List<ReceiptAlias>>
  _receiptAliasesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.receiptAliases,
    aliasName: 'items__id__receipt_aliases__item_id',
  );

  $$ReceiptAliasesTableProcessedTableManager get receiptAliasesRefs {
    final manager = $$ReceiptAliasesTableTableManager(
      $_db,
      $_db.receiptAliases,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptAliasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pantrySection => $composableBuilder(
    column: $table.pantrySection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FinanceCategory, FinanceCategory, String>
  get financeCategory => $composableBuilder(
    column: $table.financeCategory,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<BaseUnit, BaseUnit, String> get baseUnit =>
      $composableBuilder(
        column: $table.baseUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get minStockQty => $composableBuilder(
    column: $table.minStockQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoRestock => $composableBuilder(
    column: $table.autoRestock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultRestockQty => $composableBuilder(
    column: $table.defaultRestockQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductTypesTableFilterComposer get productTypeId {
    final $$ProductTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productTypeId,
      referencedTable: $db.productTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductTypesTableFilterComposer(
            $db: $db,
            $table: $db.productTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockBatchesRefs(
    Expression<bool> Function($$StockBatchesTableFilterComposer f) f,
  ) {
    final $$StockBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockBatches,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockBatchesTableFilterComposer(
            $db: $db,
            $table: $db.stockBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> priceObservationsRefs(
    Expression<bool> Function($$PriceObservationsTableFilterComposer f) f,
  ) {
    final $$PriceObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceObservations,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceObservationsTableFilterComposer(
            $db: $db,
            $table: $db.priceObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipeIngredientsRefs(
    Expression<bool> Function($$RecipeIngredientsTableFilterComposer f) f,
  ) {
    final $$RecipeIngredientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeIngredients,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeIngredientsTableFilterComposer(
            $db: $db,
            $table: $db.recipeIngredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> receiptAliasesRefs(
    Expression<bool> Function($$ReceiptAliasesTableFilterComposer f) f,
  ) {
    final $$ReceiptAliasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptAliases,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptAliasesTableFilterComposer(
            $db: $db,
            $table: $db.receiptAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pantrySection => $composableBuilder(
    column: $table.pantrySection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get financeCategory => $composableBuilder(
    column: $table.financeCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minStockQty => $composableBuilder(
    column: $table.minStockQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoRestock => $composableBuilder(
    column: $table.autoRestock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultRestockQty => $composableBuilder(
    column: $table.defaultRestockQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductTypesTableOrderingComposer get productTypeId {
    final $$ProductTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productTypeId,
      referencedTable: $db.productTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductTypesTableOrderingComposer(
            $db: $db,
            $table: $db.productTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get pantrySection => $composableBuilder(
    column: $table.pantrySection,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<FinanceCategory, String>
  get financeCategory => $composableBuilder(
    column: $table.financeCategory,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BaseUnit, String> get baseUnit =>
      $composableBuilder(column: $table.baseUnit, builder: (column) => column);

  GeneratedColumn<double> get minStockQty => $composableBuilder(
    column: $table.minStockQty,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoRestock => $composableBuilder(
    column: $table.autoRestock,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultRestockQty => $composableBuilder(
    column: $table.defaultRestockQty,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProductTypesTableAnnotationComposer get productTypeId {
    final $$ProductTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productTypeId,
      referencedTable: $db.productTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.productTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockBatchesRefs<T extends Object>(
    Expression<T> Function($$StockBatchesTableAnnotationComposer a) f,
  ) {
    final $$StockBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockBatches,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.stockBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> priceObservationsRefs<T extends Object>(
    Expression<T> Function($$PriceObservationsTableAnnotationComposer a) f,
  ) {
    final $$PriceObservationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.priceObservations,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PriceObservationsTableAnnotationComposer(
                $db: $db,
                $table: $db.priceObservations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> recipeIngredientsRefs<T extends Object>(
    Expression<T> Function($$RecipeIngredientsTableAnnotationComposer a) f,
  ) {
    final $$RecipeIngredientsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recipeIngredients,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecipeIngredientsTableAnnotationComposer(
                $db: $db,
                $table: $db.recipeIngredients,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> receiptAliasesRefs<T extends Object>(
    Expression<T> Function($$ReceiptAliasesTableAnnotationComposer a) f,
  ) {
    final $$ReceiptAliasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptAliases,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptAliasesTableAnnotationComposer(
            $db: $db,
            $table: $db.receiptAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Item,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Item, $$ItemsTableReferences),
          Item,
          PrefetchHooks Function({
            bool productTypeId,
            bool stockBatchesRefs,
            bool priceObservationsRefs,
            bool recipeIngredientsRefs,
            bool shoppingListItemsRefs,
            bool receiptAliasesRefs,
          })
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> pantrySection = const Value.absent(),
                Value<FinanceCategory> financeCategory = const Value.absent(),
                Value<BaseUnit> baseUnit = const Value.absent(),
                Value<double> minStockQty = const Value.absent(),
                Value<bool> autoRestock = const Value.absent(),
                Value<double> defaultRestockQty = const Value.absent(),
                Value<int?> productTypeId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                name: name,
                barcode: barcode,
                pantrySection: pantrySection,
                financeCategory: financeCategory,
                baseUnit: baseUnit,
                minStockQty: minStockQty,
                autoRestock: autoRestock,
                defaultRestockQty: defaultRestockQty,
                productTypeId: productTypeId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> barcode = const Value.absent(),
                required String pantrySection,
                required FinanceCategory financeCategory,
                required BaseUnit baseUnit,
                Value<double> minStockQty = const Value.absent(),
                Value<bool> autoRestock = const Value.absent(),
                Value<double> defaultRestockQty = const Value.absent(),
                Value<int?> productTypeId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                name: name,
                barcode: barcode,
                pantrySection: pantrySection,
                financeCategory: financeCategory,
                baseUnit: baseUnit,
                minStockQty: minStockQty,
                autoRestock: autoRestock,
                defaultRestockQty: defaultRestockQty,
                productTypeId: productTypeId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, Item>(table),
                  $$ItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productTypeId = false,
                stockBatchesRefs = false,
                priceObservationsRefs = false,
                recipeIngredientsRefs = false,
                shoppingListItemsRefs = false,
                receiptAliasesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockBatchesRefs) db.stockBatches,
                    if (priceObservationsRefs) db.priceObservations,
                    if (recipeIngredientsRefs) db.recipeIngredients,
                    if (shoppingListItemsRefs) db.shoppingListItems,
                    if (receiptAliasesRefs) db.receiptAliases,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productTypeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productTypeId,
                            referencedTable: $$ItemsTableReferences
                                ._productTypeIdTable(db),
                            referencedColumn: $$ItemsTableReferences
                                ._productTypeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockBatchesRefs)
                        await $_getPrefetchedDataByColumns<
                          Item,
                          $ItemsTable,
                          StockBatch,
                          $StockBatchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._stockBatchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockBatchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                      if (priceObservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Item,
                          $ItemsTable,
                          PriceObservation,
                          $PriceObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._priceObservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceObservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                      if (recipeIngredientsRefs)
                        await $_getPrefetchedDataByColumns<
                          Item,
                          $ItemsTable,
                          RecipeIngredient,
                          $RecipeIngredientsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._recipeIngredientsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeIngredientsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                      if (shoppingListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Item,
                          $ItemsTable,
                          ShoppingListItem,
                          $ShoppingListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._shoppingListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).shoppingListItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                      if (receiptAliasesRefs)
                        await $_getPrefetchedDataByColumns<
                          Item,
                          $ItemsTable,
                          ReceiptAlias,
                          $ReceiptAliasesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._receiptAliasesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).receiptAliasesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Item,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Item, $$ItemsTableReferences),
      Item,
      PrefetchHooks Function({
        bool productTypeId,
        bool stockBatchesRefs,
        bool priceObservationsRefs,
        bool recipeIngredientsRefs,
        bool shoppingListItemsRefs,
        bool receiptAliasesRefs,
      })
    >;
typedef $$PurchaseLogsTableCreateCompanionBuilder =
    PurchaseLogsCompanion Function({
      Value<int> id,
      required String storeName,
      required double totalAmount,
      Value<String> currency,
      required DateTime purchasedAt,
      Value<bool> financeExported,
    });
typedef $$PurchaseLogsTableUpdateCompanionBuilder =
    PurchaseLogsCompanion Function({
      Value<int> id,
      Value<String> storeName,
      Value<double> totalAmount,
      Value<String> currency,
      Value<DateTime> purchasedAt,
      Value<bool> financeExported,
    });

final class $$PurchaseLogsTableReferences
    extends BaseReferences<_$AppDatabase, $PurchaseLogsTable, PurchaseLog> {
  $$PurchaseLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StockBatchesTable, List<StockBatch>>
  _stockBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockBatches,
    aliasName: 'purchase_logs__id__stock_batches__purchase_log_id',
  );

  $$StockBatchesTableProcessedTableManager get stockBatchesRefs {
    final manager = $$StockBatchesTableTableManager(
      $_db,
      $_db.stockBatches,
    ).filter((f) => f.purchaseLogId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PurchaseLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseLogsTable> {
  $$PurchaseLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get financeExported => $composableBuilder(
    column: $table.financeExported,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> stockBatchesRefs(
    Expression<bool> Function($$StockBatchesTableFilterComposer f) f,
  ) {
    final $$StockBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockBatches,
      getReferencedColumn: (t) => t.purchaseLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockBatchesTableFilterComposer(
            $db: $db,
            $table: $db.stockBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchaseLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseLogsTable> {
  $$PurchaseLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get financeExported => $composableBuilder(
    column: $table.financeExported,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchaseLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseLogsTable> {
  $$PurchaseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeName =>
      $composableBuilder(column: $table.storeName, builder: (column) => column);

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get financeExported => $composableBuilder(
    column: $table.financeExported,
    builder: (column) => column,
  );

  Expression<T> stockBatchesRefs<T extends Object>(
    Expression<T> Function($$StockBatchesTableAnnotationComposer a) f,
  ) {
    final $$StockBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockBatches,
      getReferencedColumn: (t) => t.purchaseLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.stockBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchaseLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchaseLogsTable,
          PurchaseLog,
          $$PurchaseLogsTableFilterComposer,
          $$PurchaseLogsTableOrderingComposer,
          $$PurchaseLogsTableAnnotationComposer,
          $$PurchaseLogsTableCreateCompanionBuilder,
          $$PurchaseLogsTableUpdateCompanionBuilder,
          (PurchaseLog, $$PurchaseLogsTableReferences),
          PurchaseLog,
          PrefetchHooks Function({bool stockBatchesRefs})
        > {
  $$PurchaseLogsTableTableManager(_$AppDatabase db, $PurchaseLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> storeName = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
                Value<bool> financeExported = const Value.absent(),
              }) => PurchaseLogsCompanion(
                id: id,
                storeName: storeName,
                totalAmount: totalAmount,
                currency: currency,
                purchasedAt: purchasedAt,
                financeExported: financeExported,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String storeName,
                required double totalAmount,
                Value<String> currency = const Value.absent(),
                required DateTime purchasedAt,
                Value<bool> financeExported = const Value.absent(),
              }) => PurchaseLogsCompanion.insert(
                id: id,
                storeName: storeName,
                totalAmount: totalAmount,
                currency: currency,
                purchasedAt: purchasedAt,
                financeExported: financeExported,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchaseLogsTable, PurchaseLog>(table),
                  $$PurchaseLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({stockBatchesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (stockBatchesRefs) db.stockBatches],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (stockBatchesRefs)
                    await $_getPrefetchedDataByColumns<
                      PurchaseLog,
                      $PurchaseLogsTable,
                      StockBatch,
                      $StockBatchesTable
                    >(
                      currentTable: table,
                      referencedTable: $$PurchaseLogsTableReferences
                          ._stockBatchesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PurchaseLogsTableReferences(
                            db,
                            table,
                            p0,
                          ).stockBatchesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'purchase_log_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PurchaseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchaseLogsTable,
      PurchaseLog,
      $$PurchaseLogsTableFilterComposer,
      $$PurchaseLogsTableOrderingComposer,
      $$PurchaseLogsTableAnnotationComposer,
      $$PurchaseLogsTableCreateCompanionBuilder,
      $$PurchaseLogsTableUpdateCompanionBuilder,
      (PurchaseLog, $$PurchaseLogsTableReferences),
      PurchaseLog,
      PrefetchHooks Function({bool stockBatchesRefs})
    >;
typedef $$StockBatchesTableCreateCompanionBuilder =
    StockBatchesCompanion Function({
      Value<int> id,
      required int itemId,
      Value<int?> purchaseLogId,
      required double initialQty,
      required double remainingQty,
      required double pricePaid,
      Value<DateTime?> expiresAt,
      Value<DateTime> createdAt,
    });
typedef $$StockBatchesTableUpdateCompanionBuilder =
    StockBatchesCompanion Function({
      Value<int> id,
      Value<int> itemId,
      Value<int?> purchaseLogId,
      Value<double> initialQty,
      Value<double> remainingQty,
      Value<double> pricePaid,
      Value<DateTime?> expiresAt,
      Value<DateTime> createdAt,
    });

final class $$StockBatchesTableReferences
    extends BaseReferences<_$AppDatabase, $StockBatchesTable, StockBatch> {
  $$StockBatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('stock_batches__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PurchaseLogsTable _purchaseLogIdTable(_$AppDatabase db) => db
      .purchaseLogs
      .createAlias('stock_batches__purchase_log_id__purchase_logs__id');

  $$PurchaseLogsTableProcessedTableManager? get purchaseLogId {
    final $_column = $_itemColumn<int>('purchase_log_id');
    if ($_column == null) return null;
    final manager = $$PurchaseLogsTableTableManager(
      $_db,
      $_db.purchaseLogs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $StockBatchesTable> {
  $$StockBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get initialQty => $composableBuilder(
    column: $table.initialQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remainingQty => $composableBuilder(
    column: $table.remainingQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pricePaid => $composableBuilder(
    column: $table.pricePaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PurchaseLogsTableFilterComposer get purchaseLogId {
    final $$PurchaseLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseLogId,
      referencedTable: $db.purchaseLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLogsTableFilterComposer(
            $db: $db,
            $table: $db.purchaseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $StockBatchesTable> {
  $$StockBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get initialQty => $composableBuilder(
    column: $table.initialQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remainingQty => $composableBuilder(
    column: $table.remainingQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pricePaid => $composableBuilder(
    column: $table.pricePaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PurchaseLogsTableOrderingComposer get purchaseLogId {
    final $$PurchaseLogsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseLogId,
      referencedTable: $db.purchaseLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLogsTableOrderingComposer(
            $db: $db,
            $table: $db.purchaseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockBatchesTable> {
  $$StockBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get initialQty => $composableBuilder(
    column: $table.initialQty,
    builder: (column) => column,
  );

  GeneratedColumn<double> get remainingQty => $composableBuilder(
    column: $table.remainingQty,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pricePaid =>
      $composableBuilder(column: $table.pricePaid, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PurchaseLogsTableAnnotationComposer get purchaseLogId {
    final $$PurchaseLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseLogId,
      referencedTable: $db.purchaseLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.purchaseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockBatchesTable,
          StockBatch,
          $$StockBatchesTableFilterComposer,
          $$StockBatchesTableOrderingComposer,
          $$StockBatchesTableAnnotationComposer,
          $$StockBatchesTableCreateCompanionBuilder,
          $$StockBatchesTableUpdateCompanionBuilder,
          (StockBatch, $$StockBatchesTableReferences),
          StockBatch,
          PrefetchHooks Function({bool itemId, bool purchaseLogId})
        > {
  $$StockBatchesTableTableManager(_$AppDatabase db, $StockBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<int?> purchaseLogId = const Value.absent(),
                Value<double> initialQty = const Value.absent(),
                Value<double> remainingQty = const Value.absent(),
                Value<double> pricePaid = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StockBatchesCompanion(
                id: id,
                itemId: itemId,
                purchaseLogId: purchaseLogId,
                initialQty: initialQty,
                remainingQty: remainingQty,
                pricePaid: pricePaid,
                expiresAt: expiresAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int itemId,
                Value<int?> purchaseLogId = const Value.absent(),
                required double initialQty,
                required double remainingQty,
                required double pricePaid,
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StockBatchesCompanion.insert(
                id: id,
                itemId: itemId,
                purchaseLogId: purchaseLogId,
                initialQty: initialQty,
                remainingQty: remainingQty,
                pricePaid: pricePaid,
                expiresAt: expiresAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockBatchesTable, StockBatch>(table),
                  $$StockBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false, purchaseLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$StockBatchesTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$StockBatchesTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (purchaseLogId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.purchaseLogId,
                        referencedTable: $$StockBatchesTableReferences
                            ._purchaseLogIdTable(db),
                        referencedColumn: $$StockBatchesTableReferences
                            ._purchaseLogIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StockBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockBatchesTable,
      StockBatch,
      $$StockBatchesTableFilterComposer,
      $$StockBatchesTableOrderingComposer,
      $$StockBatchesTableAnnotationComposer,
      $$StockBatchesTableCreateCompanionBuilder,
      $$StockBatchesTableUpdateCompanionBuilder,
      (StockBatch, $$StockBatchesTableReferences),
      StockBatch,
      PrefetchHooks Function({bool itemId, bool purchaseLogId})
    >;
typedef $$PriceObservationsTableCreateCompanionBuilder =
    PriceObservationsCompanion Function({
      Value<int> id,
      Value<int?> itemId,
      Value<String?> barcode,
      required int supermarketId,
      required double packQty,
      required BaseUnit baseUnit,
      required double pricePaid,
      required double unitPrice,
      Value<bool> isPromo,
      Value<DateTime> observedAt,
    });
typedef $$PriceObservationsTableUpdateCompanionBuilder =
    PriceObservationsCompanion Function({
      Value<int> id,
      Value<int?> itemId,
      Value<String?> barcode,
      Value<int> supermarketId,
      Value<double> packQty,
      Value<BaseUnit> baseUnit,
      Value<double> pricePaid,
      Value<double> unitPrice,
      Value<bool> isPromo,
      Value<DateTime> observedAt,
    });

final class $$PriceObservationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PriceObservationsTable,
          PriceObservation
        > {
  $$PriceObservationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('price_observations__item_id__items__id');

  $$ItemsTableProcessedTableManager? get itemId {
    final $_column = $_itemColumn<int>('item_id');
    if ($_column == null) return null;
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SupermarketsTable _supermarketIdTable(_$AppDatabase db) => db
      .supermarkets
      .createAlias('price_observations__supermarket_id__supermarkets__id');

  $$SupermarketsTableProcessedTableManager get supermarketId {
    final $_column = $_itemColumn<int>('supermarket_id')!;

    final manager = $$SupermarketsTableTableManager(
      $_db,
      $_db.supermarkets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_supermarketIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PriceObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $PriceObservationsTable> {
  $$PriceObservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get packQty => $composableBuilder(
    column: $table.packQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BaseUnit, BaseUnit, String> get baseUnit =>
      $composableBuilder(
        column: $table.baseUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get pricePaid => $composableBuilder(
    column: $table.pricePaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPromo => $composableBuilder(
    column: $table.isPromo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SupermarketsTableFilterComposer get supermarketId {
    final $$SupermarketsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supermarketId,
      referencedTable: $db.supermarkets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupermarketsTableFilterComposer(
            $db: $db,
            $table: $db.supermarkets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceObservationsTable> {
  $$PriceObservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get packQty => $composableBuilder(
    column: $table.packQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pricePaid => $composableBuilder(
    column: $table.pricePaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPromo => $composableBuilder(
    column: $table.isPromo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SupermarketsTableOrderingComposer get supermarketId {
    final $$SupermarketsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supermarketId,
      referencedTable: $db.supermarkets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupermarketsTableOrderingComposer(
            $db: $db,
            $table: $db.supermarkets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceObservationsTable> {
  $$PriceObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get packQty =>
      $composableBuilder(column: $table.packQty, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BaseUnit, String> get baseUnit =>
      $composableBuilder(column: $table.baseUnit, builder: (column) => column);

  GeneratedColumn<double> get pricePaid =>
      $composableBuilder(column: $table.pricePaid, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<bool> get isPromo =>
      $composableBuilder(column: $table.isPromo, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => column,
  );

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SupermarketsTableAnnotationComposer get supermarketId {
    final $$SupermarketsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supermarketId,
      referencedTable: $db.supermarkets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupermarketsTableAnnotationComposer(
            $db: $db,
            $table: $db.supermarkets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceObservationsTable,
          PriceObservation,
          $$PriceObservationsTableFilterComposer,
          $$PriceObservationsTableOrderingComposer,
          $$PriceObservationsTableAnnotationComposer,
          $$PriceObservationsTableCreateCompanionBuilder,
          $$PriceObservationsTableUpdateCompanionBuilder,
          (PriceObservation, $$PriceObservationsTableReferences),
          PriceObservation,
          PrefetchHooks Function({bool itemId, bool supermarketId})
        > {
  $$PriceObservationsTableTableManager(
    _$AppDatabase db,
    $PriceObservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceObservationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> itemId = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<int> supermarketId = const Value.absent(),
                Value<double> packQty = const Value.absent(),
                Value<BaseUnit> baseUnit = const Value.absent(),
                Value<double> pricePaid = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<bool> isPromo = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
              }) => PriceObservationsCompanion(
                id: id,
                itemId: itemId,
                barcode: barcode,
                supermarketId: supermarketId,
                packQty: packQty,
                baseUnit: baseUnit,
                pricePaid: pricePaid,
                unitPrice: unitPrice,
                isPromo: isPromo,
                observedAt: observedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> itemId = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                required int supermarketId,
                required double packQty,
                required BaseUnit baseUnit,
                required double pricePaid,
                required double unitPrice,
                Value<bool> isPromo = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
              }) => PriceObservationsCompanion.insert(
                id: id,
                itemId: itemId,
                barcode: barcode,
                supermarketId: supermarketId,
                packQty: packQty,
                baseUnit: baseUnit,
                pricePaid: pricePaid,
                unitPrice: unitPrice,
                isPromo: isPromo,
                observedAt: observedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceObservationsTable, PriceObservation>(table),
                  $$PriceObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false, supermarketId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$PriceObservationsTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$PriceObservationsTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (supermarketId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.supermarketId,
                        referencedTable: $$PriceObservationsTableReferences
                            ._supermarketIdTable(db),
                        referencedColumn: $$PriceObservationsTableReferences
                            ._supermarketIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PriceObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceObservationsTable,
      PriceObservation,
      $$PriceObservationsTableFilterComposer,
      $$PriceObservationsTableOrderingComposer,
      $$PriceObservationsTableAnnotationComposer,
      $$PriceObservationsTableCreateCompanionBuilder,
      $$PriceObservationsTableUpdateCompanionBuilder,
      (PriceObservation, $$PriceObservationsTableReferences),
      PriceObservation,
      PrefetchHooks Function({bool itemId, bool supermarketId})
    >;
typedef $$RecipesTableCreateCompanionBuilder = RecipesCompanion Function({
  Value<int> id,
  required String title,
  required int prepMinutes,
  required int servings,
  required String instructionsJson,
  Value<String?> imagePath,
  Value<DateTime> createdAt,
});
typedef $$RecipesTableUpdateCompanionBuilder = RecipesCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<int> prepMinutes,
  Value<int> servings,
  Value<String> instructionsJson,
  Value<String?> imagePath,
  Value<DateTime> createdAt,
});

final class $$RecipesTableReferences
    extends BaseReferences<_$AppDatabase, $RecipesTable, Recipe> {
  $$RecipesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecipeIngredientsTable, List<RecipeIngredient>>
  _recipeIngredientsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recipeIngredients,
        aliasName: 'recipes__id__recipe_ingredients__recipe_id',
      );

  $$RecipeIngredientsTableProcessedTableManager get recipeIngredientsRefs {
    final manager = $$RecipeIngredientsTableTableManager(
      $_db,
      $_db.recipeIngredients,
    ).filter((f) => f.recipeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recipeIngredientsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingListItem>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName: 'recipes__id__shopping_list_items__recipe_id',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager = $$ShoppingListItemsTableTableManager(
      $_db,
      $_db.shoppingListItems,
    ).filter((f) => f.recipeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prepMinutes => $composableBuilder(
    column: $table.prepMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructionsJson => $composableBuilder(
    column: $table.instructionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recipeIngredientsRefs(
    Expression<bool> Function($$RecipeIngredientsTableFilterComposer f) f,
  ) {
    final $$RecipeIngredientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeIngredients,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeIngredientsTableFilterComposer(
            $db: $db,
            $table: $db.recipeIngredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prepMinutes => $composableBuilder(
    column: $table.prepMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructionsJson => $composableBuilder(
    column: $table.instructionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get prepMinutes => $composableBuilder(
    column: $table.prepMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get servings =>
      $composableBuilder(column: $table.servings, builder: (column) => column);

  GeneratedColumn<String> get instructionsJson => $composableBuilder(
    column: $table.instructionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> recipeIngredientsRefs<T extends Object>(
    Expression<T> Function($$RecipeIngredientsTableAnnotationComposer a) f,
  ) {
    final $$RecipeIngredientsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recipeIngredients,
          getReferencedColumn: (t) => t.recipeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecipeIngredientsTableAnnotationComposer(
                $db: $db,
                $table: $db.recipeIngredients,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.recipeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          Recipe,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (Recipe, $$RecipesTableReferences),
          Recipe,
          PrefetchHooks Function({
            bool recipeIngredientsRefs,
            bool shoppingListItemsRefs,
          })
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> prepMinutes = const Value.absent(),
                Value<int> servings = const Value.absent(),
                Value<String> instructionsJson = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecipesCompanion(
                id: id,
                title: title,
                prepMinutes: prepMinutes,
                servings: servings,
                instructionsJson: instructionsJson,
                imagePath: imagePath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int prepMinutes,
                required int servings,
                required String instructionsJson,
                Value<String?> imagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecipesCompanion.insert(
                id: id,
                title: title,
                prepMinutes: prepMinutes,
                servings: servings,
                instructionsJson: instructionsJson,
                imagePath: imagePath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipesTable, Recipe>(table),
                  $$RecipesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({recipeIngredientsRefs = false, shoppingListItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recipeIngredientsRefs) db.recipeIngredients,
                    if (shoppingListItemsRefs) db.shoppingListItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recipeIngredientsRefs)
                        await $_getPrefetchedDataByColumns<
                          Recipe,
                          $RecipesTable,
                          RecipeIngredient,
                          $RecipeIngredientsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecipesTableReferences
                              ._recipeIngredientsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecipesTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeIngredientsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recipe_id',
                          typedResults: items,
                        ),
                      if (shoppingListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Recipe,
                          $RecipesTable,
                          ShoppingListItem,
                          $ShoppingListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecipesTableReferences
                              ._shoppingListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecipesTableReferences(
                                db,
                                table,
                                p0,
                              ).shoppingListItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recipe_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      Recipe,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (Recipe, $$RecipesTableReferences),
      Recipe,
      PrefetchHooks Function({
        bool recipeIngredientsRefs,
        bool shoppingListItemsRefs,
      })
    >;
typedef $$RecipeIngredientsTableCreateCompanionBuilder =
    RecipeIngredientsCompanion Function({
      Value<int> id,
      required int recipeId,
      required int itemId,
      required double requiredQty,
    });
typedef $$RecipeIngredientsTableUpdateCompanionBuilder =
    RecipeIngredientsCompanion Function({
      Value<int> id,
      Value<int> recipeId,
      Value<int> itemId,
      Value<double> requiredQty,
    });

final class $$RecipeIngredientsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RecipeIngredientsTable,
          RecipeIngredient
        > {
  $$RecipeIngredientsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecipesTable _recipeIdTable(_$AppDatabase db) =>
      db.recipes.createAlias('recipe_ingredients__recipe_id__recipes__id');

  $$RecipesTableProcessedTableManager get recipeId {
    final $_column = $_itemColumn<int>('recipe_id')!;

    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('recipe_ingredients__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipeIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $RecipeIngredientsTable> {
  $$RecipeIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get requiredQty => $composableBuilder(
    column: $table.requiredQty,
    builder: (column) => ColumnFilters(column),
  );

  $$RecipesTableFilterComposer get recipeId {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipeIngredientsTable> {
  $$RecipeIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get requiredQty => $composableBuilder(
    column: $table.requiredQty,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecipesTableOrderingComposer get recipeId {
    final $$RecipesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableOrderingComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipeIngredientsTable> {
  $$RecipeIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get requiredQty => $composableBuilder(
    column: $table.requiredQty,
    builder: (column) => column,
  );

  $$RecipesTableAnnotationComposer get recipeId {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeIngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipeIngredientsTable,
          RecipeIngredient,
          $$RecipeIngredientsTableFilterComposer,
          $$RecipeIngredientsTableOrderingComposer,
          $$RecipeIngredientsTableAnnotationComposer,
          $$RecipeIngredientsTableCreateCompanionBuilder,
          $$RecipeIngredientsTableUpdateCompanionBuilder,
          (RecipeIngredient, $$RecipeIngredientsTableReferences),
          RecipeIngredient,
          PrefetchHooks Function({bool recipeId, bool itemId})
        > {
  $$RecipeIngredientsTableTableManager(
    _$AppDatabase db,
    $RecipeIngredientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeIngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeIngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeIngredientsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recipeId = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<double> requiredQty = const Value.absent(),
              }) => RecipeIngredientsCompanion(
                id: id,
                recipeId: recipeId,
                itemId: itemId,
                requiredQty: requiredQty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recipeId,
                required int itemId,
                required double requiredQty,
              }) => RecipeIngredientsCompanion.insert(
                id: id,
                recipeId: recipeId,
                itemId: itemId,
                requiredQty: requiredQty,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeIngredientsTable, RecipeIngredient>(table),
                  $$RecipeIngredientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recipeId = false, itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (recipeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recipeId,
                        referencedTable: $$RecipeIngredientsTableReferences
                            ._recipeIdTable(db),
                        referencedColumn: $$RecipeIngredientsTableReferences
                            ._recipeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$RecipeIngredientsTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$RecipeIngredientsTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecipeIngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipeIngredientsTable,
      RecipeIngredient,
      $$RecipeIngredientsTableFilterComposer,
      $$RecipeIngredientsTableOrderingComposer,
      $$RecipeIngredientsTableAnnotationComposer,
      $$RecipeIngredientsTableCreateCompanionBuilder,
      $$RecipeIngredientsTableUpdateCompanionBuilder,
      (RecipeIngredient, $$RecipeIngredientsTableReferences),
      RecipeIngredient,
      PrefetchHooks Function({bool recipeId, bool itemId})
    >;
typedef $$ShoppingListItemsTableCreateCompanionBuilder =
    ShoppingListItemsCompanion Function({
      Value<int> id,
      required int itemId,
      required double neededQty,
      Value<double?> estimatedPrice,
      Value<int?> preferredSupermarketId,
      required ListSource source,
      Value<int?> recipeId,
      Value<bool> isChecked,
      Value<DateTime> createdAt,
      Value<DateTime?> archivedAt,
    });
typedef $$ShoppingListItemsTableUpdateCompanionBuilder =
    ShoppingListItemsCompanion Function({
      Value<int> id,
      Value<int> itemId,
      Value<double> neededQty,
      Value<double?> estimatedPrice,
      Value<int?> preferredSupermarketId,
      Value<ListSource> source,
      Value<int?> recipeId,
      Value<bool> isChecked,
      Value<DateTime> createdAt,
      Value<DateTime?> archivedAt,
    });

final class $$ShoppingListItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ShoppingListItemsTable,
          ShoppingListItem
        > {
  $$ShoppingListItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('shopping_list_items__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SupermarketsTable _preferredSupermarketIdTable(_$AppDatabase db) =>
      db.supermarkets.createAlias(
        'shopping_list_items__preferred_supermarket_id__supermarkets__id',
      );

  $$SupermarketsTableProcessedTableManager? get preferredSupermarketId {
    final $_column = $_itemColumn<int>('preferred_supermarket_id');
    if ($_column == null) return null;
    final manager = $$SupermarketsTableTableManager(
      $_db,
      $_db.supermarkets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _preferredSupermarketIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecipesTable _recipeIdTable(_$AppDatabase db) =>
      db.recipes.createAlias('shopping_list_items__recipe_id__recipes__id');

  $$RecipesTableProcessedTableManager? get recipeId {
    final $_column = $_itemColumn<int>('recipe_id');
    if ($_column == null) return null;
    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShoppingListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get neededQty => $composableBuilder(
    column: $table.neededQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get estimatedPrice => $composableBuilder(
    column: $table.estimatedPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ListSource, ListSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isChecked => $composableBuilder(
    column: $table.isChecked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SupermarketsTableFilterComposer get preferredSupermarketId {
    final $$SupermarketsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferredSupermarketId,
      referencedTable: $db.supermarkets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupermarketsTableFilterComposer(
            $db: $db,
            $table: $db.supermarkets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableFilterComposer get recipeId {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get neededQty => $composableBuilder(
    column: $table.neededQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get estimatedPrice => $composableBuilder(
    column: $table.estimatedPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isChecked => $composableBuilder(
    column: $table.isChecked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SupermarketsTableOrderingComposer get preferredSupermarketId {
    final $$SupermarketsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferredSupermarketId,
      referencedTable: $db.supermarkets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupermarketsTableOrderingComposer(
            $db: $db,
            $table: $db.supermarkets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableOrderingComposer get recipeId {
    final $$RecipesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableOrderingComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get neededQty =>
      $composableBuilder(column: $table.neededQty, builder: (column) => column);

  GeneratedColumn<double> get estimatedPrice => $composableBuilder(
    column: $table.estimatedPrice,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ListSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get isChecked =>
      $composableBuilder(column: $table.isChecked, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SupermarketsTableAnnotationComposer get preferredSupermarketId {
    final $$SupermarketsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferredSupermarketId,
      referencedTable: $db.supermarkets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupermarketsTableAnnotationComposer(
            $db: $db,
            $table: $db.supermarkets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableAnnotationComposer get recipeId {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingListItemsTable,
          ShoppingListItem,
          $$ShoppingListItemsTableFilterComposer,
          $$ShoppingListItemsTableOrderingComposer,
          $$ShoppingListItemsTableAnnotationComposer,
          $$ShoppingListItemsTableCreateCompanionBuilder,
          $$ShoppingListItemsTableUpdateCompanionBuilder,
          (ShoppingListItem, $$ShoppingListItemsTableReferences),
          ShoppingListItem,
          PrefetchHooks Function({
            bool itemId,
            bool preferredSupermarketId,
            bool recipeId,
          })
        > {
  $$ShoppingListItemsTableTableManager(
    _$AppDatabase db,
    $ShoppingListItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<double> neededQty = const Value.absent(),
                Value<double?> estimatedPrice = const Value.absent(),
                Value<int?> preferredSupermarketId = const Value.absent(),
                Value<ListSource> source = const Value.absent(),
                Value<int?> recipeId = const Value.absent(),
                Value<bool> isChecked = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
              }) => ShoppingListItemsCompanion(
                id: id,
                itemId: itemId,
                neededQty: neededQty,
                estimatedPrice: estimatedPrice,
                preferredSupermarketId: preferredSupermarketId,
                source: source,
                recipeId: recipeId,
                isChecked: isChecked,
                createdAt: createdAt,
                archivedAt: archivedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int itemId,
                required double neededQty,
                Value<double?> estimatedPrice = const Value.absent(),
                Value<int?> preferredSupermarketId = const Value.absent(),
                required ListSource source,
                Value<int?> recipeId = const Value.absent(),
                Value<bool> isChecked = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
              }) => ShoppingListItemsCompanion.insert(
                id: id,
                itemId: itemId,
                neededQty: neededQty,
                estimatedPrice: estimatedPrice,
                preferredSupermarketId: preferredSupermarketId,
                source: source,
                recipeId: recipeId,
                isChecked: isChecked,
                createdAt: createdAt,
                archivedAt: archivedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingListItemsTable, ShoppingListItem>(table),
                  $$ShoppingListItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                itemId = false,
                preferredSupermarketId = false,
                recipeId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (itemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.itemId,
                            referencedTable: $$ShoppingListItemsTableReferences
                                ._itemIdTable(db),
                            referencedColumn: $$ShoppingListItemsTableReferences
                                ._itemIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (preferredSupermarketId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.preferredSupermarketId,
                            referencedTable: $$ShoppingListItemsTableReferences
                                ._preferredSupermarketIdTable(db),
                            referencedColumn: $$ShoppingListItemsTableReferences
                                ._preferredSupermarketIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recipeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recipeId,
                            referencedTable: $$ShoppingListItemsTableReferences
                                ._recipeIdTable(db),
                            referencedColumn: $$ShoppingListItemsTableReferences
                                ._recipeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ShoppingListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingListItemsTable,
      ShoppingListItem,
      $$ShoppingListItemsTableFilterComposer,
      $$ShoppingListItemsTableOrderingComposer,
      $$ShoppingListItemsTableAnnotationComposer,
      $$ShoppingListItemsTableCreateCompanionBuilder,
      $$ShoppingListItemsTableUpdateCompanionBuilder,
      (ShoppingListItem, $$ShoppingListItemsTableReferences),
      ShoppingListItem,
      PrefetchHooks Function({
        bool itemId,
        bool preferredSupermarketId,
        bool recipeId,
      })
    >;
typedef $$ProductCacheTableCreateCompanionBuilder =
    ProductCacheCompanion Function({
      required String barcode,
      required String json,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });
typedef $$ProductCacheTableUpdateCompanionBuilder =
    ProductCacheCompanion Function({
      Value<String> barcode,
      Value<String> json,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$ProductCacheTableFilterComposer
    extends Composer<_$AppDatabase, $ProductCacheTable> {
  $$ProductCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductCacheTable> {
  $$ProductCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductCacheTable> {
  $$ProductCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ProductCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductCacheTable,
          CachedProduct,
          $$ProductCacheTableFilterComposer,
          $$ProductCacheTableOrderingComposer,
          $$ProductCacheTableAnnotationComposer,
          $$ProductCacheTableCreateCompanionBuilder,
          $$ProductCacheTableUpdateCompanionBuilder,
          (
            CachedProduct,
            BaseReferences<_$AppDatabase, $ProductCacheTable, CachedProduct>,
          ),
          CachedProduct,
          PrefetchHooks Function()
        > {
  $$ProductCacheTableTableManager(_$AppDatabase db, $ProductCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> barcode = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductCacheCompanion(
                barcode: barcode,
                json: json,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String barcode,
                required String json,
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductCacheCompanion.insert(
                barcode: barcode,
                json: json,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductCacheTable, CachedProduct>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductCacheTable,
                    CachedProduct
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductCacheTable,
      CachedProduct,
      $$ProductCacheTableFilterComposer,
      $$ProductCacheTableOrderingComposer,
      $$ProductCacheTableAnnotationComposer,
      $$ProductCacheTableCreateCompanionBuilder,
      $$ProductCacheTableUpdateCompanionBuilder,
      (
        CachedProduct,
        BaseReferences<_$AppDatabase, $ProductCacheTable, CachedProduct>,
      ),
      CachedProduct,
      PrefetchHooks Function()
    >;
typedef $$ReceiptAliasesTableCreateCompanionBuilder =
    ReceiptAliasesCompanion Function({
      Value<int> id,
      required String alias,
      required int itemId,
    });
typedef $$ReceiptAliasesTableUpdateCompanionBuilder =
    ReceiptAliasesCompanion Function({
      Value<int> id,
      Value<String> alias,
      Value<int> itemId,
    });

final class $$ReceiptAliasesTableReferences
    extends BaseReferences<_$AppDatabase, $ReceiptAliasesTable, ReceiptAlias> {
  $$ReceiptAliasesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('receipt_aliases__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReceiptAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptAliasesTable> {
  $$ReceiptAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptAliasesTable> {
  $$ReceiptAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptAliasesTable> {
  $$ReceiptAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptAliasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptAliasesTable,
          ReceiptAlias,
          $$ReceiptAliasesTableFilterComposer,
          $$ReceiptAliasesTableOrderingComposer,
          $$ReceiptAliasesTableAnnotationComposer,
          $$ReceiptAliasesTableCreateCompanionBuilder,
          $$ReceiptAliasesTableUpdateCompanionBuilder,
          (ReceiptAlias, $$ReceiptAliasesTableReferences),
          ReceiptAlias,
          PrefetchHooks Function({bool itemId})
        > {
  $$ReceiptAliasesTableTableManager(
    _$AppDatabase db,
    $ReceiptAliasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> alias = const Value.absent(),
            Value<int> itemId = const Value.absent(),
          }) => ReceiptAliasesCompanion(id: id, alias: alias, itemId: itemId),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String alias,
                required int itemId,
              }) => ReceiptAliasesCompanion.insert(
                id: id,
                alias: alias,
                itemId: itemId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptAliasesTable, ReceiptAlias>(table),
                  $$ReceiptAliasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$ReceiptAliasesTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$ReceiptAliasesTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReceiptAliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptAliasesTable,
      ReceiptAlias,
      $$ReceiptAliasesTableFilterComposer,
      $$ReceiptAliasesTableOrderingComposer,
      $$ReceiptAliasesTableAnnotationComposer,
      $$ReceiptAliasesTableCreateCompanionBuilder,
      $$ReceiptAliasesTableUpdateCompanionBuilder,
      (ReceiptAlias, $$ReceiptAliasesTableReferences),
      ReceiptAlias,
      PrefetchHooks Function({bool itemId})
    >;
typedef $$TinyPlatesCacheTableCreateCompanionBuilder =
    TinyPlatesCacheCompanion Function({
      required String key,
      required String json,
      Value<DateTime> fetchedAt,
      required int expiresAt,
      Value<int> rowid,
    });
typedef $$TinyPlatesCacheTableUpdateCompanionBuilder =
    TinyPlatesCacheCompanion Function({
      Value<String> key,
      Value<String> json,
      Value<DateTime> fetchedAt,
      Value<int> expiresAt,
      Value<int> rowid,
    });

class $$TinyPlatesCacheTableFilterComposer
    extends Composer<_$AppDatabase, $TinyPlatesCacheTable> {
  $$TinyPlatesCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TinyPlatesCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $TinyPlatesCacheTable> {
  $$TinyPlatesCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TinyPlatesCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $TinyPlatesCacheTable> {
  $$TinyPlatesCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$TinyPlatesCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TinyPlatesCacheTable,
          CachedTinyPlatesResponse,
          $$TinyPlatesCacheTableFilterComposer,
          $$TinyPlatesCacheTableOrderingComposer,
          $$TinyPlatesCacheTableAnnotationComposer,
          $$TinyPlatesCacheTableCreateCompanionBuilder,
          $$TinyPlatesCacheTableUpdateCompanionBuilder,
          (
            CachedTinyPlatesResponse,
            BaseReferences<
              _$AppDatabase,
              $TinyPlatesCacheTable,
              CachedTinyPlatesResponse
            >,
          ),
          CachedTinyPlatesResponse,
          PrefetchHooks Function()
        > {
  $$TinyPlatesCacheTableTableManager(
    _$AppDatabase db,
    $TinyPlatesCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TinyPlatesCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TinyPlatesCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TinyPlatesCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TinyPlatesCacheCompanion(
                key: key,
                json: json,
                fetchedAt: fetchedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String json,
                Value<DateTime> fetchedAt = const Value.absent(),
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => TinyPlatesCacheCompanion.insert(
                key: key,
                json: json,
                fetchedAt: fetchedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TinyPlatesCacheTable, CachedTinyPlatesResponse>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TinyPlatesCacheTable,
                    CachedTinyPlatesResponse
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TinyPlatesCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TinyPlatesCacheTable,
      CachedTinyPlatesResponse,
      $$TinyPlatesCacheTableFilterComposer,
      $$TinyPlatesCacheTableOrderingComposer,
      $$TinyPlatesCacheTableAnnotationComposer,
      $$TinyPlatesCacheTableCreateCompanionBuilder,
      $$TinyPlatesCacheTableUpdateCompanionBuilder,
      (
        CachedTinyPlatesResponse,
        BaseReferences<
          _$AppDatabase,
          $TinyPlatesCacheTable,
          CachedTinyPlatesResponse
        >,
      ),
      CachedTinyPlatesResponse,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SupermarketsTableTableManager get supermarkets =>
      $$SupermarketsTableTableManager(_db, _db.supermarkets);
  $$ProductTypesTableTableManager get productTypes =>
      $$ProductTypesTableTableManager(_db, _db.productTypes);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$PurchaseLogsTableTableManager get purchaseLogs =>
      $$PurchaseLogsTableTableManager(_db, _db.purchaseLogs);
  $$StockBatchesTableTableManager get stockBatches =>
      $$StockBatchesTableTableManager(_db, _db.stockBatches);
  $$PriceObservationsTableTableManager get priceObservations =>
      $$PriceObservationsTableTableManager(_db, _db.priceObservations);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$RecipeIngredientsTableTableManager get recipeIngredients =>
      $$RecipeIngredientsTableTableManager(_db, _db.recipeIngredients);
  $$ShoppingListItemsTableTableManager get shoppingListItems =>
      $$ShoppingListItemsTableTableManager(_db, _db.shoppingListItems);
  $$ProductCacheTableTableManager get productCache =>
      $$ProductCacheTableTableManager(_db, _db.productCache);
  $$ReceiptAliasesTableTableManager get receiptAliases =>
      $$ReceiptAliasesTableTableManager(_db, _db.receiptAliases);
  $$TinyPlatesCacheTableTableManager get tinyPlatesCache =>
      $$TinyPlatesCacheTableTableManager(_db, _db.tinyPlatesCache);
}
