import 'package:flutter/widgets.dart';

import 'shell_slot.dart';

/// A look registered under a tag (`AppShell(looks:)`, `AppShell.look`): draws any content that names that tag, from
/// the content's [ShellContent.data].
typedef ShellLookBuilder = Widget Function(BuildContext context, ShellContent content);

/// How a content comes in and goes out, from [animation] (0 gone, 1 in; it runs back on the way out).
typedef ShellTransitionBuilder = Widget Function(BuildContext context, Animation<double> animation, Widget child);

/// A slot laid out the app's own way: [entries] are its contents as they show (and go), highest priority first.
typedef ShellLayoutBuilder = Widget Function(BuildContext context, List<Widget> entries);

/// One popup, banner or strip the [AppShell] shows: where ([slot]), on which [pages], when ([when], told by
/// [listenable]), before which others ([priority]) and what: its own [builder], or the look registered under its
/// [look] tag, drawing its [data].
///
/// It shows while all of these hold: its switch is on ([shown] at first, then `AppShell.show`, `hide` and `toggle`),
/// [when] says so, one of [pages] is open and none of [except] is.
class ShellContent {
  const ShellContent({
    required this.id,
    required this.slot,
    this.builder,
    this.look,
    this.data,
    this.priority = 0,
    this.pages,
    this.except = const {},
    this.when,
    this.listenable,
    this.shown = true,
    this.overlap,
    this.duration,
    this.transition,
    this.transitionBuilder,
    this.transitionDuration,
    this.transitionReverseDuration,
    this.transitionCurve,
    this.alignment,
    this.dismissible = false,
    this.onBack,
    this.swipeable = false,
    this.swipeDirection,
    this.frame,
  }) : assert(builder != null || look != null, 'A content needs a builder or a look.');

  /// Unique: `AppShell.show(id)` and the others find it by this.
  final String id;

  final ShellSlot slot;

  /// What it shows. It listens to its own data, so a change redraws only it. Null uses its [look].
  final WidgetBuilder? builder;

  /// The tag of a registered look that draws it, when it has no [builder]: the same content takes another look by
  /// another tag, and a new look registered under a tag changes every content that names it.
  final String? look;

  /// What its look draws (a message, an icon, an action…); `AppShell.update(id, data)` changes it while it shows, and
  /// its builder reads it with `AppShell.dataOf(context)`.
  final Object? data;

  /// Higher shows first; the same priority keeps the order they were added in.
  final int priority;

  /// The pages it shows on, and every page opened over them; null shows it on every page. A page is a route's name
  /// (`RouteSettings.name`, through `AppShell.observer`) or one marked with `AppShell.enter`.
  final Set<String>? pages;

  /// Never while one of these pages is open.
  final Set<String> except;

  /// Whether its data has something to show now; null always has.
  final bool Function()? when;

  /// Tells when [when] may have changed.
  final Listenable? listenable;

  /// Its switch at first: false keeps it hidden until `AppShell.show(id)`.
  final bool shown;

  /// [ShellSlot.header] only: how much of it lies over the pages' top (such as the status bar it fills), so they move
  /// down by the rest.
  final double Function(BuildContext context)? overlap;

  /// Hides itself this long after it starts to show (a toast, a snackbar); null stays until hidden.
  final Duration? duration;

  /// How it comes in and goes out; null takes the shell's (`AppShell(transition:)`, none at first).
  final ShellTransition? transition;

  /// Its own way in and out, over [transition].
  final ShellTransitionBuilder? transitionBuilder;

  /// How long its way in (and out) takes, and its curve; null takes the shell's.
  final Duration? transitionDuration;

  /// How long its way out takes, when not as long as its way in.
  final Duration? transitionReverseDuration;
  final Curve? transitionCurve;

  /// Where it sits in its slot (a bottom sheet at the bottom of the modal slot); null takes the slot's own place.
  final Alignment? alignment;

  /// [ShellSlot.modal]: a tap outside it, or back, hides it (a bottom sheet, a popup with nothing to decide). Otherwise
  /// back does nothing while it shows.
  final bool dismissible;

  /// [ShellSlot.modal]: back asks it first while it is in front; true when it dealt with back itself (closed something
  /// of its own, such as a panel or a question over it), so it stays and nothing else happens. False leaves back to
  /// [dismissible].
  final bool Function()? onBack;

  /// Dragging it away hides it (up at the top, down at the bottom, sideways elsewhere), and holding it keeps its
  /// [duration] from running out until it is let go.
  final bool swipeable;

  /// Which way dragging it hides it; null takes its slot's (up at the top, down at the bottom, sideways elsewhere).
  final DismissDirection? swipeDirection;

  /// [ShellSlot.modal]: its own dim or barrier behind it, over the shell's `modalFrame`.
  final TransitionBuilder? frame;

  /// This content with some of it changed: any kind (a preset's toast, popup or sheet) takes any setting, as
  /// `ShellPresets.popup(…).copyWith(duration: …, swipeable: true)`.
  ShellContent copyWith({
    String? id,
    ShellSlot? slot,
    WidgetBuilder? builder,
    String? look,
    Object? data = _keep,
    int? priority,
    Set<String>? pages,
    Set<String>? except,
    bool Function()? when,
    Listenable? listenable,
    bool? shown,
    double Function(BuildContext context)? overlap,
    Duration? duration,
    ShellTransition? transition,
    ShellTransitionBuilder? transitionBuilder,
    Duration? transitionDuration,
    Duration? transitionReverseDuration,
    Curve? transitionCurve,
    Alignment? alignment,
    bool? dismissible,
    bool Function()? onBack,
    bool? swipeable,
    DismissDirection? swipeDirection,
    TransitionBuilder? frame,
  }) => ShellContent(
    id: id ?? this.id,
    slot: slot ?? this.slot,
    builder: builder ?? this.builder,
    look: look ?? this.look,
    data: identical(data, _keep) ? this.data : data,
    priority: priority ?? this.priority,
    pages: pages ?? this.pages,
    except: except ?? this.except,
    when: when ?? this.when,
    listenable: listenable ?? this.listenable,
    shown: shown ?? this.shown,
    overlap: overlap ?? this.overlap,
    duration: duration ?? this.duration,
    transition: transition ?? this.transition,
    transitionBuilder: transitionBuilder ?? this.transitionBuilder,
    transitionDuration: transitionDuration ?? this.transitionDuration,
    transitionReverseDuration: transitionReverseDuration ?? this.transitionReverseDuration,
    transitionCurve: transitionCurve ?? this.transitionCurve,
    alignment: alignment ?? this.alignment,
    dismissible: dismissible ?? this.dismissible,
    onBack: onBack ?? this.onBack,
    swipeable: swipeable ?? this.swipeable,
    swipeDirection: swipeDirection ?? this.swipeDirection,
    frame: frame ?? this.frame,
  );

  /// [copyWith] keeps the data unless given some (null too).
  static const _keep = Object();

  /// The same content drawing [data] instead: what a look is given once `AppShell.update` changed it.
  ShellContent withData(Object? data) => copyWith(data: data);
}
