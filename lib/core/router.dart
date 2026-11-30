import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/ledger/presentation/ledger_screen.dart';
import '../features/pantry/presentation/item_detail_screen.dart';
import '../features/pantry/presentation/pantry_screen.dart';
import '../features/recipes/presentation/recipe_detail_screen.dart';
import '../features/recipes/presentation/recipe_editor_screen.dart';
import '../features/recipes/presentation/recipes_screen.dart';
import '../features/scanner/domain/receipt_models.dart';
import '../features/scanner/presentation/dual_scanner_screen.dart';
import '../features/scanner/presentation/receipt_review_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shopping/presentation/shopping_screen.dart';
import '../features/splash/splash_screen.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter buildRouter({String initialLocation = '/splash'}) => GoRouter(
      navigatorKey: _rootKey,
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const CornucopiaSplashScreen()),
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/pantry',
                builder: (_, _) => const PantryScreen(),
                routes: [
                  GoRoute(
                    path: 'item/:id',
                    builder: (_, s) => ItemDetailScreen(itemId: int.parse(s.pathParameters['id']!)),
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/recipes',
                builder: (_, _) => const RecipesScreen(),
                routes: [
                  // Full-screen (no tab bar), as in the cooking-mode mockup.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const RecipeEditorScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) => RecipeDetailScreen(recipeId: int.parse(s.pathParameters['id']!)),
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/shop', builder: (_, _) => const ShoppingScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/ledger', builder: (_, _) => const LedgerScreen()),
            ]),
          ],
        ),
        GoRoute(
          path: '/scan',
          parentNavigatorKey: _rootKey,
          builder: (_, _) => const DualScannerScreen(),
          routes: [
            GoRoute(
              path: 'review',
              parentNavigatorKey: _rootKey,
              // The parsed receipt is passed in memory; a cold start has none.
              redirect: (_, s) => s.extra is ParsedReceipt ? null : '/scan',
              builder: (_, s) => ReceiptReviewScreen(receipt: s.extra! as ParsedReceipt),
            ),
          ],
        ),
        GoRoute(
          path: '/settings',
          parentNavigatorKey: _rootKey,
          builder: (_, _) => const SettingsScreen(),
        ),
      ],
    );

/// Four-tab shell: Pantry, Recipes, Shop, Ledger.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.kitchen_outlined),
              selectedIcon: Icon(Icons.kitchen),
              label: 'Pantry',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Recipes',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_cart_outlined),
              selectedIcon: Icon(Icons.shopping_cart),
              label: 'Shop',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Ledger',
            ),
          ],
        ),
      );
}
