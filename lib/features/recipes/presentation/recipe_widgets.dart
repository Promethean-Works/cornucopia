import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../core/theme/cornucopia_theme.dart';

/// Recipe photo from local storage, or a themed placeholder when none is set.
class RecipeImage extends StatelessWidget {
  const RecipeImage({super.key, this.path, this.height = 180});
  final String? path;
  final double height;

  /// Set in `main()`; where picked photos are copied to (`recipe_images/`).
  static String? documentsDir;

  /// The stored path is absolute, and iOS moves the app's container on update,
  /// so a missing file is looked for by name in the current one.
  static File? resolve(String? path) {
    if (path == null) return null;
    final stored = File(path);
    if (stored.existsSync() || documentsDir == null) return stored;
    return File(p.join(documentsDir!, 'recipe_images', p.basename(path)));
  }

  @override
  Widget build(BuildContext context) {
    final file = resolve(path);
    if (file != null && file.existsSync()) {
      return Image.file(
        file,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2D6A4F), Color(0xFF52B788)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(
        Icons.restaurant_menu,
        size: 56,
        color: Color(0x99FAF9F6),
      ),
    );
  }
}

class RecipeMatchPill extends StatelessWidget {
  const RecipeMatchPill({
    super.key,
    required this.percent,
    required this.inStock,
    required this.total,
  });
  final int percent;
  final int inStock;
  final int total;

  @override
  Widget build(BuildContext context) {
    final label = percent == 100
        ? '100% Match ($inStock/$total in stock)'
        : '$inStock/$total in stock';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE6BFE3CF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          label,
          style: const TextStyle(
            color: CornucopiaColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
