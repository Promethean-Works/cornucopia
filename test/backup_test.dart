// Database backup validation and restore.

import 'dart:io';

import 'package:cornucopia/core/database/app_database.dart';
import 'package:cornucopia/features/pantry/data/pantry_repository.dart';
import 'package:cornucopia/features/settings/data/backup_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('cornucopia_backup'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// Writes a real backup of [db] (as the app does) and returns its path.
  Future<String> backupOf(AppDatabase db, String name) async {
    final path = '${dir.path}/$name';
    await db.customStatement('VACUUM INTO ?', [path]);
    return path;
  }

  Matcher refusedWith(String text) => throwsA(
    isA<FormatException>().having((e) => e.message, 'message', contains(text)),
  );

  group('validateBackupFile', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('accepts a backup made by this version', () async {
      final path = await backupOf(db, 'ok.sqlite');
      expect(
        () => BackupService.validateBackupFile(
          path,
          appSchemaVersion: db.schemaVersion,
        ),
        returnsNormally,
      );
    });

    test('accepts a backup from an older version (migrated on open)', () async {
      final path = await backupOf(db, 'old.sqlite');
      sqlite.sqlite3.open(path)
        ..userVersion = db.schemaVersion - 1
        ..close();
      expect(
        () => BackupService.validateBackupFile(
          path,
          appSchemaVersion: db.schemaVersion,
        ),
        returnsNormally,
      );
    });

    test('refuses a backup from a newer version', () async {
      final path = await backupOf(db, 'new.sqlite');
      sqlite.sqlite3.open(path)
        ..userVersion = db.schemaVersion + 1
        ..close();
      expect(
        () => BackupService.validateBackupFile(
          path,
          appSchemaVersion: db.schemaVersion,
        ),
        refusedWith('newer version'),
      );
    });

    test('a newer backup with renamed tables still says "newer"', () {
      final path = '${dir.path}/future.sqlite';
      sqlite.sqlite3.open(path)
        ..execute('CREATE TABLE products (id INTEGER PRIMARY KEY)')
        ..userVersion = db.schemaVersion + 1
        ..close();
      expect(
        () => BackupService.validateBackupFile(
          path,
          appSchemaVersion: db.schemaVersion,
        ),
        refusedWith('newer version'),
      );
    });

    test('refuses a file with the tables but no schema version', () async {
      final path = await backupOf(db, 'handmade.sqlite');
      sqlite.sqlite3.open(path)
        ..userVersion = 0
        ..close();
      expect(
        () => BackupService.validateBackupFile(
          path,
          appSchemaVersion: db.schemaVersion,
        ),
        refusedWith('not a Cornucopia backup'),
      );
    });

    test('refuses an SQLite file without the Cornucopia tables', () {
      final path = '${dir.path}/other.sqlite';
      sqlite.sqlite3.open(path)
        ..execute('CREATE TABLE notes (id INTEGER PRIMARY KEY)')
        ..close();
      expect(
        () => BackupService.validateBackupFile(path, appSchemaVersion: 3),
        refusedWith('not a Cornucopia backup'),
      );
    });

    test('refuses a file that is not SQLite', () {
      final path = '${dir.path}/photo.jpg';
      File(path).writeAsStringSync('definitely not a database' * 100);
      expect(
        () => BackupService.validateBackupFile(path, appSchemaVersion: 3),
        refusedWith('not a valid SQLite database'),
      );
    });
  });

  test('replaceDatabaseFile swaps in the backup and drops WAL files', () async {
    final source = AppDatabase(NativeDatabase.memory());
    await PantryRepository(source).addItem(
      name: 'Rice',
      pantrySection: 'Pantry',
      financeCategory: FinanceCategory.groceriesFood,
      baseUnit: BaseUnit.g,
    );
    final backup = await backupOf(source, 'backup.sqlite');
    await source.close();

    final target = '${dir.path}/cornucopia.sqlite';
    final current = AppDatabase(NativeDatabase(File(target)));
    await PantryRepository(current).addItem(
      name: 'Beans',
      pantrySection: 'Pantry',
      financeCategory: FinanceCategory.groceriesFood,
      baseUnit: BaseUnit.g,
    );
    await current.close();
    // Stale write-ahead-log files would be replayed over the restored copy.
    File('$target-wal').writeAsStringSync('stale');
    File('$target-shm').writeAsStringSync('stale');

    await BackupService.replaceDatabaseFile(backup, target: target);

    expect(File('$target-wal').existsSync(), isFalse);
    expect(File('$target-shm').existsSync(), isFalse);
    final restored = AppDatabase(NativeDatabase(File(target)));
    addTearDown(restored.close);
    expect((await restored.select(restored.items).get()).map((i) => i.name), [
      'Rice',
    ]);
  });
}
