import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/widgets/common.dart';
import '../../recipes/data/tiny_plates_service.dart';

/// Settings for the optional Tiny Plates online recipes: the API key, a
/// connection test and this device's request count.
class TinyPlatesSettingsSection extends ConsumerStatefulWidget {
  const TinyPlatesSettingsSection({super.key});

  @override
  ConsumerState<TinyPlatesSettingsSection> createState() =>
      _TinyPlatesSettingsSectionState();
}

class _TinyPlatesSettingsSectionState
    extends ConsumerState<TinyPlatesSettingsSection> {
  bool _testing = false;

  @override
  Widget build(BuildContext context) {
    final apiKey = ref.watch(tinyPlatesApiKeyProvider);
    final usage = ref.watch(tinyPlatesUsageProvider).value;
    final key = apiKey.value;

    if (apiKey.isLoading) {
      return const ListTile(
        leading: Icon(Icons.travel_explore),
        title: Text('Tiny Plates'),
        subtitle: Text('Loading…'),
      );
    }

    if (key == null) {
      return ListTile(
        leading: const Icon(Icons.travel_explore),
        title: const Text('Add Tiny Plates API key'),
        subtitle: const Text(
          'Off. Turns on online recipe search. Your searches and key go to '
          'tinyplates.dev; your pantry stays on this device.',
        ),
        isThreeLine: true,
        onTap: _editKey,
      );
    }

    final blockedUntil = usage?.blockedUntil;
    final blockedBy = usage?.blockedBy;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.key_outlined),
          title: const Text('Tiny Plates API key'),
          subtitle: Text('${_masked(key)} · stored on this device'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Remove key',
            onPressed: _removeKey,
          ),
          onTap: _editKey,
        ),
        ListTile(
          leading: _testing
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.wifi_tethering),
          title: const Text('Test connection'),
          subtitle: const Text('Uses one request'),
          onTap: _testing ? null : _test,
        ),
        ListTile(
          leading: const Icon(Icons.data_usage),
          title: Text(
            'Requests from this device today: ${usage?.requestsToday ?? 0}',
          ),
          subtitle: Text(
            [
              if (blockedUntil != null)
                '${blockedBy == null ? 'Rate limited' : 'The ${blockedBy.label} limit is reached'}'
                    ' until ${TimeOfDay.fromDateTime(blockedUntil).format(context)}.',
              'The free plan allows 50 a day and 300 a week across all your '
                  'devices; your exact use is at tinyplates.dev/console/usage.',
            ].join('\n'),
          ),
          isThreeLine: true,
        ),
      ],
    );
  }

  static String _masked(String key) => key.length <= 8
      ? '••••'
      : '${key.substring(0, 3)}…${key.substring(key.length - 4)}';

  Future<void> _editKey() async {
    final controller = TextEditingController();
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tiny Plates API key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Get a free key at tinyplates.dev. It is kept in this '
              'device\'s secure storage and never included in backups.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'API key',
                hintText: 'rd_…',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved == null || saved.isEmpty) return;
    await ref.read(tinyPlatesApiKeyProvider.notifier).save(saved);
    if (mounted) {
      showSnack(context, 'Key saved. Use Test connection to check it.');
    }
  }

  Future<void> _removeKey() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove the API key?'),
        content: const Text(
          'Online recipe search turns off. Recipes you imported stay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: CornucopiaColors.terracotta),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(tinyPlatesApiKeyProvider.notifier).clear();
    if (mounted) showSnack(context, 'Key removed.');
  }

  Future<void> _test() async {
    final service = ref.read(tinyPlatesServiceProvider);
    if (service == null) return;
    setState(() => _testing = true);
    String message;
    try {
      await service.checkConnection();
      message = 'Connected to Tiny Plates.';
    } on TinyPlatesAuthException catch (e) {
      message = 'The key was refused: ${e.message}';
    } on TinyPlatesException catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _testing = false);
    showSnack(context, message);
  }
}
