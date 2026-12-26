import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'core/database/app_database.dart';
import 'core/providers.dart';
import 'core/router.dart';
import 'core/theme/cornucopia_theme.dart';
import 'features/recipes/presentation/recipe_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbPath = await AppDatabase.defaultPath();
  RecipeImage.documentsDir = p.dirname(dbPath);
  runApp(
    ProviderScope(
      overrides: [databasePathProvider.overrideWithValue(dbPath)],
      child: const CornucopiaApp(),
    ),
  );
}

class CornucopiaApp extends StatefulWidget {
  const CornucopiaApp({super.key, this.initialLocation = '/splash'});
  final String initialLocation;

  @override
  State<CornucopiaApp> createState() => _CornucopiaAppState();
}

class _CornucopiaAppState extends State<CornucopiaApp> {
  late final _router = buildRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Cornucopia',
        debugShowCheckedModeBanner: false,
        theme: CornucopiaTheme.light(),
        routerConfig: _router,
      );
}
