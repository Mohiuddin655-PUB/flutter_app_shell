import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_app_shell/flutter_app_shell.dart';

/// The app taking over: a popup's answer, data changed while it shows, its time driven from a button, its own way in,
/// its own dim and its own drag.
abstract final class ExampleMore {
  static void _toast(String text) =>
      AppShell.present(ShellPresets.toast(id: 'said', look: ShellLooks.toast, data: ShellMessage(text)));

  /// A popup whose answer comes back from `present`.
  static Future<void> ask() async {
    Widget answer(String text) => TextButton(onPressed: () => AppShell.hide('ask', text), child: Text(text));
    final choice = await AppShell.present<String>(
      ShellPresets.popup(
        id: 'ask',
        builder: (_) => Center(
          child: AlertDialog(title: const Text('Coffee or tea?'), actions: [answer('Coffee'), answer('Tea')]),
        ),
      ),
    );
    _toast(choice == null ? 'No answer' : 'You chose $choice');
  }

  /// A snackbar whose progress changes while it shows, without coming in again.
  static Future<void> upload() async {
    AppShell.present(
      ShellPresets.snackbar(
        id: 'upload',
        duration: const Duration(seconds: 30),
        data: 0,
        builder: (context) {
          final percent = AppShell.dataOf<int>(context) ?? 0;
          return SafeArea(
            child: Card(
              margin: const EdgeInsets.all(16),
              child: ListTile(
                title: Text('Uploading… $percent%'),
                subtitle: LinearProgressIndicator(value: percent / 100),
              ),
            ),
          );
        },
      ),
    );
    for (var percent = 20; percent <= 100; percent += 20) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      AppShell.update('upload', percent);
    }
    AppShell.hide('upload');
    _toast('Uploaded');
  }

  /// A toast that spins in, the app's own way.
  static void spin() => AppShell.present(
    ShellPresets.toast(
      id: 'spin',
      look: ShellLooks.toast,
      data: const ShellMessage('Spun in, the app\'s own way', icon: Icons.autorenew),
      transitionDuration: const Duration(milliseconds: 500),
      transitionBuilder: (context, t, child) => FadeTransition(
        opacity: t,
        child: AnimatedBuilder(
          animation: t,
          child: child,
          builder: (_, child) => Transform.rotate(angle: (1 - t.value) * math.pi, child: child),
        ),
      ),
    ),
  );

  /// A sheet with its own lighter dim.
  static void lightSheet() => AppShell.present(
    ShellContent(
      id: 'light',
      slot: ShellSlot.modal,
      look: ShellLooks.sheet,
      data: ShellMessage('Its own dim', body: 'This sheet brings a lighter dim than the shell\'s.'),
      alignment: Alignment.bottomCenter,
      dismissible: true,
      transition: ShellTransition.slideUp,
      frame: (context, child) => Material(
        type: MaterialType.transparency,
        child: ColoredBox(color: Colors.black12, child: child),
      ),
    ),
  );

  /// A toast at each edge, each corner and the middle, each sliding in from its own edge.
  static void everyEdge() {
    const places = {
      'Top left': Alignment.topLeft,
      'Top': Alignment.topCenter,
      'Top right': Alignment.topRight,
      'Left': Alignment.centerLeft,
      'Middle': Alignment.center,
      'Right': Alignment.centerRight,
      'Bottom left': Alignment.bottomLeft,
      'Bottom': Alignment.bottomCenter,
      'Bottom right': Alignment.bottomRight,
    };
    for (final MapEntry(key: name, value: at) in places.entries) {
      AppShell.present(
        ShellPresets.toast(
          id: 'edge_$name',
          look: ShellLooks.toast,
          data: ShellMessage(name),
          alignment: at,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  /// A popup from the right edge, dragged or tapped away.
  static void sidePopup() => AppShell.present(
    ShellPresets.popup(
      id: 'side',
      look: ShellLooks.popup,
      alignment: Alignment.centerRight,
      data: const ShellMessage('From the right', body: 'Any popup can sit at any edge.', icon: Icons.east),
    ),
  );

  /// Any kind takes any setting: a popup that times out and is dragged away, like a toast.
  static void timedPopup() => AppShell.present(
    ShellPresets.popup(
      id: 'timed',
      look: ShellLooks.popup,
      data: const ShellMessage('Gone in 3 seconds', body: 'A popup with a toast\'s time and drag.', icon: Icons.timer),
    ).copyWith(duration: const Duration(seconds: 3), swipeable: true),
  );

  static final buttons = <(String, VoidCallback)>[
    ('Toasts at every edge', everyEdge),
    ('Popup at the right edge', sidePopup),
    ('Popup with a toast\'s time and drag', timedPopup),
    ('Popup that answers back', ask),
    ('Snackbar updated while it shows', upload),
    ('Snackbar: +3s to its time', () => AppShell.extend('deleted', const Duration(seconds: 3))),
    ('Toast: the app\'s own animation', spin),
    ('Sheet with its own dim', lightSheet),
  ];
}
