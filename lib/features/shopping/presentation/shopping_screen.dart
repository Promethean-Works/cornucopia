import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('${formatEur(cart.estimatedTotal)} est.',
                      style: const TextStyle(
                          color: Color(0xFF2A1D0C), fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
      actions: [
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
              onPressed: () => _checkout(context, ref, cart),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Checkout & Log Purchase'),
            ),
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
    );
  }

  Future<void> _addManual(BuildContext context, WidgetRef ref) async {
    final items = await ref.read(pantryRepositoryProvider).allItems();
    if (!context.mounted) return;
    if (items.isEmpty) {
      showSnack(context, 'Add items to your pantry first.');
      return;
    }
    Item? selected;
    final qtyC = TextEditingController(text: '1');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add to list'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<Item>(
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Item'),
              items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i.name))],
              onChanged: (v) => setState(() {
                selected = v;
                qtyC.text = v == null ? '1' : formatQtyNumberLocal(v.defaultRestockQty);
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyC,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Quantity (${selected?.baseUnit.label ?? '…'})'),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
          ],
        ),
      ),
    );
    final qty = parseDecimal(qtyC.text);
    qtyC.dispose();
    if (ok == true && selected != null && qty != null && qty > 0) {
      await ref.read(shoppingRepositoryProvider).addManual(selected!.id, qty);
    }
  }

  Future<void> _checkout(BuildContext context, WidgetRef ref, CartComparison cart) async {
    final checked = cart.lines.where((l) => l.row.isChecked).toList();
    if (checked.isEmpty) {
      showSnack(context, 'Tick the items you bought first.');
      return;
    }
    final logged = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CheckoutSheet(lines: checked, initialStoreId: cart.cheapest?.store.id),
    );
    if (logged == true && context.mounted) {
      showSnack(context, 'Purchase logged and stock updated.');
    }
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
      ('Auto-Restock', const StatusPill('(Low Stock)', tone: PillTone.gold), ListSource.lowStockAuto),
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
              child: Row(children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (pill != null) ...[const SizedBox(width: 8), pill],
              ]),
            ),
            Card(
              child: Column(children: [
                for (final (i, line) in cart.lines.where((l) => l.row.source == source).indexed) ...[
                  if (i > 0) const Divider(),
                  _CartRow(line: line),
                ],
              ]),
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
          child: Row(children: [
            Icon(Icons.info_outline, color: CornucopiaColors.gold),
            SizedBox(width: 12),
            Expanded(child: Text('Log store prices on item pages to see which supermarket is cheapest.')),
          ]),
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
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Cheapest Store: ${best.store.displayName}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                  Text(formatEur(best.total),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  if (cart.savings != null && cart.savings! > 0.004)
                    StatusPill('Save ${formatEur(cart.savings!)}', tone: PillTone.sage),
                ]),
                if (best.estimatedLines > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${best.estimatedLines} item(s) estimated',
                        style: const TextStyle(color: CornucopiaColors.mutedInk, fontSize: 12)),
                  ),
              ]),
            ),
            if (second != null)
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(second.store.displayName, style: const TextStyle(color: CornucopiaColors.mutedInk)),
                Text(formatEur(second.total),
                    style: const TextStyle(color: CornucopiaColors.mutedInk, fontSize: 20)),
              ]),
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
      onDismissed: (_) async {
        final row = line.row;
        await repo.remove(row.id);
        if (!context.mounted) return;
        showSnack(context, '${line.item.name} removed', undo: () => repo.restore(row));
      },
      child: InkWell(
        onTap: () => repo.setChecked(line.row.id, !line.row.isChecked),
        onLongPress: () => _editQty(context, repo),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(children: [
            Checkbox(value: line.row.isChecked, onChanged: (v) => repo.setChecked(line.row.id, v ?? false)),
            Expanded(
              child: Text(
                '${line.item.name} - ${formatQty(line.row.neededQty, line.item.baseUnit)}',
                style: TextStyle(
                  fontSize: 16,
                  decoration: line.row.isChecked ? TextDecoration.lineThrough : null,
                  color: line.row.isChecked ? CornucopiaColors.mutedInk : CornucopiaColors.ink,
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _editPrice(context, repo),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(price == null ? 'Add price' : formatEur(price),
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: price == null ? CornucopiaColors.mutedInk : CornucopiaColors.ink)),
                    const SizedBox(width: 4),
                    const Icon(Icons.edit_outlined, size: 14, color: CornucopiaColors.mutedInk),
                  ]),
                  if (line.showStoreBadge) ...[
                    const SizedBox(height: 4),
                    StatusPill(line.bestStore!.displayName, tone: PillTone.sage),
                  ],
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _editQty(BuildContext context, ShoppingRepository repo) async {
    final c = TextEditingController(text: formatQtyNumberLocal(line.row.neededQty));
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Quantity of ${line.item.name}'),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(suffixText: line.item.baseUnit.label),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    final v = parseDecimal(c.text);
    c.dispose();
    if (ok == true && v != null && v > 0) await repo.setQty(line.row.id, v);
  }

  Future<void> _editPrice(BuildContext context, ShoppingRepository repo) async {
    final c = TextEditingController(text: line.displayPrice?.toStringAsFixed(2) ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Price for ${line.item.name}'),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(prefixText: '€ '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    final v = c.text.trim().isEmpty ? null : parseDecimal(c.text);
    c.dispose();
    if (ok == true) await repo.setEstimatedPrice(line.row.id, v);
  }
}
