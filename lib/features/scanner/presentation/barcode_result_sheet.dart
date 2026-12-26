import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../pantry/data/pantry_repository.dart';
import '../../pantry/presentation/item_detail_screen.dart';
import '../../pantry/presentation/item_form_sheet.dart';
import '../data/off_models.dart';

/// Result of a barcode scan: known pantry item (add or remove packs, store
/// prices), a new Open Food Facts product to add, or an unknown code.
class BarcodeResultSheet extends ConsumerWidget {
  const BarcodeResultSheet({
    super.key,
    required this.barcode,
    this.existingItem,
    this.product,
    this.networkError,
    this.initialAction = ScanAction.add,
    this.onActionChanged,
  });

  final String barcode;
  final Item? existingItem;
  final OffProduct? product;
  final String? networkError;

  /// Add or Remove, preselected for a known item; the scanner passes the
  /// last choice so a run of scans keeps counting the same way.
  final ScanAction initialAction;
  final ValueChanged<ScanAction>? onActionChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      // Scrolls in landscape, where the sheet is shorter than its content.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (existingItem != null)
              _Existing(
                item: existingItem!,
                barcode: barcode,
                initialAction: initialAction,
                onActionChanged: onActionChanged,
              )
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

/// What a scan of a known item does to its stock, like a till's sale/refund.
enum ScanAction { add, remove }

class _Existing extends ConsumerStatefulWidget {
  const _Existing({
    required this.item,
    required this.barcode,
    required this.initialAction,
    this.onActionChanged,
  });
  final Item item;
  final String barcode;
  final ScanAction initialAction;
  final ValueChanged<ScanAction>? onActionChanged;

  @override
  ConsumerState<_Existing> createState() => _ExistingState();
}

class _ExistingState extends ConsumerState<_Existing> {
  late ScanAction _action = widget.initialAction;
  int _packs = 1;
  ScanPack? _pack;
  bool _saving = false;

  Item get item => widget.item;

  @override
  void initState() {
    super.initState();
    ref
        .read(pantryRepositoryProvider)
        .scanPack(item.id, barcode: widget.barcode)
        .then((pack) {
          if (mounted) setState(() => _pack = pack);
        });
  }

  /// What [_packs] packs cost at the last logged price, to the cent; null
  /// when no price is logged.
  double? get _addPrice {
    final price = _pack?.price;
    return price == null ? null : (price * _packs * 100).round() / 100;
  }

  Future<void> _apply() async {
    final size = _pack?.qty;
    if (size == null || _saving) return;
    setState(() => _saving = true);
    final repo = ref.read(pantryRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final qty = size * _packs;
    final String message;
    if (_action == ScanAction.add) {
      final added = await repo.addScannedPacks(
        item.id,
        packs: _packs,
        barcode: widget.barcode,
      );
      message =
          'Added ${formatQty(added.qty, item.baseUnit)} of ${item.name}'
          '${added.price == null ? '' : ' at ${formatEur(added.price!)}'}.';
    } else {
      final taken = await repo.consumeItemFifo(item.id, qty);
      message = taken < qty - 1e-9
          ? 'Removed ${formatQty(taken, item.baseUnit)} of ${item.name}: '
                'that was all in stock.'
          : 'Removed ${formatQty(taken, item.baseUnit)} of ${item.name}.';
    }
    if (!mounted) return;
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final prices =
        ref.watch(itemStorePricesProvider(item.id)).value ?? const [];
    final batches =
        ref.watch(itemBatchesProvider(item.id)).value ?? const <StockBatch>[];
    final total = batches.fold<double>(0, (s, b) => s + b.remainingQty);
    final size = _pack?.qty;
    final addPrice = _addPrice;
    final adding = _action == ScanAction.add;
    final qty = size == null ? null : size * _packs;
    final canApply = size != null && !_saving && (adding || total > 1e-9);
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
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<ScanAction>(
            segments: const [
              ButtonSegment(
                value: ScanAction.add,
                icon: Icon(Icons.add),
                label: Text('Add'),
              ),
              ButtonSegment(
                value: ScanAction.remove,
                icon: Icon(Icons.remove),
                label: Text('Remove'),
              ),
            ],
            selected: {_action},
            onSelectionChanged: (s) {
              setState(() => _action = s.first);
              widget.onActionChanged?.call(s.first);
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: 'One pack fewer',
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: _packs > 1 ? () => setState(() => _packs--) : null,
            ),
            Expanded(
              child: Text(
                size == null
                    ? '$_packs'
                    : '$_packs × ${formatQty(size, item.baseUnit)}',
                key: const ValueKey('scan-pack-count'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'One pack more',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => setState(() => _packs++),
            ),
          ],
        ),
        if (adding && size != null)
          Text(
            addPrice == null
                ? 'No price logged yet, so it\'s added at €0.'
                : '${formatEur(addPrice)} at the last logged price.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: CornucopiaColors.mutedInk),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            icon: Icon(
              adding ? Icons.add_shopping_cart : Icons.remove_shopping_cart,
            ),
            label: Text(
              qty == null
                  ? (adding ? 'Add' : 'Remove')
                  : '${adding ? 'Add' : 'Remove'} ${formatQty(qty, item.baseUnit)}',
            ),
            onPressed: canApply ? _apply : null,
          ),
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
              child: OutlinedButton(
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
