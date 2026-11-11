import 'package:flutter/widgets.dart';

import '../app_shell.dart';
import '../shell_content.dart';
import 'shell_message.dart';
import 'shell_views.dart';

/// The default looks, by tag, each drawing a [ShellMessage] given as the content's `data`:
/// `AppShell(looks: ShellLooks.defaults)`, then `ShellPresets.toast(id: 'saved', look: ShellLooks.toast,
/// data: ShellMessage('Saved'))`. Any tag can be replaced with the app's own look (`AppShell.look`).
abstract final class ShellLooks {
  static const toast = 'toast';
  static const snackbar = 'snackbar';
  static const notification = 'notification';
  static const popup = 'popup';
  static const sheet = 'sheet';

  static ShellMessage _message(ShellContent c) =>
      c.data is ShellMessage ? c.data! as ShellMessage : ShellMessage('${c.data ?? ''}');

  static final Map<String, ShellLookBuilder> defaults = {
    toast: (context, c) => ShellToastView(_message(c)),
    snackbar: (context, c) => ShellSnackbarView(_message(c)),
    notification: (context, c) => ShellNotificationView(_message(c)),
    popup: (context, c) =>
        ShellPopupView(_message(c), alignment: c.alignment ?? Alignment.center, onClose: () => AppShell.hide(c.id)),
    sheet: (context, c) => ShellSheetView(_message(c)),
  };
}
