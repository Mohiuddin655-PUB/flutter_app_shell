import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_group.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';
import 'shell_slot_view.dart';

/// A floating slot over [child]: each content at its alignment (an edge, a corner or the middle), those at the same
/// place laid out together as [layout] (or [builder]) says, clear of the system's bars unless [safeArea] is false.
/// With nothing in it, [child] alone.
class ShellFloating extends StatelessWidget {
  const ShellFloating({
    super.key,
    required this.slot,
    required this.layout,
    required this.stackOffset,
    required this.safeArea,
    required this.child,
    this.builder,
  });

  final ShellSlot slot;
  final ShellLayout layout;
  final ShellLayoutBuilder? builder;
  final double stackOffset;
  final bool safeArea;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShellSlotView(
      slot: slot,
      child: child,
      builder: (context, shown, child) {
        if (shown.isEmpty) return child;
        // Over the keyboard: one at the bottom sits above it, not under it.
        final media = MediaQuery.of(context);
        final keyboard = media.viewInsets.bottom;
        final places = <Alignment, List<ShellContent>>{};
        for (final c in shown.all) {
          (places[ShellRegistry.i.alignmentOf(c)] ??= []).add(c);
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            child,
            Padding(
              padding: EdgeInsets.only(bottom: keyboard),
              child: MediaQuery(
                data: media.removeViewInsets(removeBottom: true).removePadding(removeBottom: keyboard > 0),
                // Its own Overlay: a text field in a content (a reply) can be focused and selected above the pages.
                child: Overlay.wrap(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final MapEntry(key: at, value: contents) in places.entries)
                        // Keyed by its place, so a place coming or going leaves the others' contents as they are.
                        Align(
                          key: ValueKey(at),
                          alignment: at,
                          child: SafeArea(
                            top: safeArea,
                            bottom: safeArea,
                            left: safeArea,
                            right: safeArea,
                            child: ShellGroup(
                              shown: ShellShown(all: contents, leaving: shown.leaving, onGone: shown.onGone),
                              layout: layout,
                              builder: builder,
                              stackOffset: stackOffset,
                              alignment: at,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
