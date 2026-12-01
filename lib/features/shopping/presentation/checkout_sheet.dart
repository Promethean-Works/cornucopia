import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../domain/shopping_models.dart';

/// Confirms store, final prices and expiry dates before logging a purchase.
class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({super.key, required this.lines, this.initialStoreId});
  final List<ShoppingLine> lines;
  final int? initialStoreId;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  late int? _storeId = widget.initialStoreId;
  late final List<TextEditingController> _prices;
  late final List<DateTime?> _expiry = List.filled(widget.lines.length, null);
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prices = [
      for (final l in widget.lines)
        TextEditingController(
          text: _priceFor(l, _storeId)?.toStringAsFixed(2) ?? '',
        ),
    ];
  }

  double? _priceFor(ShoppingLine l, int? storeId) =>
      (storeId == null ? null : l.storeLinePrices[storeId]) ??
      l.row.estimatedPrice ??
      l.bestLinePrice;

  @override
  void dispose() {
    for (final c in _prices) {
      c.dispose();
    }
    super.dispose();
  }

  void _changeStore(int? id) {
    setState(() {
      _storeId = id;
      for (final (i, l) in widget.lines.indexed) {
        _prices[i].text =
            _priceFor(l, id)?.toStringAsFixed(2) ?? _prices[i].text;
      }
    });
  }

  double get _total =>
      _prices.fold<double>(0, (s, c) => s + (parseDecimal(c.text) ?? 0));

  Future<void> _confirm() async {
    if (_storeId == null) {
      showSnack(context, 'Choose the supermarket.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(shoppingRepositoryProvider).checkoutAndLogPurchase(
        _storeId!,
        [
          for (final (i, l) in widget.lines.indexed)
            CheckoutLine(
              itemId: l.item.id,
              qty: l.row.neededQty,
              pricePaid: parseDecimal(_prices[i].text) ?? 0,
              shoppingItemId: l.row.id,
              expiresAt: _expiry[i],
            ),
        ],
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Could not log purchase: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stores =
        ref.watch(supermarketsProvider).value ?? const <Supermarket>[];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              children: [
                Text(
                  'Checkout & Log Purchase',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: _storeId,
                  decoration: const InputDecoration(
                    labelText: 'Where did you shop?',
                  ),
                  items: [
                    for (final s in stores)
                      DropdownMenuItem(value: s.id, child: Text(s.displayName)),
                  ],
                  onChanged: _changeStore,
                ),
                const SizedBox(height: 16),
                for (final (i, l) in widget.lines.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                formatQty(l.row.neededQty, l.item.baseUnit),
                                style: const TextStyle(
                                  color: CornucopiaColors.mutedInk,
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
                                label: Text(
                                  _expiry[i] == null
                                      ? 'Expiry date'
                                      : formatDate(_expiry[i]!),
                                ),
                                onPressed: () async {
                                  final d = await pickFutureDate(
                                    context,
                                    initial: _expiry[i],
                                  );
                                  if (d != null) setState(() => _expiry[i] = d);
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: _prices[i],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              prefixText: '€ ',
                              labelText: 'Paid',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _confirm,
                child: Text('Confirm · ${formatEur(_total)}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
