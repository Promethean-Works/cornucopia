// Display and input helpers in lib/core/utils/format.dart.
//
// The daylight-saving cases only bite in a zone with DST: CI also runs this
// file with TZ=Europe/Lisbon (see .github/workflows/ci.yml).

import 'package:cornucopia/core/database/tables.dart';
import 'package:cornucopia/core/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatQty', () {
    test('grams switch to kg from 1000', () {
      expect(formatQty(250, BaseUnit.g), '250g');
      expect(formatQty(1000, BaseUnit.g), '1kg');
      expect(formatQty(1500, BaseUnit.g), '1.5kg');
      expect(formatQty(1250, BaseUnit.g), '1.25kg');
    });

    test('millilitres and pieces keep their unit', () {
      expect(formatQty(1000, BaseUnit.ml), '1000ml');
      expect(formatQty(330, BaseUnit.ml), '330ml');
      expect(formatQty(3, BaseUnit.pcs), '3 pcs');
      expect(formatQty(0.5, BaseUnit.pcs), '0.5 pcs');
    });

    test('floating-point noise is rounded away', () {
      expect(formatQty(0.1 + 0.2, BaseUnit.pcs), '0.3 pcs');
      expect(formatQty(749.999, BaseUnit.ml), '750ml');
      expect(formatQty(0, BaseUnit.g), '0g');
    });
  });

  test('formatEur shows two decimals', () {
    expect(formatEur(1.5), contains('1.50'));
    expect(formatEur(1.5), contains('€'));
    expect(formatEur(0), contains('0.00'));
  });

  test('formatUnitPrice converts to kg, L and pieces', () {
    expect(
      formatUnitPrice(0.00399, BaseUnit.g),
      allOf(contains('3.99'), endsWith('/kg')),
    );
    expect(
      formatUnitPrice(0.00125, BaseUnit.ml),
      allOf(contains('1.25'), endsWith('/L')),
    );
    expect(
      formatUnitPrice(0.3, BaseUnit.pcs),
      allOf(contains('0.30'), endsWith('/pc')),
    );
  });

  group('daysUntil', () {
    final now = DateTime(2026, 12, 6, 23, 30);

    test('counts calendar days, ignoring the time of day', () {
      expect(daysUntil(DateTime(2026, 12, 6, 0, 1), now), 0);
      expect(daysUntil(DateTime(2026, 12, 7, 0, 1), now), 1);
      expect(daysUntil(DateTime(2026, 12, 13), now), 7);
    });

    test('past dates are negative', () {
      expect(daysUntil(DateTime(2026, 12, 5, 23, 59), now), -1);
      expect(daysUntil(DateTime(2026, 11, 6), now), -30);
    });

    test('crosses month and year ends', () {
      expect(daysUntil(DateTime(2027, 1, 1), now), 26);
      expect(daysUntil(DateTime(2028, 3, 1), DateTime(2028, 2, 28)), 2);
    });

    test('a daylight-saving change does not lose or add a day', () {
      // Europe moves clocks forward on 29 March 2026 and back on 25 October:
      // those local days are 23 and 25 hours long.
      expect(daysUntil(DateTime(2026, 3, 30), DateTime(2026, 3, 28, 12)), 2);
      expect(daysUntil(DateTime(2026, 3, 29), DateTime(2026, 3, 28, 12)), 1);
      expect(daysUntil(DateTime(2026, 10, 26), DateTime(2026, 10, 24, 12)), 2);
      expect(daysUntil(DateTime(2026, 3, 28), DateTime(2026, 3, 30, 12)), -2);
    });
  });

  group('parseDecimal', () {
    test('accepts a comma or a dot', () {
      expect(parseDecimal('1,5'), 1.5);
      expect(parseDecimal(' 2.25 '), 2.25);
      expect(parseDecimal('3'), 3);
    });

    test('empty or garbled input is null', () {
      expect(parseDecimal(null), isNull);
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
      expect(parseDecimal('1.234,5'), isNull);
    });
  });
}
