import 'package:flutter/material.dart';

import 'shell_message.dart';
import 'shell_time_bar.dart';

/// The default looks' shared card: the theme's surfaces, rounded, raised, with the time bar along its bottom.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.color, this.radius = 16, this.margin = const EdgeInsets.all(12), this.onTap});

  final Widget child;
  final Color? color;
  final double radius;
  final EdgeInsets margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Material(
        color: color ?? Theme.of(context).colorScheme.inverseSurface,
        elevation: 6,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          child: Column(mainAxisSize: MainAxisSize.min, children: [child, const ShellTimeBar()]),
        ),
      ),
    );
  }
}

/// A short note: an icon and a line, in a pill.
class ShellToastView extends StatelessWidget {
  const ShellToastView(this.message, {super.key});

  final ShellMessage message;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onInverseSurface;
    // As big as the toast, not its slot, so toasts at the left, the middle and the right of a row stay apart; its time
    // bar as wide as its text.
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: IntrinsicWidth(
        child: _Card(
          radius: 40,
          onTap: message.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (message.leading != null || message.icon != null) ...[
                  message.leading ?? Icon(message.icon, color: on, size: 20),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(message.title, style: TextStyle(color: on)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A note at the bottom with its action (Undo).
class ShellSnackbarView extends StatelessWidget {
  const ShellSnackbarView(this.message, {super.key});

  final ShellMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      radius: 12,
      onTap: message.onTap,
      child: ListTile(
        leading: message.leading ?? (message.icon == null ? null : Icon(message.icon, color: scheme.onInverseSurface)),
        title: Text(message.title, style: TextStyle(color: scheme.onInverseSurface)),
        trailing: message.action == null
            ? null
            : TextButton(
                onPressed: message.onAction,
                child: Text(message.action!, style: TextStyle(color: scheme.inversePrimary)),
              ),
      ),
    );
  }
}

/// An in-app notification: who or what (its leading), its title and body; a tap opens it.
class ShellNotificationView extends StatelessWidget {
  const ShellNotificationView(this.message, {super.key});

  final ShellMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      radius: 18,
      color: scheme.surfaceContainerHighest,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      onTap: message.onTap,
      child: ListTile(
        leading: message.leading ?? (message.icon == null ? null : CircleAvatar(child: Icon(message.icon))),
        title: Text(message.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: message.body == null ? null : Text(message.body!, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

/// A popup in the middle: its title, body and action ([onClose] for OK when it has none).
class ShellPopupView extends StatelessWidget {
  const ShellPopupView(this.message, {super.key, required this.onClose, this.alignment = Alignment.center});

  final ShellMessage message;

  /// Where it sits: the middle, an edge or a corner.
  final Alignment alignment;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      alignment: alignment,
      icon: message.icon == null ? null : Icon(message.icon),
      title: Text(message.title),
      content: message.body == null ? null : Text(message.body!),
      actions: [
        if (message.action != null)
          TextButton(onPressed: onClose, child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          onPressed: message.onAction ?? onClose,
          child: Text(message.action ?? MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

/// A sheet from the bottom: a handle, its title, body and action.
class ShellSheetView extends StatelessWidget {
  const ShellSheetView(this.message, {super.key, this.child});

  final ShellMessage message;

  /// More under its body (a list of choices).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(color: scheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text(message.title, style: Theme.of(context).textTheme.titleLarge),
              if (message.body != null) ...[const SizedBox(height: 8), Text(message.body!)],
              ?child,
              if (message.action != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: message.onAction, child: Text(message.action!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
