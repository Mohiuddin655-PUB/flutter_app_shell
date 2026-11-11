import 'package:flutter/widgets.dart';

import 'shell_content.dart';
import 'shell_registry.dart';
import 'shell_slot.dart';

/// What a slot draws now: the contents that show, and those still animating out ([leaving]), each where it was.
class ShellShown {
  const ShellShown({required this.all, required this.leaving, required this.onGone});

  final List<ShellContent> all;
  final Set<ShellContent> leaving;

  /// Its way out has ended: it leaves the tree.
  final ValueSetter<ShellContent> onGone;

  bool get isEmpty => all.isEmpty;

  /// The ones that show, not leaving.
  Iterable<ShellContent> get showing => all.where((c) => !leaving.contains(c));
}

/// Builds [slot] over [child] from what shows in it now. Rebuilds only when that changes (one comes, goes or moves up),
/// not on every change to their data: each content redraws itself. One that goes with an animation stays, leaving,
/// until its way out ends.
///
/// [builder] gets [child] keyed, so it can give back [child] alone while nothing shows (no tree of the slot's own on a
/// page with nothing for it) and wrap it again when something does, the pages keeping their state either way.
class ShellSlotView extends StatefulWidget {
  const ShellSlotView({super.key, required this.slot, required this.builder, required this.child});

  final ShellSlot slot;
  final Widget Function(BuildContext context, ShellShown shown, Widget child) builder;
  final Widget child;

  @override
  State<ShellSlotView> createState() => _ShellSlotViewState();
}

class _ShellSlotViewState extends State<ShellSlotView> {
  final _registry = ShellRegistry.i;

  /// Moves [ShellSlotView.child] in and out of the slot's own tree without rebuilding it.
  final _child = GlobalKey();

  late List<ShellContent> _all = _registry.showing(widget.slot);
  final _leaving = <ShellContent>{};

  /// The slot's contents' own listenables, listened to while they are in the slot.
  List<Listenable> _data = const [];

  @override
  void initState() {
    super.initState();
    _registry.addListener(_contentsChanged);
    _registry.pages.addListener(_check);
    _listenToData();
  }

  void _contentsChanged() {
    _listenToData();
    _check();
  }

  void _listenToData() {
    for (final l in _data) {
      l.removeListener(_check);
    }
    _data = [for (final c in _registry.inSlot(widget.slot)) ?c.listenable];
    for (final l in _data) {
      l.addListener(_check);
    }
  }

  void _check() {
    if (!mounted) return;
    final next = _registry.showing(widget.slot);
    // Those gone with a way out stay where they were until it ends; those back stop leaving.
    final all = [...next];
    final leaving = <ShellContent>{};
    for (final (i, c) in _all.indexed) {
      if (next.contains(c) || !_registry.animates(c)) continue;
      leaving.add(c);
      all.insert(i.clamp(0, all.length), c);
    }
    if (_same(all, _all) && leaving.length == _leaving.length && leaving.containsAll(_leaving)) return;
    setState(() {
      _all = all;
      _leaving
        ..clear()
        ..addAll(leaving);
    });
  }

  void _gone(ShellContent c) {
    if (!mounted || !_leaving.contains(c)) return;
    setState(() {
      _leaving.remove(c);
      _all = [..._all]..remove(c);
    });
  }

  static bool _same(List<ShellContent> a, List<ShellContent> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _registry.removeListener(_contentsChanged);
    _registry.pages.removeListener(_check);
    for (final l in _data) {
      l.removeListener(_check);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    ShellShown(all: _all, leaving: _leaving, onGone: _gone),
    KeyedSubtree(key: _child, child: widget.child),
  );
}
