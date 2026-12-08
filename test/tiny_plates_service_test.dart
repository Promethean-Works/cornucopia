// Tiny Plates client: parsing of the documented recipe object, the SQLite
// cache, error codes, the client-side block after a 429, and the request
// count. No real network: the HTTP client is a MockClient.

import 'dart:convert';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_service.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_usage.dart';
import 'package:cornucopia/features/recipes/domain/tiny_plates_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A recipe in the shape documented at
/// https://www.tinyplates.dev/docs/recipe-object.
Map<String, dynamic> documentedRecipe({
  String id = 'r1',
  String title = 'Lentil soup',
  num servings = 4,
}) => {
  'id': id,
  'title': title,
  'description': 'A weeknight soup.',
  'language': 'en',
  'url': 'https://example.com/lentil-soup',
  'author': {'name': 'A. Cook', 'url': 'https://example.com/about'},
  'servings': {'quantity': servings, 'original': '$servings'},
  'times': {
    'prep': {'seconds': 600},
    'cook': {'seconds': 1500},
  },
  'allergens': {
    'celery': true,
    'milk': false,
    'gluten-cereals': false,
    'disclaimer': 'Allergen data is indicative. Check labels.',
  },
  'dietary': {'vegetarian': true, 'glutenFree': true},
  'ingredients': [
    {
      'display': '200 g red lentils',
      'original': '200g red lentils',
      'name': 'red lentil',
      'ingredientId': 'ing_lentil',
      'quantity': {'value': 200, 'unit': 'g'},
    },
    {
      'display': '2 tbsp olive oil',
      'name': 'olive oil',
      'quantity': {'value': 2, 'unit': 'tbsp'},
    },
    {'display': 'a pinch of salt', 'name': 'salt'},
    {'display': 'parsley, to serve', 'name': 'parsley', 'optional': true},
  ],
  'instructions': [
    {'step': 2, 'text': 'Simmer for 25 minutes.'},
    {'step': 1, 'text': 'Soften the onion in the oil.'},
  ],
  'media': [
    {'id': 'm1', 'role': 'hero', 'type': 'image', 'url': 'https://x/y.jpg'},
  ],
};

void main() {
  late AppDatabase db;
  late List<Uri> requests;
  late Map<String, String> sentHeaders;
  late http.Response Function(http.Request) respond;
  late DateTime now;
  late TinyPlatesUsage usage;
  late TinyPlatesService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    requests = [];
    now = DateTime.utc(2026, 12, 8, 10);
    respond = (req) {
      if (req.url.path == '/search') {
        return http.Response(
          jsonEncode({
            'results': [
              documentedRecipe(),
              documentedRecipe(id: 'r2', title: 'Dal'),
            ],
          }),
          200,
        );
      }
      final servings = int.tryParse(req.url.queryParameters['servings'] ?? '');
      return http.Response(
        jsonEncode({'recipe': documentedRecipe(servings: servings ?? 4)}),
        200,
      );
    };
    final client = MockClient((req) async {
      requests.add(req.url);
      sentHeaders = req.headers;
      return respond(req);
    });
    usage = TinyPlatesUsage(
      await SharedPreferences.getInstance(),
      clock: () => now,
    );
    service = TinyPlatesService(
      db,
      'rd_test',
      usage,
      client: client,
      clock: () => now,
    );
  });

  tearDown(() async {
    service.dispose();
    await db.close();
  });

  group('TinyPlatesRecipe.fromJson', () {
    test('reads the documented recipe object', () {
      final r = TinyPlatesRecipe.fromJson({'recipe': documentedRecipe()});
      expect(r.id, 'r1');
      expect(r.servings, 4);
      expect(r.prepSeconds, 600);
      expect(r.cookSeconds, 1500);
      expect(r.totalTimeSeconds, 2100);
      expect(r.totalMinutes, 35);
      expect(r.sourceUrl, 'https://example.com/lentil-soup');
      expect(r.authorName, 'A. Cook');
      expect(r.dietary, {'vegetarian': true, 'glutenFree': true});
      expect(r.ingredients.first.ingredientId, 'ing_lentil');
      expect(r.ingredients.first.quantity!.value, 200);
      expect(r.ingredients[2].quantity, isNull);
      expect(r.ingredients.last.optional, isTrue);
      expect(r.instructions.map((s) => s.step), [1, 2]);
    });

    test('the allergen disclaimer is kept and not read as a flag', () {
      final r = TinyPlatesRecipe.fromJson(documentedRecipe());
      expect(
        r.allergenDisclaimer,
        'Allergen data is indicative. Check labels.',
      );
      expect(r.allergens.containsKey('disclaimer'), isFalse);
      expect(r.presentAllergens, [TinyPlatesAllergen.celery]);
    });

    test('a bare recipe with no optional fields parses', () {
      final r = TinyPlatesRecipe.fromJson({'id': 'x', 'title': 'Toast'});
      expect(r.ingredients, isEmpty);
      expect(r.totalTimeSeconds, isNull);
      expect(r.totalMinutes, 0);
      expect(r.servings, isNull);
    });
  });

  test('requests carry the key as a bearer token', () async {
    await service.getRecipe('r1');
    expect(sentHeaders['Authorization'], 'Bearer rd_test');
    expect(requests.single.host, 'api.tinyplates.dev');
    expect(requests.single.path, '/recipes/r1');
  });

  test('one search request caches every result as a recipe', () async {
    final results = await service.search(
      query: 'lentil',
      without: [TinyPlatesAllergen.milk, TinyPlatesAllergen.nutsEu],
    );
    expect(results.map((r) => r.title), ['Lentil soup', 'Dal']);
    expect(requests.single.queryParameters['without'], 'milk,nuts-eu');

    // Opening a result and repeating the search cost nothing more.
    expect((await service.getRecipe('r2'))!.title, 'Dal');
    await service.search(
      query: 'lentil',
      without: [TinyPlatesAllergen.milk, TinyPlatesAllergen.nutsEu],
    );
    expect(requests, hasLength(1));
  });

  test('a fetched recipe is served from the cache the second time', () async {
    await service.getRecipe('r1');
    await service.getRecipe('r1');
    expect(requests, hasLength(1));
    final row = await db.select(db.tinyPlatesCache).getSingle();
    expect(row.key, 'recipe:r1');
    expect(
      row.expiresAt,
      now.add(TinyPlatesService.recipeCacheLifetime).millisecondsSinceEpoch ~/
          1000,
    );
  });

  test('a different serving count is not answered from the cache', () async {
    final four = await service.getRecipe('r1');
    final two = await service.getRecipe('r1', servings: 2);
    expect(four!.servings, 4);
    expect(two!.servings, 2);
    expect(requests, hasLength(2));
    expect(await service.getCacheCount(), 2);
  });

  test('an expired entry is fetched again and cleared', () async {
    final past = now.subtract(const Duration(days: 1));
    for (final key in ['recipe:r1', 'recipe:old']) {
      await db
          .into(db.tinyPlatesCache)
          .insert(
            TinyPlatesCacheCompanion.insert(
              key: key,
              json: jsonEncode({'recipe': documentedRecipe(title: 'Stale')}),
              fetchedAt: Value(past),
              expiresAt: past.millisecondsSinceEpoch ~/ 1000,
            ),
          );
    }
    expect((await service.getRecipe('r1'))!.title, 'Lentil soup');
    expect(requests, hasLength(1));

    await service.clearExpiredCache();
    final keys = (await db.select(db.tinyPlatesCache).get()).map((r) => r.key);
    expect(keys, ['recipe:r1']);
  });

  test('recipe_not_found gives null', () async {
    respond = (_) => http.Response(
      jsonEncode({
        'error': {'code': 'recipe_not_found', 'message': 'No such recipe.'},
      }),
      404,
    );
    expect(await service.getRecipe('nope'), isNull);
  });

  test('a refused key is a TinyPlatesAuthException with its code', () async {
    respond = (_) => http.Response(
      jsonEncode({
        'error': {'code': 'invalid_api_key', 'message': 'Invalid API key.'},
      }),
      401,
    );
    await expectLater(
      service.checkConnection(),
      throwsA(
        isA<TinyPlatesAuthException>()
            .having((e) => e.code, 'code', 'invalid_api_key')
            .having((e) => e.message, 'message', 'Invalid API key.'),
      ),
    );
  });

  test('after a 429 nothing is sent until Retry-After has passed', () async {
    respond = (_) => http.Response(
      jsonEncode({
        'error': {'code': 'daily_limit_reached', 'message': 'Daily limit.'},
      }),
      429,
      headers: {'retry-after': '3600'},
    );
    await expectLater(
      service.getRecipe('r1'),
      throwsA(
        isA<TinyPlatesLimitException>()
            .having((e) => e.limit, 'limit', TinyPlatesLimit.daily)
            .having((e) => e.until, 'until', now.add(const Duration(hours: 1))),
      ),
    );
    expect(usage.blockedBy, TinyPlatesLimit.daily);

    // Still blocked: refused locally, no request sent.
    now = now.add(const Duration(minutes: 59));
    await expectLater(
      service.getRecipe('r2'),
      throwsA(isA<TinyPlatesLimitException>()),
    );
    expect(requests, hasLength(1));

    // After the hour, requests go out again.
    now = now.add(const Duration(minutes: 2));
    respond = (_) =>
        http.Response(jsonEncode({'recipe': documentedRecipe()}), 200);
    expect(await service.getRecipe('r2'), isNotNull);
    expect(requests, hasLength(2));
    expect(usage.blockedUntil, isNull);
  });

  test('requests are counted per UTC day; cache hits are not', () async {
    await service.getRecipe('r1');
    await service.getRecipe('r1');
    await service.checkConnection();
    expect(usage.requestsToday, 2);

    now = DateTime.utc(2026, 12, 9, 0, 5);
    expect(usage.requestsToday, 0);
    await service.getRecipe('r1', servings: 2);
    expect(usage.requestsToday, 1);
  });

  test('an unreachable server is a TinyPlatesException', () async {
    final offline = TinyPlatesService(
      db,
      'rd_test',
      usage,
      client: MockClient((_) async => throw http.ClientException('offline')),
      clock: () => now,
    );
    await expectLater(
      offline.getRecipe('r9'),
      throwsA(isA<TinyPlatesException>()),
    );
    expect(usage.requestsToday, 0);
  });
}
