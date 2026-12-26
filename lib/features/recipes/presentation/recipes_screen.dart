import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../domain/recipe_models.dart';
import 'online_recipes_tab.dart';
import 'recipe_widgets.dart';

enum RecipeFilter { all, cookable, expiring }

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  RecipeFilter _filter = RecipeFilter.all;
  bool _searching = false;
  bool _online = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipeMatchesProvider);
    return CornucopiaPage(
      title: 'Smart Recipes',
      subtitle: const Text('Based on your current pantry'),
      actions: [
        if (!_online) ...[
          HeaderIconButton(
            icon: _searching ? Icons.close : Icons.search,
            tooltip: 'Search',
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
          ),
          PopupMenuButton<RecipeFilter>(
            icon: const Icon(Icons.filter_list, color: CornucopiaColors.canvas),
            tooltip: 'Filter',
            initialValue: _filter,
            onSelected: (f) => setState(() => _filter = f),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: RecipeFilter.all,
                child: Text('All recipes'),
              ),
              PopupMenuItem(
                value: RecipeFilter.cookable,
                child: Text('Cookable now (100%)'),
              ),
              PopupMenuItem(
                value: RecipeFilter.expiring,
                child: Text('Uses expiring items'),
              ),
            ],
          ),
        ],
      ],
      floatingActionButton: _online
          ? null
          : FloatingActionButton.extended(
              heroTag: 'fab_recipes',
              onPressed: () => context.push('/recipes/new'),
              icon: const Icon(Icons.add),
              label: const Text('New recipe'),
            ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.menu_book_outlined),
                  label: Text('My recipes'),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.travel_explore),
                  label: Text('Online'),
                ),
              ],
              selected: {_online},
              // The search box is rebuilt empty, so drop its filter too.
              onSelectionChanged: (s) => setState(() {
                _online = s.first;
                _searching = false;
                _query = '';
              }),
            ),
          ),
          if (_online) const Expanded(child: OnlineRecipesTab()),
          if (!_online && _searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search recipes',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
          if (!_online)
            Expanded(
              child: recipes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text('Could not load recipes: $e')),
                data: (all) {
                  final visible = all.where((m) {
                    if (_query.isNotEmpty &&
                        !m.recipe.title.toLowerCase().contains(_query)) {
                      return false;
                    }
                    return switch (_filter) {
                      RecipeFilter.all => true,
                      RecipeFilter.cookable => m.matchPercentage == 100,
                      RecipeFilter.expiring => m.usesExpiringSoon,
                    };
                  }).toList();
                  if (visible.isEmpty) {
                    return EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: all.isEmpty
                          ? 'No recipes yet'
                          : 'No recipes match',
                      message: all.isEmpty
                          ? 'Create a recipe from your pantry items, or load sample data from Settings.'
                          : null,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (_, i) => _RecipeCard(match: visible[i]),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _RecipeCard extends ConsumerWidget {
  const _RecipeCard({required this.match});
  final RecipeMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = match.recipe;
    return Card(
      child: InkWell(
        onTap: () => context.push('/recipes/${r.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                RecipeImage(path: r.imagePath),
                Positioned(
                  left: 12,
                  top: 12,
                  child: RecipeMatchPill(
                    percent: match.matchPercentage,
                    inStock: match.inStockIngredients,
                    total: match.totalIngredients,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: Theme.of(context).textTheme.titleLarge),
                  if (match.usesExpiringSoon) ...[
                    const SizedBox(height: 8),
                    const StatusPill(
                      'Uses Expiring Items',
                      tone: PillTone.terracotta,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Meta(icon: Icons.schedule, text: '${r.prepMinutes} min'),
                      _Meta(
                        icon: Icons.euro,
                        text: '${formatEur(match.costPerServing)} / serving',
                      ),
                    ],
                  ),
                  if (match.missingCount > 0) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.add),
                        label: Text(
                          'Add Missing (${match.missingCount}) to List',
                        ),
                        onPressed: () async {
                          final n = await ref
                              .read(recipeRepositoryProvider)
                              .addMissingToShoppingList(r.id);
                          if (context.mounted) {
                            showSnack(
                              context,
                              'Added $n ingredient${n == 1 ? '' : 's'} to your shopping list.',
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: CornucopiaColors.mutedInk),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(color: CornucopiaColors.ink, fontSize: 15),
      ),
    ],
  );
}
