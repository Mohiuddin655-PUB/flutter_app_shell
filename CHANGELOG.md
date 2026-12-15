## 1.0.1

* A modal's `onBack` is asked first when back is pressed: one with something of its own open over it (a panel, a
  question) closes that and stays, rather than going as a whole.

## 1.0.0

* `AppShell` around every page: modal, header, top and bottom slots; contents by page, priority, data and switch;
  queue, list or stack layouts.
* Toasts, snackbars, in-app notifications, popups and bottom sheets (`ShellPresets`), shown once with
  `AppShell.present`; timed ones dragged away or held, their time from `AppShell.progressOf`.
* Looks by tag, the default ones in `ShellLooks`; transitions in and out, the app's own or ready ones.
* `present` returns the result `hide(id, result)` was given; `update(id, data)` and `dataOf(context)` change and read
  a content's data while it shows; `pause`, `resume`, `restart` and `extend` drive its time.
* `layoutBuilders` per slot, `swipeDirection` and a modal's own `frame` per content; presets take their own
  transition.
* Any content at any edge, corner or the middle by `alignment`, sliding in from it (`ShellTransition.slide`) and
  dragged away towards it; `copyWith` gives any kind any setting.
* `ShellExtension`: an outside source (a notifications package's in-app banners) shows through the shell, attached
  while it is.
