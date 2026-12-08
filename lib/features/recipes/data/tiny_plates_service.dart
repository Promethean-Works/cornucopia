import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../../core/database/app_database.dart';
import '../domain/tiny_plates_models.dart';
import 'tiny_plates_usage.dart';

/// An error from Tiny Plates, or from reaching it. [code] is the API's error
/// code (https://www.tinyplates.dev/docs/errors) when it sent one.
class TinyPlatesException implements Exception {
  const TinyPlatesException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

/// The API key is missing, wrong, disabled or expired (401).
class TinyPlatesAuthException extends TinyPlatesException {
  const TinyPlatesAuthException(super.message, {super.statusCode, super.code});
}

/// A rate or quota limit was reached (429), or still applies from an earlier
/// 429 so no request was sent.
class TinyPlatesLimitException extends TinyPlatesException {
  const TinyPlatesLimitException(
    super.message, {
    required this.until,
    this.limit,
    super.statusCode,
    super.code,
  });

  final TinyPlatesLimit? limit;

  /// When requests may be sent again.
  final DateTime until;
}

/// Client for the Tiny Plates recipe API (https://www.tinyplates.dev/docs).
///
/// Responses are cached in `tiny_plates_cache`, which keeps recipes already
/// seen available offline and saves quota (the free plan allows 50 requests
/// a day).
class TinyPlatesService {
  TinyPlatesService(
    this._db,
    this._apiKey,
    this._usage, {
    http.Client? client,
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String _apiKey;
  final TinyPlatesUsage _usage;
  final http.Client _client;
  final bool _ownsClient;
  final DateTime Function() _clock;

  static const host = 'api.tinyplates.dev';
  static const _userAgent = 'Cornucopia (open-source pantry app)';

  /// How long a recipe is served from the cache.
  static const recipeCacheLifetime = Duration(days: 14);

  /// How long a search result list is served from the cache.
  static const searchCacheLifetime = Duration(days: 1);

  /// Searches recipes. Each result is a full recipe and is also cached on
  /// its own, so opening or importing it costs no further request.
  Future<List<TinyPlatesRecipe>> search({
    required String query,
    int limit = 10,
    List<TinyPlatesAllergen> without = const [],
  }) async {
    final uri = Uri.https(host, '/search', {
      'query': query.trim(),
      'limit': '${limit.clamp(1, 50)}',
      if (without.isNotEmpty) 'without': without.map((a) => a.id).join(','),
    });
    final key = 'search:${uri.query}';
    var body = await _cached(key);
    if (body == null) {
      body = await _getJson(uri);
      await _store(key, body, searchCacheLifetime);
      for (final r in body['results'] as List? ?? const []) {
        if (r is Map<String, dynamic> && r['id'] is String) {
          await _store('recipe:${r['id']}', {'recipe': r}, recipeCacheLifetime);
        }
      }
    }
    return [
      for (final r in body['results'] as List? ?? const [])
        if (r is Map<String, dynamic> && r['id'] is String)
          TinyPlatesRecipe.fromJson(r),
    ];
  }

  /// One recipe, or null if Tiny Plates does not have it. [servings] and
  /// [units] (`metric` or `imperial`) rescale it, and are part of the cache
  /// key.
  Future<TinyPlatesRecipe?> getRecipe(
    String id, {
    int? servings,
    String? units,
  }) async {
    final params = {
      if (servings != null) 'servings': '$servings',
      'units': ?units,
    };
    final uri = Uri.https(host, '/recipes/$id', params.isEmpty ? null : params);
    final key = params.isEmpty ? 'recipe:$id' : 'recipe:$id?${uri.query}';
    var body = await _cached(key);
    if (body == null) {
      try {
        body = await _getJson(uri);
      } on TinyPlatesException catch (e) {
        if (e.code == 'recipe_not_found') return null;
        rethrow;
      }
      await _store(key, body, recipeCacheLifetime);
    }
    return body['recipe'] is Map<String, dynamic>
        ? TinyPlatesRecipe.fromJson(body)
        : null;
  }

  /// Checks the key with one request to `/vocabularies`, the cheapest call
  /// that needs a key. Throws [TinyPlatesAuthException] for a bad key.
  Future<void> checkConnection() async {
    await _getJson(Uri.https(host, '/vocabularies'));
  }

  /// Deletes expired cache entries.
  Future<void> clearExpiredCache() async {
    final now = _unix(_clock());
    await (_db.delete(
      _db.tinyPlatesCache,
    )..where((c) => c.expiresAt.isSmallerOrEqualValue(now))).go();
  }

  /// Number of cached responses.
  Future<int> getCacheCount() async {
    final count = _db.tinyPlatesCache.key.count();
    final row = await (_db.selectOnly(
      _db.tinyPlatesCache,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }

  // ---------------------------------------------------------------------------

  static int _unix(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  Future<Map<String, dynamic>?> _cached(String key) async {
    final row =
        await (_db.select(_db.tinyPlatesCache)..where(
              (c) =>
                  c.key.equals(key) &
                  c.expiresAt.isBiggerThanValue(_unix(_clock())),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    try {
      final decoded = jsonDecode(row.json);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _store(
    String key,
    Map<String, dynamic> body,
    Duration lifetime,
  ) async {
    final now = _clock();
    await _db
        .into(_db.tinyPlatesCache)
        .insertOnConflictUpdate(
          TinyPlatesCacheCompanion.insert(
            key: key,
            json: jsonEncode(body),
            fetchedAt: Value(now),
            expiresAt: _unix(now.add(lifetime)),
          ),
        );
  }

  /// GETs [uri] with the key and returns the decoded JSON object, mapping
  /// errors to [TinyPlatesException]s. Sends nothing while an earlier limit
  /// still applies.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final blockedUntil = _usage.blockedUntil;
    if (blockedUntil != null) {
      final limit = _usage.blockedBy;
      throw TinyPlatesLimitException(
        _limitMessage(limit),
        limit: limit,
        until: blockedUntil,
        code: limit?.code,
      );
    }

    final http.Response res;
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
    } on TimeoutException {
      throw const TinyPlatesException('Tiny Plates did not answer in time.');
    } on http.ClientException catch (e) {
      throw TinyPlatesException('Could not reach Tiny Plates: ${e.message}');
    }
    await _usage.recordRequest();

    Map<String, dynamic>? body;
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } on FormatException {
      body = null;
    }
    if (res.statusCode == 200 && body != null) return body;

    final error = body?['error'] is Map<String, dynamic>
        ? body!['error'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final code = error['code'] as String?;
    final message =
        error['message'] as String? ??
        'Tiny Plates answered with HTTP ${res.statusCode}.';

    if (res.statusCode == 401) {
      throw TinyPlatesAuthException(message, statusCode: 401, code: code);
    }
    if (res.statusCode == 429) {
      final limit = TinyPlatesLimit.fromCode(code);
      final retryAfter = Duration(
        seconds: int.tryParse(res.headers['retry-after'] ?? '') ?? 60,
      );
      await _usage.block(limit, retryAfter);
      throw TinyPlatesLimitException(
        _limitMessage(limit),
        limit: limit,
        until: _clock().add(retryAfter),
        statusCode: 429,
        code: code,
      );
    }
    throw TinyPlatesException(message, statusCode: res.statusCode, code: code);
  }

  static String _limitMessage(TinyPlatesLimit? limit) => limit == null
      ? 'Tiny Plates is limiting requests. Try again later.'
      : 'Your Tiny Plates ${limit.label} limit is reached.';
}
