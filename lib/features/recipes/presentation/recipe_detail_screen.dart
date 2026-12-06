import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../domain/recipe_models.dart';
import 'recipe_widgets.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});
  final int recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  final _ticked = <int>{}; // item ids ticked while cooking

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(recipeMatchProvider(widget.recipeId));
    final match = async.value;

    if (async.hasValue && match == null) {
      return CornucopiaPage(
        title: 'Recipe',
        leading: HeaderIconButton(
          icon: Icons.arrow_back,
          onPressed: () => context.pop(),
        ),
        child: const EmptyState(
          icon: Icons.search_off,
          title: 'Recipe not found',
        ),
      );
    }

    return CornucopiaPage(
      title: match?.recipe.title ?? '',
      subtitle: const Text('Cooking Mode & Ingredients'),
      leading: HeaderIconButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onPressed: () => context.pop(),
      ),
      actions: [
        if (match != null)
          PopupMenuButton<String>(
            iconColor: CornucopiaColors.canvas,
            onSelected: (_) => _delete(match),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Delete recipe')),
            ],
          ),
      ],
      bottomBar: match == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  icon: const Icon(Icons.soup_kitchen_outlined),
                  label: const Text('Cooked This (Deduct Stock)'),
                  onPressed: () => _cook(match),
                ),
              ),
            ),
      child: match == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  children: [
                    RecipeImage(path: match.recipe.imagePath, height: 220),
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: StatusPill(
                        '${match.recipe.prepMinutes} min · ${match.recipe.servings} servings · '
                        '${formatEur(match.costPerServing)}/serving',
                        tone: PillTone.neutral,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _IngredientsCard(
                        match: match,
                        ticked: _ticked,
                        onToggle: (id) => setState(
                          () => _ticked.contains(id)
                              ? _ticked.remove(id)
                              : _ticked.add(id),
                        ),
                        onAddMissing: () async {
                          final n = await ref
                              .read(recipeRepositoryProvider)
                              .addMissingToShoppingList(match.recipe.id);
                          if (!mounted) return;
                          showSnack(
                            this.context,
                            'Added $n ingredient${n == 1 ? '' : 's'} to your cart.',
                          );
                        },
                      ),
                      if (match.steps.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _StepsCard(steps: match.steps),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _cook(RecipeMatch match) async {
    final short = match.ingredients.where((i) => !i.hasEnough).toList();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cooked this?'),
        content: Text(
          short.isEmpty
              ? 'Ingredients will be deducted from your pantry (oldest batches first).'
              : 'You\'re short on ${short.map((e) => e.item.name).join(', ')}. '
                    'Available stock will be deducted (oldest batches first).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deduct stock'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(recipeRepositoryProvider).cook(match.recipe.id);
    if (mounted) {
      showSnack(context, 'Stock updated. Enjoy your ${match.recipe.title}!');
    }
  }

  Future<void> _delete(RecipeMatch match) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete ${match.recipe.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(recipeRepositoryProvider).deleteRecipe(match.recipe.id);
    if (mounted) context.pop();
  }
}

class _IngredientsCard extends StatelessWidget {
  const _IngredientsCard({
    required this.match,
    required this.ticked,
    required this.onToggle,
    required this.onAddMissing,
  });

  final RecipeMatch match;
  final Set<int> ticked;
  final ValueChanged<int> onToggle;
  final VoidCallback onAddMissing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ingredients',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: CornucopiaColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final line in match.ingredients)
              InkWell(
                onTap: () => onToggle(line.item.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: ticked.contains(line.item.id),
                        onChanged: (_) => onToggle(line.item.id),
                      ),
                      Expanded(
                        child: Text(
                          '${line.item.name} - ${formatQty(line.requiredQty, line.item.baseUnit)}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      _statusPill(line),
                    ],
                  ),
                ),
              ),
            if (match.missingCount > 0)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text('Add Missing (${match.missingCount}) to Cart'),
                  onPressed: onAddMissing,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusPill(IngredientLine line) => switch (line.status) {
    IngredientStatus.missing =>
      line.availableQty > 0
          ? StatusPill(
              'Short (${formatQty(line.availableQty, line.item.baseUnit)})',
              tone: PillTone.gold,
            )
          : const StatusPill('Missing', tone: PillTone.gold),
    IngredientStatus.expiring => StatusPill(
      line.soonestExpiryDays! <= 0
          ? 'Expires today'
          : 'Expires in ${line.soonestExpiryDays}d',
      tone: PillTone.terracotta,
    ),
    IngredientStatus.inStock => StatusPill(
      'In Stock (${formatQty(line.availableQty, line.item.baseUnit)})',
      tone: PillTone.sage,
    ),
  };
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.steps});
  final List<String> steps;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instructions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: CornucopiaColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: CornucopiaColors.primary,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: CornucopiaColors.canvas,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: const TextStyle(fontSize: 16, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
