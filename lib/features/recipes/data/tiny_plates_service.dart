import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/database/app_database.dart';
import '../domain/tiny_plates_models.dart';

/// Exception thrown when Tiny Plates API returns an error.
class TinyPlatesException implements Exception {
  const TinyPlatesException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => 'TinyPlatesException: $message (status: $statusCode, code: $code)';
}

/// Exception thrown when quota is exceeded (402).
class TinyPlatesQuotaExceededException extends TinyPlatesException {
  const TinyPlatesQuotaExceededException(super.message,
      {super.statusCode, super.code, this.dailyLimit, this.weeklyLimit});

  final int? dailyLimit;
  final int? weeklyLimit;
}

/// Exception thrown when API key is invalid (401).
class TinyPlatesAuthException extends TinyPlatesException {
  const TinyPlatesAuthException(super.message, {super.statusCode, super.code});
}

/// Exception thrown when rate limited (429).
class TinyPlatesRateLimitException extends TinyPlatesException {
  const TinyPlatesRateLimitException(super.message, {super.statusCode, super.code, this.retryAfter});

  final int? retryAfter;
}

/// Tiny Plates API client with local SQLite caching.
class TinyPlatesService {
  TinyPlatesService(this._db, this._apiKey, {http.Client? client})
      : _client = client ?? http.Client();

  final AppDatabase _db;
  final String _apiKey;
  final http.Client _client;

  static const _baseUrl = 'https://api.tinyplates.dev';
  static const _userAgent = 'Cornucopia/1.0 (open-source pantry app)';

  /// Cache table name for Tiny Plates recipes.
  static const _cacheTableName = 'tiny_plates_cache';

  /// Search recipes by query.
  /// Returns list of recipe summaries.
  Future<List<TinyPlatesRecipeSummary>> search({
    required String query,
    int limit = 10,
    String language = 'en',
    List<TinyPlatesAllergen> withoutAllergens = const [],
    String? fields,
    Map<String, dynamic>? nutritionFilters,
  }) async {
    final withoutParam = withoutAllergens.map((a) => a.id).join(',');

    final queryParams = <String, String>{
      'query': query,
      'limit': limit.toString(),
      'language': language,
    };

    if (withoutParam.isNotEmpty) {
      queryParams['without'] = withoutParam;
    }
    if (fields != null && fields.isNotEmpty) {
      queryParams['fields'] = fields;
    }
    if (nutritionFilters != null) {
      queryParams.addAll(nutritionFilters.map((k, v) => MapEntry(k, v.toString())));
    }

    final uri = Uri.https(_baseUrl.replaceFirst('https://', ''), '/search', queryParams);

    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['results'] is! List) {
      return [];
    }

    return (body['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(TinyPlatesRecipeSummary.fromJson)
        .toList();
  }

  /// Fetch a single recipe by ID with full details.
  Future<TinyPlatesRecipe?> getRecipe(
    String id, {
    int? servings,
    String? units, // 'metric' or 'imperial'
  }) async {
    final queryParams = <String, String>{};
    if (servings != null) queryParams['servings'] = servings.toString();
    if (units != null) queryParams['units'] = units;

    final uri = Uri.https(
      _baseUrl.replaceFirst('https://', ''),
      '/recipes/$id',
      queryParams.isEmpty ? null : queryParams,
    );

    // Check cache first
    final cached = await _getCachedRecipe(id);
    if (cached != null) {
      // Check if cache is fresh (less than 2 weeks old per Tiny Plates terms)
      final age = DateTime.now().difference(cached.fetchedAt);
      if (age.inDays < 14) {
        return cached.recipe;
      }
    }

    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['recipe'] is! Map) {
      return null;
    }

    final recipe = TinyPlatesRecipe.fromJson(body);

    // Cache the recipe
    await _cacheRecipe(recipe);

    return recipe;
  }

  /// Get popular recipes.
  Future<List<TinyPlatesRecipeSummary>> getPopular({int limit = 10}) async {
    final uri = Uri.https(
      _baseUrl.replaceFirst('https://', ''),
      '/popular',
      {'limit': limit.toString()},
    );

    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['results'] is! List) {
      return [];
    }

    return (body['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(TinyPlatesRecipeSummary.fromJson)
        .toList();
  }

  /// Get similar recipes.
  Future<List<TinyPlatesRecipeSummary>> getSimilar(
    String id, {
    int limit = 10,
  }) async {
    final uri = Uri.https(
      _baseUrl.replaceFirst('https://', ''),
      '/recipes/$id/similar',
      {'limit': limit.toString()},
    );

    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['results'] is! List) {
      return [];
    }

    return (body['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(TinyPlatesRecipeSummary.fromJson)
        .toList();
  }

  /// Get pantry recipes (ranked by pantry coverage).
  /// Requires passing the pantry ingredient IDs.
  Future<List<TinyPlatesRecipeSummary>> getPantryRecipes({
    required List<String> pantryIngredientIds,
    int limit = 10,
  }) async {
    final uri = Uri.https(
      _baseUrl.replaceFirst('https://', ''),
      '/pantry',
      {
        'ingredients': pantryIngredientIds.join(','),
        'limit': limit.toString(),
      },
    );

    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['results'] is! List) {
      return [];
    }

    return (body['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(TinyPlatesRecipeSummary.fromJson)
        .toList();
  }

  /// Get shopping list for multiple recipes.
  Future<Map<String, dynamic>> getShoppingList({
    required List<String> recipeIds,
    required List<int> servings,
  }) async {
    final uri = Uri.https(
      _baseUrl.replaceFirst('https://', ''),
      '/shopping-list',
      {
        'recipe_ids': recipeIds.join(','),
        'servings': servings.join(','),
      },
    );

    final response = await _get(uri);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Resolve ingredient names to canonical IDs.
  Future<List<Map<String, dynamic>>> resolveIngredients(List<String> names) async {
    final uri = Uri.https(
      _baseUrl.replaceFirst('https://', ''),
      '/ingredients/resolve',
      {'names': names.join(',')},
    );

    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['results'] is! List) {
      return [];
    }

    return (body['results'] as List).cast<Map<String, dynamic>>();
  }

  /// Get vocabularies (cuisines, courses, diets, allergens, units).
  Future<Map<String, List<String>>> getVocabularies() async {
    final uri = Uri.https(_baseUrl.replaceFirst('https://', ''), '/vocabularies');
    final response = await _get(uri);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    return body.map((k, v) => MapEntry(k, (v as List).cast<String>()));
  }

  /// Make a GET request with auth and error handling.
  Future<http.Response> _get(Uri uri) async {
    http.Response res;
    try {
      res = await _client
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'User-Agent': _userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw TinyPlatesException('Network error: $e');
    }

    if (res.statusCode == 401) {
      throw TinyPlatesAuthException('Invalid API key', statusCode: 401);
    }
    if (res.statusCode == 402) {
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      throw TinyPlatesQuotaExceededException(
        body?['error']?['message'] as String? ?? 'Quota exceeded',
        statusCode: 402,
        code: body?['error']?['code'] as String?,
      );
    }
    if (res.statusCode == 429) {
      final retryAfter = int.tryParse(res.headers['retry-after'] ?? '');
      throw TinyPlatesRateLimitException(
        'Rate limited',
        statusCode: 429,
        retryAfter: retryAfter,
      );
    }
    if (res.statusCode >= 400) {
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      throw TinyPlatesException(
        body?['error']?['message'] as String? ?? 'API error: ${res.statusCode}',
        statusCode: res.statusCode,
        code: body?['error']?['code'] as String?,
      );
    }

    return res;
  }

  /// Get a cached recipe from the database.
  Future<_CachedRecipe?> _getCachedRecipe(String id) async {
    try {
      final result = await _db.customSelect(
        'SELECT json, fetched_at FROM $_cacheTableName WHERE id = ?',
        variables: [Variable.withString(id)],
      ).getSingleOrNull();

      if (result == null) return null;

      final json = jsonDecode(result.read<String>('json')) as Map<String, dynamic>;
      final fetchedAt = result.read<DateTime>('fetched_at');

      return _CachedRecipe(
        recipe: TinyPlatesRecipe.fromJson(json),
        fetchedAt: fetchedAt,
      );
    } catch (_) {
      return null;
    }
  }

  /// Cache a recipe in the database.
  Future<void> _cacheRecipe(TinyPlatesRecipe recipe) async {
    try {
      await _db.customStatement(
        '''
        INSERT OR REPLACE INTO $_cacheTableName (id, json, fetched_at)
        VALUES (?, ?, ?)
        ''',
        variables: [
          Variable.withString(recipe.id),
          Variable.withString(jsonEncode(recipe.toJson())),
          Variable.withDateTime(DateTime.now()),
        ],
      );
    } catch (_) {
      // Ignore cache errors
    }
  }

  /// Initialize the cache table (call once on app startup).
  static Future<void> initializeCacheTable(AppDatabase db) async {
    await db.customStatement('''
      CREATE TABLE IF NOT EXISTS $_cacheTableName (
        id TEXT PRIMARY KEY,
        json TEXT NOT NULL,
        fetched_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  /// Clear expired cache entries (older than 30 days).
  Future<void> clearExpiredCache() async {
    try {
      await _db.customStatement(
        'DELETE FROM $_cacheTableName WHERE fetched_at < ?',
        variables: [Variable.withDateTime(DateTime.now().subtract(const Duration(days: 30)))],
      );
    } catch (_) {
      // Ignore
    }
  }

  /// Get cache stats.
  Future<int> getCacheCount() async {
    try {
      final result = await _db.customSelect('SELECT COUNT(*) as count FROM $_cacheTableName').getSingle();
      return result.read<int>('count');
    } catch (_) {
      return 0;
    }
  }

  void dispose() {
    _client.close();
  }
}

/// Internal cached recipe container.
class _CachedRecipe {
  const _CachedRecipe({required this.recipe, required this.fetchedAt});

  final TinyPlatesRecipe recipe;
  final DateTime fetchedAt;
}