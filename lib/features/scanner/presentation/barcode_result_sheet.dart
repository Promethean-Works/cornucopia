import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../pantry/presentation/item_detail_screen.dart';
import '../../pantry/presentation/item_form_sheet.dart';
import '../data/off_models.dart';

/// Result of a barcode scan: known pantry item (with store prices), a new
/// Open Food Facts product to add, or an unknown code.
class BarcodeResultSheet extends ConsumerWidget {
  const BarcodeResultSheet({
    super.key,
    required this.barcode,
    this.existingItem,
    this.product,
    this.networkError,
  });

  final String barcode;
  final Item? existingItem;
  final OffProduct? product;
  final String? networkError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (existingItem != null)
              _Existing(item: existingItem!)
            else if (product != null)
              _NewProduct(product: product!, barcode: barcode)
            else
              _Unknown(barcode: barcode, networkError: networkError),
          ],
        ),
      ),
    );
  }
}

class _Existing extends ConsumerWidget {
  const _Existing({required this.item});
  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices =
        ref.watch(itemStorePricesProvider(item.id)).value ?? const [];
    final batches =
        ref.watch(itemBatchesProvider(item.id)).value ?? const <StockBatch>[];
    final total = batches.fold<double>(0, (s, b) => s + b.remainingQty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'In pantry: ${formatQty(total, item.baseUnit)}',
          style: const TextStyle(color: CornucopiaColors.mutedInk),
        ),
        const SizedBox(height: 16),
        Text('Store prices', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        if (prices.isEmpty)
          const Text(
            'No prices logged yet.',
            style: TextStyle(color: CornucopiaColors.mutedInk),
          ),
        for (final (i, p) in prices.indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${p.store.displayName} – ${formatEur(p.observation.pricePaid)} '
              '(${formatUnitPrice(p.observation.unitPrice, item.baseUnit)})',
            ),
            trailing: i == 0 && prices.length > 1
                ? const StatusPill('Best Price')
                : null,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => LogStorePriceSheet(item: item),
                ),
                child: const Text('Log price'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () {
                  // `go`, not `push`: the scanner is on the root navigator
                  // above the tab shell, and pushing a shell route from there
                  // duplicates the shell's page key (Navigator asserts
                  // `!keyReservation.contains(key)`). Back returns to Pantry.
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.go('/pantry/item/${item.id}');
                },
                child: const Text('View item'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NewProduct extends StatelessWidget {
  const _NewProduct({required this.product, required this.barcode});
  final OffProduct product;
  final String barcode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusPill('Open Food Facts', icon: Icons.public),
        const SizedBox(height: 12),
        Text(
          product.displayName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (product.quantityText != null) ...[
          const SizedBox(height: 4),
          Text(
            product.quantityText!,
            style: const TextStyle(color: CornucopiaColors.mutedInk),
          ),
        ],
        const SizedBox(height: 4),
        Text(
          '${product.financeCategory.label} · ${product.pantrySection}',
          style: const TextStyle(color: CornucopiaColors.mutedInk),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add to pantry'),
            onPressed: () async {
              final id = await showItemFormSheet(
                context,
                prefill: ItemFormPrefill(
                  name: product.displayName,
                  barcode: barcode,
                  section: product.pantrySection,
                  category: product.financeCategory,
                  unit: product.baseUnit,
                  packQty: product.packQty,
                ),
              );
              if (id != null && context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }
}

class _Unknown extends StatelessWidget {
  const _Unknown({required this.barcode, this.networkError});
  final String barcode;
  final String? networkError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Unknown product', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          networkError != null
              ? '$networkError You can still add it by hand now.'
              : 'Barcode $barcode isn\'t in Open Food Facts.',
          style: const TextStyle(color: CornucopiaColors.mutedInk),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Add manually'),
            onPressed: () async {
              final id = await showItemFormSheet(
                context,
                prefill: ItemFormPrefill(barcode: barcode),
              );
              if (id != null && context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }
}
