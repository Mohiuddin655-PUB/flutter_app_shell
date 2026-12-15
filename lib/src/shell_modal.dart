import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_group.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';
import 'shell_slot_view.dart';

/// The modal slot over [child]: while a content shows, [frame] (the dim behind it) holds it, the pages underneath are
/// left out of the screen reader and back belongs to nothing under it.
class ShellModal extends StatefulWidget {
  const ShellModal({super.key, required this.layout, required this.child, this.frame, this.builder});

  final ShellLayout layout;
  final ShellLayoutBuilder? builder;
  final TransitionBuilder? frame;
  final Widget child;

  @override
  State<ShellModal> createState() => _ShellModalState();
}

class _ShellModalState extends State<ShellModal> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static final _r = ShellRegistry.i;

  /// The dim behind: in with the first that shows, out with the last.
  late final _dim = AnimationController(vsync: this, duration: _r.transitionDuration);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dim.dispose();
    super.dispose();
  }

  /// The modal in front, while one shows (not one on its way out).
  ShellContent? _front;

  bool get _blocked => _front != null;

  /// Back goes to the one in front first ([ShellContent.onBack]); unless it dealt with it, back hides it when it may be
  /// dismissed, and otherwise does nothing while one shows.
  @override
  Future<bool> didPopRoute() async {
    final dealt = _front?.onBack?.call() ?? false;
    if (dealt) return true;
    _dismiss();
    return _blocked;
  }

  void _dismiss() {
    final front = _front;
    if (front != null && front.dismissible) _r.turn(front.id, false);
  }

  /// The dim follows: at once for one that comes at once, else with its way in or out, as long as it.
  void _fade(ShellShown shown) {
    final front = _front;
    final lead = front ?? shown.all.first;
    _dim
      ..duration = lead.transitionDuration ?? _r.transitionDuration
      ..reverseDuration = lead.transitionReverseDuration;
    if (front != null && !_r.animates(front)) {
      _dim.value = 1;
    } else if (front != null) {
      _dim.forward();
    } else {
      _dim.reverse();
    }
  }

  /// The dim of the one in front (or the last going out), else the shell's.
  TransitionBuilder? _frame(ShellShown shown) => (_front ?? shown.all.first).frame ?? widget.frame;

  Widget _over(BuildContext context, ShellShown shown, Widget child) {
    _front = shown.showing.firstOrNull;
    // Nothing shows, nor goes out: the pages alone, with nothing of the slot's own around them.
    if (shown.isEmpty) {
      _dim.value = 0;
      return child;
    }
    _fade(shown);
    // Android's predictive back closes the app by itself when no page can go back; while one shows, back has to come
    // here. After the frame, as the pages underneath set it too.
    if (_blocked) WidgetsBinding.instance.addPostFrameCallback((_) => SystemNavigator.setFrameworkHandlesBack(true));
    // A tap outside the one in front reaches the barrier under it (it closes one that may be dismissed). The same
    // tree throughout, so a content never starts again as the one in front changes.
    final group = Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(behavior: HitTestBehavior.opaque, onTap: _dismiss),
        ShellGroup(
          shown: shown,
          layout: widget.layout,
          builder: widget.builder,
          alignment: Alignment.center,
          fit: StackFit.expand,
        ),
      ],
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: _blocked, child: child),
        // While the last goes out, the pages take taps again.
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_blocked,
            // Its own Overlay: a text field in a popup or a sheet can be focused and selected above the pages.
            child: Overlay.wrap(
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _dim,
                  curve: (_front ?? shown.all.first).transitionCurve ?? _r.transitionCurve,
                ),
                child: _frame(shown)?.call(context, group) ?? group,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ShellSlotView(slot: ShellSlot.modal, builder: _over, child: widget.child);
}
