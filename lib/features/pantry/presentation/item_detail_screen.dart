import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/dispose_on_unmount.dart';
import 'item_form_sheet.dart';

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});
  final int itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(itemProvider(itemId));
    final item = itemAsync.value;
    final batches =
        ref.watch(itemBatchesProvider(itemId)).value ?? const <StockBatch>[];
    final total = batches.fold<double>(0, (s, b) => s + b.remainingQty);

    if (itemAsync.hasValue && item == null) {
      // Deleted while open.
      return const CornucopiaPage(
        title: 'Item',
        child: EmptyState(icon: Icons.search_off, title: 'Item not found'),
      );
    }

    return CornucopiaPage(
      title: item?.name ?? '',
      subtitle: item == null
          ? null
          : Text('${formatQty(total, item.baseUnit)} · ${item.pantrySection}'),
      leading: HeaderIconButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onPressed: () => context.pop(),
      ),
      actions: [
        if (item != null)
          PopupMenuButton<String>(
            iconColor: CornucopiaColors.canvas,
            onSelected: (v) async {
              if (v == 'edit') {
                await showEditItemSheet(context, item);
              } else if (v == 'delete') {
                await _confirmDelete(context, ref, item);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit item')),
              PopupMenuItem(value: 'delete', child: Text('Delete item')),
            ],
          ),
      ],
      child: item == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _BatchesCard(item: item, batches: batches),
                const SizedBox(height: 16),
                _PriceComparisonCard(item: item),
                const SizedBox(height: 16),
                _RestockCard(item: item),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Item item,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        content: const Text(
          'Its stock batches and price history are deleted too.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(pantryRepositoryProvider).deleteItem(item.id);
      if (context.mounted) context.pop();
    } catch (_) {
      if (context.mounted) {
        showSnack(
          context,
          'This item is used by a recipe. Remove it from the recipe first.',
        );
      }
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });
  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Icon(icon, color: CornucopiaColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        for (final c in children) ...[const Divider(), c],
      ],
    ),
  );
}

class _BatchesCard extends ConsumerWidget {
  const _BatchesCard({required this.item, required this.batches});
  final Item item;
  final List<StockBatch> batches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SectionCard(
      icon: Icons.inventory_2_outlined,
      title: 'Active Stock Batches (FIFO)',
      children: [
        if (batches.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'No stock on hand.',
              style: TextStyle(color: CornucopiaColors.mutedInk),
            ),
          ),
        for (var i = 0; i < batches.length; i++)
          ListTile(
            dense: true,
            leading: const Icon(
              Icons.event_outlined,
              color: CornucopiaColors.terracotta,
            ),
            title: Text(
              'Batch ${i + 1}: ${formatQty(batches[i].remainingQty, item.baseUnit)} remaining'
              ' · ${batches[i].expiresAt == null ? 'No expiry' : _expiryLabel(batches[i].expiresAt!)}'
              '${batches[i].pricePaid > 0 ? ' · ${formatEur(batches[i].pricePaid)}' : ''}',
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add stock'),
                  onPressed: () => _addStock(context, ref),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.remove),
                  label: const Text('Use some'),
                  onPressed: batches.isEmpty ? null : () => _use(context, ref),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _expiryLabel(DateTime d) {
    final days = daysUntil(d);
    if (days < 0) return 'Expired';
    if (days == 0) return 'Expires today';
    return 'Expires in ${days}d';
  }

  Future<void> _use(BuildContext context, WidgetRef ref) async {
    final qty = await _askNumber(
      context,
      'Use how much (${item.baseUnit.label})?',
    );
    if (qty == null || qty <= 0) return;
    final taken = await ref
        .read(pantryRepositoryProvider)
        .consumeItemFifo(item.id, qty);
    if (context.mounted) {
      showSnack(context, 'Used ${formatQty(taken, item.baseUnit)}.');
    }
  }

  Future<void> _addStock(BuildContext context, WidgetRef ref) async {
    final qtyC = TextEditingController();
    final priceC = TextEditingController();
    DateTime? expires;
    String? qtyError;
    String? priceError;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DisposeOnUnmount(
        notifiers: [qtyC, priceC],
        child: StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            // The keyboard leaves little height on small phones.
            scrollable: true,
            title: const Text('Add stock'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qtyC,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Quantity (${item.baseUnit.label})',
                    errorText: qtyError,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceC,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Price paid',
                    prefixText: '€ ',
                    errorText: priceError,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  icon: const Icon(Icons.event_outlined),
                  label: Text(
                    expires == null ? 'Set expiry date' : formatDate(expires!),
                  ),
                  onPressed: () async {
                    final d = await pickFutureDate(context, initial: expires);
                    if (d != null) setState(() => expires = d);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
                onPressed: () {
                  final qty = parseDecimal(qtyC.text);
                  final price = parseDecimal(priceC.text);
                  setState(() {
                    qtyError = qty == null || qty <= 0
                        ? 'Enter a positive number'
                        : null;
                    priceError =
                        priceC.text.trim().isNotEmpty &&
                            (price == null || price < 0)
                        ? 'Invalid price'
                        : null;
                  });
                  if (qtyError == null && priceError == null) {
                    Navigator.pop(context, true);
                  }
                },
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ),
    );
    final qty = parseDecimal(qtyC.text);
    final price = parseDecimal(priceC.text) ?? 0;
    if (ok != true || qty == null || qty <= 0) return;
    await ref
        .read(pantryRepositoryProvider)
        .addStockBatch(
          itemId: item.id,
          qty: qty,
          pricePaid: price,
          expiresAt: expires,
        );
  }
}

Future<double?> _askNumber(BuildContext context, String label) async {
  final c = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => DisposeOnUnmount(
      notifiers: [c],
      child: AlertDialog(
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          onSubmitted: (_) => Navigator.pop(dialogContext, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('OK'),
          ),
        ],
      ),
    ),
  );
  final v = ok == true ? parseDecimal(c.text) : null;
  return v;
}

class _PriceComparisonCard extends ConsumerWidget {
  const _PriceComparisonCard({required this.item});
  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices =
        ref.watch(itemStorePricesProvider(item.id)).value ?? const [];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _SectionCard(
          icon: Icons.storefront_outlined,
          title: 'Supermarket Price Comparison',
          children: [
            if (prices.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No prices logged yet.',
                  style: TextStyle(color: CornucopiaColors.mutedInk),
                ),
              ),
            for (var i = 0; i < prices.length; i++)
              ListTile(
                title: Text(
                  '${prices[i].store.displayName} – ${formatEur(prices[i].observation.pricePaid)}'
                  ' (${formatUnitPrice(prices[i].observation.unitPrice, item.baseUnit)})',
                ),
                subtitle: prices[i].observation.isPromo
                    ? const Text('Promo price')
                    : null,
                trailing: i == 0 && prices.length > 1
                    ? const StatusPill('Best Price', tone: PillTone.sage)
                    : null,
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Log Store Price'),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => LogStorePriceSheet(item: item),
                ),
              ),
            ),
          ],
        ),
        if (prices.isNotEmpty)
          const Positioned(
            right: 12,
            top: -10,
            child: StatusPill('Crowdsourced Ready', tone: PillTone.sage),
          ),
      ],
    );
  }
}

class LogStorePriceSheet extends ConsumerStatefulWidget {
  const LogStorePriceSheet({super.key, required this.item});
  final Item item;

  @override
  ConsumerState<LogStorePriceSheet> createState() => _LogStorePriceSheetState();
}

class _LogStorePriceSheetState extends ConsumerState<LogStorePriceSheet> {
  final _form = GlobalKey<FormState>();
  final _pack = TextEditingController();
  final _price = TextEditingController();
  int? _storeId;
  bool _promo = false;

  @override
  void dispose() {
    _pack.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stores =
        ref.watch(supermarketsProvider).value ?? const <Supermarket>[];
    final unit = widget.item.baseUnit.label;
    String? number(String? v) {
      final n = parseDecimal(v);
      return n == null || n <= 0 ? 'Enter a positive number' : null;
    }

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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Log store price',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _storeId,
                decoration: const InputDecoration(labelText: 'Supermarket'),
                items: [
                  for (final s in stores)
                    DropdownMenuItem(value: s.id, child: Text(s.displayName)),
                ],
                validator: (v) => v == null ? 'Choose a store' : null,
                onChanged: (v) => setState(() => _storeId = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _pack,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Pack size ($unit)',
                      ),
                      validator: number,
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
                        labelText: 'Price',
                        prefixText: '€ ',
                      ),
                      validator: number,
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Promotional price'),
                value: _promo,
                onChanged: (v) => setState(() => _promo = v),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (!_form.currentState!.validate()) return;
                    await ref
                        .read(pantryRepositoryProvider)
                        .logStorePrice(
                          itemId: widget.item.id,
                          supermarketId: _storeId!,
                          packQty: parseDecimal(_pack.text)!,
                          pricePaid: parseDecimal(_price.text)!,
                          baseUnit: widget.item.baseUnit,
                          isPromo: _promo,
                          barcode: widget.item.barcode,
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save price'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestockCard extends ConsumerStatefulWidget {
  const _RestockCard({required this.item});
  final Item item;

  @override
  ConsumerState<_RestockCard> createState() => _RestockCardState();
}

class _RestockCardState extends ConsumerState<_RestockCard> {
  late final _min = TextEditingController(
    text: formatQtyNumber(widget.item.minStockQty),
  );
  late final _restock = TextEditingController(
    text: formatQtyNumber(widget.item.defaultRestockQty),
  );

  @override
  void dispose() {
    _min.dispose();
    _restock.dispose();
    super.dispose();
  }

  Future<void> _save({bool? autoRestock}) async {
    final min = parseDecimal(_min.text);
    var restock = parseDecimal(_restock.text);
    if (min == null || restock == null || min < 0 || restock < 0) return;
    // Items saved with "Restock by 0" would otherwise never accept the switch.
    if (restock == 0) _restock.text = formatQtyNumber(restock = 1);
    await ref
        .read(pantryRepositoryProvider)
        .updateItem(
          widget.item.copyWith(
            autoRestock: autoRestock ?? widget.item.autoRestock,
            minStockQty: min,
            defaultRestockQty: restock,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final unit = item.baseUnit.label;
    return _SectionCard(
      icon: Icons.autorenew,
      title: 'Auto-restock rules',
      children: [
        SwitchListTile(
          title: const Text('Add to shopping list when low'),
          value: item.autoRestock,
          onChanged: (v) => _save(autoRestock: v),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _min,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: 'Minimum ($unit)'),
                  onEditingComplete: () {
                    FocusScope.of(context).unfocus();
                    _save();
                  },
                  onTapOutside: (_) => _save(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _restock,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: 'Restock by ($unit)'),
                  onEditingComplete: () {
                    FocusScope.of(context).unfocus();
                    _save();
                  },
                  onTapOutside: (_) => _save(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
