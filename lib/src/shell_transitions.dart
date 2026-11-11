import 'package:flutter/widgets.dart';

import 'shell_slot.dart';

/// [child] coming in by [transition] as [t] runs from 0 to 1 (and going out as it runs back), sitting at [alignment].
Widget shellTransition(ShellTransition transition, Animation<double> t, Widget child, Alignment alignment) {
  Animation<Offset> from(Offset start) => Tween(begin: start, end: Offset.zero).animate(t);
  if (transition == ShellTransition.slide) {
    // From its nearest edge: the side it leans to, up or down first.
    final edge = alignment.y != 0 ? Offset(0, alignment.y.sign) : Offset(alignment.x.sign, 0);
    if (edge == Offset.zero) return shellTransition(ShellTransition.scale, t, child, alignment);
    return SlideTransition(position: from(edge), child: child);
  }
  return switch (transition) {
    ShellTransition.none => child,
    ShellTransition.fade => FadeTransition(opacity: t, child: child),
    ShellTransition.scale => FadeTransition(
      opacity: t,
      child: ScaleTransition(scale: Tween(begin: .9, end: 1.0).animate(t), child: child),
    ),
    ShellTransition.slideUp => SlideTransition(position: from(const Offset(0, 1)), child: child),
    ShellTransition.slideDown => SlideTransition(position: from(const Offset(0, -1)), child: child),
    ShellTransition.slideRight => SlideTransition(position: from(const Offset(-1, 0)), child: child),
    ShellTransition.slideLeft => SlideTransition(position: from(const Offset(1, 0)), child: child),
    ShellTransition.slide => child,
  };
}
