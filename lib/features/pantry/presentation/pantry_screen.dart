import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart'
    show sectionIcon, CornucopiaPage, HeaderIconButton, EmptyState,
         StatusPill, PillTone;
import '../domain/pantry_models.dart';
import 'item_form_sheet.dart';

enum PantryFilter { all, expiring, low }

class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  PantryFilter _filter = PantryFilter.all;

  @override
  Widget build(BuildContext context) {
    final groupByProductType = ref.watch(pantryGroupByProductTypeProvider);
    final itemEntries = ref.watch(pantryEntriesProvider);
    final typeEntries = ref.watch(pantryByProductTypeProvider);

    return CornucopiaPage(
      title: 'Cornucopia',
      actions: [
        HeaderIconButton(
          icon: Icons.qr_code_scanner,
          tooltip: 'Scan barcode or receipt',
          onPressed: () => context.push('/scan'),
        ),
        HeaderIconButton(
          icon: groupByProductType ? Icons.view_list : Icons.category,
          tooltip: groupByProductType ? 'Show items' : 'Group by type',
          onPressed: () => ref.read(pantryGroupByProductTypeProvider.notifier).state =
              !groupByProductType,
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_pantry',
        onPressed: () => showItemFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      child: groupByProductType
          ? typeEntries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load pantry: $e')),
              data: (all) {
                final visible = all
                    .where(
                      (e) => switch (_filter) {
                        PantryFilter.all => true,
                        PantryFilter.expiring => e.isExpiringSoon,
                        PantryFilter.low => e.isLowStock,
                      },
                    )
                    .toList();
                return _buildPantryList(
                  visible,
                  isGrouped: true,
                  pantryEmpty: all.isEmpty,
                );
              },
            )
          : itemEntries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load pantry: $e')),
              data: (all) {
                final visible = all
                    .where(
                      (e) => switch (_filter) {
                        PantryFilter.all => true,
                        PantryFilter.expiring => e.isExpiringSoon,
                        PantryFilter.low => e.isLowStock,
                      },
                    )
                    .toList();
                return _buildPantryList(
                  visible,
                  isGrouped: false,
                  pantryEmpty: all.isEmpty,
                );
              },
            ),
    );
  }

  Widget _buildPantryList(
    List entries, {
    required bool isGrouped,
    required bool pantryEmpty,
  }) {
    return Column(
      children: [
        SizedBox(
          height: 64,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              for (final (f, label) in [
                (PantryFilter.all, 'All'),
                (PantryFilter.expiring, 'Expiring Soon'),
                (PantryFilter.low, 'Low Stock'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _filter == f,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: _filter == f
                          ? CornucopiaColors.canvas
                          : CornucopiaColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? EmptyState(
                  icon: Icons.shelves,
                  title: pantryEmpty
                      ? 'Your pantry is empty'
                      : 'Nothing matches this filter',
                  message: pantryEmpty
                      ? 'Scan a barcode or receipt, add an item by hand, or load sample data from Settings.'
                      : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => isGrouped
                      ? ProductTypeCard(entry: entries[i] as ProductTypeEntry)
                      : PantryCard(entry: entries[i] as PantryEntry),
                ),
        ),
      ],
    );
  }
}

class PantryCard extends StatelessWidget {
  const PantryCard({super.key, required this.entry});
  final PantryEntry entry;

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final days = entry.daysLeft;
    return Card(
      child: InkWell(
        onTap: () => context.push('/pantry/item/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: CornucopiaColors.sage.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  sectionIcon(item.pantrySection),
                  color: CornucopiaColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatQty(entry.totalQty, item.baseUnit),
                      style: const TextStyle(
                        color: CornucopiaColors.mutedInk,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (days != null)
                          StatusPill(
                            expiryLabel(days),
                            tone: days <= 1
                                ? PillTone.terracotta
                                : PillTone.sage,
                          ),
                        if (entry.isLowStock)
                          const StatusPill('Low Stock', tone: PillTone.gold),
                      ],
                    ),
                  ],
                ),
              ),
              if (entry.latestPrice != null)
                Text(
                  formatEur(entry.latestPrice!),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card for aggregated product type view
class ProductTypeCard extends StatelessWidget {
  const ProductTypeCard({super.key, required this.entry});
  final ProductTypeEntry entry;

  @override
  Widget build(BuildContext context) {
    final pt = entry.productType;
    final days = entry.daysLeft;
    final itemCount = entry.items.length;

    return Card(
      child: InkWell(
        onTap: () => _showItems(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                sectionIcon(pt.pantrySection),
                color: CornucopiaColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pt.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatQty(entry.totalQty, pt.baseUnit)} · '
                      '$itemCount item${itemCount == 1 ? "" : "s"} · '
                      '${pt.pantrySection}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (days != null) ...[
                      const SizedBox(height: 8),
                      StatusPill(
                        expiryLabel(days),
                        tone: days <= 1 ? PillTone.terracotta : PillTone.sage,
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: CornucopiaColors.mutedInk),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showItems(BuildContext context) {
    final router = GoRouter.of(context);
    return showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final e in entry.items)
              ListTile(
                title: Text(e.item.name),
                subtitle: Text(formatQty(e.totalQty, e.item.baseUnit)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(sheet);
                  router.push('/pantry/item/${e.item.id}');
                },
              ),
          ],
        ),
      ),
    );
  }
}
