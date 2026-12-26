import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../pantry/presentation/item_form_sheet.dart' show formatQtyNumber;
import '../../shopping/domain/shopping_models.dart';
import '../data/receipt_check.dart';
import '../domain/receipt_models.dart';

/// Editable state for one OCR line.
class _ReviewLine {
  _ReviewLine({
    required this.parsed,
    required this.item,
    required this.newName,
    required this.category,
    required this.unit,
    required this.qty,
    required this.price,
  });

  final ParsedLine parsed;
  Item? item; // null => create a new item called [newName]
  String newName;
  FinanceCategory category;
  BaseUnit unit;
  double qty;
  double price;
  bool include = true;

  String get displayName => item?.name ?? newName;

  /// Quantity as the receipt counts it: units, or kilograms when weighed.
  String get receiptQtyText => parsed.weighed
      ? '${formatQtyNumber(parsed.receiptQty)} kg'
      : '${parsed.count}';

  /// Unit price, rebuilt from the total when the price was edited.
  double get unitPrice => (price - parsed.price).abs() < 0.005
      ? parsed.displayUnitPrice
      : (parsed.receiptQty > 0 ? price / parsed.receiptQty : price);

  /// What lands in the pantry, when that is not simply the receipt quantity.
  String? get pantryNote {
    final pantry = formatQty(qty, unit);
    final onReceipt = parsed.weighed ? receiptQtyText : '${parsed.count}';
    return pantry == onReceipt ? null : 'Adds $pantry to the pantry';
  }

  bool get isNew => item == null;
}

class ReceiptReviewScreen extends ConsumerStatefulWidget {
  const ReceiptReviewScreen({super.key, required this.receipt});
  final ParsedReceipt receipt;

  @override
  ConsumerState<ReceiptReviewScreen> createState() =>
      _ReceiptReviewScreenState();
}

class _ReceiptReviewScreenState extends ConsumerState<ReceiptReviewScreen> {
  late final TextEditingController _store = TextEditingController(
    text:
        widget.receipt.storeText ??
        widget.receipt.supermarket?.displayName ??
        '',
  );
  late DateTime _date = widget.receipt.date ?? DateTime.now();
  List<_ReviewLine>? _lines;
  List<Item> _items = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await ref.read(pantryRepositoryProvider).allItems();
    final byId = {for (final i in items) i.id: i};
    final lines = <_ReviewLine>[];
    for (final p in widget.receipt.lines) {
      final item = byId[p.matchedItemId];
      final BaseUnit unit = item?.baseUnit ?? p.packUnit ?? BaseUnit.pcs;
      double qty;
      if (p.totalQty != null && p.packUnit == unit) {
        qty = p.totalQty!;
      } else if (unit == BaseUnit.pcs) {
        qty = p.count.toDouble();
      } else {
        qty = item?.defaultRestockQty ?? 1;
      }
      lines.add(
        _ReviewLine(
          parsed: p,
          item: item,
          newName: _titleCase(p.description),
          category: item?.financeCategory ?? FinanceCategory.groceriesFood,
          unit: unit,
          qty: qty,
          price: p.price,
        ),
      );
    }
    if (mounted) {
      setState(() {
        _items = items;
        _lines = lines;
      });
    }
  }

  static String _titleCase(String s) => s
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');

  double get _sum =>
      _lines!.where((l) => l.include).fold<double>(0, (s, l) => s + l.price);

  /// Prefer the printed total when every line is kept (it also covers lines OCR
  /// missed); otherwise the sum of the kept lines.
  double get _total {
    final printed = widget.receipt.total;
    final all = _lines!.every((l) => l.include);
    return all && printed != null && printed >= _sum - 0.005 ? printed : _sum;
  }

  Future<void> _confirm() async {
    final included = _lines!.where((l) => l.include).toList();
    if (included.isEmpty) {
      showSnack(context, 'Select at least one line to add.');
      return;
    }
    setState(() => _saving = true);
    try {
      final pantry = ref.read(pantryRepositoryProvider);
      final ocr = ref.read(receiptOcrServiceProvider);
      final checkoutLines = <CheckoutLine>[];
      for (final l in included) {
        var id = l.item?.id;
        if (id == null) {
          id =
              (await pantry.findByName(l.newName))?.id ??
              await pantry.addItem(
                name: l.newName,
                pantrySection:
                    l.category == FinanceCategory.householdCleaning ||
                        l.category == FinanceCategory.personalCare ||
                        l.category == FinanceCategory.petSupplies
                    ? 'Household'
                    : 'Pantry',
                financeCategory: l.category,
                baseUnit: l.unit,
              );
        } else if (l.item!.financeCategory != l.category) {
          await pantry.updateItem(
            l.item!.copyWith(financeCategory: l.category),
          );
        }
        await ocr.learnAlias(l.parsed.description, id);
        checkoutLines.add(
          CheckoutLine(itemId: id, qty: l.qty, pricePaid: l.price),
        );
      }
      final name = _store.text.trim().isEmpty
          ? 'Unknown store'
          : _store.text.trim();
      await ref
          .read(shoppingRepositoryProvider)
          .logPurchase(
            storeName: name,
            supermarketId: widget.receipt.supermarket?.id,
            purchasedAt: DateTime(_date.year, _date.month, _date.day, 12),
            totalOverride: _total,
            lines: checkoutLines,
          );
      if (!mounted) return;
      context.go('/pantry');
      showSnack(
        context,
        'Added ${included.length} item${included.length == 1 ? '' : 's'} to your pantry.',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Could not save receipt: $e');
      }
    }
  }

  Future<void> _edit(_ReviewLine line) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LineEditor(line: line, items: _items),
    );
    if (changed == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Review Scanned Receipt'),
      ),
      bottomNavigationBar: lines == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Confirm & Add to Pantry'),
                  onPressed: _saving ? null : _confirm,
                ),
              ),
            ),
      body: lines == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: const Color(0xFFF1EFE8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Store Summary',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextField(
                                    controller: _store,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Store name',
                                      isDense: true,
                                      filled: false,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 32),
                                    ),
                                    icon: const Icon(
                                      Icons.event_outlined,
                                      size: 18,
                                    ),
                                    label: Text(formatDate(_date)),
                                    onPressed: () async {
                                      final d = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            _date.isAfter(DateTime.now())
                                            ? DateTime.now()
                                            : _date,
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime.now(),
                                      );
                                      if (d != null) setState(() => _date = d);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Total: ${formatEur(_total)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const StatusPill(
                                  'Finance Sync Ready',
                                  icon: Icons.sync,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.receipt.notice != null) ...[
                  const SizedBox(height: 12),
                  _Banner(
                    icon: Icons.info_outline,
                    color: CornucopiaColors.gold,
                    text: widget.receipt.notice!,
                  ),
                ],
                if (TotalDifference.of(_sum, widget.receipt.total)
                    case final diff?) ...[
                  const SizedBox(height: 12),
                  diff.matches
                      ? _Banner(
                          icon: Icons.check_circle_outline,
                          color: CornucopiaColors.sage,
                          text:
                              'Items match the receipt total '
                              '(${formatEur(diff.printed)}).',
                        )
                      : _Banner(
                          icon: Icons.warning_amber_rounded,
                          color: diff.large
                              ? CornucopiaColors.terracotta
                              : CornucopiaColors.gold,
                          text: diff.message,
                        ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Extracted Line Items',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: CornucopiaColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                for (final line in lines)
                  _LineTile(
                    line: line,
                    onEdit: () => _edit(line),
                    onToggle: (v) => setState(() => line.include = v),
                  ),
              ],
            ),
    );
  }
}

/// Quantity, unit price and total of one line, each labelled.
class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.line});
  final _ReviewLine line;

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(
      fontSize: 11,
      letterSpacing: 0.6,
      color: CornucopiaColors.mutedInk,
    );
    const value = TextStyle(fontSize: 16);
    Widget cell(
      String title,
      String text, {
      bool end = false,
      bool bold = false,
    }) => Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: label),
        const SizedBox(height: 2),
        Text(
          text,
          style: bold ? value.copyWith(fontWeight: FontWeight.w700) : value,
        ),
      ],
    );
    return Row(
      children: [
        Expanded(flex: 3, child: cell('Qty', line.receiptQtyText)),
        Expanded(
          flex: 4,
          child: cell(
            line.parsed.weighed ? 'Price / kg' : 'Unit price',
            formatEur(line.unitPrice),
          ),
        ),
        Expanded(
          flex: 3,
          child: cell('Total', formatEur(line.price), end: true, bold: true),
        ),
      ],
    );
  }
}

/// A tinted message box above the line items.
class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
      ],
    ),
  );
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.line,
    required this.onEdit,
    required this.onToggle,
  });
  final _ReviewLine line;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final lowConfidence = !line.isNew && line.parsed.matchScore < 0.7;
    return Column(
      children: [
        InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  tooltip: line.include ? 'Included' : 'Skipped',
                  icon: Icon(
                    line.include ? Icons.check_circle : Icons.circle_outlined,
                    color: line.include
                        ? CornucopiaColors.sage
                        : CornucopiaColors.mutedInk,
                    size: 32,
                  ),
                  onPressed: () => onToggle(!line.include),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Opacity(
                    opacity: line.include ? 1 : 0.5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.parsed.rawText.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            color: CornucopiaColors.mutedInk,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          line.displayName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _AmountRow(line: line),
                        if (line.pantryNote != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            line.pantryNote!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: CornucopiaColors.mutedInk,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            StatusPill(
                              line.category.label,
                              icon: categoryIcon(line.category),
                            ),
                            if (line.isNew)
                              const StatusPill('New item', tone: PillTone.gold),
                            if (lowConfidence)
                              const StatusPill(
                                'Check match',
                                tone: PillTone.terracotta,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}

class _LineEditor extends StatefulWidget {
  const _LineEditor({required this.line, required this.items});
  final _ReviewLine line;
  final List<Item> items;

  @override
  State<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends State<_LineEditor> {
  static const _newItem = -1;
  late int _choice = widget.line.item?.id ?? _newItem;
  late final _name = TextEditingController(text: widget.line.newName);
  late final _qty = TextEditingController(
    text: formatQtyNumber(widget.line.qty),
  );
  late final _price = TextEditingController(
    text: widget.line.price.toStringAsFixed(2),
  );
  late FinanceCategory _category = widget.line.category;
  late BaseUnit _unit = widget.line.unit;
  String? _qtyError;
  String? _priceError;
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  Item? get _selected => widget.items.where((i) => i.id == _choice).firstOrNull;

  void _apply() {
    final qty = parseDecimal(_qty.text);
    final price = parseDecimal(_price.text);
    final sel = _selected;
    setState(() {
      _qtyError = qty == null || qty <= 0 ? 'Enter a number' : null;
      _priceError = price == null || price < 0 ? 'Enter a price' : null;
      _nameError = sel == null && _name.text.trim().isEmpty ? 'Required' : null;
    });
    if (_qtyError != null || _priceError != null || _nameError != null) return;
    final l = widget.line;
    if (sel != null) {
      l.item = sel;
      l.unit = sel.baseUnit;
    } else {
      l.item = null;
      l.newName = _name.text.trim();
      l.unit = _unit;
    }
    l.category = _category;
    l.qty = qty!;
    l.price = price!;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final sel = _selected;
    final unit = sel?.baseUnit ?? _unit;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.line.parsed.rawText,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: CornucopiaColors.mutedInk,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _choice,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Pantry item'),
              items: [
                const DropdownMenuItem(
                  value: _newItem,
                  child: Text('➕ New item…'),
                ),
                for (final i in widget.items)
                  DropdownMenuItem(value: i.id, child: Text(i.name)),
              ],
              onChanged: (v) => setState(() {
                _choice = v ?? _newItem;
                final s = _selected;
                if (s != null) _category = s.financeCategory;
              }),
            ),
            if (sel == null) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'New item name',
                  errorText: _nameError,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<BaseUnit>(
                segments: const [
                  ButtonSegment(value: BaseUnit.g, label: Text('grams')),
                  ButtonSegment(value: BaseUnit.ml, label: Text('ml')),
                  ButtonSegment(value: BaseUnit.pcs, label: Text('pieces')),
                ],
                selected: {_unit},
                onSelectionChanged: (s) => setState(() => _unit = s.first),
              ),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<FinanceCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Finance category'),
              items: [
                for (final c in FinanceCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qty,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Quantity (${unit.label})',
                      errorText: _qtyError,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Price',
                      prefixText: '€ ',
                      errorText: _priceError,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _apply,
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
