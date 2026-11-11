import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_entry.dart';
import 'shell_group.dart';
import 'shell_header.dart';
import 'shell_modal.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';
import 'shell_slot_view.dart';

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
    this.looks = const {},
    this.modalFrame,
    this.layers = const [],
    this.layouts = const {},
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

  /// Looks by tag, for contents that name one instead of a builder; more with [look].
  final Map<String, ShellLookBuilder> looks;

  /// Wraps the modal that shows: the dim behind it and its look.
  final TransitionBuilder? modalFrame;

  /// Around the pages and the header, under the top, bottom and modal slots (such as a notifications package's gate).
  final List<TransitionBuilder> layers;

  /// Each slot's [ShellLayout]; by default the modal is a queue and the others are lists.
  final Map<ShellSlot, ShellLayout> layouts;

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
  /// `ShellPresets`). The same id again replaces the one showing.
  static void present(ShellContent content) => _r.present(content);
  static void remove(String id) => _r.remove(id);

  /// Registers [builder] as the look under [tag], or replaces it: every content naming [tag] redraws with it.
  static void look(String tag, ShellLookBuilder builder) => _r.look(tag, builder);

  /// Inside a content with a `duration` (a toast, a snackbar): how much of it has shown, 0 to 1, paused while held.
  /// Draw it as a bar or a ring with an `AnimatedBuilder`; null in a content without one.
  static Animation<double>? progressOf(BuildContext context) => ShellEntry.progressOf(context);

  /// Turn a content's switch on, off or the other way (from a button, say); it still shows only on its pages and
  /// while its `when` says so.
  static void show(String id) => _r.turn(id, true);
  static void hide(String id) => _r.turn(id, false);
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
  }

  ShellLayout _layout(ShellSlot slot) =>
      widget.layouts[slot] ?? (slot == ShellSlot.modal ? ShellLayout.queue : ShellLayout.list);

  /// [slot] floating over [pages] at [alignment]; with nothing in it, the pages alone.
  Widget _floating(ShellSlot slot, Alignment alignment, Widget pages) => ShellSlotView(
    slot: slot,
    child: pages,
    builder: (context, shown, child) => shown.isEmpty
        ? child
        : Stack(
            fit: StackFit.expand,
            children: [
              child,
              Align(
                alignment: alignment,
                child: SafeArea(
                  top: widget.safeArea && slot == ShellSlot.top,
                  bottom: widget.safeArea && slot == ShellSlot.bottom,
                  child: ShellGroup(
                    shown: shown,
                    layout: _layout(slot),
                    stackOffset: widget.stackOffset,
                    alignment: alignment,
                  ),
                ),
              ),
            ],
          ),
  );

  @override
  Widget build(BuildContext context) {
    Widget pages = ShellHeader(
      layout: _layout(ShellSlot.header),
      duration: widget.headerDuration,
      curve: widget.headerCurve,
      child: widget.child,
    );
    for (final layer in widget.layers) {
      pages = layer(context, pages);
    }
    pages = _floating(ShellSlot.bottom, Alignment.bottomCenter, pages);
    pages = _floating(ShellSlot.top, Alignment.topCenter, pages);
    return ShellModal(layout: _layout(ShellSlot.modal), frame: widget.modalFrame, child: pages);
  }
}
