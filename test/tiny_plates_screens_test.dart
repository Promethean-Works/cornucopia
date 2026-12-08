// Online recipes in the app: off without a key, search and import with one,
// and the Settings section. The network is a MockClient.

import 'dart:convert';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/core/providers.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_service.dart';
import 'package:cornucopia/features/recipes/data/tiny_plates_usage.dart';
import 'package:cornucopia/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tiny_plates_service_test.dart' show documentedRecipe;

void main() {
  late AppDatabase db;
  late int requests;
  Uri? lastRequest;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    requests = 0;
    lastRequest = null;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpApp(
    WidgetTester tester,
    String location, {
    bool withKey = false,
    Size logicalSize = const Size(415, 1615),
  }) async {
    if (withKey) {
      FlutterSecureStorage.setMockInitialValues({
        'tiny_plates_api_key': 'rd_test_1234',
      });
    }
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final client = MockClient((req) async {
      requests++;
      lastRequest = req.url;
      return http.Response(
        jsonEncode({
          'results': [documentedRecipe()],
        }),
        200,
      );
    });
    tester.view.physicalSize = logicalSize * 2.6;
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          tinyPlatesServiceProvider.overrideWith((ref) {
            final key = ref.watch(tinyPlatesApiKeyProvider).value;
            if (key == null) return null;
            return TinyPlatesService(
              db,
              key,
              TinyPlatesUsage(prefs!),
              client: client,
            );
          }),
        ],
        child: CornucopiaApp(initialLocation: location),
      ),
    );
    await settle(tester);
  }

  testWidgets('without a key the Online tab is off and sends nothing', (
    tester,
  ) async {
    await pumpApp(tester, '/recipes');
    await tester.tap(find.text('Online'));
    await settle(tester);
    expect(find.text('Online recipes are off'), findsOneWidget);
    expect(find.text('Open Settings'), findsOneWidget);
    expect(requests, 0);
  });

  testWidgets('search shows pantry match and allergens; import saves it', (
    tester,
  ) async {
    await pumpApp(tester, '/recipes', withKey: true);
    await tester.tap(find.text('Online'));
    await settle(tester);

    await tester.enterText(find.byType(TextField), 'lentil');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);

    expect(requests, 1);
    expect(find.text('Lentil soup'), findsOneWidget);
    expect(find.text('Contains: Celery'), findsOneWidget);
    expect(
      find.text('Allergen data is indicative. Check labels.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Lentil soup'));
    await settle(tester);
    expect(find.text('200 g red lentils'), findsOneWidget);
    await tester.tap(find.text('Import to my recipes'));
    await settle(tester);

    final saved = await tester.runAsync(() => db.select(db.recipes).get());
    expect(saved!.map((r) => r.title), ['Lentil soup']);
    expect(requests, 1, reason: 'the search already cached the recipe');
  });

  testWidgets('Settings offers to add a key when there is none', (
    tester,
  ) async {
    await pumpApp(tester, '/settings');
    await tester.scrollUntilVisible(find.text('Add Tiny Plates API key'), 200);
    expect(find.text('Add Tiny Plates API key'), findsOneWidget);
  });

  testWidgets('Settings shows the saved key masked and today\'s requests', (
    tester,
  ) async {
    await pumpApp(tester, '/settings', withKey: true);
    await tester.scrollUntilVisible(find.text('Test connection'), 200);
    expect(find.textContaining('rd_…1234'), findsOneWidget);
    expect(find.text('Requests from this device today: 0'), findsOneWidget);
  });

  testWidgets('allergens can be left out, even on a small screen', (
    tester,
  ) async {
    // Regression: the picker's chips overflowed a fixed-height sheet.
    await pumpApp(
      tester,
      '/recipes',
      withKey: true,
      logicalSize: const Size(320, 568),
    );
    await tester.tap(find.text('Online'));
    await settle(tester);

    await tester.tap(find.byTooltip('Leave out allergens'));
    await settle(tester);
    await tester.tap(find.text('Milk'));
    await tester.tap(find.text('Tree nuts (EU)'));
    await settle(tester);
    await tester.tapAt(const Offset(160, 20)); // close the sheet
    await settle(tester);

    await tester.enterText(find.byType(TextField), 'lentil');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(lastRequest!.queryParameters['without'], 'milk,nuts-eu');
  });
}
