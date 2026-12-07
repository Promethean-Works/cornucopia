import '../../../core/database/app_database.dart';

/// Nutrient values per 100g (or 100ml) and per serving.
class OffNutrients {
  const OffNutrients({
    // Energy
    this.energyKj100g,
    this.energyKcal100g,
    this.energyKjServing,
    this.energyKcalServing,
    // Macronutrients
    this.proteins100g,
    this.carbohydrates100g,
    this.sugars100g,
    this.fiber100g,
    this.fat100g,
    this.saturatedFat100g,
    this.monounsaturatedFat100g,
    this.polyunsaturatedFat100g,
    this.omega3Fat100g,
    this.omega6Fat100g,
    this.omega9Fat100g,
    this.transFat100g,
    this.cholesterol100g,
    this.alcohol100g,
    // Sugars breakdown
    this.sucrose100g,
    this.glucose100g,
    this.fructose100g,
    this.lactose100g,
    this.maltose100g,
    this.maltodextrins100g,
    this.starch100g,
    this.polyols100g,
    // Fatty acids detail
    this.butyricAcid100g,
    this.caproicAcid100g,
    this.caprylicAcid100g,
    this.capricAcid100g,
    this.lauricAcid100g,
    this.myristicAcid100g,
    this.palmiticAcid100g,
    this.stearicAcid100g,
    this.arachidicAcid100g,
    this.behenicAcid100g,
    this.lignocericAcid100g,
    this.ceroticAcid100g,
    this.montanicAcid100g,
    this.melissicAcid100g,
    this.elaidicAcid100g,
    this.gondoicAcid100g,
    this.meadAcid100g,
    this.erucicAcid100g,
    this.nervonicAcid100g,
    this.alphaLinolenicAcid100g,
    this.eicosapentaenoicAcid100g,
    this.docosahexaenoicAcid100g,
    this.linoleicAcid100g,
    this.arachidonicAcid100g,
    this.gammaLinolenicAcid100g,
    this.dihomoGammaLinolenicAcid100g,
    this.oleicAcid100g,
    // Minerals
    this.sodium100g,
    this.potassium100g,
    this.calcium100g,
    this.phosphorus100g,
    this.iron100g,
    this.magnesium100g,
    this.zinc100g,
    this.copper100g,
    this.manganese100g,
    this.fluoride100g,
    this.selenium100g,
    this.chromium100g,
    this.molybdenum100g,
    this.iodine100g,
    this.chloride100g,
    this.bicarbonate100g,
    this.silica100g,
    // Vitamins
    this.vitaminA100g,
    this.vitaminD100g,
    this.vitaminE100g,
    this.vitaminK100g,
    this.vitaminC100g,
    this.vitaminB1_100g,
    this.vitaminB2_100g,
    this.vitaminPP_100g,
    this.vitaminB6_100g,
    this.vitaminB9_100g,
    this.vitaminB12_100g,
    this.biotin100g,
    this.pantothenicAcid100g,
    // Other
    this.caffeine100g,
    this.taurine100g,
    this.ph100g,
    this.fruitsVegetablesNuts100g,
    this.carbonFootprint100g,
    // Per serving equivalents
    this.proteinsServing,
    this.carbohydratesServing,
    this.sugarsServing,
    this.fiberServing,
    this.fatServing,
    this.saturatedFatServing,
    this.sodiumServing,
    this.saltServing,
  });

  // Energy
  final double? energyKj100g;
  final double? energyKcal100g;
  final double? energyKjServing;
  final double? energyKcalServing;

  // Macronutrients
  final double? proteins100g;
  final double? carbohydrates100g;
  final double? sugars100g;
  final double? fiber100g;
  final double? fat100g;
  final double? saturatedFat100g;
  final double? monounsaturatedFat100g;
  final double? polyunsaturatedFat100g;
  final double? omega3Fat100g;
  final double? omega6Fat100g;
  final double? omega9Fat100g;
  final double? transFat100g;
  final double? cholesterol100g;
  final double? alcohol100g;

  // Sugars breakdown
  final double? sucrose100g;
  final double? glucose100g;
  final double? fructose100g;
  final double? lactose100g;
  final double? maltose100g;
  final double? maltodextrins100g;
  final double? starch100g;
  final double? polyols100g;

  // Fatty acids detail
  final double? butyricAcid100g;
  final double? caproicAcid100g;
  final double? caprylicAcid100g;
  final double? capricAcid100g;
  final double? lauricAcid100g;
  final double? myristicAcid100g;
  final double? palmiticAcid100g;
  final double? stearicAcid100g;
  final double? arachidicAcid100g;
  final double? behenicAcid100g;
  final double? lignocericAcid100g;
  final double? ceroticAcid100g;
  final double? montanicAcid100g;
  final double? melissicAcid100g;
  final double? elaidicAcid100g;
  final double? gondoicAcid100g;
  final double? meadAcid100g;
  final double? erucicAcid100g;
  final double? nervonicAcid100g;
  final double? alphaLinolenicAcid100g;
  final double? eicosapentaenoicAcid100g;
  final double? docosahexaenoicAcid100g;
  final double? linoleicAcid100g;
  final double? arachidonicAcid100g;
  final double? gammaLinolenicAcid100g;
  final double? dihomoGammaLinolenicAcid100g;
  final double? oleicAcid100g;

  // Minerals
  final double? sodium100g;
  final double? potassium100g;
  final double? calcium100g;
  final double? phosphorus100g;
  final double? iron100g;
  final double? magnesium100g;
  final double? zinc100g;
  final double? copper100g;
  final double? manganese100g;
  final double? fluoride100g;
  final double? selenium100g;
  final double? chromium100g;
  final double? molybdenum100g;
  final double? iodine100g;
  final double? chloride100g;
  final double? bicarbonate100g;
  final double? silica100g;

  // Vitamins
  final double? vitaminA100g;
  final double? vitaminD100g;
  final double? vitaminE100g;
  final double? vitaminK100g;
  final double? vitaminC100g;
  final double? vitaminB1_100g;
  final double? vitaminB2_100g;
  final double? vitaminPP_100g;
  final double? vitaminB6_100g;
  final double? vitaminB9_100g;
  final double? vitaminB12_100g;
  final double? biotin100g;
  final double? pantothenicAcid100g;

  // Other
  final double? caffeine100g;
  final double? taurine100g;
  final double? ph100g;
  final double? fruitsVegetablesNuts100g;
  final double? carbonFootprint100g;

  // Per serving
  final double? proteinsServing;
  final double? carbohydratesServing;
  final double? sugarsServing;
  final double? fiberServing;
  final double? fatServing;
  final double? saturatedFatServing;
  final double? sodiumServing;
  final double? saltServing;

  Map<String, dynamic> toJson() => {
    'energyKj100g': energyKj100g,
    'energyKcal100g': energyKcal100g,
    'energyKjServing': energyKjServing,
    'energyKcalServing': energyKcalServing,
    'proteins100g': proteins100g,
    'carbohydrates100g': carbohydrates100g,
    'sugars100g': sugars100g,
    'fiber100g': fiber100g,
    'fat100g': fat100g,
    'saturatedFat100g': saturatedFat100g,
    'monounsaturatedFat100g': monounsaturatedFat100g,
    'polyunsaturatedFat100g': polyunsaturatedFat100g,
    'omega3Fat100g': omega3Fat100g,
    'omega6Fat100g': omega6Fat100g,
    'omega9Fat100g': omega9Fat100g,
    'transFat100g': transFat100g,
    'cholesterol100g': cholesterol100g,
    'alcohol100g': alcohol100g,
    'sucrose100g': sucrose100g,
    'glucose100g': glucose100g,
    'fructose100g': fructose100g,
    'lactose100g': lactose100g,
    'maltose100g': maltose100g,
    'maltodextrins100g': maltodextrins100g,
    'starch100g': starch100g,
    'polyols100g': polyols100g,
    'butyricAcid100g': butyricAcid100g,
    'caproicAcid100g': caproicAcid100g,
    'caprylicAcid100g': caprylicAcid100g,
    'capricAcid100g': capricAcid100g,
    'lauricAcid100g': lauricAcid100g,
    'myristicAcid100g': myristicAcid100g,
    'palmiticAcid100g': palmiticAcid100g,
    'stearicAcid100g': stearicAcid100g,
    'arachidicAcid100g': arachidicAcid100g,
    'behenicAcid100g': behenicAcid100g,
    'lignocericAcid100g': lignocericAcid100g,
    'ceroticAcid100g': ceroticAcid100g,
    'montanicAcid100g': montanicAcid100g,
    'melissicAcid100g': melissicAcid100g,
    'elaidicAcid100g': elaidicAcid100g,
    'gondoicAcid100g': gondoicAcid100g,
    'meadAcid100g': meadAcid100g,
    'erucicAcid100g': erucicAcid100g,
    'nervonicAcid100g': nervonicAcid100g,
    'alphaLinolenicAcid100g': alphaLinolenicAcid100g,
    'eicosapentaenoicAcid100g': eicosapentaenoicAcid100g,
    'docosahexaenoicAcid100g': docosahexaenoicAcid100g,
    'linoleicAcid100g': linoleicAcid100g,
    'arachidonicAcid100g': arachidonicAcid100g,
    'gammaLinolenicAcid100g': gammaLinolenicAcid100g,
    'dihomoGammaLinolenicAcid100g': dihomoGammaLinolenicAcid100g,
    'oleicAcid100g': oleicAcid100g,
    'sodium100g': sodium100g,
    'potassium100g': potassium100g,
    'calcium100g': calcium100g,
    'phosphorus100g': phosphorus100g,
    'iron100g': iron100g,
    'magnesium100g': magnesium100g,
    'zinc100g': zinc100g,
    'copper100g': copper100g,
    'manganese100g': manganese100g,
    'fluoride100g': fluoride100g,
    'selenium100g': selenium100g,
    'chromium100g': chromium100g,
    'molybdenum100g': molybdenum100g,
    'iodine100g': iodine100g,
    'chloride100g': chloride100g,
    'bicarbonate100g': bicarbonate100g,
    'silica100g': silica100g,
    'vitaminA100g': vitaminA100g,
    'vitaminD100g': vitaminD100g,
    'vitaminE100g': vitaminE100g,
    'vitaminK100g': vitaminK100g,
    'vitaminC100g': vitaminC100g,
    'vitaminB1_100g': vitaminB1_100g,
    'vitaminB2_100g': vitaminB2_100g,
    'vitaminPP_100g': vitaminPP_100g,
    'vitaminB6_100g': vitaminB6_100g,
    'vitaminB9_100g': vitaminB9_100g,
    'vitaminB12_100g': vitaminB12_100g,
    'biotin100g': biotin100g,
    'pantothenicAcid100g': pantothenicAcid100g,
    'caffeine100g': caffeine100g,
    'taurine100g': taurine100g,
    'ph100g': ph100g,
    'fruitsVegetablesNuts100g': fruitsVegetablesNuts100g,
    'carbonFootprint100g': carbonFootprint100g,
    'proteinsServing': proteinsServing,
    'carbohydratesServing': carbohydratesServing,
    'sugarsServing': sugarsServing,
    'fiberServing': fiberServing,
    'fatServing': fatServing,
    'saturatedFatServing': saturatedFatServing,
    'sodiumServing': sodiumServing,
    'saltServing': saltServing,
  };

  factory OffNutrients.fromJson(Map<String, dynamic> j) => OffNutrients(
    energyKj100g: _asDouble(j['energy_kj_100g']),
    energyKcal100g: _asDouble(j['energy_kcal_100g']),
    energyKjServing: _asDouble(j['energy_kj_serving']),
    energyKcalServing: _asDouble(j['energy_kcal_serving']),
    proteins100g: _asDouble(j['proteins_100g']),
    carbohydrates100g: _asDouble(j['carbohydrates_100g']),
    sugars100g: _asDouble(j['sugars_100g']),
    fiber100g: _asDouble(j['fiber_100g']),
    fat100g: _asDouble(j['fat_100g']),
    saturatedFat100g: _asDouble(j['saturated-fat_100g']),
    monounsaturatedFat100g: _asDouble(j['monounsaturated-fat_100g']),
    polyunsaturatedFat100g: _asDouble(j['polyunsaturated-fat_100g']),
    omega3Fat100g: _asDouble(j['omega-3-fat_100g']),
    omega6Fat100g: _asDouble(j['omega-6-fat_100g']),
    omega9Fat100g: _asDouble(j['omega-9-fat_100g']),
    transFat100g: _asDouble(j['trans-fat_100g']),
    cholesterol100g: _asDouble(j['cholesterol_100g']),
    alcohol100g: _asDouble(j['alcohol_100g']),
    sucrose100g: _asDouble(j['sucrose_100g']),
    glucose100g: _asDouble(j['glucose_100g']),
    fructose100g: _asDouble(j['fructose_100g']),
    lactose100g: _asDouble(j['lactose_100g']),
    maltose100g: _asDouble(j['maltose_100g']),
    maltodextrins100g: _asDouble(j['maltodextrins_100g']),
    starch100g: _asDouble(j['starch_100g']),
    polyols100g: _asDouble(j['polyols_100g']),
    butyricAcid100g: _asDouble(j['butyric-acid_100g']),
    caproicAcid100g: _asDouble(j['caproic-acid_100g']),
    caprylicAcid100g: _asDouble(j['caprylic-acid_100g']),
    capricAcid100g: _asDouble(j['capric-acid_100g']),
    lauricAcid100g: _asDouble(j['lauric-acid_100g']),
    myristicAcid100g: _asDouble(j['myristic-acid_100g']),
    palmiticAcid100g: _asDouble(j['palmitic-acid_100g']),
    stearicAcid100g: _asDouble(j['stearic-acid_100g']),
    arachidicAcid100g: _asDouble(j['arachidic-acid_100g']),
    behenicAcid100g: _asDouble(j['behenic-acid_100g']),
    lignocericAcid100g: _asDouble(j['lignoceric-acid_100g']),
    ceroticAcid100g: _asDouble(j['cerotic-acid_100g']),
    montanicAcid100g: _asDouble(j['montanic-acid_100g']),
    melissicAcid100g: _asDouble(j['melissic-acid_100g']),
    elaidicAcid100g: _asDouble(j['elaidic-acid_100g']),
    gondoicAcid100g: _asDouble(j['gondoic-acid_100g']),
    meadAcid100g: _asDouble(j['mead-acid_100g']),
    erucicAcid100g: _asDouble(j['erucic-acid_100g']),
    nervonicAcid100g: _asDouble(j['nervonic-acid_100g']),
    alphaLinolenicAcid100g: _asDouble(j['alpha-linolenic-acid_100g']),
    eicosapentaenoicAcid100g: _asDouble(j['eicosapentaenoic-acid_100g']),
    docosahexaenoicAcid100g: _asDouble(j['docosahexaenoic-acid_100g']),
    linoleicAcid100g: _asDouble(j['linoleic-acid_100g']),
    arachidonicAcid100g: _asDouble(j['arachidonic-acid_100g']),
    gammaLinolenicAcid100g: _asDouble(j['gamma-linolenic-acid_100g']),
    dihomoGammaLinolenicAcid100g: _asDouble(j['dihomo-gamma-linolenic-acid_100g']),
    oleicAcid100g: _asDouble(j['oleic-acid_100g']),
    sodium100g: _asDouble(j['sodium_100g']),
    potassium100g: _asDouble(j['potassium_100g']),
    calcium100g: _asDouble(j['calcium_100g']),
    phosphorus100g: _asDouble(j['phosphorus_100g']),
    iron100g: _asDouble(j['iron_100g']),
    magnesium100g: _asDouble(j['magnesium_100g']),
    zinc100g: _asDouble(j['zinc_100g']),
    copper100g: _asDouble(j['copper_100g']),
    manganese100g: _asDouble(j['manganese_100g']),
    fluoride100g: _asDouble(j['fluoride_100g']),
    selenium100g: _asDouble(j['selenium_100g']),
    chromium100g: _asDouble(j['chromium_100g']),
    molybdenum100g: _asDouble(j['molybdenum_100g']),
    iodine100g: _asDouble(j['iodine_100g']),
    chloride100g: _asDouble(j['chloride_100g']),
    bicarbonate100g: _asDouble(j['bicarbonate_100g']),
    silica100g: _asDouble(j['silica_100g']),
    vitaminA100g: _asDouble(j['vitamin-a_100g']),
    vitaminD100g: _asDouble(j['vitamin-d_100g']),
    vitaminE100g: _asDouble(j['vitamin-e_100g']),
    vitaminK100g: _asDouble(j['vitamin-k_100g']),
    vitaminC100g: _asDouble(j['vitamin-c_100g']),
    vitaminB1_100g: _asDouble(j['vitamin-b1_100g']),
    vitaminB2_100g: _asDouble(j['vitamin-b2_100g']),
    vitaminPP_100g: _asDouble(j['vitamin-pp_100g']),
    vitaminB6_100g: _asDouble(j['vitamin-b6_100g']),
    vitaminB9_100g: _asDouble(j['vitamin-b9_100g']),
    vitaminB12_100g: _asDouble(j['vitamin-b12_100g']),
    biotin100g: _asDouble(j['biotin_100g']),
    pantothenicAcid100g: _asDouble(j['pantothenic-acid_100g']),
    caffeine100g: _asDouble(j['caffeine_100g']),
    taurine100g: _asDouble(j['taurine_100g']),
    ph100g: _asDouble(j['ph_100g']),
    fruitsVegetablesNuts100g: _asDouble(j['fruits-vegetables-nuts_100g']),
    carbonFootprint100g: _asDouble(j['carbon-footprint_100g']),
    proteinsServing: _asDouble(j['proteins_serving']),
    carbohydratesServing: _asDouble(j['carbohydrates_serving']),
    sugarsServing: _asDouble(j['sugars_serving']),
    fiberServing: _asDouble(j['fiber_serving']),
    fatServing: _asDouble(j['fat_serving']),
    saturatedFatServing: _asDouble(j['saturated-fat_serving']),
    sodiumServing: _asDouble(j['sodium_serving']),
    saltServing: _asDouble(j['salt_serving']),
  );

  static double? _asDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}

/// Product packaging information.
class OffPackaging {
  const OffPackaging({
    this.packagingText,
    this.packagingTags,
    this.packagingMaterials,
    this.packagingMaterialsTags,
    this.packagingShapes,
    this.packagingShapesTags,
    this.packagingRecyclable,
    this.packagingRecyclableTags,
  });

  final String? packagingText;
  final List<String>? packagingTags;
  final List<String>? packagingMaterials;
  final List<String>? packagingMaterialsTags;
  final List<String>? packagingShapes;
  final List<String>? packagingShapesTags;
  final List<String>? packagingRecyclable;
  final List<String>? packagingRecyclableTags;

  Map<String, dynamic> toJson() => {
    'packagingText': packagingText,
    'packagingTags': packagingTags,
    'packagingMaterials': packagingMaterials,
    'packagingMaterialsTags': packagingMaterialsTags,
    'packagingShapes': packagingShapes,
    'packagingShapesTags': packagingShapesTags,
    'packagingRecyclable': packagingRecyclable,
    'packagingRecyclableTags': packagingRecyclableTags,
  };

  factory OffPackaging.fromJson(Map<String, dynamic> j) => OffPackaging(
    packagingText: j['packaging'] as String?,
    packagingTags: _asList(j['packaging_tags']),
    packagingMaterials: _asList(j['packaging_materials']),
    packagingMaterialsTags: _asList(j['packaging_materials_tags']),
    packagingShapes: _asList(j['packaging_shapes']),
    packagingShapesTags: _asList(j['packaging_shapes_tags']),
    packagingRecyclable: _asList(j['packaging_recyclable']),
    packagingRecyclableTags: _asList(j['packaging_recyclable_tags']),
  );

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

/// Product labels (organic, fair-trade, etc.)
class OffLabels {
  const OffLabels({
    this.labelsText,
    this.labelsTags,
    this.labelsFr,
  });

  final String? labelsText;
  final List<String>? labelsTags;
  final List<String>? labelsFr;

  Map<String, dynamic> toJson() => {
    'labelsText': labelsText,
    'labelsTags': labelsTags,
    'labelsFr': labelsFr,
  };

  factory OffLabels.fromJson(Map<String, dynamic> j) => OffLabels(
    labelsText: j['labels'] as String?,
    labelsTags: _asList(j['labels_tags']),
    labelsFr: _asList(j['labels_fr']),
  );

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

/// Product origins.
class OffOrigins {
  const OffOrigins({
    this.originsText,
    this.originsTags,
  });

  final String? originsText;
  final List<String>? originsTags;

  Map<String, dynamic> toJson() => {
    'originsText': originsText,
    'originsTags': originsTags,
  };

  factory OffOrigins.fromJson(Map<String, dynamic> j) => OffOrigins(
    originsText: j['origins'] as String?,
    originsTags: _asList(j['origins_tags']),
  );

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

/// Product manufacturing places.
class OffManufacturingPlaces {
  const OffManufacturingPlaces({
    this.manufacturingPlacesText,
    this.manufacturingPlacesTags,
  });

  final String? manufacturingPlacesText;
  final List<String>? manufacturingPlacesTags;

  Map<String, dynamic> toJson() => {
    'manufacturingPlacesText': manufacturingPlacesText,
    'manufacturingPlacesTags': manufacturingPlacesTags,
  };

  factory OffManufacturingPlaces.fromJson(Map<String, dynamic> j) => OffManufacturingPlaces(
    manufacturingPlacesText: j['manufacturing_places'] as String?,
    manufacturingPlacesTags: _asList(j['manufacturing_places_tags']),
  );

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

/// Product purchase places and stores.
class OffPurchasePlaces {
  const OffPurchasePlaces({
    this.purchasePlacesText,
    this.storesText,
    this.storesTags,
    this.countriesText,
    this.countriesTags,
    this.countriesFr,
  });

  final String? purchasePlacesText;
  final String? storesText;
  final List<String>? storesTags;
  final String? countriesText;
  final List<String>? countriesTags;
  final List<String>? countriesFr;

  Map<String, dynamic> toJson() => {
    'purchasePlacesText': purchasePlacesText,
    'storesText': storesText,
    'storesTags': storesTags,
    'countriesText': countriesText,
    'countriesTags': countriesTags,
    'countriesFr': countriesFr,
  };

  factory OffPurchasePlaces.fromJson(Map<String, dynamic> j) => OffPurchasePlaces(
    purchasePlacesText: j['purchase_places'] as String?,
    storesText: j['stores'] as String?,
    storesTags: _asList(j['stores_tags']),
    countriesText: j['countries'] as String?,
    countriesTags: _asList(j['countries_tags']),
    countriesFr: _asList(j['countries_fr']),
  );

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

/// Product categories with hierarchy.
class OffCategories {
  const OffCategories({
    this.categoriesText,
    this.categoriesTags,
    this.categoriesFr,
    this.mainCategory,
    this.mainCategoryFr,
  });

  final String? categoriesText;
  final List<String>? categoriesTags;
  final List<String>? categoriesFr;
  final String? mainCategory;
  final String? mainCategoryFr;

  Map<String, dynamic> toJson() => {
    'categoriesText': categoriesText,
    'categoriesTags': categoriesTags,
    'categoriesFr': categoriesFr,
    'mainCategory': mainCategory,
    'mainCategoryFr': mainCategoryFr,
  };

  factory OffCategories.fromJson(Map<String, dynamic> j) => OffCategories(
    categoriesText: j['categories'] as String?,
    categoriesTags: _asList(j['categories_tags']),
    categoriesFr: _asList(j['categories_fr']),
    mainCategory: j['main_category'] as String?,
    mainCategoryFr: j['main_category_fr'] as String?,
  );

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

/// Product images.
class OffImages {
  const OffImages({
    this.imageUrl,
    this.imageSmallUrl,
    this.imageFrontUrl,
    this.imageFrontSmallUrl,
    this.imageIngredientsUrl,
    this.imageIngredientsSmallUrl,
    this.imageNutritionUrl,
    this.imageNutritionSmallUrl,
    this.imagePackagingUrl,
    this.imagePackagingSmallUrl,
  });

  final String? imageUrl;
  final String? imageSmallUrl;
  final String? imageFrontUrl;
  final String? imageFrontSmallUrl;
  final String? imageIngredientsUrl;
  final String? imageIngredientsSmallUrl;
  final String? imageNutritionUrl;
  final String? imageNutritionSmallUrl;
  final String? imagePackagingUrl;
  final String? imagePackagingSmallUrl;

  Map<String, dynamic> toJson() => {
    'imageUrl': imageUrl,
    'imageSmallUrl': imageSmallUrl,
    'imageFrontUrl': imageFrontUrl,
    'imageFrontSmallUrl': imageFrontSmallUrl,
    'imageIngredientsUrl': imageIngredientsUrl,
    'imageIngredientsSmallUrl': imageIngredientsSmallUrl,
    'imageNutritionUrl': imageNutritionUrl,
    'imageNutritionSmallUrl': imageNutritionSmallUrl,
    'imagePackagingUrl': imagePackagingUrl,
    'imagePackagingSmallUrl': imagePackagingSmallUrl,
  };

  factory OffImages.fromJson(Map<String, dynamic> j) => OffImages(
    imageUrl: j['image_url'] as String?,
    imageSmallUrl: j['image_small_url'] as String?,
    imageFrontUrl: j['image_front_url'] as String?,
    imageFrontSmallUrl: j['image_front_small_url'] as String?,
    imageIngredientsUrl: j['image_ingredients_url'] as String?,
    imageIngredientsSmallUrl: j['image_ingredients_small_url'] as String?,
    imageNutritionUrl: j['image_nutrition_url'] as String?,
    imageNutritionSmallUrl: j['image_nutrition_small_url'] as String?,
    imagePackagingUrl: j['image_packaging_url'] as String?,
    imagePackagingSmallUrl: j['image_packaging_small_url'] as String?,
  );
}

/// Miscellaneous product metadata.
class OffMetadata {
  const OffMetadata({
    this.code,
    this.url,
    this.creator,
    this.createdT,
    this.createdDatetime,
    this.lastModifiedT,
    this.lastModifiedDatetime,
    this.genericName,
    this.servingSize,
    this.noNutriments,
    this.additivesN,
    this.ingredientsFromPalmOilN,
    this.ingredientsFromPalmOilTags,
    this.ingredientsThatMayBeFromPalmOilN,
    this.ingredientsThatMayBeFromPalmOilTags,
    this.nutritionGradeFr,
    this.nutritionScoreFr100g,
    this.nutritionScoreUk100g,
    this.novaGroup,
    this.novaGroupTags,
    this.ecoscoreGrade,
    this.ecoscoreScore,
    this.fruitsVegetablesNuts100g,
    this.carbonFootprint100g,
    this.states,
    this.statesTags,
    this.ingredientsAnalysisTags,
  });

  final String? code;
  final String? url;
  final String? creator;
  final int? createdT;
  final String? createdDatetime;
  final int? lastModifiedT;
  final String? lastModifiedDatetime;
  final String? genericName;
  final String? servingSize;
  final String? noNutriments;
  final int? additivesN;
  final int? ingredientsFromPalmOilN;
  final List<String>? ingredientsFromPalmOilTags;
  final int? ingredientsThatMayBeFromPalmOilN;
  final List<String>? ingredientsThatMayBeFromPalmOilTags;
  final String? nutritionGradeFr;
  final double? nutritionScoreFr100g;
  final double? nutritionScoreUk100g;
  final int? novaGroup;
  final List<String>? novaGroupTags;
  final String? ecoscoreGrade;
  final double? ecoscoreScore;
  final double? fruitsVegetablesNuts100g;
  final double? carbonFootprint100g;
  final List<String>? states;
  final List<String>? statesTags;
  final List<String>? ingredientsAnalysisTags;

  Map<String, dynamic> toJson() => {
    'code': code,
    'url': url,
    'creator': creator,
    'createdT': createdT,
    'createdDatetime': createdDatetime,
    'lastModifiedT': lastModifiedT,
    'lastModifiedDatetime': lastModifiedDatetime,
    'genericName': genericName,
    'servingSize': servingSize,
    'noNutriments': noNutriments,
    'additivesN': additivesN,
    'ingredientsFromPalmOilN': ingredientsFromPalmOilN,
    'ingredientsFromPalmOilTags': ingredientsFromPalmOilTags,
    'ingredientsThatMayBeFromPalmOilN': ingredientsThatMayBeFromPalmOilN,
    'ingredientsThatMayBeFromPalmOilTags': ingredientsThatMayBeFromPalmOilTags,
    'nutritionGradeFr': nutritionGradeFr,
    'nutritionScoreFr100g': nutritionScoreFr100g,
    'nutritionScoreUk100g': nutritionScoreUk100g,
    'novaGroup': novaGroup,
    'novaGroupTags': novaGroupTags,
    'ecoscoreGrade': ecoscoreGrade,
    'ecoscoreScore': ecoscoreScore,
    'fruitsVegetablesNuts100g': fruitsVegetablesNuts100g,
    'carbonFootprint100g': carbonFootprint100g,
    'states': states,
    'statesTags': statesTags,
    'ingredientsAnalysisTags': ingredientsAnalysisTags,
  };

  factory OffMetadata.fromJson(Map<String, dynamic> j) => OffMetadata(
    code: j['code'] as String?,
    url: j['url'] as String?,
    creator: j['creator'] as String?,
    createdT: _asInt(j['created_t']),
    createdDatetime: j['created_datetime'] as String?,
    lastModifiedT: _asInt(j['last_modified_t']),
    lastModifiedDatetime: j['last_modified_datetime'] as String?,
    genericName: j['generic_name'] as String?,
    servingSize: j['serving_size'] as String?,
    noNutriments: j['no_nutriments'] as String?,
    additivesN: _asInt(j['additives_n']),
    ingredientsFromPalmOilN: _asInt(j['ingredients_from_palm_oil_n']),
    ingredientsFromPalmOilTags: _asList(j['ingredients_from_palm_oil_tags']),
    ingredientsThatMayBeFromPalmOilN: _asInt(j['ingredients_that_may_be_from_palm_oil_n']),
    ingredientsThatMayBeFromPalmOilTags: _asList(j['ingredients_that_may_be_from_palm_oil_tags']),
    nutritionGradeFr: j['nutrition_grade_fr'] as String?,
    nutritionScoreFr100g: _asDouble(j['nutrition-score-fr_100g']),
    nutritionScoreUk100g: _asDouble(j['nutrition-score-uk_100g']),
    novaGroup: _asInt(j['nova_group']),
    novaGroupTags: _asList(j['nova_group_tags']),
    ecoscoreGrade: j['ecoscore_grade'] as String?,
    ecoscoreScore: _asDouble(j['ecoscore_score']),
    fruitsVegetablesNuts100g: _asDouble(j['fruits-vegetables-nuts_100g']),
    carbonFootprint100g: _asDouble(j['carbon-footprint_100g']),
    states: _asList(j['states']),
    statesTags: _asList(j['states_tags']),
    ingredientsAnalysisTags: _asList(j['ingredients_analysis_tags']),
  );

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

  static List<String>? _asList(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return null;
  }
}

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
    // New comprehensive fields
    this.genericName,
    this.servingSize,
    this.nutrients,
    this.ingredientsText,
    this.ingredientsTags,
    this.allergensText,
    this.allergensTags,
    this.tracesText,
    this.tracesTags,
    this.additivesText,
    this.additivesTags,
    this.additivesN,
    this.labels,
    this.packaging,
    this.categories,
    this.origins,
    this.manufacturingPlaces,
    this.purchasePlaces,
    this.images,
    this.metadata,
    this.nutritionGradeFr,
    this.nutritionScoreFr,
    this.nutritionScoreUk,
    this.novaGroup,
    this.ecoscoreGrade,
    this.ecoscoreScore,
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

  // New fields
  final String? genericName;
  final String? servingSize;
  final OffNutrients? nutrients;
  final String? ingredientsText;
  final List<String>? ingredientsTags;
  final String? allergensText;
  final List<String>? allergensTags;
  final String? tracesText;
  final List<String>? tracesTags;
  final String? additivesText;
  final List<String>? additivesTags;
  final int? additivesN;
  final OffLabels? labels;
  final OffPackaging? packaging;
  final OffCategories? categories;
  final OffOrigins? origins;
  final OffManufacturingPlaces? manufacturingPlaces;
  final OffPurchasePlaces? purchasePlaces;
  final OffImages? images;
  final OffMetadata? metadata;
  final String? nutritionGradeFr;
  final double? nutritionScoreFr;
  final double? nutritionScoreUk;
  final int? novaGroup;
  final String? ecoscoreGrade;
  final double? ecoscoreScore;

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
    'genericName': genericName,
    'servingSize': servingSize,
    'nutrients': nutrients?.toJson(),
    'ingredientsText': ingredientsText,
    'ingredientsTags': ingredientsTags,
    'allergensText': allergensText,
    'allergensTags': allergensTags,
    'tracesText': tracesText,
    'tracesTags': tracesTags,
    'additivesText': additivesText,
    'additivesTags': additivesTags,
    'additivesN': additivesN,
    'labels': labels?.toJson(),
    'packaging': packaging?.toJson(),
    'categories': categories?.toJson(),
    'origins': origins?.toJson(),
    'manufacturingPlaces': manufacturingPlaces?.toJson(),
    'purchasePlaces': purchasePlaces?.toJson(),
    'images': images?.toJson(),
    'metadata': metadata?.toJson(),
    'nutritionGradeFr': nutritionGradeFr,
    'nutritionScoreFr': nutritionScoreFr,
    'nutritionScoreUk': nutritionScoreUk,
    'novaGroup': novaGroup,
    'ecoscoreGrade': ecoscoreGrade,
    'ecoscoreScore': ecoscoreScore,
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
    genericName: j['genericName'] as String?,
    servingSize: j['servingSize'] as String?,
    nutrients: j['nutrients'] != null ? OffNutrients.fromJson(j['nutrients'] as Map<String, dynamic>) : null,
    ingredientsText: j['ingredientsText'] as String?,
    ingredientsTags: (j['ingredientsTags'] as List?)?.map((e) => e as String).toList(),
    allergensText: j['allergensText'] as String?,
    allergensTags: (j['allergensTags'] as List?)?.map((e) => e as String).toList(),
    tracesText: j['tracesText'] as String?,
    tracesTags: (j['tracesTags'] as List?)?.map((e) => e as String).toList(),
    additivesText: j['additivesText'] as String?,
    additivesTags: (j['additivesTags'] as List?)?.map((e) => e as String).toList(),
    additivesN: j['additivesN'] as int?,
    labels: j['labels'] != null ? OffLabels.fromJson(j['labels'] as Map<String, dynamic>) : null,
    packaging: j['packaging'] != null ? OffPackaging.fromJson(j['packaging'] as Map<String, dynamic>) : null,
    categories: j['categories'] != null ? OffCategories.fromJson(j['categories'] as Map<String, dynamic>) : null,
    origins: j['origins'] != null ? OffOrigins.fromJson(j['origins'] as Map<String, dynamic>) : null,
    manufacturingPlaces: j['manufacturingPlaces'] != null ? OffManufacturingPlaces.fromJson(j['manufacturingPlaces'] as Map<String, dynamic>) : null,
    purchasePlaces: j['purchasePlaces'] != null ? OffPurchasePlaces.fromJson(j['purchasePlaces'] as Map<String, dynamic>) : null,
    images: j['images'] != null ? OffImages.fromJson(j['images'] as Map<String, dynamic>) : null,
    metadata: j['metadata'] != null ? OffMetadata.fromJson(j['metadata'] as Map<String, dynamic>) : null,
    nutritionGradeFr: j['nutritionGradeFr'] as String?,
    nutritionScoreFr: (j['nutritionScoreFr'] as num?)?.toDouble(),
    nutritionScoreUk: (j['nutritionScoreUk'] as num?)?.toDouble(),
    novaGroup: j['novaGroup'] as int?,
    ecoscoreGrade: j['ecoscoreGrade'] as String?,
    ecoscoreScore: (j['ecoscoreScore'] as num?)?.toDouble(),
  );
}

class OffNetworkException implements Exception {
  const OffNetworkException(this.message);
  final String message;

  @override
  String toString() => 'OffNetworkException: $message';
}
