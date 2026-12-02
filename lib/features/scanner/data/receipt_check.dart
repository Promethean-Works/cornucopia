import '../domain/receipt_models.dart';

enum CheckKind {
  /// The items add up to the printed total.
  verified,

  /// No total was read, so the items cannot be checked.
  unverified,

  /// The items contradict the printed total (or there are none).
  mismatch,
}

class ReceiptCheck {
  const ReceiptCheck(this.kind, this.message);
  final CheckKind kind;
  final String message;

  /// Checks a model-read receipt against its own printed total: a vision model
  /// that guesses prices produces items that do not add up.
  static ReceiptCheck evaluate(ParsedReceipt r) {
    if (r.lines.isEmpty) {
      return const ReceiptCheck(CheckKind.mismatch, 'No items were found.');
    }
    final total = r.total;
    if (total == null || total <= 0) {
      return const ReceiptCheck(
        CheckKind.unverified,
        'The receipt total could not be read, so the items are unchecked - '
        'please review them.',
      );
    }
    final sum = r.linesTotal;
    final tolerance = total * 0.015 > 0.5 ? total * 0.015 : 0.5;
    final tooBig = r.lines.any((l) => l.price > total * 1.01);
    if (tooBig || (sum - total).abs() > tolerance) {
      return ReceiptCheck(
        CheckKind.mismatch,
        'The items added up to ${sum.toStringAsFixed(2)} but the receipt '
        'total is ${total.toStringAsFixed(2)}.',
      );
    }
    return const ReceiptCheck(CheckKind.verified, '');
  }
}

/// How far the items on screen are from the total printed on the receipt.
class TotalDifference {
  const TotalDifference(this.itemsSum, this.printed);

  final double itemsSum;
  final double printed;

  /// Printed minus items: positive means money the items do not account for.
  double get delta => printed - itemsSum;

  /// Rounding on a long receipt can leave a few cents.
  bool get matches => delta.abs() <= 0.05;

  /// Large enough that rows are likely missing or wrong, not just rounded.
  bool get large => delta.abs() > printed * 0.05;

  String get message {
    final eur = (double v) => v.toStringAsFixed(2);
    final gap = eur(delta.abs());
    return delta > 0
        ? 'Items add up to ${eur(itemsSum)} but the receipt says '
              '${eur(printed)}: $gap is not accounted for. A row may be '
              'missing or a price misread - check the rows below.'
        : 'Items add up to ${eur(itemsSum)}, which is $gap more than the '
              'receipt total of ${eur(printed)}. A row may be duplicated or a '
              'price misread - check the rows below.';
  }

  /// Null when the receipt printed no total to compare with.
  static TotalDifference? of(double itemsSum, double? printed) =>
      printed == null || printed <= 0
      ? null
      : TotalDifference(itemsSum, printed);
}
