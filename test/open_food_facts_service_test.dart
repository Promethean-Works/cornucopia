// Open Food Facts lookup: response parsing, categorisation, the SQLite cache
// and network failures. No real network: the HTTP client is a MockClient.

import 'dart:convert';
import 'dart:io';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/features/scanner/data/off_models.dart';
import 'package:cornucopia/features/scanner/data/open_food_facts_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('parseProduct', () {
    OffProduct? parse(Map<String, dynamic> p) =>
        OpenFoodFactsService.parseProduct('123', p);

    test('a product without a name is unknown', () {
      expect(parse({}), isNull);
      expect(parse({'product_name': '   '}), isNull);
    });

    test('reads name, brand, image and the normalised quantity', () {
      // Shape of a real v2 response (3017624010701, fields as requested).
      final p = parse({
        'product_name': ' Nutella ',
        'brands': 'Ferrero, Nutella',
        'quantity': '400.0 g',
        'product_quantity': 400,
        'product_quantity_unit': 'g',
        'image_front_small_url': 'https://images.example/front.jpg',
      })!;
      expect(p.barcode, '123');
      expect(p.name, 'Nutella');
      expect(p.brand, 'Ferrero, Nutella');
      expect(p.displayName, 'Ferrero Nutella');
      expect(p.quantityText, '400.0 g');
      expect(p.packQty, 400);
      expect(p.baseUnit, BaseUnit.g);
      expect(p.imageUrl, 'https://images.example/front.jpg');
    });

    test('a quantity sent as a string is still read', () {
      final p = parse({
        'product_name': 'Cola',
        'product_quantity': '330',
        'product_quantity_unit': 'ml',
      })!;
      expect(p.packQty, 330);
      expect(p.baseUnit, BaseUnit.ml);
    });

    test('without product_quantity the label text is parsed', () {
      final p = parse({'product_name': 'Olive Oil', 'quantity': '0,75 L'})!;
      expect(p.packQty, 750);
      expect(p.baseUnit, BaseUnit.ml);
    });

    test('a missing unit is taken from the label text', () {
      final p = parse({
        'product_name': 'Rice',
        'quantity': '1 kg',
        'product_quantity': 1000,
      })!;
      expect(p.packQty, 1000);
      expect(p.baseUnit, BaseUnit.g);
    });

    test('no quantity anywhere leaves the pack size empty', () {
      final p = parse({'product_name': 'Bread'})!;
      expect(p.packQty, isNull);
      expect(p.baseUnit, isNull);
      expect(p.displayName, 'Bread');
    });
  });

  group('categories', () {
    (FinanceCategory, String) classify(List<String> tags) {
      final p = OpenFoodFactsService.parseProduct('1', {
        'product_name': 'X',
        'categories_tags': tags,
      })!;
      return (p.financeCategory, p.pantrySection);
    }

    // The next four use categories_tags copied from real OFF responses
    // (barcodes 5449000000996, 3502110009449, 3080216043807, 3080216048543).
    test('a cola is a treat, not alcohol', () {
      expect(
        classify([
          'en:beverages-and-beverages-preparations',
          'en:beverages',
          'en:non-alcoholic-beverages',
          'en:soft-drinks',
          'en:carbonated-drinks',
          'en:flavoured-soft-drinks',
          'en:sodas',
          'en:colas',
          'en:caffeinated-colas',
        ]),
        (FinanceCategory.snacksTreats, 'Pantry'),
      );
    });

    test('orange juice is a beverage, not alcohol', () {
      expect(
        classify([
          'en:beverages-and-beverages-preparations',
          'en:plant-based-foods-and-beverages',
          'en:beverages',
          'en:fruit-based-foods-and-beverages',
          'en:non-alcoholic-beverages',
          'en:plant-based-beverages',
          'en:fruit-based-beverages',
          'en:juices-and-nectars',
          'en:fruit-juices',
          'en:orange-juices',
        ]),
        (FinanceCategory.groceriesBeverages, 'Pantry'),
      );
    });

    test('alcohol-free beer is a beverage, even when also tagged beers', () {
      expect(
        classify([
          'en:beverages-and-beverages-preparations',
          'en:beverages',
          'en:non-alcoholic-beverages',
          'en:non-alcoholic-beers',
          'en:sweetened-beverages',
        ]).$1,
        FinanceCategory.groceriesBeverages,
      );
      expect(
        classify([
          'en:beverages',
          'en:alcoholic-beverages',
          'en:beers',
          'en:non-alcoholic-beverages',
          'en:non-alcoholic-beers',
          'en:flavored-beers',
        ]).$1,
        FinanceCategory.groceriesBeverages,
      );
    });

    test('beer, wine and spirits are alcohol', () {
      for (final tag in ['en:beers', 'en:red-wines', 'en:spirits']) {
        expect(
          classify(['en:beverages', 'en:alcoholic-beverages', tag]).$1,
          FinanceCategory.alcohol,
          reason: tag,
        );
      }
    });

    test('any non-alcoholic tag wins over alcoholic ones (deliberate)', () {
      // Products like ginger beer are tagged non-alcoholic but not always with
      // a matching non-alcoholic-<kind> tag, so a non-alcoholic tag anywhere
      // rules out alcohol. A mislabelled wine is filed as a beverage instead.
      expect(
        classify([
          'en:alcoholic-beverages',
          'en:wines',
          'en:non-alcoholic-beverages',
        ]).$1,
        FinanceCategory.groceriesBeverages,
      );
    });

    test('food, household and fridge/freezer sections', () {
      expect(classify(['en:chocolates']).$1, FinanceCategory.snacksTreats);
      expect(classify(['en:waters']).$1, FinanceCategory.groceriesBeverages);
      expect(classify(['en:dishwasher-detergents']), (
        FinanceCategory.householdCleaning,
        'Household',
      ));
      expect(classify(['en:dog-foods', 'en:pet-foods']), (
        FinanceCategory.petSupplies,
        'Household',
      ));
      expect(classify(['en:hygiene']), (
        FinanceCategory.personalCare,
        'Household',
      ));
      expect(classify(['en:dairies', 'en:yogurts']), (
        FinanceCategory.groceriesFood,
        'Fridge',
      ));
      expect(classify(['en:frozen-foods', 'en:dairies']), (
        FinanceCategory.groceriesFood,
        'Freezer',
      ));
      expect(classify([]), (FinanceCategory.groceriesFood, 'Pantry'));
    });
  });

  test('cache JSON round-trips every field', () {
    const p = OffProduct(
      barcode: '42',
      name: 'Milk',
      brand: 'Mimosa',
      quantityText: '1 L',
      packQty: 1000,
      baseUnit: BaseUnit.ml,
      financeCategory: FinanceCategory.groceriesFood,
      pantrySection: 'Fridge',
      imageUrl: 'https://images.example/milk.jpg',
    );
    final back = OffProduct.fromCache(
      jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>,
    );
    expect(back.toJson(), p.toJson());
  });

  group('lookup', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    const barcode = '3017624010701';
    final found = jsonEncode({
      'code': barcode,
      'status': 1,
      'product': {
        'product_name': 'Nutella',
        'brands': 'Ferrero',
        'quantity': '400 g',
        'product_quantity': 400,
        'product_quantity_unit': 'g',
        'categories_tags': ['en:spreads', 'en:sweet-spreads'],
      },
    });

    Future<int> cachedRows() async =>
        (await db.select(db.productCache).get()).length;

    test(
      'fetches the product, sends the right request and caches it',
      () async {
        final requests = <http.Request>[];
        final service = OpenFoodFactsService(
          db,
          client: MockClient((req) async {
            requests.add(req);
            return http.Response(found, 200);
          }),
        );

        final p = (await service.lookup(barcode))!;
        expect(p.displayName, 'Ferrero Nutella');
        expect(p.packQty, 400);

        final uri = requests.single.url;
        expect(uri.scheme, 'https');
        expect(uri.host, 'world.openfoodfacts.org');
        expect(uri.path, '/api/v2/product/$barcode.json');
        expect(uri.queryParameters['fields'], contains('product_name'));
        expect(
          requests.single.headers['User-Agent'],
          startsWith('Cornucopia/'),
        );
        expect(await cachedRows(), 1);
      },
    );

    test('a cached barcode is answered offline, without a request', () async {
      var calls = 0;
      await OpenFoodFactsService(
        db,
        client: MockClient((_) async {
          calls++;
          return http.Response(found, 200);
        }),
      ).lookup(barcode);

      final offline = OpenFoodFactsService(
        db,
        client: MockClient((_) async {
          calls++;
          throw const SocketException('offline');
        }),
      );
      final p = (await offline.lookup(barcode))!;
      expect(p.name, 'Nutella');
      expect(p.baseUnit, BaseUnit.g);
      expect(calls, 1);
    });

    test('unknown barcodes return null and are not cached', () async {
      for (final res in [
        http.Response('{"status":0,"status_verbose":"product not found"}', 404),
        http.Response('{"status":0}', 200),
        http.Response('{"status":1,"product":{"brands":"No name"}}', 200),
      ]) {
        final service = OpenFoodFactsService(
          db,
          client: MockClient((_) async => res),
        );
        expect(await service.lookup('0000000000000'), isNull);
      }
      expect(await cachedRows(), 0);
    });

    test('server errors and no network throw OffNetworkException', () async {
      final down = OpenFoodFactsService(
        db,
        client: MockClient((_) async => http.Response('busy', 503)),
      );
      await expectLater(
        down.lookup(barcode),
        throwsA(
          isA<OffNetworkException>().having(
            (e) => e.message,
            'message',
            contains('503'),
          ),
        ),
      );

      final offline = OpenFoodFactsService(
        db,
        client: MockClient((_) async => throw const SocketException('no')),
      );
      await expectLater(
        offline.lookup(barcode),
        throwsA(isA<OffNetworkException>()),
      );
      expect(await cachedRows(), 0);
    });
  });
}
