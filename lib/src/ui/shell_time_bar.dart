import 'package:flutter/material.dart';

import '../shell_entry.dart';

/// The time left of the content around it (a toast's, a snackbar's), as a thin bar that empties; nothing in a content
/// without a `duration`.
class ShellTimeBar extends StatelessWidget {
  const ShellTimeBar({super.key, this.color, this.height = 3});

  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final progress = ShellEntry.progressOf(context);
    if (progress == null) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) => LinearProgressIndicator(
        value: 1 - progress.value,
        minHeight: height,
        color: color,
        backgroundColor: Colors.transparent,
      ),
    );
  }
}
