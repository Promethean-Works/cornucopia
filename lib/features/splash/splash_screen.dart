import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/cornucopia_theme.dart';
import '../../core/widgets/cornucopia_logo.dart';

/// Animated logo on forest green, then straight into the pantry.
class CornucopiaSplashScreen extends StatefulWidget {
  const CornucopiaSplashScreen({super.key});

  @override
  State<CornucopiaSplashScreen> createState() => _CornucopiaSplashScreenState();
}

class _CornucopiaSplashScreenState extends State<CornucopiaSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _scale = Tween(
    begin: 0.7,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack));
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (mounted) context.go('/pantry');
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: CornucopiaColors.primary,
    body: Center(
      child: FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CornucopiaLogo(size: 128),
              const SizedBox(height: 24),
              Text(
                'Cornucopia',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: CornucopiaColors.canvas,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
