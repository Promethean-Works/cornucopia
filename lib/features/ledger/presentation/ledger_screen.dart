import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../data/ledger_repository.dart';

Color categoryColor(FinanceCategory c) =>
    CornucopiaColors.chart[FinanceCategory.values.indexOf(c) %
        CornucopiaColors.chart.length];

class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spending = ref.watch(monthlySpendingProvider);
    final recent = ref.watch(recentLedgerProvider);
    final pending = ref.watch(hasUnexportedProvider).value ?? false;

    return CornucopiaPage(
      title: 'Pantry Ledger',
      subtitle: Align(
        alignment: Alignment.centerLeft,
        child: StatusPill(
          pending ? 'Finance Sync Ready' : 'All exported',
          tone: PillTone.sage,
          icon: pending ? Icons.sync : Icons.check,
        ),
      ),
      actions: [
        HeaderIconButton(
          icon: Icons.settings_outlined,
          tooltip: 'Settings',
          onPressed: () => context.push('/settings'),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _SpendingCard(spending: spending),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.ios_share),
            label: const Text('Export JSON for Finance App'),
            onPressed: () async {
              try {
                final n = await ref
                    .read(financeExportServiceProvider)
                    .exportPending();
                if (!context.mounted) return;
                showSnack(
                  context,
                  n == 0
                      ? 'Nothing new to export.'
                      : 'Exported $n purchase${n == 1 ? '' : 's'}.',
                );
              } catch (e) {
                if (context.mounted) showSnack(context, 'Export failed: $e');
              }
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Recent receipt logs',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          recent.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Could not load receipts: $e'),
            data: (entries) => entries.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No purchases yet. Check out your shopping list or scan a receipt.',
                      style: TextStyle(color: CornucopiaColors.mutedInk),
                    ),
                  )
                : Column(
                    children: [for (final e in entries) _ReceiptTile(entry: e)],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SpendingCard extends ConsumerWidget {
  const _SpendingCard({required this.spending});
  final AsyncValue<MonthlySpending> spending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final data = spending.value;
    return Card(
      elevation: 2,
      shadowColor: Colors.black26,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Monthly Spending',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => notifier.shift(-1),
                ),
                Text(DateFormat.yMMM().format(month)),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: isCurrent ? null : () => notifier.shift(1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (data == null)
              const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total spent',
                          style: TextStyle(color: CornucopiaColors.mutedInk),
                        ),
                        Text(
                          formatEur(data.total),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Needs ${formatEur(data.essentialTotal)} · '
                          'Treats ${formatEur(data.luxuryTotal)}',
                          style: const TextStyle(
                            color: CornucopiaColors.mutedInk,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (data.byCategory.isEmpty)
                          const Text(
                            'No spending this month',
                            style: TextStyle(color: CornucopiaColors.mutedInk),
                          ),
                        for (final e in data.byCategory.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 7,
                                  backgroundColor: categoryColor(e.key),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '${e.key.label} · ${formatEur(e.value)}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: data.byCategory.isEmpty
                        ? const Center(
                            child: Icon(
                              Icons.donut_large,
                              size: 64,
                              color: CornucopiaColors.border,
                            ),
                          )
                        : PieChart(
                            PieChartData(
                              centerSpaceRadius: 36,
                              sectionsSpace: 2,
                              sections: [
                                for (final e in data.byCategory.entries)
                                  PieChartSectionData(
                                    value: e.value,
                                    color: categoryColor(e.key),
                                    radius: 30,
                                    title:
                                        '${(e.value / data.total * 100).round()}%',
                                    titleStyle: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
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

class _ReceiptTile extends StatelessWidget {
  const _ReceiptTile({required this.entry});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final log = entry.log;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            '${log.storeName} - ${formatEur(log.totalAmount)}',
            style: const TextStyle(fontSize: 16),
          ),
          subtitle: Text(formatDate(log.purchasedAt)),
          trailing: log.financeExported
              ? const StatusPill('Exported', tone: PillTone.sage)
              : const StatusPill('Pending Export', tone: PillTone.gold),
        ),
        const Divider(),
      ],
    );
  }
}
