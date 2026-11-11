import 'package:flutter/material.dart';
import 'package:flutter_app_shell/flutter_app_shell.dart';

/// The example's registered contents, and its own looks beside the package's.
abstract final class ExampleContents {
  /// Data a content follows: the header shows while this is true.
  static final offline = ValueNotifier(false);

  static Widget _popup(String id, String title, String body, {VoidCallback? onOpen}) => Center(
    child: AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        if (onOpen != null) TextButton(onPressed: onOpen, child: const Text('Open shop')),
        FilledButton(onPressed: () => AppShell.hide(id), child: const Text('OK')),
      ],
    ),
  );

  static Widget _banner(String text, Color color, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: Material(
      color: color,
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        leading: Icon(icon, color: Colors.white),
        title: Text(
          text,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );

  static final all = [
    // Popups: one at a time, the higher priority first; they come and go with a scale.
    ShellContent(
      id: 'update',
      slot: ShellSlot.modal,
      priority: 20,
      shown: false,
      transition: ShellTransition.scale,
      builder: (_) => _popup('update', 'Update available', 'Priority 20: shows before the welcome popup.'),
    ),
    ShellContent(
      id: 'welcome',
      slot: ShellSlot.modal,
      priority: 10,
      shown: false,
      transition: ShellTransition.scale,
      builder: (_) => _popup(
        'welcome',
        'Welcome',
        'Priority 10: shows once the update popup is closed.',
        onOpen: () {
          AppShell.hide('welcome');
          AppShell.navigator?.pushNamed('shop');
        },
      ),
    ),
    // A header that moves the pages down while its data says so; above the pages, so it brings its own Material.
    ShellContent(
      id: 'offline',
      slot: ShellSlot.header,
      listenable: offline,
      when: () => offline.value,
      overlap: (context) => MediaQuery.paddingOf(context).top,
      builder: (context) => Material(
        color: Colors.deepOrange,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 12, 16, 12),
          child: const Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.white),
              SizedBox(width: 12),
              Text(
                'You are offline',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    ),
    // Banners at the bottom: on every page, or only on the shop; they slide up and down.
    for (final (id, priority, text, color, icon) in [
      ('sale', 3, 'Sale: 30% off today', Colors.pink, Icons.local_offer),
      ('tip', 2, 'Tip: swipe to see more', Colors.indigo, Icons.lightbulb),
    ])
      ShellContent(
        id: id,
        slot: ShellSlot.bottom,
        priority: priority,
        shown: false,
        transition: ShellTransition.slideUp,
        builder: (_) => _banner(text, color, icon),
      ),
    ShellContent(
      id: 'cart',
      slot: ShellSlot.bottom,
      priority: 1,
      pages: {'shop'},
      transition: ShellTransition.slideUp,
      builder: (_) => _banner('Shop only: 2 items in your cart', Colors.teal, Icons.shopping_cart),
    ),
  ];

  /// The app's own looks by tag; "success" is restyled from a button.
  static const looks = {'success': success, 'error': error, 'message': message};

  static Widget success(BuildContext context, ShellContent c) =>
      _Pill(c.data as String, Icons.check_circle, Colors.black87, Colors.greenAccent);
  static Widget error(BuildContext context, ShellContent c) =>
      _Pill(c.data as String, Icons.error, Colors.red.shade700, Colors.white);
  static Widget successOutlined(BuildContext context, ShellContent c) =>
      _Pill(c.data as String, Icons.verified, Colors.green.shade600, Colors.white);

  /// A new message, as a chat app shows it: who and what; a tap opens the shop (as it would open the chat).
  static Widget message(BuildContext context, ShellContent c) {
    final (who, text) = c.data as (String, String);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Material(
        color: const Color(0xFF2B2D31),
        elevation: 6,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () {
            AppShell.hide(c.id);
            AppShell.navigator?.pushNamed('shop');
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CircleAvatar(backgroundColor: Colors.indigoAccent, child: Text(who[0])),
                title: Text(
                  who,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(text, style: const TextStyle(color: Colors.white70)),
                trailing: const Text('now', style: TextStyle(color: Colors.white38)),
              ),
              // The package's time bar, in the app's own look.
              const ShellTimeBar(color: Colors.amber),
            ],
          ),
        ),
      ),
    );
  }
}

/// A toast as a pill, its time as a ring around its icon (from `AppShell.progressOf`).
class _Pill extends StatelessWidget {
  const _Pill(this.text, this.icon, this.color, this.iconColor);

  final String text;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final progress = AppShell.progressOf(context);
    return Center(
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
