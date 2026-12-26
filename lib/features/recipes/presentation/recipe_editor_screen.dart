import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../data/recipe_repository.dart';
import 'recipe_widgets.dart';

class _Row {
  Item? item;
  final qty = TextEditingController();
}

class RecipeEditorScreen extends ConsumerStatefulWidget {
  const RecipeEditorScreen({super.key});

  @override
  ConsumerState<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends ConsumerState<RecipeEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _minutes = TextEditingController(text: '30');
  final _servings = TextEditingController(text: '2');
  final _steps = TextEditingController();
  final _rows = <_Row>[_Row()];
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _minutes, _servings, _steps]) {
      c.dispose();
    }
    for (final r in _rows) {
      r.qty.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;
    // Copy into app storage so the photo outlives the picker's temp file.
    final dir = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'recipe_images'),
    );
    await dir.create(recursive: true);
    final dest = p.join(
      dir.path,
      '${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}',
    );
    await File(picked.path).copy(dest);
    setState(() => _imagePath = dest);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    // One entry per item: two rows of the same one would each be checked
    // against the whole stock.
    final quantities = <int, double>{};
    for (final r in _rows) {
      if (r.item == null) continue;
      final qty = parseDecimal(r.qty.text) ?? 0;
      if (qty <= 0) {
        showSnack(context, 'Enter a quantity for ${r.item!.name}.');
        return;
      }
      quantities[r.item!.id] = (quantities[r.item!.id] ?? 0) + qty;
    }
    final ingredients = [
      for (final e in quantities.entries) RecipeDraftIngredient(e.key, e.value),
    ];
    if (ingredients.isEmpty) {
      showSnack(context, 'Add at least one ingredient with a quantity.');
      return;
    }
    setState(() => _saving = true);
    final id = await ref
        .read(recipeRepositoryProvider)
        .createRecipe(
          title: _title.text,
          prepMinutes: int.parse(_minutes.text.trim()),
          servings: int.parse(_servings.text.trim()),
          steps: _steps.text
              .split('\n')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList(),
          ingredients: ingredients,
          imagePath: _imagePath,
        );
    if (mounted) context.pushReplacement('/recipes/$id');
  }

  @override
  Widget build(BuildContext context) {
    final items =
        ref.watch(pantryEntriesProvider).value?.map((e) => e.item).toList() ??
        const <Item>[];
    String? positiveInt(String? v) {
      final n = int.tryParse((v ?? '').trim());
      return n == null || n <= 0 ? 'Enter a whole number' : null;
    }

    return CornucopiaPage(
      title: 'New recipe',
      leading: HeaderIconButton(
        icon: Icons.arrow_back,
        onPressed: () => context.pop(),
      ),
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save recipe'),
          ),
        ),
      ),
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    RecipeImage(path: _imagePath, height: 150),
                    const Positioned(
                      right: 8,
                      bottom: 8,
                      child: StatusPill(
                        'Choose photo',
                        tone: PillTone.neutral,
                        icon: Icons.photo_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prep minutes',
                    ),
                    validator: positiveInt,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Servings'),
                    validator: positiveInt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const Text(
                'Add pantry items first; recipes are built from your item catalog.',
                style: TextStyle(color: CornucopiaColors.mutedInk),
              ),
            for (var i = 0; i < _rows.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<Item>(
                        initialValue: _rows[i].item,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Item'),
                        items: [
                          for (final it in items)
                            DropdownMenuItem(
                              value: it,
                              child: Text(
                                it.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _rows[i].item = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _rows[i].qty,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              'Qty (${_rows[i].item?.baseUnit.label ?? '…'})',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _rows.length == 1
                          ? null
                          : () =>
                                setState(() => _rows.removeAt(i).qty.dispose()),
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add ingredient'),
              onPressed: () => setState(() => _rows.add(_Row())),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _steps,
              minLines: 4,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Instructions',
                helperText: 'One step per line',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
