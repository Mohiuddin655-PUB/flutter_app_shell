import 'package:flutter/material.dart';

/// The default dim behind a modal (`AppShell(modalFrame: ShellDim.frame)`), with the Material its text needs.
abstract final class ShellDim {
  static Widget frame(BuildContext context, Widget? child) => Material(
    type: MaterialType.transparency,
    child: ColoredBox(color: Colors.black54, child: child),
  );
}
