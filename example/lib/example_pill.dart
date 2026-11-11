import 'package:flutter/material.dart';
import 'package:flutter_app_shell/flutter_app_shell.dart';

/// A toast as a pill, its time as a ring around its icon (from `AppShell.progressOf`).
class ExamplePill extends StatelessWidget {
  const ExamplePill(this.text, this.icon, this.color, this.iconColor, {super.key});

  final String text;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final progress = AppShell.progressOf(context);
    return Center(
      heightFactor: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Material(
          color: color,
          shape: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (progress != null)
                      SizedBox.square(
                        dimension: 32,
                        child: AnimatedBuilder(
                          animation: progress,
                          builder: (_, _) => CircularProgressIndicator(
                            value: 1 - progress.value,
                            strokeWidth: 2.5,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    Icon(icon, color: iconColor),
                  ],
                ),
                const SizedBox(width: 8),
                Text(text, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
