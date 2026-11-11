# flutter_app_shell

One place around every page of a Flutter app that decides which popup, sheet, banner, toast, snackbar or in-app
notification shows, on which page and when. The shell holds the logic; the app gives the look, or takes the
package's default ones.

<img src="screenshots/0_use_cases.png" alt="Use cases: what the app sets up, and what happens while it runs">

## Features

- **Slots**: `modal` (over everything, the pages dimmed), `header` (at the top, the pages moved down under it),
  `top` and `bottom` (floating).
- **Pages**: a content shows only on its `pages` (and every page opened over them), never on its `except`. Pages are
  route names, through `AppShell.observer`, or marked with `AppShell.enter` / `leave`.
- **Order**: highest `priority` first, then the order they were added. Each slot's layout is a `queue` (one at a
  time, the next when it goes), a `list` or a `stack` of cards.
- **When**: its own data says so (`when`, told by `listenable`), and its switch is on: `AppShell.show`, `hide` and
  `toggle` from any button. `AppShell.present` shows a one-off and forgets it once hidden.
- **Looks by tag**: a content names a `look` and gives its `data`; the app registers looks under tags
  (`AppShell(looks:)`, `AppShell.look`) and a new look under a tag restyles every content that names it. Or the
  content brings its own `builder`.
- **Default UI**: `ShellLooks.defaults` (toast, snackbar, notification, popup, sheet) draws a `ShellMessage`;
  `ShellDim.frame` dims behind popups; `ShellTimeBar` shows the time left.
- **Animated in and out**: a ready `transition` (fade, scale, slide up or down) or the app's own
  `transitionBuilder`, with its duration and curve, per content or for the whole shell. One that goes stays until
  its way out ends.
- **Timed**: a `duration` hides it by itself; `AppShell.progressOf(context)` gives its time so far, 0 to 1, to draw.
  `swipeable` ones are dragged away, and held to stop the time.
- **Popups**: back stays with a popup (the pages underneath are left alone); a `dismissible` one closes on back or a
  tap outside. `AppShell.navigator` opens a page from one.
- **Light**: a page with nothing to show has nothing of the shell's own around it; a hidden content builds nothing.

## What it looks like

| Popups by priority | Header | Banners as a list | Banners as a stack | In-app notifications |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshots/1_modal.png" width="160" alt="A popup over the dimmed page"> | <img src="screenshots/2_header.png" width="160" alt="An offline strip moving the page down"> | <img src="screenshots/3_list.png" width="160" alt="Two banners one under the other"> | <img src="screenshots/4_stack.png" width="160" alt="Two banners as stacked cards"> | <img src="screenshots/5_notification.png" width="160" alt="Message notifications stacked at the top"> |

| Toast | Snackbar | Bottom sheet | Popup (dismissible) |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/6_toast.png" width="160" alt="A toast at the top"> | <img src="screenshots/7_snackbar.png" width="160" alt="A snackbar with Undo and its time bar"> | <img src="screenshots/8_bottom_sheet.png" width="160" alt="A share sheet from the bottom"> | <img src="screenshots/9_popup.png" width="160" alt="A popup that closes on a tap outside"> |

## Use it

```dart
MaterialApp(
  navigatorObservers: [AppShell.observer],
  builder: (context, child) => AppShell(
    contents: [
      // The app's own look, on home and every page over it, while its data says so.
      ShellContent(
        id: 'offline',
        slot: ShellSlot.header,
        pages: {'home'},
        listenable: connection,
        when: () => !connection.value,
        builder: (context) => const OfflineStrip(),
      ),
    ],
    looks: {...ShellLooks.defaults, 'success': (context, c) => SuccessToast(c.data as String)},
    modalFrame: ShellDim.frame,
    transition: ShellTransition.fade,
    child: child!,
  ),
);

// Anywhere, from a button:
AppShell.present(ShellPresets.toast(id: 'saved', look: 'success', data: 'Saved'));
AppShell.present(ShellPresets.snackbar(
  id: 'deleted',
  look: ShellLooks.snackbar,
  data: ShellMessage('Message deleted', action: 'UNDO', onAction: undo),
));
AppShell.present(ShellPresets.notification(
  id: 'message_42',
  look: ShellLooks.notification,
  data: ShellMessage('Maya', body: 'Are you around later?', onTap: openChat),
));
AppShell.toggle('offline');
```

The [example](example/lib) shows every kind, in the default looks and the app's own.
