import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/dispose_on_unmount.dart';
import '../domain/shopping_models.dart';
import '../data/shopping_repository.dart';
import 'checkout_sheet.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);
    final cart = cartAsync.value;

    return CornucopiaPage(
      title: 'Shopping List',
      subtitle: cart == null || cart.lines.isEmpty
          ? null
          : Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: CornucopiaColors.gold,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    '${formatEur(cart.estimatedTotal)} est.',
                    style: const TextStyle(
                      color: Color(0xFF2A1D0C),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
      actions: [
        HeaderIconButton(
          icon: Icons.inventory_2_outlined,
          tooltip: 'Archive',
          onPressed: () => _openArchive(context, ref),
        ),
        if (cart != null && cart.lines.any((l) => l.row.isChecked))
          HeaderIconButton(
            icon: Icons.archive_outlined,
            tooltip: 'Archive ticked items',
            onPressed: () async {
              final n = await ref
                  .read(shoppingRepositoryProvider)
                  .archiveChecked();
              if (context.mounted) showSnack(context, '$n item(s) archived');
            },
          ),
        HeaderIconButton(
          icon: Icons.add,
          tooltip: 'Add item',
          onPressed: () => _addManual(context, ref),
        ),
      ],
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: cart == null || cart.lines.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'fab_shopping',
              onPressed: () => _checkout(context, ref, cart),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Checkout & Log Purchase'),
            ),
      child: Column(
        children: [
          Expanded(
            child: cartAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load list: $e')),
              data: (cart) => cart.lines.isEmpty
                  ? const EmptyState(
                      icon: Icons.shopping_cart_outlined,
                      title: 'Your list is empty',
                      message:
                          'Items appear here when stock runs low, when you add missing recipe ingredients, or with the + button.',
                    )
                  : _CartList(cart: cart),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addManual(BuildContext context, WidgetRef ref) async {
    final pantry = ref.read(pantryRepositoryProvider);
    final items = await pantry.allItems();
    if (!context.mounted) return;
    final nameC = TextEditingController();
    final nameFocus = FocusNode();
    final qtyC = TextEditingController(text: '1');
    var unit = BaseUnit.pcs;
    Item? existing;
    Item? matchFor(String text) {
      final t = text.trim().toLowerCase();
      for (final i in items) {
        if (i.name.toLowerCase() == t) return i;
      }
      return null;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DisposeOnUnmount(
        notifiers: [nameC, nameFocus, qtyC],
        child: StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Add to list'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Autocomplete<Item>(
                  // Our own controller, so the dialog reads the name directly
                  // instead of copying it from Autocomplete's.
                  textEditingController: nameC,
                  focusNode: nameFocus,
                  displayStringForOption: (i) => i.name,
                  optionsBuilder: (v) {
                    final t = v.text.trim().toLowerCase();
                    if (t.isEmpty) return const Iterable<Item>.empty();
                    return items.where((i) => i.name.toLowerCase().contains(t));
                  },
                  onSelected: (i) => setState(() {
                    existing = i;
                    qtyC.text = formatQtyNumberLocal(i.defaultRestockQty);
                  }),
                  fieldViewBuilder: (context, controller, focus, _) {
                    return TextField(
                      controller: controller,
                      focusNode: focus,
                      autofocus: true,
                      onChanged: (text) =>
                          setState(() => existing = matchFor(text)),
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Item name',
                        helperText: 'Pick an existing item or type a new one',
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyC,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText:
                        'Quantity (${(existing?.baseUnit ?? unit).label})',
                  ),
                ),
                if (existing == null && nameC.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<BaseUnit>(
                    initialValue: unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: [
                      for (final u in BaseUnit.values)
                        DropdownMenuItem(value: u, child: Text(u.label)),
                    ],
                    onChanged: (v) => setState(() => unit = v ?? unit),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ),
    );
    final name = nameC.text.trim();
    final qty = parseDecimal(qtyC.text);
    if (ok != true || name.isEmpty || qty == null || qty <= 0) return;
    var item = existing ?? matchFor(name);
    final id =
        item?.id ??
        await pantry.addItem(
          name: name,
          pantrySection: 'Pantry',
          financeCategory: FinanceCategory.groceriesFood,
          baseUnit: unit,
        );
    await ref
        .read(shoppingRepositoryProvider)
        .addManual(id, qty);
  }

  Future<void> _openArchive(BuildContext context, WidgetRef ref) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => const _ArchiveSheet(),
      );

  Future<void> _checkout(
    BuildContext context,
    WidgetRef ref,
    CartComparison cart,
  ) async {
    final checked = cart.lines.where((l) => l.row.isChecked).toList();
    if (checked.isEmpty) {
      showSnack(context, 'Tick the items you bought first.');
      return;
    }
    final logged = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CheckoutSheet(
        lines: checked,
        initialStoreId: cart.cheapest?.store.id,
      ),
    );
    if (logged == true && context.mounted) {
      showSnack(context, 'Purchase logged and stock updated.');
    }
  }
}

class _ArchiveSheet extends ConsumerWidget {
  const _ArchiveSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(shoppingRepositoryProvider);
    final rows = ref.watch(archivedShoppingProvider).value ?? const [];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Archived (${rows.length})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (rows.isNotEmpty)
                    TextButton(
                      onPressed: repo.clearArchive,
                      child: const Text('Clear all'),
                    ),
                ],
              ),
            ),
            if (rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Bought items you archive appear here.',
                  style: TextStyle(color: CornucopiaColors.mutedInk),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final a in rows)
                      ListTile(
                        title: Text(
                          '${a.item.name} - ${formatQty(a.row.neededQty, a.item.baseUnit)}',
                        ),
                        subtitle: Text(
                          a.row.archivedAt == null
                              ? ''
                              : '${a.row.archivedAt!.day.toString().padLeft(2, '0')}/${a.row.archivedAt!.month.toString().padLeft(2, '0')}/${a.row.archivedAt!.year}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.unarchive_outlined),
                          tooltip: 'Back to list',
                          onPressed: () => repo.unarchive(a.row.id),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String formatQtyNumberLocal(double v) =>
    (v - v.roundToDouble()).abs() < 1e-9 ? v.round().toString() : v.toString();

class _CartList extends ConsumerWidget {
  const _CartList({required this.cart});
  final CartComparison cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = <(String, Widget?, ListSource)>[
      (
        'Auto-Restock',
        const StatusPill('(Low Stock)', tone: PillTone.gold),
        ListSource.lowStockAuto,
      ),
      ('From Recipes', null, ListSource.recipeMissing),
      ('Manual', null, ListSource.manual),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _CheapestBanner(cart: cart),
        for (final (title, pill, source) in groups)
          if (cart.lines.any((l) => l.row.source == source)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Row(
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (pill != null) ...[const SizedBox(width: 8), pill],
                ],
              ),
            ),
            Card(
              child: Column(
                children: [
                  for (final (i, line)
                      in cart.lines
                          .where((l) => l.row.source == source)
                          .indexed) ...[
                    if (i > 0) const Divider(),
                    _CartRow(line: line),
                  ],
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _CheapestBanner extends StatelessWidget {
  const _CheapestBanner({required this.cart});
  final CartComparison cart;

  @override
  Widget build(BuildContext context) {
    final best = cart.cheapest;
    if (best == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: CornucopiaColors.gold),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Log store prices on item pages to see which supermarket is cheapest.',
                ),
              ),
            ],
          ),
        ),
      );
    }
    final second = cart.runnerUp;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: CornucopiaColors.primary, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cheapest Store: ${best.store.displayName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        formatEur(best.total),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (cart.savings != null && cart.savings! > 0.004)
                        StatusPill(
                          'Save ${formatEur(cart.savings!)}',
                          tone: PillTone.sage,
                        ),
                    ],
                  ),
                  if (best.estimatedLines > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${best.estimatedLines} item(s) estimated',
                        style: const TextStyle(
                          color: CornucopiaColors.mutedInk,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (second != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    second.store.displayName,
                    style: const TextStyle(color: CornucopiaColors.mutedInk),
                  ),
                  Text(
                    formatEur(second.total),
                    style: const TextStyle(
                      color: CornucopiaColors.mutedInk,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CartRow extends ConsumerWidget {
  const _CartRow({required this.line});
  final ShoppingLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(shoppingRepositoryProvider);
    final price = line.displayPrice;
    return Dismissible(
      key: ValueKey('shopping_${line.row.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: CornucopiaColors.terracotta,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        // Show the message first: this row leaves the tree once it is removed.
        final row = line.row;
        showSnack(
          context,
          '${line.item.name} removed',
          undo: () => repo.restore(row),
        );
        repo.remove(row.id);
      },
      child: InkWell(
        onTap: () => repo.setChecked(line.row.id, !line.row.isChecked),
        onLongPress: () => _editQty(context, repo),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Checkbox(
                value: line.row.isChecked,
                onChanged: (v) => repo.setChecked(line.row.id, v ?? false),
              ),
              Expanded(
                child: Text(
                  '${line.item.name} - ${formatQty(line.row.neededQty, line.item.baseUnit)}',
                  style: TextStyle(
                    fontSize: 16,
                    decoration: line.row.isChecked
                        ? TextDecoration.lineThrough
                        : null,
                    color: line.row.isChecked
                        ? CornucopiaColors.mutedInk
                        : CornucopiaColors.ink,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _editPrice(context, repo),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            price == null ? 'Add price' : formatEur(price),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: price == null
                                  ? CornucopiaColors.mutedInk
                                  : CornucopiaColors.ink,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: CornucopiaColors.mutedInk,
                          ),
                        ],
                      ),
                      if (line.showStoreBadge) ...[
                        const SizedBox(height: 4),
                        StatusPill(
                          line.bestStore!.displayName,
                          tone: PillTone.sage,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editQty(BuildContext context, ShoppingRepository repo) async {
    final c = TextEditingController(
      text: formatQtyNumberLocal(line.row.neededQty),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DisposeOnUnmount(
        notifiers: [c],
        child: AlertDialog(
          title: Text('Quantity of ${line.item.name}'),
          content: TextField(
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(suffixText: line.item.baseUnit.label),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final v = parseDecimal(c.text);
    if (ok == true && v != null && v > 0) await repo.setQty(line.row.id, v);
  }

  Future<void> _editPrice(BuildContext context, ShoppingRepository repo) async {
    final c = TextEditingController(
      text: line.displayPrice?.toStringAsFixed(2) ?? '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DisposeOnUnmount(
        notifiers: [c],
        child: AlertDialog(
          title: Text('Price for ${line.item.name}'),
          content: TextField(
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(prefixText: '€ '),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final v = c.text.trim().isEmpty ? null : parseDecimal(c.text);
    // A cleared field removes the price; unreadable text changes nothing.
    if (ok == true && (v != null || c.text.trim().isEmpty)) {
      await repo.setEstimatedPrice(line.row.id, v);
    }
  }
}
