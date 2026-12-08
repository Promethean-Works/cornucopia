// Tiny Plates recipe cache: responses are stored in tiny_plates_cache, keyed
// by recipe and by the options that change the response. No real network: the
// HTTP client is a MockClient that counts requests.

import 'dart:convert';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late AppDatabase db;
  late List<Uri> requests;
  late TinyPlatesService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    requests = [];
    final client = MockClient((req) async {
      requests.add(req.url);
      final servings = int.tryParse(req.url.queryParameters['servings'] ?? '');
      return http.Response(
        jsonEncode({
          'recipe': {
            'id': 'r1',
            'title': 'Lentil soup',
            'servings': servings ?? 4,
          },
        }),
        200,
      );
    });
    service = TinyPlatesService(db, 'test-key', client: client);
  });

  tearDown(() async {
    service.dispose();
    await db.close();
  });

  test('a fetched recipe is served from the cache the second time', () async {
    final first = await service.getRecipe('r1');
    final second = await service.getRecipe('r1');

    expect(first!.title, 'Lentil soup');
    expect(second!.title, 'Lentil soup');
    expect(requests, hasLength(1));

    final row = await db.select(db.tinyPlatesCache).getSingle();
    expect(row.key, 'recipe:r1');
    expect(
      row.expiresAt,
      greaterThan(DateTime.now()
              .add(TinyPlatesService.cacheLifetime)
              .millisecondsSinceEpoch ~/
          1000 -
          60),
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
    await db.into(db.tinyPlatesCache).insert(
          TinyPlatesCacheCompanion.insert(
            key: 'recipe:r1',
            json: jsonEncode({
              'recipe': {'id': 'r1', 'title': 'Stale soup'},
            }),
            fetchedAt: Value(DateTime(2020)),
            expiresAt: DateTime(2020, 1, 15).millisecondsSinceEpoch ~/ 1000,
          ),
        );
    await db.into(db.tinyPlatesCache).insert(
          TinyPlatesCacheCompanion.insert(
            key: 'recipe:old',
            json: '{}',
            expiresAt: DateTime(2020, 1, 15).millisecondsSinceEpoch ~/ 1000,
          ),
        );

    final recipe = await service.getRecipe('r1');
    expect(recipe!.title, 'Lentil soup');
    expect(requests, hasLength(1));

    await service.clearExpiredCache();
    final keys = (await db.select(db.tinyPlatesCache).get()).map((r) => r.key);
    expect(keys, ['recipe:r1']);
  });
}
