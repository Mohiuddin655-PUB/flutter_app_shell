import 'dart:async' show Completer;

import 'package:flutter/foundation.dart' show ValueListenable, mergeSort;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_slot.dart';

/// A shown content's time, driven from the app.
abstract interface class ShellTimer {
  void pause();
  void resume();
  void restart();
  void extend(Duration by);
}

/// Every content the shell knows, their switches and the pages open now. One for the whole app; reached through
/// `AppShell`'s static members.
class ShellRegistry extends ChangeNotifier {
  ShellRegistry._();

  static final i = ShellRegistry._();

  /// In the order they were added.
  final _contents = <String, ShellContent>{};
  final _switches = <String, bool>{};

  /// The pages open now: the routes' names and the pages marked with [enter].
  final pages = ValueNotifier<Set<String>>(const {});
  final _routes = <Route<dynamic>>[];
  final _marks = <String>{};

  late final observer = _ShellObserver(this);

  /// The shell's way in and out for contents that set none (`AppShell(transition: …)`).
  ShellTransition transition = ShellTransition.none;
  ShellTransitionBuilder? transitionBuilder;
  Duration transitionDuration = const Duration(milliseconds: 220);
  Curve transitionCurve = Curves.easeOutCubic;

  ShellTransitionBuilder? transitionBuilderOf(ShellContent c) =>
      c.transitionBuilder ?? (c.transition == null ? transitionBuilder : null);
  ShellTransition transitionOf(ShellContent c) => c.transition ?? transition;

  /// Where it sits: its own `alignment`, else its slot's place (the top, the bottom, the middle of the screen).
  Alignment alignmentOf(ShellContent c) =>
      c.alignment ??
      switch (c.slot) {
        ShellSlot.top || ShellSlot.header => Alignment.topCenter,
        ShellSlot.bottom => Alignment.bottomCenter,
        ShellSlot.modal => Alignment.center,
      };

  /// Dragged away to the edge it sits at: up at the top, down at the bottom, to its side at a side; sideways in the
  /// middle. Its own `swipeDirection` wins.
  DismissDirection swipeDirectionOf(ShellContent c, TextDirection text) {
    final own = c.swipeDirection;
    if (own != null) return own;
    final at = alignmentOf(c);
    if (at.y != 0) return at.y < 0 ? DismissDirection.up : DismissDirection.down;
    if (at.x == 0) return DismissDirection.horizontal;
    return (at.x < 0) == (text == TextDirection.ltr) ? DismissDirection.endToStart : DismissDirection.startToEnd;
  }

  /// It comes and goes with an animation, so it stays while it goes.
  bool animates(ShellContent c) => transitionBuilderOf(c) != null || transitionOf(c) != ShellTransition.none;

  /// The looks by tag; told when one is added or replaced, so every content using it redraws.
  final looks = ValueNotifier<Map<String, ShellLookBuilder>>(const {});

  void look(String tag, ShellLookBuilder builder) => _safely(() => looks.value = {...looks.value, tag: builder});

  /// The app's navigator, for a content above it that opens a page.
  NavigatorState? get navigator => observer.navigator;

  void add(ShellContent content) {
    _contents[content.id] = content;
    _changed();
  }

  void remove(String id, [Object? result]) {
    _presented.remove(id);
    _switches.remove(id);
    _results.remove(id)?.complete(result);
    _data.remove(id);
    if (_contents.remove(id) != null) _changed();
  }

  /// Shown with [present]: removed again once hidden, its result told to who presented it.
  final _presented = <String>{};
  final _results = <String, Completer<Object?>>{};

  Future<T?> present<T>(ShellContent content) {
    // The same id again: the one before ends with no result.
    _results.remove(content.id)?.complete(null);
    final done = Completer<Object?>();
    _results[content.id] = done;
    _data.remove(content.id);
    _presented.add(content.id);
    _contents[content.id] = content;
    _switches[content.id] = true;
    _changed();
    return done.future.then((result) => result is T ? result : null);
  }

  /// Data changed while it shows ([update]), by id; a content listens to its own.
  final _data = <String, ValueNotifier<Object?>>{};

  ValueListenable<Object?> dataOf(ShellContent c) => _data.putIfAbsent(c.id, () => ValueNotifier(c.data));

  void update(String id, Object? data) {
    final content = _contents[id];
    if (content == null) return;
    final notifier = _data.putIfAbsent(id, () => ValueNotifier(content.data));
    _safely(() => notifier.value = data);
  }

  /// The timers of the contents showing with a duration, by id.
  final timers = <String, ShellTimer>{};

  bool isOn(String id) => _switches[id] ?? _contents[id]?.shown ?? false;

  void turn(String id, bool on, [Object? result]) {
    if (!on && _presented.contains(id)) return remove(id, result);
    if (isOn(id) == on) return;
    _switches[id] = on;
    _changed();
  }

  void enter(String page) {
    if (_marks.add(page)) _pagesChanged();
  }

  void leave(String page) {
    if (_marks.remove(page)) _pagesChanged();
  }

  /// [slot]'s contents, whether they show or not: the slot listens to their data.
  Iterable<ShellContent> inSlot(ShellSlot slot) => _contents.values.where((c) => c.slot == slot);

  /// [slot]'s contents that show now, highest priority first, then in the order they were added (the sort is stable).
  List<ShellContent> showing(ShellSlot slot) {
    final open = pages.value;
    bool onPage(ShellContent c) => (c.pages == null || c.pages!.any(open.contains)) && !c.except.any(open.contains);
    final list = inSlot(slot).where((c) => isOn(c.id) && onPage(c) && (c.when?.call() ?? true)).toList();
    mergeSort(list, compare: (a, b) => b.priority.compareTo(a.priority));
    return list;
  }

  void _routesChanged(void Function(List<Route<dynamic>> routes) change) {
    change(_routes);
    _pagesChanged();
  }

  void _pagesChanged() {
    final names = {for (final r in _routes) ?r.settings.name, ..._marks};
    _safely(() => pages.value = names);
  }

  void _changed() => _safely(notifyListeners);

  /// A navigator tells its observers while it builds, when nothing may rebuild: then after the frame.
  void _safely(VoidCallback tell) {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => tell());
    } else {
      tell();
    }
  }
}

/// Follows the navigator's routes, for [ShellContent.pages].
class _ShellObserver extends NavigatorObserver {
  _ShellObserver(this._registry);

  final ShellRegistry _registry;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _registry._routesChanged((r) => r.add(route));

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _registry._routesChanged((r) => r.remove(route));

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _registry._routesChanged((r) => r.remove(route));

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _registry._routesChanged((r) {
    final at = oldRoute == null ? -1 : r.indexOf(oldRoute);
    if (newRoute == null) {
      if (at >= 0) r.removeAt(at);
    } else if (at >= 0) {
      r[at] = newRoute;
    } else {
      r.add(newRoute);
    }
  });
}
