import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_entry.dart';
import 'shell_slot.dart';
import 'shell_slot_view.dart';

/// What [shown] holds, laid out as [layout] says, the first (highest priority) first or in front; those leaving run
/// their way out where they were. Each keeps its element by its content, so one coming or going leaves the others'
/// state alone.
class ShellGroup extends StatelessWidget {
  const ShellGroup({
    super.key,
    required this.shown,
    required this.layout,
    this.stackOffset = 8,
    this.alignment = Alignment.topCenter,
    this.fit = StackFit.loose,
    this.builder,
  });

  final ShellShown shown;
  final ShellLayout layout;

  /// [ShellLayout.stack]: how much lower each card behind lies.
  final double stackOffset;

  /// Where a stack's cards line up: their top for a top slot, their bottom for a bottom one.
  final Alignment alignment;

  /// [ShellLayout.queue]: how its contents size (the modal's fill the screen).
  final StackFit fit;

  /// The app's own layout, over [layout].
  final ShellLayoutBuilder? builder;

  Widget _one(ShellContent c) =>
      ShellEntry(key: ObjectKey(c), content: c, leaving: shown.leaving.contains(c), onGone: shown.onGone);

  @override
  Widget build(BuildContext context) {
    if (shown.isEmpty) return const SizedBox.shrink();
    final custom = builder;
    if (custom != null) return custom(context, [for (final c in shown.all) _one(c)]);
    switch (layout) {
      case ShellLayout.queue:
        // The first that shows, over those still going out (in one Stack throughout, so it never starts again).
        final first = shown.showing.firstOrNull;
        return Stack(
          alignment: alignment,
          fit: fit,
          children: [for (final c in shown.leaving) _one(c), ?(first == null ? null : _one(first))],
        );
      case ShellLayout.list:
        return Column(mainAxisSize: MainAxisSize.min, children: [for (final c in shown.all) _one(c)]);
      case ShellLayout.stack:
        // Behind ones further down (or up, at the bottom), the first painted last so it is in front.
        final down = alignment.y <= 0;
        return Stack(
          alignment: alignment,
          children: [
            for (final (i, c) in shown.all.indexed.toList().reversed)
              Padding(
                padding: EdgeInsets.only(top: down ? i * stackOffset : 0, bottom: down ? 0 : i * stackOffset),
                // Only the card in front takes a tap.
                child: IgnorePointer(ignoring: i > 0, child: _one(c)),
              ),
          ],
        );
    }
  }
}
