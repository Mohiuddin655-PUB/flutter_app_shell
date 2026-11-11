import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';

/// One content as it shows: it comes in and goes out by its transition, sits by its `alignment` and hides itself after
/// its `duration`, counted from when it starts to show (so a toast waiting in a queue keeps its time). Its time so far
/// is [ShellEntry.progressOf] for its builder or look, to draw. While [leaving], it runs its way out and then calls
/// [onGone].
class ShellEntry extends StatefulWidget {
  const ShellEntry({super.key, required this.content, this.leaving = false, this.onGone});

  final ShellContent content;
  final bool leaving;
  final ValueSetter<ShellContent>? onGone;

  /// How much of its `duration` the content around [context] has shown, 0 to 1 (paused while held); null when it has
  /// none.
  static Animation<double>? progressOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShellEntryScope>()?.progress;

  @override
  State<ShellEntry> createState() => _ShellEntryState();
}

class _ShellEntryScope extends InheritedWidget {
  const _ShellEntryScope({required this.progress, required super.child});

  final Animation<double>? progress;

  @override
  bool updateShouldNotify(_ShellEntryScope old) => old.progress != progress;
}

class _ShellEntryState extends State<ShellEntry> with TickerProviderStateMixin {
  static final _r = ShellRegistry.i;

  ShellContent get _c => widget.content;

  /// Its way in (forward) and out (reverse); null for one that comes and goes at once.
  late final AnimationController? _in = _r.animates(_c)
      ? (AnimationController(vsync: this, duration: _c.transitionDuration ?? _r.transitionDuration)
          ..addStatusListener(_settled)
          ..forward())
      : null;

  /// Its time, 0 to 1 over its duration: it hides at 1.
  late final AnimationController? _life = _c.duration == null
      ? null
      : (AnimationController(vsync: this, duration: _c.duration)
          ..addStatusListener((status) => status == AnimationStatus.completed ? _hide() : null)
          ..forward());

  /// Dragged away: already off the screen, so it goes without its way out.
  bool _swiped = false;

  void _hide() => _r.turn(_c.id, false);

  @override
  void initState() {
    super.initState();
    // Built on its way out (it was never seen): it goes at once.
    if (widget.leaving) WidgetsBinding.instance.addPostFrameCallback((_) => widget.onGone?.call(_c));
  }

  void _settled(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && widget.leaving) widget.onGone?.call(_c);
  }

  @override
  void didUpdateWidget(ShellEntry old) {
    super.didUpdateWidget(old);
    if (widget.leaving == old.leaving) return;
    final controller = _in;
    if (!widget.leaving) {
      controller?.forward();
    } else if (controller == null || _swiped) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onGone?.call(_c));
    } else {
      controller.reverse();
    }
  }

  /// Held: the time stops until it is let go. Its finger may lift after it has gone (a tap that hid it).
  void _hold() => mounted ? _life?.stop() : null;
  void _run() => mounted && !widget.leaving ? _life?.forward() : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) _in?.duration = Duration.zero;
  }

  @override
  void dispose() {
    _life?.dispose();
    _in?.dispose();
    super.dispose();
  }

  Widget _transition(Widget child) {
    final controller = _in;
    if (controller == null) return child;
    final t = CurvedAnimation(parent: controller, curve: _c.transitionCurve ?? _r.transitionCurve);
    final custom = _r.transitionBuilderOf(_c);
    if (custom != null) return custom(context, t, child);
    Animation<Offset> from(Offset start) => Tween(begin: start, end: Offset.zero).animate(t);
    return switch (_r.transitionOf(_c)) {
      ShellTransition.none => child,
      ShellTransition.fade => FadeTransition(opacity: t, child: child),
      ShellTransition.scale => FadeTransition(
        opacity: t,
        child: ScaleTransition(scale: Tween(begin: .9, end: 1.0).animate(t), child: child),
      ),
      ShellTransition.slideUp => SlideTransition(position: from(const Offset(0, 1)), child: child),
      ShellTransition.slideDown => SlideTransition(position: from(const Offset(0, -1)), child: child),
    };
  }

  /// Drawn by the look under its tag, again whenever that look is replaced.
  Widget _looked() => ValueListenableBuilder(
    valueListenable: _r.looks,
    builder: (context, looks, _) => looks[_c.look]?.call(context, _c) ?? const SizedBox.shrink(),
  );

  DismissDirection get _away => switch (_c.slot) {
    ShellSlot.top || ShellSlot.header => DismissDirection.up,
    ShellSlot.bottom => DismissDirection.down,
    ShellSlot.modal => DismissDirection.horizontal,
  };

  Widget _swipeable(Widget child) => Listener(
    onPointerDown: (_) => _hold(),
    onPointerUp: (_) => _run(),
    onPointerCancel: (_) => _run(),
    child: Dismissible(
      key: ObjectKey(_c),
      direction: _away,
      onDismissed: (_) {
        setState(() => _swiped = true);
        _hide();
      },
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    // A dismissed Dismissible must leave the tree at once.
    if (_swiped) return const SizedBox.shrink();
    Widget child = _c.builder != null ? Builder(builder: _c.builder!) : _looked();
    if (_c.swipeable) child = _swipeable(child);
    child = _transition(child);
    if (_life != null) child = _ShellEntryScope(progress: _life, child: child);
    // On its way out it takes no tap.
    if (widget.leaving) child = IgnorePointer(child: child);
    final alignment = _c.alignment;
    return alignment == null ? child : Align(alignment: alignment, child: child);
  }
}
