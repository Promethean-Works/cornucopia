import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../features/ledger/data/finance_export_service.dart';
import '../features/ledger/data/ledger_repository.dart';
import '../features/pantry/data/pantry_repository.dart';
import '../features/pantry/domain/pantry_models.dart';
import '../features/recipes/data/recipe_repository.dart';
import '../features/recipes/data/tiny_plates_repository.dart';
import '../features/recipes/data/tiny_plates_service.dart';
import '../features/recipes/data/tiny_plates_usage.dart';
import '../features/recipes/domain/recipe_models.dart';
import '../features/scanner/data/multi_open_food_facts_service.dart';
import '../features/scanner/data/open_food_facts_config.dart';
import '../features/scanner/data/receipt_ocr_service.dart';
import '../features/settings/data/backup_service.dart';
import '../features/settings/data/sample_data_service.dart';
import '../features/shopping/data/shopping_repository.dart';
import '../features/shopping/domain/shopping_models.dart';
import 'database/app_database.dart';

/// Resolved in `main()` (path_provider is async); override in tests.
final databasePathProvider = Provider<String>(
  (ref) => throw UnimplementedError('databasePathProvider must be overridden'),
);

/// Incremented after a backup restore so every provider reopens the database.
class DatabaseReopen extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final databaseReopenProvider =
    NotifierProvider<DatabaseReopen, int>(DatabaseReopen.new);

final databaseProvider = Provider<AppDatabase>((ref) {
  ref.watch(databaseReopenProvider);
  final db = AppDatabase.onDevice(ref.watch(databasePathProvider));
  ref.onDispose(db.close);
  return db;
});

// ---- Repositories & services -------------------------------------------------

final pantryRepositoryProvider =
    Provider((ref) => PantryRepository(ref.watch(databaseProvider)));

final recipeRepositoryProvider = Provider((ref) => RecipeRepository(
      ref.watch(databaseProvider),
      ref.watch(pantryRepositoryProvider),
    ));

final shoppingRepositoryProvider =
    Provider((ref) => ShoppingRepository(ref.watch(databaseProvider)));

final ledgerRepositoryProvider =
    Provider((ref) => LedgerRepository(ref.watch(databaseProvider)));

final financeExportServiceProvider = Provider((ref) => FinanceExportService(
      ref.watch(databaseProvider),
      ref.watch(ledgerRepositoryProvider),
    ));

final backupServiceProvider = Provider((ref) => BackupService(
      ref.watch(databaseProvider),
      ref.watch(pantryRepositoryProvider),
    ));

final sampleDataServiceProvider =
    Provider((ref) => SampleDataService(ref.watch(databaseProvider)));

final openFoodFactsConfigProvider = FutureProvider<OpenFoodFactsConfig>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonStr = prefs.getString('openFoodFactsConfig');
  if (jsonStr != null) {
    return OpenFoodFactsConfig.fromJson(jsonStr);
  }
  return OpenFoodFactsConfig.defaultConfig;
});

final openFoodFactsServiceProvider = Provider((ref) {
  final config = ref.watch(openFoodFactsConfigProvider);
  final client = http.Client();
  ref.onDispose(client.close);
  return MultiOpenFoodFactsService(
    ref.watch(databaseProvider),
    config.value ?? OpenFoodFactsConfig.defaultConfig,
    client: client,
  );
});

// ---- Tiny Plates (optional online recipes; off until the user adds a key) ----

final tinyPlatesKeyStoreProvider = Provider(
  (ref) => const TinyPlatesKeyStore(FlutterSecureStorage()),
);

/// The saved Tiny Plates API key, or null when online recipes are off.
class TinyPlatesApiKey extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => ref.watch(tinyPlatesKeyStoreProvider).read();

  Future<void> save(String apiKey) async {
    await ref.read(tinyPlatesKeyStoreProvider).write(apiKey);
    state = AsyncData(apiKey.trim());
  }

  Future<void> clear() async {
    await ref.read(tinyPlatesKeyStoreProvider).delete();
    state = const AsyncData(null);
  }
}

final tinyPlatesApiKeyProvider =
    AsyncNotifierProvider<TinyPlatesApiKey, String?>(TinyPlatesApiKey.new);

final tinyPlatesUsageProvider = FutureProvider<TinyPlatesUsage>(
  (ref) async => TinyPlatesUsage(await SharedPreferences.getInstance()),
);

/// Null until a key is saved, so nothing is sent without one.
final tinyPlatesServiceProvider = Provider<TinyPlatesService?>((ref) {
  final apiKey = ref.watch(tinyPlatesApiKeyProvider).value;
  final usage = ref.watch(tinyPlatesUsageProvider).value;
  if (apiKey == null || usage == null) return null;
  final service = TinyPlatesService(
    ref.watch(databaseProvider),
    apiKey,
    usage,
  );
  ref.onDispose(service.dispose);
  return service;
});

final tinyPlatesRepositoryProvider = Provider<TinyPlatesRepository?>((ref) {
  final service = ref.watch(tinyPlatesServiceProvider);
  if (service == null) return null;
  return TinyPlatesRepository(
    ref.watch(databaseProvider),
    ref.watch(pantryRepositoryProvider),
    ref.watch(recipeRepositoryProvider),
    service,
  );
});

final receiptOcrServiceProvider =
    Provider((ref) => ReceiptOcrService(ref.watch(databaseProvider)));

// ---- Reactive data -----------------------------------------------------------

final supermarketsProvider = StreamProvider<List<Supermarket>>(
  (ref) => ref.watch(databaseProvider).watchSupermarkets(),
);

final pantryEntriesProvider = StreamProvider<List<PantryEntry>>(
  (ref) => ref.watch(pantryRepositoryProvider).watchPantry(),
);

/// Aggregated pantry view grouped by product type (e.g., "Long-grain Rice" = sum of all brands).
final pantryByProductTypeProvider = StreamProvider<List<ProductTypeEntry>>(
  (ref) => ref.watch(pantryRepositoryProvider).watchPantryByProductType(),
);

/// Whether to group pantry by product type instead of individual items.
final pantryGroupByProductTypeProvider = StateProvider<bool>((ref) => false);

final itemProvider = StreamProvider.family<Item?, int>(
  (ref, id) => ref.watch(pantryRepositoryProvider).watchItem(id),
);

final itemBatchesProvider = StreamProvider.family<List<StockBatch>, int>(
  (ref, id) => ref.watch(pantryRepositoryProvider).watchBatches(id),
);

final itemStorePricesProvider = StreamProvider.family<List<StorePrice>, int>(
  (ref, id) => ref.watch(pantryRepositoryProvider).watchStorePrices(id),
);
final recipeMatchesProvider = StreamProvider<List<RecipeMatch>>(
  (ref) => ref.watch(recipeRepositoryProvider).watchCookableRecipes(),
);

final recipeMatchProvider = StreamProvider.family<RecipeMatch?, int>(
  (ref, id) => ref.watch(recipeRepositoryProvider).watchRecipe(id),
);

final archivedShoppingProvider = StreamProvider<List<ArchivedLine>>(
  (ref) => ref.watch(shoppingRepositoryProvider).watchArchived(),
);

final cartProvider = StreamProvider<CartComparison>(
  (ref) => ref
      .watch(shoppingRepositoryProvider)
      .watchCartComparison(),
);

/// First day of the month shown on the ledger screen.
class SelectedMonth extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void shift(int months) => state = DateTime(state.year, state.month + months);
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonth, DateTime>(SelectedMonth.new);

final monthlySpendingProvider = StreamProvider<MonthlySpending>((ref) {
  final month = ref.watch(selectedMonthProvider);
  return ref.watch(ledgerRepositoryProvider).watchMonth(month);
});

final hasUnexportedProvider = StreamProvider<bool>(
  (ref) => ref.watch(ledgerRepositoryProvider).watchHasUnexported(),
);

final recentLedgerProvider = StreamProvider<List<LedgerEntry>>(
  (ref) => ref.watch(ledgerRepositoryProvider).watchRecent(),
);
