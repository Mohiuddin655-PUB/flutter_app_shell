import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_group.dart';
import 'shell_slot.dart';
import 'shell_slot_view.dart';

/// The header slot over [child]: its contents slide in at the very top and the pages move down by their height (less
/// the first one's `overlap`), with that much less height; they slide back up as the last one goes.
class ShellHeader extends StatefulWidget {
  const ShellHeader({
    this.builder,
    super.key,
    required this.layout,
    required this.duration,
    required this.curve,
    required this.child,
  });

  final ShellLayout layout;
  final ShellLayoutBuilder? builder;
  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  State<ShellHeader> createState() => _ShellHeaderState();
}

class _ShellHeaderState extends State<ShellHeader> with SingleTickerProviderStateMixin {
  /// 0 gone, 1 fully in.
  late final _in = AnimationController(vsync: this, duration: widget.duration)..addStatusListener(_settled);

  /// What shows, kept while the last one slides out; null once it is out, when the pages show alone.
  ShellShown? _shown;

  /// The header, measured after each layout: the pages move down by its [_row].
  final _header = GlobalKey();
  double _row = 0;

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  /// Out: nothing of the header's own stays around the pages.
  void _settled(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) setState(() => _shown = null);
  }

  void _slide(bool visible) {
    final to = visible ? 1.0 : 0.0;
    if (_in.value == to && !_in.isAnimating) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _in.value = to;
    } else {
      _in.animateTo(to, curve: widget.curve);
    }
  }

  /// Its row once laid out (it first is in the frame that shows it), and again when its size changes.
  void _measure() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final height = _header.currentContext?.size?.height;
    final first = _shown?.all.firstOrNull;
    if (!mounted || height == null || first == null) return;
    final overlap = first.overlap?.call(context) ?? 0;
    final row = math.max(0.0, height - overlap);
    if (row != _row) setState(() => _row = row);
  });

  @override
  Widget build(BuildContext context) {
    return ShellSlotView(
      slot: ShellSlot.header,
      child: widget.child,
      builder: (context, shown, child) {
        final visible = shown.showing.isNotEmpty;
        if (!shown.isEmpty) _shown = shown;
        // Gone before it began to slide in: nothing to slide out, so nothing of the header's own stays.
        if (!visible && _in.value == 0 && !_in.isAnimating && shown.isEmpty) _shown = null;
        if (visible || _in.value > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _slide(visible) : null);
        }
        return _shown == null ? child : _frame(context, child);
      },
    );
  }

  Widget _frame(BuildContext context, Widget pages) {
    final media = MediaQuery.of(context);
    return AnimatedBuilder(
      animation: _in,
      // The pages keep their element as the header comes and goes: only where they start changes.
      child: pages,
      builder: (context, child) {
        final t = _in.value;
        if (t > 0) _measure();
        final shift = t * _row;
        return Stack(
          children: [
            Positioned.fill(
              top: shift,
              child: MediaQuery(
                data: media.copyWith(size: Size(media.size.width, media.size.height - shift)),
                child: child!,
              ),
            ),
            if (t > 0)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    heightFactor: t,
                    child: KeyedSubtree(
                      key: _header,
                      child: ShellGroup(shown: _shown!, layout: widget.layout, builder: widget.builder),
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
