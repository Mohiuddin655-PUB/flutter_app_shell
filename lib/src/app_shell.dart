import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_entry.dart';
import 'shell_extension.dart';
import 'shell_floating.dart';
import 'shell_header.dart';
import 'shell_modal.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';

/// Around every page (`MaterialApp.builder`): shows each [ShellContent] in its slot, on its pages, while it should,
/// highest priority first. From the bottom up: the pages (moved down under the header), [layers], the top and bottom
/// slots, and the modal slot over all of them.
///
/// Give [observer] to the app's navigator (`GoRouter(observers:)` or `MaterialApp(navigatorObservers:)`) so the shell
/// knows which pages are open.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.contents = const [],
    this.extensions = const [],
    this.looks = const {},
    this.modalFrame,
    this.layers = const [],
    this.layouts = const {},
    this.layoutBuilders = const {},
    this.stackOffset = 8,
    this.safeArea = true,
    this.headerDuration = const Duration(milliseconds: 250),
    this.headerCurve = Curves.easeOut,
    this.transition = ShellTransition.none,
    this.transitionBuilder,
    this.transitionDuration = const Duration(milliseconds: 220),
    this.transitionCurve = Curves.easeOutCubic,
    required this.child,
  });

  /// Added when the shell first shows, in this order; more come and go with [add] and [remove].
  final List<ShellContent> contents;

  /// Outside sources that show through the shell (a notifications package's banners), attached while it is.
  final List<ShellExtension> extensions;

  /// Looks by tag, for contents that name one instead of a builder; more with [look].
  final Map<String, ShellLookBuilder> looks;

  /// Wraps the modal that shows: the dim behind it and its look.
  final TransitionBuilder? modalFrame;

  /// Around the pages and the header, under the top, bottom and modal slots (such as a notifications package's gate).
  final List<TransitionBuilder> layers;

  /// Each slot's [ShellLayout]; by default the modal is a queue and the others are lists.
  final Map<ShellSlot, ShellLayout> layouts;

  /// A slot laid out the app's own way, over its [layouts].
  final Map<ShellSlot, ShellLayoutBuilder> layoutBuilders;

  /// [ShellLayout.stack]: how much lower each card behind lies.
  final double stackOffset;

  /// The top and bottom slots keep clear of the status bar and the system's bar; false lets their contents reach the
  /// edges (and keep clear themselves).
  final bool safeArea;

  /// How contents come in and go out when they set none of their own: one of the ready ones, or [transitionBuilder]
  /// for the app's own; with [transitionDuration] and [transitionCurve] (a content's own win).
  final ShellTransition transition;
  final ShellTransitionBuilder? transitionBuilder;
  final Duration transitionDuration;
  final Curve transitionCurve;

  final Duration headerDuration;
  final Curve headerCurve;
  final Widget child;

  static ShellRegistry get _r => ShellRegistry.i;

  /// For the app's navigator, so [ShellContent.pages] can follow its routes.
  static NavigatorObserver get observer => _r.observer;

  /// The app's navigator: a content shows above it, so it opens pages through this, not its own context.
  static NavigatorState? get navigator => _r.navigator;

  /// The pages open now (the routes' names and the pages marked with [enter]).
  static ValueListenable<Set<String>> get pages => _r.pages;

  static void add(ShellContent content) => _r.add(content);

  /// Shows [content] at once and forgets it once it is hidden: a one-off toast, snackbar, popup or sheet (see
  /// `ShellPresets`). The same id again replaces the one showing. Its future gives what [hide] was given (a choice, a
  /// text), or null when it went without one (back, a tap outside, its time).
  static Future<T?> present<T>(ShellContent content) => _r.present<T>(content);
  static void remove(String id) => _r.remove(id);

  /// Changes the data of the content [id] while it shows, redrawing only it, with no new way in.
  static void update(String id, Object? data) => _r.update(id, data);

  /// Inside a content: its latest data (as given, or since [update]).
  static T? dataOf<T>(BuildContext context) {
    final data = ShellEntry.dataOf(context);
    return data is T ? data : null;
  }

  /// The time of the content [id] showing with a `duration`: stopped until [resume], started again from 0, or made
  /// longer by [by], what has run kept.
  static void pause(String id) => _r.timers[id]?.pause();
  static void resume(String id) => _r.timers[id]?.resume();
  static void restart(String id) => _r.timers[id]?.restart();
  static void extend(String id, Duration by) => _r.timers[id]?.extend(by);

  /// Registers [builder] as the look under [tag], or replaces it: every content naming [tag] redraws with it.
  static void look(String tag, ShellLookBuilder builder) => _r.look(tag, builder);

  /// Inside a content with a `duration` (a toast, a snackbar): how much of it has shown, 0 to 1, paused while held.
  /// Draw it as a bar or a ring with an `AnimatedBuilder`; null in a content without one.
  static Animation<double>? progressOf(BuildContext context) => ShellEntry.progressOf(context);

  /// Turn a content's switch on, off or the other way (from a button, say); it still shows only on its pages and
  /// while its `when` says so.
  static void show(String id) => _r.turn(id, true);
  static void hide(String id, [Object? result]) => _r.turn(id, false, result);
  static void toggle(String id) => _r.turn(id, !_r.isOn(id));
  static bool isOn(String id) => _r.isOn(id);

  /// Mark [page] open, for a page that isn't a route of its own (such as one inside another); [leave] when it goes.
  static void enter(String page) => _r.enter(page);
  static void leave(String page) => _r.leave(page);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    ShellRegistry.i
      ..transition = widget.transition
      ..transitionBuilder = widget.transitionBuilder
      ..transitionDuration = widget.transitionDuration
      ..transitionCurve = widget.transitionCurve;
    widget.looks.forEach(AppShell.look);
    widget.contents.forEach(AppShell.add);
    for (final extension in widget.extensions) {
      extension.attach();
    }
  }

  @override
  void dispose() {
    for (final extension in widget.extensions) {
      extension.detach();
    }
    super.dispose();
  }

  ShellLayout _layout(ShellSlot slot) =>
      widget.layouts[slot] ?? (slot == ShellSlot.modal ? ShellLayout.queue : ShellLayout.list);

  @override
  Widget build(BuildContext context) {
    Widget pages = ShellHeader(
      layout: _layout(ShellSlot.header),
      builder: widget.layoutBuilders[ShellSlot.header],
      duration: widget.headerDuration,
      curve: widget.headerCurve,
      child: widget.child,
    );
    for (final layer in widget.layers) {
      pages = layer(context, pages);
    }
    for (final slot in [ShellSlot.bottom, ShellSlot.top]) {
      pages = ShellFloating(
        slot: slot,
        layout: _layout(slot),
        builder: widget.layoutBuilders[slot],
        stackOffset: widget.stackOffset,
        safeArea: widget.safeArea,
        child: pages,
      );
    }
    return ShellModal(
      layout: _layout(ShellSlot.modal),
      builder: widget.layoutBuilders[ShellSlot.modal],
      frame: widget.modalFrame,
      child: pages,
    );
  }
}
