import 'dart:convert';

/// Known Open Food Facts country/region instances.
enum OffRegion {
  world,
  europe,
  portugal,
  brazil,
}

extension OffRegionDomain on OffRegion {
  String get domain => switch (this) {
    OffRegion.world => 'world.openfoodfacts.org',
    OffRegion.europe => 'europe.openfoodfacts.org',
    OffRegion.portugal => 'pt.openfoodfacts.org',
    OffRegion.brazil => 'br.openfoodfacts.org',
  };

  String get displayName => switch (this) {
    OffRegion.world => 'World (default)',
    OffRegion.europe => 'Europe',
    OffRegion.portugal => 'Portugal',
    OffRegion.brazil => 'Brazil',
  };

  String get shortName => switch (this) {
    OffRegion.world => 'World',
    OffRegion.europe => 'Europe',
    OffRegion.portugal => 'Portugal',
    OffRegion.brazil => 'Brazil',
  };

  static OffRegion fromString(String s) => switch (s) {
    'world' => OffRegion.world,
    'europe' => OffRegion.europe,
    'portugal' => OffRegion.portugal,
    'brazil' => OffRegion.brazil,
    _ => OffRegion.world,
  };
}

/// User-configured priority list of Open Food Facts regions to query.
class OpenFoodFactsConfig {
  const OpenFoodFactsConfig({required this.regions});

  final List<OffRegion> regions;

  /// Default priority: Portugal, Brazil, Europe, World
  static const OpenFoodFactsConfig defaultConfig = OpenFoodFactsConfig(
    regions: [
      OffRegion.portugal,
      OffRegion.brazil,
      OffRegion.europe,
      OffRegion.world,
    ],
  );

  /// Creates a config from JSON string.
  static OpenFoodFactsConfig fromJson(String jsonStr) {
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
    final regionsJson = decoded['regions'] as List<dynamic>? ?? [];
    final regions = regionsJson
        .map((e) => OffRegionDomain.fromString(e as String))
        .toList();
    return OpenFoodFactsConfig(regions: regions);
  }

  /// Converts to JSON string.
  String toJson() {
    return jsonEncode({
      'regions': regions.map((r) => r.name).toList(),
    });
  }

  /// Returns the list of domains to query in priority order.
  List<String> get domains => regions.map((r) => r.domain).toList();

  /// Returns a copy with updated regions.
  OpenFoodFactsConfig copyWith({List<OffRegion>? regions}) {
    return OpenFoodFactsConfig(regions: regions ?? this.regions);
  }
}