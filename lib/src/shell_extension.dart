/// Something outside the shell that shows through it, such as a notifications package's banners: attached while the
/// shell is, it presents, updates and hides its own contents with `AppShell`'s members (`present`, `update`, `hide`,
/// `pause`…), and the shell stays free of it.
abstract class ShellExtension {
  const ShellExtension();

  /// The shell is up: start listening to the outside source.
  void attach();

  /// The shell is gone: stop listening.
  void detach();
}
