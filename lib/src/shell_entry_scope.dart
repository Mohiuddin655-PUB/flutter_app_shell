import 'package:flutter/widgets.dart';

/// A shown content's time and latest data, for its builder or look.
class ShellEntryScope extends InheritedWidget {
  const ShellEntryScope({super.key, required this.progress, required this.data, required super.child});

  final Animation<double>? progress;
  final Object? data;

  @override
  bool updateShouldNotify(ShellEntryScope old) => old.progress != progress || old.data != data;
}
