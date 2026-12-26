import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class MonthlySpending {
  const MonthlySpending({required this.total, required this.byCategory});
  final double total;

  /// Only categories with spend > 0, largest first.
  final Map<FinanceCategory, double> byCategory;

  /// Spend on essentials (needs) vs. luxuries (wants).
  double get essentialTotal => byCategory.entries
      .where((e) => e.key.essential)
      .fold(0.0, (a, e) => a + e.value);
  double get luxuryTotal => byCategory.entries
      .where((e) => !e.key.essential)
      .fold(0.0, (a, e) => a + e.value);
}

class LedgerEntry {
  const LedgerEntry({required this.log, required this.splits});
  final PurchaseLog log;
  final Map<FinanceCategory, double> splits;
}

class LedgerRepository {
  LedgerRepository(this._db);
  final AppDatabase _db;

  Stream<MonthlySpending> watchMonth(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return _db.watchComputed(
      {_db.purchaseLogs, _db.stockBatches, _db.items},
      () async {
        final logs =
            await (_db.select(_db.purchaseLogs)..where(
                  (l) =>
                      l.purchasedAt.isBiggerOrEqualValue(start) &
                      l.purchasedAt.isSmallerThanValue(end),
                ))
                .get();
        final byCategory = <FinanceCategory, double>{};
        var total = 0.0;
        for (final log in logs) {
          total += log.totalAmount;
          (await splitsFor(log)).forEach((c, v) {
            byCategory[c] = (byCategory[c] ?? 0) + v;
          });
        }
        final sorted = byCategory.entries.where((e) => e.value > 0.004).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        return MonthlySpending(
          total: total,
          byCategory: {for (final e in sorted) e.key: e.value},
        );
      },
    );
  }

  Stream<List<LedgerEntry>> watchRecent({int limit = 20}) => _db.watchComputed(
    {_db.purchaseLogs, _db.stockBatches, _db.items},
    () async {
      final logs =
          await (_db.select(_db.purchaseLogs)
                ..orderBy([
                  (l) => OrderingTerm.desc(l.purchasedAt),
                  (l) => OrderingTerm.desc(l.id),
                ])
                ..limit(limit))
              .get();
      return [
        for (final l in logs) LedgerEntry(log: l, splits: await splitsFor(l)),
      ];
    },
  );

  /// Splits a purchase's total across finance categories using the item
  /// categories of its stock batches. Splits are scaled so they always add up
  /// to `totalAmount` (receipt totals can differ from the sum of lines) and are
  /// rounded to cents with the rounding residue absorbed by the largest split.
  Future<Map<FinanceCategory, double>> splitsFor(PurchaseLog log) async {
    final rows = await (_db.select(_db.stockBatches).join([
      innerJoin(_db.items, _db.items.id.equalsExp(_db.stockBatches.itemId)),
    ])..where(_db.stockBatches.purchaseLogId.equals(log.id))).get();

    final raw = <FinanceCategory, double>{};
    for (final r in rows) {
      final cat = r.readTable(_db.items).financeCategory;
      raw[cat] = (raw[cat] ?? 0) + r.readTable(_db.stockBatches).pricePaid;
    }
    return splitAmount(log.totalAmount, raw);
  }

  static Map<FinanceCategory, double> splitAmount(
    double total,
    Map<FinanceCategory, double> raw,
  ) {
    final sum = raw.values.fold<double>(0, (s, v) => s + v);
    if (raw.isEmpty || sum <= 0) {
      return {FinanceCategory.groceriesFood: _round(total)};
    }
    final out = <FinanceCategory, double>{
      for (final e in raw.entries) e.key: _round(e.value / sum * total),
    };
    final residue = _round(total - out.values.fold<double>(0, (s, v) => s + v));
    if (residue != 0) {
      final largest = out.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
      out[largest] = _round(out[largest]! + residue);
    }
    return out;
  }

  static double _round(double v) => (v * 100).roundToDouble() / 100;

  /// Whether any purchase, however old, still has to be exported.
  Stream<bool> watchHasUnexported() =>
      (_db.select(_db.purchaseLogs)
            ..where((l) => l.financeExported.equals(false))
            ..limit(1))
          .watch()
          .map((rows) => rows.isNotEmpty);

  Future<void> markExported(Iterable<int> ids) =>
      (_db.update(_db.purchaseLogs)..where((l) => l.id.isIn(ids))).write(
        const PurchaseLogsCompanion(financeExported: Value(true)),
      );
}
