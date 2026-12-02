import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Receipt photos carry personal data (name, tax number, purchases), so the
/// app keeps none of them: once a scan is done they are deleted.
class PhotoCleanup {
  /// Deletes [paths] that live in the app's temporary/cache storage - the
  /// camera's captures and the picker's copies. A file anywhere else (the
  /// user's own gallery original) is never touched.
  static Future<int> deleteTemporary(
    Iterable<String> paths, {
    List<String>? tempRoots,
  }) async {
    final roots = tempRoots ?? await _roots();
    var deleted = 0;
    for (final path in paths) {
      try {
        final file = File(path);
        if (!file.existsSync()) continue;
        final real = file.resolveSymbolicLinksSync();
        if (roots.any((r) => real.startsWith('$r${Platform.pathSeparator}'))) {
          await file.delete();
          deleted++;
        }
      } catch (_) {
        // Best effort: a file that cannot be removed now goes with the cache.
      }
    }
    return deleted;
  }

  static Future<List<String>> _roots() async {
    final roots = <String>{};
    for (final dir in [Directory.systemTemp, await getTemporaryDirectory()]) {
      try {
        roots.add(dir.resolveSymbolicLinksSync());
      } catch (_) {}
    }
    return roots.toList();
  }
}
