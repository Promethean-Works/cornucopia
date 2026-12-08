import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/core/providers.dart';
import 'package:cornucopia/core/theme/cornucopia_theme.dart';
import 'package:cornucopia/core/utils/format.dart';
import 'package:cornucopia/features/pantry/data/pantry_repository.dart';
import 'package:cornucopia/features/scanner/data/receipt_parser.dart';
import 'package:cornucopia/features/scanner/presentation/barcode_result_sheet.dart';
import 'package:cornucopia/features/scanner/presentation/receipt_review_screen.dart';
import 'package:cornucopia/features/settings/data/sample_data_service.dart';
import 'package:cornucopia/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await SampleDataService(db).load();
  });

  tearDown(() async {
    await db.close();
  });

  /// Drift schedules a zero-delay timer when a stream loses its last listener;
  /// unmount and pump so none is pending when the test ends.
  void unmountAtEnd(WidgetTester tester) => addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  /// Drift streams need real event-loop turns interleaved with widget pumps:
  /// queries finish in the real zone, their continuations run in the fake one.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpApp(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    unmountAtEnd(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: CornucopiaApp(initialLocation: location),
      ),
    );
    await settle(tester);
  }

  testWidgets('pantry lists items with status pills', (tester) async {
    await pumpApp(tester, '/pantry');
    expect(find.text('Whole Milk'), findsOneWidget);
    expect(find.text('Expires tomorrow'), findsOneWidget); // chicken
    expect(find.text('5d left'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    // Filter to expiring only.
    await tester.tap(find.text('Expiring Soon'));
    await tester.pump();
    expect(find.text('Arborio Rice'), findsNothing);
    expect(find.text('Chicken Breast'), findsOneWidget);
  });

  testWidgets('item detail shows FIFO batches and best store price', (
    tester,
  ) async {
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    await pumpApp(tester, '/pantry/item/${oil.id}');
    expect(find.text('Active Stock Batches (FIFO)'), findsOneWidget);
    expect(find.textContaining('Batch 1: 400ml remaining'), findsOneWidget);
    expect(find.text('Supermarket Price Comparison'), findsOneWidget);
    expect(find.textContaining('Lidl – €6.99 (€9.32/L)'), findsOneWidget);
    expect(find.text('Best Price'), findsOneWidget);
  });

  testWidgets('edit item sheet renames and recategorises', (tester) async {
    final rice = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Arborio Rice'))).getSingle();
    await pumpApp(tester, '/pantry/item/${rice.id}');
    await tester.tap(find.byType(PopupMenuButton<String>));
    await settle(tester);
    await tester.tap(find.text('Edit item'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Carnaroli Rice',
    );
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    final updated = await (db.select(
      db.items,
    )..where((i) => i.id.equals(rice.id))).getSingle();
    expect(updated.name, 'Carnaroli Rice');
    expect(updated.baseUnit, BaseUnit.g);
    expect(find.text('Carnaroli Rice'), findsWidgets);
  });

  // Regression: dialogs disposed their TextEditingControllers as soon as
  // showDialog returned, while the dialog was still animating out and its
  // TextField still rebuilt ("A TextEditingController was used after being
  // disposed").
  testWidgets('add stock and use some dialogs close cleanly', (tester) async {
    final rice = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Arborio Rice'))).getSingle();
    await pumpApp(tester, '/pantry/item/${rice.id}');
    await tester.tap(find.text('Add stock'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity (g)'),
      '250',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('Use some'));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '50',
    );
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);
    // The dialog, not the item page, was popped.
    expect(find.text('Active Stock Batches (FIFO)'), findsOneWidget);
  });

  testWidgets('recipes ranked with match pill and add-missing', (tester) async {
    await pumpApp(tester, '/recipes');
    expect(find.text('Creamy Mushroom Risotto'), findsOneWidget);
    expect(
      find.textContaining('4/4 in stock'),
      findsNothing,
    ); // parmesan is missing
    expect(find.text('Uses Expiring Items'), findsWidgets);
    expect(find.textContaining('Add Missing (1) to List'), findsWidgets);
  });

  testWidgets('recipe detail marks ingredient statuses', (tester) async {
    final r = await (db.select(
      db.recipes,
    )..where((x) => x.title.equals('Creamy Mushroom Risotto'))).getSingle();
    await pumpApp(tester, '/recipes/${r.id}');
    expect(find.text('Missing'), findsOneWidget);
    expect(find.textContaining('Expires in 2d'), findsOneWidget);
    expect(find.textContaining('In Stock'), findsWidgets);
    expect(find.text('Cooked This (Deduct Stock)'), findsOneWidget);
  });

  testWidgets('shopping list: banner, groups, checkout needs ticked items', (
    tester,
  ) async {
    final milk = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Whole Milk'))).getSingle();
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    await db.upsertShoppingEntry(
      itemId: milk.id,
      qty: 2000,
      source: ListSource.lowStockAuto,
    );
    await db.upsertShoppingEntry(
      itemId: oil.id,
      qty: 750,
      source: ListSource.lowStockAuto,
    );
    await pumpApp(tester, '/shop');
    expect(find.text('Shopping List'), findsOneWidget);
    expect(find.text('Cheapest Store: Lidl'), findsOneWidget);
    expect(find.text('Auto-Restock'), findsOneWidget);
    expect(find.textContaining('Whole Milk - 2000ml'), findsOneWidget);
    expect(find.text('Checkout & Log Purchase'), findsOneWidget);
    await tester.tap(find.text('Checkout & Log Purchase'));
    await tester.pump();
    expect(find.text('Tick the items you bought first.'), findsOneWidget);
  });

  testWidgets('shopping dialogs close cleanly', (tester) async {
    final milk = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Whole Milk'))).getSingle();
    await db.upsertShoppingEntry(
      itemId: milk.id,
      qty: 2000,
      source: ListSource.lowStockAuto,
    );
    await pumpApp(tester, '/shop');

    await tester.longPress(find.textContaining('Whole Milk - 2000ml'));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '3000',
    );
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Whole Milk - 3000ml'), findsOneWidget);
    expect(find.text('Shopping List'), findsOneWidget);

    await tester.tap(find.byTooltip('Add item'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Item name'),
      'Oat Flakes',
    );
    await settle(tester);
    await tester.tap(find.text('Add'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('add to list tracks the typed name on every keystroke', (
    tester,
  ) async {
    await pumpApp(tester, '/shop');
    await tester.tap(find.byTooltip('Add item'));
    await settle(tester);
    final nameField = find.widgetWithText(TextField, 'Item name');
    final unitPicker = find.widgetWithText(
      DropdownButtonFormField<BaseUnit>,
      'Unit',
    );

    // A new name asks for a unit.
    await tester.enterText(nameField, 'Oat Flakes');
    await settle(tester);
    expect(unitPicker, findsOneWidget);

    // An existing item's name uses that item's unit instead.
    await tester.enterText(nameField, 'whole milk');
    await settle(tester);
    expect(unitPicker, findsNothing);
    expect(find.text('Quantity (ml)'), findsOneWidget);

    // Back to a new name, then add it.
    await tester.enterText(nameField, 'Oat Flakes');
    await settle(tester);
    expect(unitPicker, findsOneWidget);
    await tester.tap(find.text('Add'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Oat Flakes - 1'), findsOneWidget);
  });

  testWidgets('ledger renders donut card and receipts', (tester) async {
    final lidl = (await db.allSupermarkets()).firstWhere(
      (s) => s.slug == 'lidl',
    );
    final milk = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Whole Milk'))).getSingle();
    await db
        .into(db.purchaseLogs)
        .insert(
          PurchaseLogsCompanion.insert(
            storeName: 'Lidl',
            totalAmount: 12.5,
            purchasedAt: DateTime.now(),
          ),
        );
    expect(milk.id, isPositive);
    expect(lidl.id, isPositive);
    await pumpApp(tester, '/ledger');
    expect(find.text('Pantry Ledger'), findsOneWidget);
    expect(find.text('Monthly Spending'), findsOneWidget);
    expect(find.text('€12.50'), findsOneWidget);
    expect(find.text('Pending Export'), findsOneWidget);
    expect(find.text('Export JSON for Finance App'), findsOneWidget);
  });

  testWidgets('receipt review maps lines and confirms into pantry + ledger', (
    tester,
  ) async {
    final parser = ReceiptParser(
      supermarkets: await db.allSupermarkets(),
      candidates: [
        for (final i in await db.select(db.items).get())
          MatchCandidate(i.name, i.id),
      ],
    );
    final receipt = parser.parse([
      'CONTINENTE MODELO',
      '30/11/2026',
      'WHOLE MILK 1L x2   2,30 B',
      'DETERG LOICA 500ML   3,45 A',
      'TOTAL 5,75',
    ]);
    expect(receipt.lines, hasLength(2));

    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    unmountAtEnd(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: CornucopiaTheme.light(),
          home: ReceiptReviewScreen(receipt: receipt),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Review Scanned Receipt'), findsOneWidget);
    expect(find.text('Total: €5.75'), findsOneWidget);
    // each line shows what the receipt says, labelled: qty, unit price, total
    expect(find.text('Whole Milk'), findsOneWidget);
    expect(find.text('QTY'), findsNWidgets(2));
    expect(find.text('UNIT PRICE'), findsNWidgets(2));
    expect(find.text('TOTAL'), findsNWidgets(2));
    expect(find.text('€1.15'), findsOneWidget); // 2 x 1.15
    expect(find.text('€2.30'), findsOneWidget);
    // ...and the pantry amount is kept apart from the receipt quantity
    expect(find.text('Adds 2000ml to the pantry'), findsOneWidget);
    expect(find.text('New item'), findsOneWidget); // detergent has no match
    expect(find.text('Finance Sync Ready'), findsOneWidget);

    final before = await db.totalRemaining(
      (await (db.select(
        db.items,
      )..where((i) => i.name.equals('Whole Milk'))).getSingle()).id,
    );
    await tester.tap(find.text('Confirm & Add to Pantry'));
    await settle(tester);
    final log = await db.select(db.purchaseLogs).getSingle();
    expect(log.storeName, 'Continente Modelo');
    expect(log.totalAmount, 5.75);
    expect(log.purchasedAt, DateTime(2026, 11, 30, 12));
    expect(await db.select(db.receiptAliases).get(), hasLength(2));
    final milk = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Whole Milk'))).getSingle();
    expect(await db.totalRemaining(milk.id), before + 2000);
    expect(
      await (db.select(
        db.items,
      )..where((i) => i.name.equals('Deterg Loica'))).getSingleOrNull(),
      isNotNull,
    );
  });

  // Regression: the scanner sits on the root navigator above the tab shell;
  // pushing a shell route (/pantry/item/:id) from it duplicated the shell's
  // page key and tripped Navigator's `!keyReservation.contains(key)`.
  testWidgets('barcode sheet "View item" opens the item from a root route', (
    tester,
  ) async {
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    await pumpApp(tester, '/pantry');
    // /settings stands in for /scan: both are root-navigator routes, and the
    // scanner needs a camera.
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.push('/settings');
    await settle(tester);
    showModalBottomSheet<void>(
      context: tester.element(find.byType(Scaffold).last),
      isScrollControlled: true,
      builder: (_) => BarcodeResultSheet(barcode: '0', existingItem: oil),
    );
    await settle(tester);
    await tester.tap(find.text('View item'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Active Stock Batches (FIFO)'), findsOneWidget);
  });

  Future<void> showSheet(
    WidgetTester tester,
    Item item, {
    ScanAction action = ScanAction.add,
    ValueChanged<ScanAction>? onActionChanged,
  }) async {
    await pumpApp(tester, '/pantry');
    showModalBottomSheet<void>(
      context: tester.element(find.byType(Scaffold).first),
      isScrollControlled: true,
      builder: (_) => BarcodeResultSheet(
        barcode: '0',
        existingItem: item,
        initialAction: action,
        onActionChanged: onActionChanged,
      ),
    );
    await settle(tester);
  }

  testWidgets('barcode sheet adds scanned packs at the last logged price', (
    tester,
  ) async {
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    final pack = await PantryRepository(db).scanPack(oil.id, barcode: '0');
    expect(pack.price, isNotNull); // sample data logs oil prices
    final cost = (pack.price! * 2 * 100).round() / 100;
    final observed = (await db.select(db.priceObservations).get()).length;
    final ids = (await db.select(db.stockBatches).get())
        .map((b) => b.id)
        .toSet();
    final before = await db.totalRemaining(oil.id);
    await showSheet(tester, oil);
    expect(
      find.text('1 × ${formatQty(pack.qty, BaseUnit.ml)}'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('One pack more'));
    await tester.pump();
    expect(
      find.text('2 × ${formatQty(pack.qty, BaseUnit.ml)}'),
      findsOneWidget,
    );
    expect(
      find.text('${formatEur(cost)} at the last logged price.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add ${formatQty(pack.qty * 2, BaseUnit.ml)}'));
    await settle(tester);
    expect(await db.totalRemaining(oil.id), before + pack.qty * 2);
    final added = (await db.select(db.stockBatches).get())
        .where((b) => !ids.contains(b.id))
        .single;
    expect(added.pricePaid, cost);
    expect(
      await db.select(db.priceObservations).get(),
      hasLength(observed + 1),
    );
    expect(
      find.text(
        'Added ${formatQty(pack.qty * 2, BaseUnit.ml)} of Extra Virgin Olive Oil at ${formatEur(cost)}.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('barcode sheet adds at €0 when no price is logged', (
    tester,
  ) async {
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    await (db.delete(
      db.priceObservations,
    )..where((o) => o.itemId.equals(oil.id))).go();
    final ids = (await db.select(db.stockBatches).get())
        .map((b) => b.id)
        .toSet();
    await showSheet(tester, oil);
    expect(
      find.text('No price logged yet, so it\'s added at €0.'),
      findsOneWidget,
    );
    await tester.tap(find.textContaining(RegExp(r'^Add \d')));
    await settle(tester);
    final added = (await db.select(db.stockBatches).get())
        .where((b) => !ids.contains(b.id))
        .single;
    expect(added.pricePaid, 0);
  });

  testWidgets('barcode sheet removes stock FIFO and reports the choice', (
    tester,
  ) async {
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    final before = await db.totalRemaining(oil.id);
    ScanAction? chosen;
    await showSheet(tester, oil, onActionChanged: (a) => chosen = a);
    await tester.tap(find.text('Remove'));
    await tester.pump();
    expect(chosen, ScanAction.remove);
    // One pack is more than the 400ml left, so it takes what there is.
    await tester.tap(find.textContaining(RegExp(r'^Remove \d')));
    await settle(tester);
    expect(await db.totalRemaining(oil.id), 0);
    expect(
      find.text(
        'Removed ${formatQty(before, BaseUnit.ml)} of Extra Virgin Olive Oil: that was all in stock.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('barcode sheet opens on the scanner\'s last choice', (
    tester,
  ) async {
    final oil = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Extra Virgin Olive Oil'))).getSingle();
    await showSheet(tester, oil, action: ScanAction.remove);
    expect(find.textContaining(RegExp(r'^Remove \d')), findsOneWidget);
  });
}
