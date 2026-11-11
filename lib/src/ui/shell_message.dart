import 'package:flutter/widgets.dart';

/// What the default looks draw ([ShellLooks]): give it as a content's `data`.
class ShellMessage {
  const ShellMessage(this.title, {this.body, this.icon, this.leading, this.action, this.onAction, this.onTap});

  final String title;
  final String? body;
  final IconData? icon;

  /// In place of [icon] (an avatar, say).
  final Widget? leading;

  /// A button's label and what it does (Undo, Open…).
  final String? action;
  final VoidCallback? onAction;

  /// A tap on the whole of it (open the chat a notification is about).
  final VoidCallback? onTap;
}
