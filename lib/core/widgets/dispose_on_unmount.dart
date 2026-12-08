import 'package:material_ui/material_ui.dart';

/// Disposes [notifiers] when this widget leaves the tree.
///
/// Wrap a dialog's content with it when the caller creates the dialog's
/// controllers. `showDialog` returns as soon as the route is popped, while the
/// dialog is still animating out and its text fields still rebuild, so
/// disposing the controllers right after the `await` throws "used after being
/// disposed". This widget unmounts only once the route is gone, after the
/// fields beneath it, so the caller can still read the controllers' text
/// straight after the `await`.
class DisposeOnUnmount extends StatefulWidget {
  const DisposeOnUnmount({
    super.key,
    required this.notifiers,
    required this.child,
  });

  final List<ChangeNotifier> notifiers;
  final Widget child;

  @override
  State<DisposeOnUnmount> createState() => _DisposeOnUnmountState();
}

class _DisposeOnUnmountState extends State<DisposeOnUnmount> {
  @override
  void dispose() {
    for (final n in widget.notifiers) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
