import 'package:flutter/material.dart';
import 'package:flutter_app_shell/flutter_app_shell.dart';

import 'example_contents.dart';
import 'example_page.dart';

void main() => runApp(const ExampleApp());

/// Two pages (home and shop) under one shell: popups, a header, banners, toasts, snackbars, notifications and a
/// sheet, in the package's default looks and the app's own, each shown from a button.
class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  ShellLayout _banners = ShellLayout.list;

  void _toggleLayout() =>
      setState(() => _banners = _banners == ShellLayout.list ? ShellLayout.stack : ShellLayout.list);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      navigatorObservers: [AppShell.observer],
      initialRoute: 'home',
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => settings.name == 'shop'
            ? const ExamplePage('Shop')
            : ExamplePage('Home', layout: _banners, onLayout: _toggleLayout),
      ),
      builder: (context, child) => AppShell(
        contents: ExampleContents.all,
        // The package's looks, and the app's own beside them.
        looks: {...ShellLooks.defaults, ...ExampleContents.looks},
        layouts: {ShellSlot.bottom: _banners, ShellSlot.top: ShellLayout.stack},
        modalFrame: ShellDim.frame,
        // Every content fades in and out unless it sets its own.
        transition: ShellTransition.fade,
        child: child!,
      ),
    );
  }
}
