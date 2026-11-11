import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_slot.dart';

/// Ready settings for the usual kinds, drawn by a `builder` or by the look under a `look` tag (with `data`). Register one with `AppShell(contents:)` or
/// `AppShell.add`, or show it once with `AppShell.present`.
abstract final class ShellPresets {
  /// A short note at the top that hides itself; drag it up to hide it, hold it to keep it.
  static ShellContent toast({
    required String id,
    WidgetBuilder? builder,
    String? look,
    Object? data,
    Duration duration = const Duration(seconds: 2),
    int priority = 0,
    Set<String>? pages,
  }) => ShellContent(
    id: id,
    slot: ShellSlot.top,
    builder: builder,
    look: look,
    data: data,
    priority: priority,
    pages: pages,
    duration: duration,
    swipeable: true,
    transition: ShellTransition.slideDown,
  );

  /// A note at the bottom, often with an action, that hides itself; drag it down to hide it, hold it to keep it.
  static ShellContent snackbar({
    required String id,
    WidgetBuilder? builder,
    String? look,
    Object? data,
    Duration duration = const Duration(seconds: 4),
    int priority = 0,
    Set<String>? pages,
  }) => ShellContent(
    id: id,
    slot: ShellSlot.bottom,
    builder: builder,
    look: look,
    data: data,
    priority: priority,
    pages: pages,
    duration: duration,
    swipeable: true,
    transition: ShellTransition.slideUp,
  );

  /// An in-app notification at the top, as chat apps show a new message: it slides down, hides itself after
  /// [duration], drag it up to hide it, hold it to keep it. A tap on it is its look's or builder's to handle (open the
  /// chat through `AppShell.navigator`, then `AppShell.hide(id)`). Each new one with its own id waits its turn when the
  /// top slot's layout is a queue, or stacks when it is a stack.
  static ShellContent notification({
    required String id,
    WidgetBuilder? builder,
    String? look,
    Object? data,
    Duration duration = const Duration(seconds: 5),
    int priority = 0,
    Set<String>? pages,
    Set<String> except = const {},
  }) => ShellContent(
    id: id,
    slot: ShellSlot.top,
    builder: builder,
    look: look,
    data: data,
    priority: priority,
    pages: pages,
    except: except,
    duration: duration,
    swipeable: true,
    transition: ShellTransition.slideDown,
  );

  /// A banner at the top that stays until hidden or its data says so.
  static ShellContent banner({
    required String id,
    WidgetBuilder? builder,
    String? look,
    Object? data,
    int priority = 0,
    Set<String>? pages,
    Listenable? listenable,
    bool Function()? when,
  }) => ShellContent(
    id: id,
    slot: ShellSlot.top,
    builder: builder,
    look: look,
    data: data,
    priority: priority,
    pages: pages,
    listenable: listenable,
    when: when,
    transition: ShellTransition.slideDown,
  );

  /// A popup in the middle over the dimmed pages; [dismissible] lets a tap outside or back close it.
  static ShellContent popup({
    required String id,
    WidgetBuilder? builder,
    String? look,
    Object? data,
    bool dismissible = true,
    int priority = 0,
    Set<String>? pages,
    Listenable? listenable,
    bool Function()? when,
  }) => ShellContent(
    id: id,
    slot: ShellSlot.modal,
    builder: builder,
    look: look,
    data: data,
    priority: priority,
    pages: pages,
    listenable: listenable,
    when: when,
    dismissible: dismissible,
    transition: ShellTransition.scale,
  );

  /// A sheet that rises from the bottom over the dimmed pages; a tap outside or back closes it.
  static ShellContent bottomSheet({
    required String id,
    WidgetBuilder? builder,
    String? look,
    Object? data,
    bool dismissible = true,
    int priority = 0,
    Set<String>? pages,
  }) => ShellContent(
    id: id,
    slot: ShellSlot.modal,
    builder: builder,
    look: look,
    data: data,
    priority: priority,
    pages: pages,
    dismissible: dismissible,
    alignment: Alignment.bottomCenter,
    transition: ShellTransition.slideUp,
  );
}
