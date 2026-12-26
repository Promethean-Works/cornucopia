import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';

/// Values used to pre-fill the form (e.g. from an Open Food Facts lookup).
class ItemFormPrefill {
  const ItemFormPrefill({
    this.name,
    this.barcode,
    this.section,
    this.category,
    this.unit,
    this.packQty,
  });
  final String? name;
  final String? barcode;
  final String? section;
  final FinanceCategory? category;
  final BaseUnit? unit;
  final double? packQty;
}

/// Bottom sheet to add a pantry item, optionally with an initial stock batch.
/// Resolves to the new item id, or null if dismissed.
Future<int?> showItemFormSheet(
  BuildContext context, {
  ItemFormPrefill? prefill,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  builder: (_) => ItemFormSheet(prefill: prefill),
);

class ItemFormSheet extends ConsumerStatefulWidget {
  const ItemFormSheet({super.key, this.prefill});
  final ItemFormPrefill? prefill;

  @override
  ConsumerState<ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends ConsumerState<ItemFormSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.prefill?.name);
  late final _qty = TextEditingController(
    text: widget.prefill?.packQty == null
        ? ''
        : formatQtyNumber(widget.prefill!.packQty!),
  );
  final _price = TextEditingController();
  final _min = TextEditingController(text: '0');
  final _restock = TextEditingController(text: '1');
  final _productType = TextEditingController();

  late String _section = widget.prefill?.section ?? 'Pantry';
  late FinanceCategory _category =
      widget.prefill?.category ?? FinanceCategory.groceriesFood;
  late BaseUnit _unit = widget.prefill?.unit ?? BaseUnit.g;
  bool _autoRestock = false;
  DateTime? _expires;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _qty, _price, _min, _restock, _productType]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _positive(String? v, {bool required = true}) {
    if ((v ?? '').trim().isEmpty) return required ? 'Required' : null;
    final n = parseDecimal(v);
    return n == null || n < 0 ? 'Invalid number' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(pantryRepositoryProvider);
    try {
      if (await repo.findByName(_name.text) != null) {
        if (mounted) {
          showSnack(context, 'An item with this name already exists.');
        }
        return;
      }
      final id = await repo.addItemWithProductType(
        name: _name.text,
        barcode: widget.prefill?.barcode,
        pantrySection: _section,
        financeCategory: _category,
        baseUnit: _unit,
        minStockQty: parseDecimal(_min.text) ?? 0,
        autoRestock: _autoRestock,
        defaultRestockQty: parseDecimal(_restock.text) ?? 1,
        productTypeName: _productType.text.trim().isEmpty ? null : _productType.text.trim(),
      );
      final qty = parseDecimal(_qty.text) ?? 0;
      if (qty > 0) {
        await repo.addStockBatch(
          itemId: id,
          qty: qty,
          pricePaid: parseDecimal(_price.text) ?? 0,
          expiresAt: _expires,
        );
      }
      await repo.syncAutoRestock(id);
      if (mounted) Navigator.pop(context, id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add item', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _productType,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Product type (optional)',
                  hintText: 'e.g., Long-grain Rice, Whole Milk',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _section,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Section'),
                      items: [
                        for (final s in pantrySections)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (v) => setState(() => _section = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<FinanceCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final c in FinanceCategory.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<BaseUnit>(
                segments: const [
                  ButtonSegment(value: BaseUnit.g, label: Text('grams')),
                  ButtonSegment(value: BaseUnit.ml, label: Text('ml')),
                  ButtonSegment(value: BaseUnit.pcs, label: Text('pieces')),
                ],
                selected: {_unit},
                onSelectionChanged: (s) => setState(() => _unit = s.first),
              ),
              const SizedBox(height: 20),
              Text(
                'Initial stock (optional)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qty,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Quantity (${_unit.label})',
                      ),
                      validator: (v) => _positive(v, required: false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price paid',
                        prefixText: '€ ',
                      ),
                      validator: (v) => _positive(v, required: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(
                  _expires == null
                      ? 'No expiry date'
                      : 'Expires ${formatDate(_expires!)}',
                ),
                trailing: _expires == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _expires = null),
                      ),
                onTap: () async {
                  final d = await pickFutureDate(context, initial: _expires);
                  if (d != null) setState(() => _expires = d);
                },
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Auto-restock when low'),
                subtitle: const Text(
                  'Adds to the shopping list below the minimum',
                ),
                value: _autoRestock,
                onChanged: (v) => setState(() => _autoRestock = v),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _min,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Minimum (${_unit.label})',
                      ),
                      validator: _positive,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _restock,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Restock by (${_unit.label})',
                      ),
                      validator: _positive,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Save item'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plain number for a text field: `750`, `0.5`.
String formatQtyNumber(double v) =>
    (v - v.roundToDouble()).abs() < 1e-9 ? v.round().toString() : v.toString();

/// Bottom sheet to edit an existing item's details. The base unit is fixed
/// because stock, prices and recipes are all stored in it.
Future<void> showEditItemSheet(BuildContext context, Item item) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditItemSheet(item: item),
    );

class EditItemSheet extends ConsumerStatefulWidget {
  const EditItemSheet({super.key, required this.item});
  final Item item;

  @override
  ConsumerState<EditItemSheet> createState() => _EditItemSheetState();
}

class _EditItemSheetState extends ConsumerState<EditItemSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item.name);
  late final _barcode = TextEditingController(text: widget.item.barcode ?? '');
  late final _productType = TextEditingController();
  late String _section = pantrySections.contains(widget.item.pantrySection)
      ? widget.item.pantrySection
      : 'Pantry';
  late FinanceCategory _category = widget.item.financeCategory;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProductType();
  }

  Future<void> _loadProductType() async {
    if (widget.item.productTypeId != null) {
      final repo = ref.read(pantryRepositoryProvider);
      final pt = await repo.findProductTypeById(widget.item.productTypeId!);
      if (mounted && pt != null) {
        _productType.text = pt.name;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _productType.dispose();
    super.dispose();
  }


  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(pantryRepositoryProvider);
    try {
      final clash = await repo.findByName(_name.text);
      if (clash != null && clash.id != widget.item.id) {
        if (mounted) showSnack(context, 'Another item already has this name.');
        return;
      }
      final barcode = _barcode.text.trim();
      int? productTypeId = widget.item.productTypeId;
      final productTypeName = _productType.text.trim();
      if (productTypeName.isEmpty) {
        productTypeId = null;
      } else {
        productTypeId = await repo.getOrCreateProductType(
          name: productTypeName,
          pantrySection: _section,
          baseUnit: widget.item.baseUnit,
        );
      }
      await repo.updateItem(
        widget.item.copyWith(
          name: _name.text.trim(),
          barcode: Value(barcode.isEmpty ? null : barcode),
          pantrySection: _section,
          financeCategory: _category,
          productTypeId: Value(productTypeId),
        ),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit item', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _barcode,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Barcode (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _productType,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Product type (optional)',
                  hintText: 'e.g., Long-grain Rice, Whole Milk',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _section,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Section'),
                      items: [
                        for (final s in pantrySections)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (v) => setState(() => _section = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<FinanceCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final c in FinanceCategory.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Unit: ${widget.item.baseUnit.label} (fixed, since stock and prices are stored in it)',
                style: const TextStyle(
                  color: CornucopiaColors.mutedInk,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
