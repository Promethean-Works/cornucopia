import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/widgets/common.dart';
import '../../scanner/data/open_food_facts_config.dart';
import '../data/backup_service.dart';
import 'tiny_plates_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CornucopiaPage(
      title: 'Settings',
      leading: HeaderIconButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onPressed: () => context.pop(),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _Header('Finance'),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export JSON for Finance App'),
            subtitle: const Text('Pending purchases as a v1 ledger payload'),
            onTap: () => _run(context, () async {
              final n = await ref
                  .read(financeExportServiceProvider)
                  .exportPending();
              return n == 0
                  ? 'Nothing new to export.'
                  : 'Exported $n purchase${n == 1 ? '' : 's'}.';
            }),
          ),
          const _Header('Community price packs'),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Export price pack'),
            subtitle: const Text(
              'Share your logged supermarket prices as JSON',
            ),
            onTap: () => _run(context, () async {
              final n = await ref.read(backupServiceProvider).exportPricePack();
              return 'Exported $n price observation${n == 1 ? '' : 's'}.';
            }),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Import price pack'),
            subtitle: const Text('Merge prices from a .json pack'),
            onTap: () => _run(context, () async {
              final r = await ref.read(backupServiceProvider).importPricePack();
              if (r == null) return null;
              return 'Imported ${r.imported} price${r.imported == 1 ? '' : 's'}'
                  '${r.skipped > 0 ? ' (${r.skipped} skipped)' : ''}.';
            }),
          ),
          const _Header('Backup'),
          ListTile(
            leading: const Icon(Icons.save_alt),
            title: const Text('Export database backup'),
            subtitle: const Text('Your data, without recipe photos'),
            onTap: () => _run(context, () async {
              await ref.read(backupServiceProvider).exportDatabase();
              return null;
            }),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore from backup'),
            subtitle: const Text('Replaces all current data'),
            onTap: () => _restore(context, ref),
          ),
          const _Header('Demo'),
          ListTile(
            leading: const Icon(Icons.science_outlined),
            title: const Text('Load sample data'),
            subtitle: const Text('Adds demo items, prices and recipes'),
            onTap: () => _run(context, () async {
              final added = await ref.read(sampleDataServiceProvider).load();
              return added
                  ? 'Sample data loaded.'
                  : 'Sample data is already loaded.';
            }),
          ),
          const _Header('Open Food Facts'),
          Consumer(
            builder: (context, ref, _) {
              final configAsync = ref.watch(openFoodFactsConfigProvider);
              return configAsync.when(
                data: (config) => ListTile(
                  leading: const Icon(Icons.public_outlined),
                  title: const Text('Region priority'),
                  subtitle: Text(
                    config.regions.map((r) => r.displayName).join(' → '),
                  ),
                  onTap: () => _showRegionPicker(context, ref, config),
                ),
                loading: () => const ListTile(
                  leading: Icon(Icons.public_outlined),
                  title: Text('Region priority'),
                  subtitle: Text('Loading…'),
                ),
                error: (_, _) => ListTile(
                  leading: const Icon(Icons.public_outlined),
                  title: const Text('Region priority'),
                  subtitle: const Text('Error loading config'),
                  onTap: () => _showRegionPicker(context, ref, OpenFoodFactsConfig.defaultConfig),
                ),
              );
            },
          ),
          const _Header('Online recipes'),
          const TinyPlatesSettingsSection(),
          const _Header('About'),
          ListTile(
            leading: const Icon(Icons.gavel_outlined),
            title: const Text('Cornucopia · Apache-2.0'),
            subtitle: const Text(
              'Free software. Offline-first, no accounts. Online recipes are '
              'optional and off until you add a key.\nOpen source licenses',
            ),
            isThreeLine: true,
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Cornucopia',
              applicationLegalese: 'Licensed under the Apache License 2.0',
            ),
          ),
        ],
      ),
    );
  }

  /// Runs [action], showing its returned message (or the error) in a snackbar.
  Future<void> _run(
    BuildContext context,
    Future<String?> Function() action,
  ) async {
    try {
      final msg = await action();
      if (context.mounted && msg != null) showSnack(context, msg);
    } on FormatException catch (e) {
      if (context.mounted) showSnack(context, e.message);
    } catch (e) {
      if (context.mounted) showSnack(context, 'Something went wrong: $e');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final String? path;
    try {
      path = await ref.read(backupServiceProvider).pickBackupFile();
    } on FormatException catch (e) {
      if (context.mounted) showSnack(context, e.message);
      return;
    }
    if (path == null || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Replace all data?'),
        content: const Text(
          'Your current pantry, recipes, prices and ledger will be replaced by the backup. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Restore',
              style: TextStyle(color: CornucopiaColors.terracotta),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // Close the live DB, swap the file, then reopen via a fresh provider state.
    final db = ref.read(databaseProvider);
    await db.close();
    Object? error;
    try {
      await BackupService.replaceDatabaseFile(path);
    } catch (e) {
      error = e;
    } finally {
      // Reopen whatever happened; a closed database breaks every screen.
      ref.read(databaseReopenProvider.notifier).bump();
    }
    if (context.mounted) {
      context.go('/pantry');
      showSnack(
        context,
        error == null ? 'Backup restored.' : 'Could not restore: $error',
      );
    }
  }
}
/// Shows a dialog to reorder Open Food Facts region priorities.
Future<void> _showRegionPicker(
  BuildContext context,
  WidgetRef ref,
  OpenFoodFactsConfig currentConfig,
) async {
  final regions = List<OffRegion>.from(currentConfig.regions);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Region priority'),
        content: SizedBox(
          width: 300,
          child: ReorderableListView(
            shrinkWrap: true,
            children: [
              for (int i = 0; i < regions.length; i++)
                ListTile(
                  key: ValueKey(regions[i]),
                  leading: Icon(Icons.drag_handle, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  title: Text(regions[i].displayName),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      if (regions.length > 1) {
                        setState(() => regions.removeAt(i));
                      }
                    },
                  ),
                ),
            ],
            onReorderItem: (int oldIndex, int newIndex) {
              setState(() {
                final item = regions.removeAt(oldIndex);
                regions.insert(newIndex, item);
              });
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('openFoodFactsConfig', OpenFoodFactsConfig(regions: regions).toJson());
              // Invalidate the config provider to reload
              ref.invalidate(openFoodFactsConfigProvider);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: CornucopiaColors.primary,
        fontWeight: FontWeight.w700,
        fontSize: 12,
        letterSpacing: 1.1,
      ),
    ),
  );
}
