import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../../core/database/app_database.dart';
import '../../pantry/data/pantry_repository.dart';

class ImportResult {
  const ImportResult({required this.imported, required this.skipped});
  final int imported;
  final int skipped;
}

/// SQLite backups and community price-pack import/export (all serverless).
class BackupService {
  BackupService(this._db, this._pantry);
  final AppDatabase _db;
  final PantryRepository _pantry;

  static final _stamp = DateFormat('yyyyMMdd_HHmm');

  // ---- SQLite backup ---------------------------------------------------------

  Future<void> exportDatabase() async {
    final dir = await getTemporaryDirectory();
    final path = p.join(
      dir.path,
      'cornucopia_backup_${_stamp.format(DateTime.now())}.sqlite',
    );
    final f = File(path);
    if (await f.exists()) await f.delete();
    // VACUUM INTO writes a consistent, WAL-free copy of the live database.
    await _db.customStatement('VACUUM INTO ?', [path]);
    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }

  /// Lets the user pick a backup file, validates it, and returns its path
  /// (or null when cancelled). Throws [FormatException] for invalid files.
  Future<String?> pickBackupFile() async {
    final picked = await FilePicker.pickFile();
    final path = picked?.path;
    if (path == null) return null;
    validateBackupFile(path, appSchemaVersion: _db.schemaVersion);
    return path;
  }

  /// Throws [FormatException] unless [path] is a Cornucopia backup this app can
  /// open. Older backups are fine (they are migrated when opened); a backup
  /// from a newer app version is refused, because there is no downgrade path
  /// and opening it would leave a schema the app does not understand.
  static void validateBackupFile(String path, {required int appSchemaVersion}) {
    final sqlite.Database db;
    try {
      db = sqlite.sqlite3.open(path, mode: sqlite.OpenMode.readOnly);
    } on sqlite.SqliteException {
      throw const FormatException('This file is not a valid SQLite database.');
    }
    try {
      // Checked first: a newer schema may have renamed the tables below.
      if (db.userVersion > appSchemaVersion) {
        throw const FormatException(
          'This backup was made by a newer version of Cornucopia. '
          'Update the app, then restore it.',
        );
      }
      final tables = db
          .select("SELECT name FROM sqlite_master WHERE type='table'")
          .map((r) => r['name'] as String)
          .toSet();
      const required = {
        'items',
        'stock_batches',
        'purchase_logs',
        'supermarkets',
      };
      // Drift stamps user_version on every database it creates; without it the
      // app would treat the file as a fresh install and fail to open it.
      if (!tables.containsAll(required) || db.userVersion == 0) {
        throw const FormatException('This file is not a Cornucopia backup.');
      }
    } on sqlite.SqliteException {
      throw const FormatException('This file is not a valid SQLite database.');
    } finally {
      db.close();
    }
  }

  /// Replaces the on-device database file (or [target], in tests) with
  /// [backupPath]. The caller must close the open [AppDatabase] first and
  /// reopen it afterwards.
  static Future<void> replaceDatabaseFile(
    String backupPath, {
    String? target,
  }) async {
    target ??= await AppDatabase.defaultPath();
    // Copy beside the database first, so a failed copy leaves it untouched.
    final copy = await File(backupPath).copy('$target.restore');
    for (final suffix in ['-wal', '-shm']) {
      final side = File('$target$suffix');
      if (await side.exists()) await side.delete();
    }
    await copy.rename(target);
  }

  // ---- Price packs ------------------------------------------------------------

  Future<int> exportPricePack() async {
    final stores = {for (final s in await _db.allSupermarkets()) s.id: s};
    final items = {for (final i in await _pantry.allItems()) i.id: i};
    final obs = await (_db.select(
      _db.priceObservations,
    )..orderBy([(o) => OrderingTerm.asc(o.observedAt)])).get();
    final entries = <Map<String, dynamic>>[
      for (final o in obs)
        if (stores[o.supermarketId] != null &&
            (o.itemId == null || items[o.itemId] != null))
          {
            'barcode': o.barcode ?? items[o.itemId]?.barcode,
            'item_name': items[o.itemId]?.name,
            'supermarket': stores[o.supermarketId]!.slug,
            'pack_qty': o.packQty,
            'base_unit': o.baseUnit.label,
            'price_paid': o.pricePaid,
            'unit_price': o.unitPrice,
            'is_promo': o.isPromo,
            'observed_at': o.observedAt.toUtc().toIso8601String(),
          },
    ];
    final payload = {
      'schema_version': '1.0',
      'type': 'cornucopia_price_pack',
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'observations': entries,
    };
    final dir = await getTemporaryDirectory();
    final file = File(
      p.join(
        dir.path,
        'cornucopia_prices_${_stamp.format(DateTime.now())}.json',
      ),
    );
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    return entries.length;
  }

  /// Picks and imports a price pack. Returns null when cancelled.
  Future<ImportResult?> importPricePack() async {
    final picked = await FilePicker.pickFile();
    final path = picked?.path;
    if (path == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(await File(path).readAsString());
    } catch (_) {
      throw const FormatException('This file is not valid JSON.');
    }
    if (decoded is! Map ||
        decoded['type'] != 'cornucopia_price_pack' ||
        decoded['observations'] is! List) {
      throw const FormatException('This file is not a Cornucopia price pack.');
    }
    return importPricePackJson(decoded.cast<String, dynamic>());
  }

  Future<ImportResult> importPricePackJson(Map<String, dynamic> pack) async {
    final stores = {for (final s in await _db.allSupermarkets()) s.slug: s};
    var imported = 0, skipped = 0;
    await _db.transaction(() async {
      for (final raw in pack['observations'] as List) {
        if (raw is! Map) {
          skipped++;
          continue;
        }
        final store = stores[raw['supermarket']];
        final packQty = (raw['pack_qty'] as num?)?.toDouble();
        final price = (raw['price_paid'] as num?)?.toDouble();
        final observedAt = DateTime.tryParse('${raw['observed_at']}');
        if (store == null ||
            packQty == null ||
            packQty <= 0 ||
            price == null ||
            observedAt == null) {
          skipped++;
          continue;
        }
        final unit = const BaseUnitConverter().fromSql('${raw['base_unit']}');
        final barcode = raw['barcode'] as String?;
        final name = (raw['item_name'] as String?)?.trim();

        Item? item;
        if (barcode != null && barcode.isNotEmpty) {
          item = await _pantry.findByBarcode(barcode);
        }
        if (item == null && name != null && name.isNotEmpty) {
          item = await _pantry.findByName(name);
        }
        if (item == null) {
          if (name == null || name.isEmpty) {
            skipped++;
            continue;
          }
          final id = await _pantry.addItem(
            name: name,
            pantrySection: 'Pantry',
            financeCategory: FinanceCategory.groceriesFood,
            baseUnit: unit,
            barcode: barcode,
          );
          item = await (_db.select(
            _db.items,
          )..where((i) => i.id.equals(id))).getSingle();
        }

        final duplicate =
            await (_db.select(_db.priceObservations)..where(
                  (o) =>
                      o.itemId.equals(item!.id) &
                      o.supermarketId.equals(store.id) &
                      o.observedAt.equals(observedAt) &
                      o.pricePaid.equals(price),
                ))
                .getSingleOrNull();
        if (duplicate != null) {
          skipped++;
          continue;
        }
        await _db.recordPriceObservation(
          itemId: item.id,
          supermarketId: store.id,
          packQty: packQty,
          baseUnit: unit,
          pricePaid: price,
          barcode: barcode,
          isPromo: raw['is_promo'] == true,
          observedAt: observedAt,
        );
        imported++;
      }
    });
    return ImportResult(imported: imported, skipped: skipped);
  }
}
