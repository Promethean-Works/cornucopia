import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../database/tables.dart';
import '../theme/cornucopia_theme.dart';

const pantrySections = ['Fridge', 'Freezer', 'Pantry', 'Household'];

IconData sectionIcon(String section) => switch (section) {
      'Fridge' => Icons.kitchen_outlined,
      'Freezer' => Icons.ac_unit,
      'Household' => Icons.cleaning_services_outlined,
      _ => Icons.inventory_2_outlined,
    };

IconData categoryIcon(FinanceCategory c) => switch (c) {
      FinanceCategory.groceriesFood => Icons.restaurant_outlined,
      FinanceCategory.groceriesBeverages => Icons.local_drink_outlined,
      FinanceCategory.householdCleaning => Icons.cleaning_services_outlined,
      FinanceCategory.personalCare => Icons.spa_outlined,
      FinanceCategory.petSupplies => Icons.pets_outlined,
      FinanceCategory.healthPharmacy => Icons.medication_outlined,
      FinanceCategory.snacksTreats => Icons.cookie_outlined,
      FinanceCategory.alcohol => Icons.wine_bar_outlined,
      FinanceCategory.other => Icons.category_outlined,
    };

enum PillTone { sage, gold, terracotta, neutral }

/// Small rounded status label (`5d left`, `Low Stock`, `Best Price`, ...).
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = PillTone.sage, this.icon});

  final String label;
  final PillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      PillTone.sage => (const Color(0xFFBFE3CF), CornucopiaColors.primary),
      PillTone.gold => (CornucopiaColors.gold, const Color(0xFF3B2A12)),
      PillTone.terracotta => (CornucopiaColors.terracotta, Colors.white),
      PillTone.neutral => (const Color(0xFFEDEAE0), CornucopiaColors.ink),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forest-green header with a rounded cream content sheet, as in the mockups.
class CornucopiaPage extends StatelessWidget {
  const CornucopiaPage({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomBar,
  });

  final String title;
  final Widget? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget child;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CornucopiaColors.primary,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        bottomNavigationBar: bottomBar,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ?leading,
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: leading == null ? 12 : 4, top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: text.headlineMedium?.copyWith(
                                color: CornucopiaColors.canvas,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 8),
                              DefaultTextStyle.merge(
                                style: TextStyle(
                                  color: CornucopiaColors.canvas.withValues(alpha: 0.75),
                                  fontSize: 15,
                                ),
                                child: subtitle!,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                // A Material, not a ColoredBox, so list tiles on the page can
                // paint their ink splashes on it.
                child: Material(
                  color: CornucopiaColors.canvas,
                  child: SizedBox.expand(child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header icon button tinted for the green header.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, required this.icon, required this.onPressed, this.tooltip});

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(icon),
        color: CornucopiaColors.canvas,
        tooltip: tooltip,
        onPressed: onPressed,
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  // Scrollable so it never overflows when little height is left (small
  // phones, the keyboard open).
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: CornucopiaColors.sage),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: CornucopiaColors.mutedInk)),
              ],
              if (action != null) ...[const SizedBox(height: 20), action!],
            ],
          ),
        ),
      );
}

void showSnack(BuildContext context, String message, {VoidCallback? undo}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      action: undo == null
          ? null
          : SnackBarAction(label: 'Undo', onPressed: undo),
      // Snack bars with an action otherwise stay until tapped.
      persist: false,
    ),
  );
}

/// Standard "tap to pick a date" field used in forms.
Future<DateTime?> pickFutureDate(BuildContext context, {DateTime? initial}) =>
    showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
