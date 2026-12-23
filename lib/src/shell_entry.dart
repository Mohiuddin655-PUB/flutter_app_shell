import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_entry_scope.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';
import 'shell_transitions.dart';

/// One content as it shows: it comes in and goes out by its transition, sits by its `alignment`, draws its latest
/// data and hides itself after its `duration`, counted from when it starts to show (so a toast waiting in a queue keeps
/// its time); the app can pause, resume, restart or extend that time. While [leaving], it runs its way out and then
/// calls [onGone].
class ShellEntry extends StatefulWidget {
  const ShellEntry({super.key, required this.content, this.leaving = false, this.onGone});

  final ShellContent content;
  final bool leaving;
  final ValueSetter<ShellContent>? onGone;

  static ShellEntryScope? _scope(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ShellEntryScope>();

  /// How much of its `duration` the content around [context] has shown, 0 to 1; null when it has none.
  static Animation<double>? progressOf(BuildContext context) => _scope(context)?.progress;

  /// The latest data of the content around [context].
  static Object? dataOf(BuildContext context) => _scope(context)?.data;

  @override
  State<ShellEntry> createState() => _ShellEntryState();
}

class _ShellEntryState extends State<ShellEntry> with TickerProviderStateMixin implements ShellTimer {
  static final _r = ShellRegistry.i;

  ShellContent get _c => widget.content;

  /// Its way in (forward) and out (reverse); null for one that comes and goes at once.
  late final AnimationController? _in = _r.animates(_c)
      ? (AnimationController(
            vsync: this,
            duration: _c.transitionDuration ?? _r.transitionDuration,
            reverseDuration: _c.transitionReverseDuration,
          )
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

  /// Paused by the app: a finger let go doesn't start its time again.
  bool _paused = false;

  void _hide() => _r.turn(_c.id, false);

  @override
  void initState() {
    super.initState();
    if (_c.duration != null) _r.timers[_c.id] = this;
    // Built on its way out (it was never seen): it goes at once.
    if (widget.leaving) WidgetsBinding.instance.addPostFrameCallback((_) => widget.onGone?.call(_c));
  }

  void _settled(AnimationStatus status) {
    if (status != AnimationStatus.dismissed || !widget.leaving) return;
    // Out at once (already out, or no time to go out in) while the slot is building: it is told after this frame.
    if (WidgetsBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onGone?.call(_c));
    } else {
      widget.onGone?.call(_c);
    }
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
  void _run() => mounted && !_paused && !widget.leaving ? _life?.forward() : null;

  @override
  void pause() {
    _paused = true;
    _hold();
  }

  @override
  void resume() {
    _paused = false;
    _run();
  }

  @override
  void restart() {
    _life?.value = 0;
    _run();
  }

  /// Its time grows by [by], what has run kept.
  @override
  void extend(Duration by) {
    final life = _life;
    if (life == null || !mounted) return;
    // Setting its value stops it: it runs on only if it was running.
    final running = life.isAnimating;
    final total = life.duration! + by;
    final ran = life.duration! * life.value;
    life
      ..duration = total
      ..value = ran.inMicroseconds / total.inMicroseconds;
    if (running) life.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _in
        ?..duration = Duration.zero
        ..reverseDuration = Duration.zero;
    }
  }

  @override
  void dispose() {
    if (identical(_r.timers[_c.id], this)) _r.timers.remove(_c.id);
    _life?.dispose();
    _in?.dispose();
    super.dispose();
  }

  Widget _transition(Widget child) {
    final controller = _in;
    if (controller == null) return child;
    final t = CurvedAnimation(parent: controller, curve: _c.transitionCurve ?? _r.transitionCurve);
    final custom = _r.transitionBuilderOf(_c);
    return custom != null
        ? custom(context, t, child)
        : shellTransition(_r.transitionOf(_c), t, child, _r.alignmentOf(_c));
  }

  /// Its builder, or the look under its tag (again whenever that look is replaced), with its latest data.
  Widget _content(Object? data) {
    final builder = _c.builder;
    if (builder != null) return Builder(builder: builder);
    return ValueListenableBuilder(
      valueListenable: _r.looks,
      builder: (context, looks, _) =>
          looks[_c.look]?.call(context, identical(data, _c.data) ? _c : _c.withData(data)) ?? const SizedBox.shrink(),
    );
  }

  Widget _swipeable(Widget child) => Listener(
    onPointerDown: (_) => _hold(),
    onPointerUp: (_) => _run(),
    onPointerCancel: (_) => _run(),
    child: Dismissible(
      key: ObjectKey(_c),
      direction: _r.swipeDirectionOf(_c, Directionality.of(context)),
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
    Widget child = ValueListenableBuilder(
      valueListenable: _r.dataOf(_c),
      builder: (context, data, _) => ShellEntryScope(progress: _life, data: data, child: _content(data)),
    );
    if (_c.swipeable) child = _swipeable(child);
    child = _transition(child);
    // On its way out it takes no tap. Always there, only switched: wrapping it then would build the content anew, which
    // would start over (a page swiped part way off coming back whole) as it goes.
    child = IgnorePointer(ignoring: widget.leaving, child: child);
    // In the modal slot it places itself; a floating slot places each by its alignment.
    final alignment = _c.alignment;
    return alignment == null || _c.slot != ShellSlot.modal ? child : Align(alignment: alignment, child: child);
  }
}
