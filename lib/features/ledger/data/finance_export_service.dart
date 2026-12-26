import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/format.dart';
import 'ledger_repository.dart';

/// Builds and shares the `v1` Personal Finance JSON ledger payload.
class FinanceExportService {
  FinanceExportService(this._db, this._ledger);
  final AppDatabase _db;
  final LedgerRepository _ledger;

  /// Payload for [logs] (all pending purchases when null).
  Future<Map<String, dynamic>> buildPayload({
    List<PurchaseLog>? logs,
    DateTime? now,
  }) async {
    final selected =
        logs ??
        await (_db.select(_db.purchaseLogs)
              ..where((l) => l.financeExported.equals(false))
              ..orderBy([(l) => OrderingTerm.asc(l.purchasedAt)]))
            .get();
    final transactions = <Map<String, dynamic>>[];
    for (final log in selected) {
      final splits = await _ledger.splitsFor(log);
      transactions.add({
        'external_id': 'cornucopia_${log.id}',
        'merchant_name': log.storeName,
        'occurred_at': log.purchasedAt.toUtc().toIso8601String(),
        'currency': log.currency,
        'total_amount': roundToCents(log.totalAmount),
        'category_splits': [
          for (final e in splits.entries)
            {'finance_category': e.key.value, 'amount': e.value},
        ],
      });
    }
    return {
      'schema_version': '1.0',
      'source_app': 'cornucopia',
      'exported_at': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'transactions': transactions,
    };
  }

  Future<int> pendingCount() async {
    final n = _db.purchaseLogs.id.count();
    final row =
        await (_db.selectOnly(_db.purchaseLogs)
              ..addColumns([n])
              ..where(_db.purchaseLogs.financeExported.equals(false)))
            .getSingle();
    return row.read(n) ?? 0;
  }

  /// Shares the pending purchases as a JSON file; marks them exported unless the
  /// user dismissed the share sheet. Returns how many were exported.
  Future<int> exportPending() async {
    final pending = await (_db.select(
      _db.purchaseLogs,
    )..where((l) => l.financeExported.equals(false))).get();
    if (pending.isEmpty) return 0;
    final payload = await buildPayload(logs: pending);
    final file = await _writeTemp(
      'cornucopia_finance_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.json',
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Cornucopia finance export',
      ),
    );
    if (result.status == ShareResultStatus.dismissed) return 0;
    await _ledger.markExported(pending.map((l) => l.id));
    return pending.length;
  }

  static Future<File> _writeTemp(String name, String contents) async {
    final dir = await getTemporaryDirectory();
    return File(p.join(dir.path, name)).writeAsString(contents);
  }
}
