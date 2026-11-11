/// Where a [ShellContent] shows around the pages.
enum ShellSlot {
  /// Over everything, the pages dimmed under it: while one shows, the pages take no tap and back stays with it.
  modal,

  /// At the very top, the pages moved down by its height (less its `overlap`) as it slides in and back up as it goes.
  header,

  /// Floating over the top of the pages.
  top,

  /// Floating over the bottom of the pages.
  bottom,
}

/// How a slot shows several contents at once, highest priority first (then in the order they were added).
enum ShellLayout {
  /// Only the first; the next shows once it goes.
  queue,

  /// All of them, one under the other.
  list,

  /// All of them as a stack of cards, the first in front and each one behind a little lower.
  stack,
}

/// How a content comes in when it starts to show, and goes out.
enum ShellTransition {
  none,
  fade,
  scale,

  /// From the edge it sits at (its `alignment`): from the top for one at the top, from the left for one at the left;
  /// one in the middle scales in.
  slide,

  /// From the bottom, the top, the left or the right.
  slideUp,
  slideDown,
  slideRight,
  slideLeft,
}
