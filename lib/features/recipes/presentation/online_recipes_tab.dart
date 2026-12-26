import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/tiny_plates_repository.dart';
import '../data/tiny_plates_service.dart';
import '../domain/tiny_plates_models.dart';
import 'recipe_widgets.dart';

/// Search Tiny Plates recipes, see how much of each the pantry covers, and
/// import one as a local recipe. Off until a key is saved in Settings.
class OnlineRecipesTab extends ConsumerStatefulWidget {
  const OnlineRecipesTab({super.key});

  @override
  ConsumerState<OnlineRecipesTab> createState() => _OnlineRecipesTabState();
}

class _OnlineRecipesTabState extends ConsumerState<OnlineRecipesTab> {
  final _query = TextEditingController();
  final _without = <TinyPlatesAllergen>{};
  Future<List<TinyPlatesRecipeMatch>>? _results;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// Searches only on submit, not per keystroke: each search can cost a
  /// request against the user's quota.
  void _search() {
    final repo = ref.read(tinyPlatesRepositoryProvider);
    final query = _query.text.trim();
    if (repo == null || query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _results = repo.searchAndMatch(query: query, without: _without.toList());
    });
  }

  @override
  Widget build(BuildContext context) {
    final apiKey = ref.watch(tinyPlatesApiKeyProvider);
    // Watched so it is loaded by the first submit, not started by it.
    ref.watch(tinyPlatesRepositoryProvider);
    if (apiKey.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (apiKey.value == null) {
      return EmptyState(
        icon: Icons.travel_explore,
        title: 'Online recipes are off',
        message:
            'Add a free Tiny Plates API key in Settings to search recipes '
            'online. Only your search words are sent; your pantry stays on '
            'this device.',
        action: FilledButton(
          onPressed: () => context.push('/settings'),
          child: const Text('Open Settings'),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search Tiny Plates, e.g. lentil soup',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: _without.isNotEmpty,
                label: Text('${_without.length}'),
                child: IconButton(
                  icon: const Icon(Icons.no_food_outlined),
                  tooltip: 'Leave out allergens',
                  onPressed: _pickAllergens,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildResults() {
    final results = _results;
    if (results == null) {
      return const EmptyState(
        icon: Icons.manage_search,
        title: 'Search online recipes',
        message:
            'Results show how much of each recipe your pantry already has.',
      );
    }
    return FutureBuilder<List<TinyPlatesRecipeMatch>>(
      future: results,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          final e = snap.error;
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Search failed',
            message: e is TinyPlatesException
                ? e.message
                : 'Something went wrong: $e',
          );
        }
        final matches = snap.data ?? const [];
        if (matches.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off,
            title: 'No recipes found',
          );
        }
        final disclaimer = matches
            .map((m) => m.recipe.allergenDisclaimer)
            .whereType<String>()
            .firstOrNull;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            for (final m in matches) ...[
              _OnlineRecipeCard(match: m, onTap: () => _showDetails(m)),
              const SizedBox(height: 12),
            ],
            if (disclaimer != null) _AllergenDisclaimer(disclaimer),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Recipes from tinyplates.dev.',
                style: TextStyle(color: CornucopiaColors.mutedInk),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickAllergens() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Leave out recipes containing',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in TinyPlatesAllergen.values)
                    FilterChip(
                      label: Text(a.label),
                      selected: _without.contains(a),
                      onSelected: (on) {
                        setSheet(
                          () => on ? _without.add(a) : _without.remove(a),
                        );
                        setState(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Allergen data can be incomplete. Always check the label.',
                style: TextStyle(color: CornucopiaColors.mutedInk),
              ),
            ],
          ),
        ),
      ),
    );
    if (_results != null) _search();
  }

  Future<void> _showDetails(TinyPlatesRecipeMatch match) async {
    final imported = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _OnlineRecipeSheet(match: match),
    );
    if (imported != null && mounted) context.push('/recipes/$imported');
  }
}

class _OnlineRecipeCard extends StatelessWidget {
  const _OnlineRecipeCard({required this.match, required this.onTap});
  final TinyPlatesRecipeMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = match.recipe;
    final allergens = r.presentAllergens;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecipeMatchPill(
                percent: match.matchPercentage,
                inStock: match.inStock.length,
                total: match.total,
              ),
              const SizedBox(height: 10),
              Text(r.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  if (r.totalTimeSeconds != null)
                    _Meta(Icons.schedule, '${r.totalMinutes} min'),
                  if (r.servings != null)
                    _Meta(Icons.people_outline, '${r.servings} servings'),
                  if (r.sourceUrl != null)
                    _Meta(Icons.link, Uri.tryParse(r.sourceUrl!)?.host ?? ''),
                ],
              ),
              if (allergens.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Contains: ${allergens.map((a) => a.label).join(', ')}',
                  style: const TextStyle(color: CornucopiaColors.terracotta),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OnlineRecipeSheet extends ConsumerStatefulWidget {
  const _OnlineRecipeSheet({required this.match});
  final TinyPlatesRecipeMatch match;

  @override
  ConsumerState<_OnlineRecipeSheet> createState() => _OnlineRecipeSheetState();
}

class _OnlineRecipeSheetState extends ConsumerState<_OnlineRecipeSheet> {
  bool _importing = false;

  Future<void> _import() async {
    final repo = ref.read(tinyPlatesRepositoryProvider);
    if (repo == null) return;
    setState(() => _importing = true);
    try {
      final result = await repo.importRecipe(widget.match.recipe);
      if (!mounted) return;
      final parts = [
        'Recipe imported.',
        if (result.createdItems.isNotEmpty)
          'Added ${result.createdItems.length} new pantry item'
              '${result.createdItems.length == 1 ? '' : 's'}.',
        if (result.checkQuantity.isNotEmpty)
          'Check the amounts for ${result.checkQuantity.join(', ')}.',
      ];
      showSnack(context, parts.join(' '));
      Navigator.pop(context, result.recipeId);
    } catch (e) {
      if (!mounted) return;
      setState(() => _importing = false);
      showSnack(context, 'Could not import: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.match;
    final r = m.recipe;
    final missing = m.missing.toSet();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(r.title, style: Theme.of(context).textTheme.headlineSmall),
          if (r.description != null) ...[
            const SizedBox(height: 8),
            Text(r.description!),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: RecipeMatchPill(
              percent: m.matchPercentage,
              inStock: m.inStock.length,
              total: m.total,
            ),
          ),
          const SizedBox(height: 16),
          Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final ing in r.ingredients)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                ing.optional
                    ? Icons.remove_circle_outline
                    : missing.contains(ing)
                    ? Icons.radio_button_unchecked
                    : Icons.check_circle,
                color: ing.optional || missing.contains(ing)
                    ? CornucopiaColors.mutedInk
                    : CornucopiaColors.primary,
              ),
              title: Text(ing.display),
              subtitle: ing.optional ? const Text('Optional') : null,
            ),
          const SizedBox(height: 8),
          Text(
            '${r.instructions.length} step${r.instructions.length == 1 ? '' : 's'}'
            '${r.totalTimeSeconds != null ? ' · ${r.totalMinutes} min' : ''}',
            style: const TextStyle(color: CornucopiaColors.mutedInk),
          ),
          if (r.presentAllergens.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Contains: ${r.presentAllergens.map((a) => a.label).join(', ')}',
              style: const TextStyle(color: CornucopiaColors.terracotta),
            ),
          ],
          if (r.allergenDisclaimer != null)
            _AllergenDisclaimer(r.allergenDisclaimer!),
          if (r.sourceUrl != null) ...[
            const SizedBox(height: 12),
            Text(
              'Source${r.authorName != null ? ' (${r.authorName})' : ''}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            SelectableText(r.sourceUrl!),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            icon: _importing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download),
            label: const Text('Import to my recipes'),
            onPressed: _importing ? null : _import,
          ),
          const SizedBox(height: 6),
          const Text(
            'Ingredients you don\'t have yet are added to your pantry with no '
            'stock, so the recipe can track them.',
            style: TextStyle(color: CornucopiaColors.mutedInk),
          ),
        ],
      ),
    );
  }
}

class _AllergenDisclaimer extends StatelessWidget {
  const _AllergenDisclaimer(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: const TextStyle(color: CornucopiaColors.mutedInk, fontSize: 13),
    ),
  );
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: CornucopiaColors.mutedInk),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(color: CornucopiaColors.ink)),
    ],
  );
}
