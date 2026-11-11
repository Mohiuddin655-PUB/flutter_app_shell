import 'package:flutter/material.dart';
import 'package:flutter_app_shell/flutter_app_shell.dart';

import 'example_contents.dart';
import 'example_more.dart';

var _messages = 0;

/// A page of buttons, each showing, hiding or presenting one kind of content.
class ExamplePage extends StatelessWidget {
  const ExamplePage(this.title, {super.key, this.onLayout, this.layout});

  final String title;
  final VoidCallback? onLayout;
  final ShellLayout? layout;

  static void _present(ShellContent content) => AppShell.present(content);

  @override
  Widget build(BuildContext context) {
    final buttons = <(String, VoidCallback)>[
      (
        'Show both popups',
        () {
          AppShell.show('welcome');
          AppShell.show('update');
        },
      ),
      ('Toggle offline header', () => ExampleContents.offline.value = !ExampleContents.offline.value),
      ('Toggle sale banner', () => AppShell.toggle('sale')),
      ('Toggle tip banner', () => AppShell.toggle('tip')),
      // The app's own looks, by tag.
      ('Toast: app look "success"', () => _present(ShellPresets.toast(id: 'saved', look: 'success', data: 'Saved'))),
      ('Toast: app look "error"', () => _present(ShellPresets.toast(id: 'failed', look: 'error', data: 'Not saved'))),
      ('Restyle the "success" look', () => AppShell.look('success', ExampleContents.successOutlined)),
      (
        'Notification: app look',
        () {
          final n = ++_messages;
          final who = ['Maya', 'Rafi', 'Lena'][n % 3];
          _present(
            // Dragged sideways, its own way, instead of up.
            ShellContent(
              id: 'message_$n',
              slot: ShellSlot.top,
              look: 'message',
              data: (who, 'Message $n: around later?'),
              duration: const Duration(seconds: 5),
              swipeable: true,
              swipeDirection: DismissDirection.horizontal,
              transition: ShellTransition.slideDown,
            ),
          );
        },
      ),
      // The package's default looks.
      (
        'Toast: default look',
        () {
          _present(
            ShellPresets.toast(
              id: 'copied',
              look: ShellLooks.toast,
              data: const ShellMessage('Link copied', icon: Icons.link),
            ),
          );
        },
      ),
      (
        'Snackbar: default look',
        () {
          final message = ShellMessage(
            'Message deleted',
            icon: Icons.delete_outline,
            action: 'UNDO',
            onAction: () => AppShell.hide('deleted'),
          );
          _present(ShellPresets.snackbar(id: 'deleted', look: ShellLooks.snackbar, data: message));
        },
      ),
      (
        'Notification: default look',
        () {
          final message = ShellMessage(
            'Rafi',
            body: 'Are you around later?',
            icon: Icons.person,
            onTap: () => AppShell.hide('rafi'),
          );
          _present(ShellPresets.notification(id: 'rafi', look: ShellLooks.notification, data: message));
        },
      ),
      (
        'Popup: default look',
        () {
          const message = ShellMessage('Hello', body: 'Tap outside, or back, to close.', icon: Icons.waving_hand);
          _present(ShellPresets.popup(id: 'hello', look: ShellLooks.popup, data: message));
        },
      ),
      (
        'Bottom sheet: default look',
        () {
          final message = ShellMessage(
            'Share',
            body: 'Send this page to a friend.',
            action: 'Copy link',
            onAction: () => AppShell.hide('share'),
          );
          _present(ShellPresets.bottomSheet(id: 'share', look: ShellLooks.sheet, data: message));
        },
      ),
      // The app taking over.
      ...ExampleMore.buttons,
      if (onLayout != null) ('Banners as ${layout == ShellLayout.list ? 'a stack' : 'a list'}', onLayout!),
      if (onLayout != null) ('Open shop', () => Navigator.of(context).pushNamed('shop')),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          for (final (label, onTap) in buttons)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(onPressed: onTap, child: Text(label)),
            ),
        ],
      ),
    );
  }
}
