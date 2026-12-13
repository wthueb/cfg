# macOS 27.2 menu-bar reveal strip and Siri

`menu-bar-strip.patch` adapts the dynamic layering described in
[SketchyBar #850](https://github.com/FelixKratz/SketchyBar/issues/850#issuecomment-6815768799)
and [StableBar #369](https://github.com/Seb-GRAF/StableBar/pull/369).

On affected displays, SketchyBar keeps its bar, brackets, and items one level
above the last observed MenuBarAgent reveal strip (usually level 26), even if
the strip disappears from the window list during a Space switch. Within one
point of the display's top edge, the pointer lowers the bar to its configured
`topmost = "window"` level so the strip can receive hover. A visible or sliding
native menu at level 24 keeps the bar low after the pointer leaves the edge.
On macOS 27.2.1, Window Server can own that menu. Its window is ignored while
the strip is present, so a closing or stale menu doesn't keep the bar low.

Siri's notch overlay also uses level 25. An onscreen `Siri` window at that
level or above intersecting the display's upper 50 points restores the
configured bar level, even when the reveal strip is present. Siri's ordinary
level-0 app window is ignored. Detection is display-local, and the bar rises
again after the overlay disappears unless the native menu is still visible.

The implementation lives inside SketchyBar, with no additional daemon or
permissions. It scans windows at 30 Hz while the pointer is in a display's
upper 50 points or a native menu or Siri overlay is visible. Otherwise it
checks the pointer and windows at 10 Hz so keyboard- or voice-invoked Siri
is detected without moving the pointer. Scanning continues even when no strip
was previously detected, permitting recovery after screen lock or display changes.
The timer pauses work during sleep and is released on configuration reload.

The overlay builds SketchyBar 2.24.1 from the pinned unstable input and runs
`tests/menu-bar-strip.c` during its Nix check phase. Tests cover display-local
strips, visible/sliding/hidden menus, unrelated windows, full-display shields,
displays with negative coordinates, top-edge hover, Siri overlay geometry,
ordinary Siri app windows, layer changes, and layer restoration after missing
strip samples or overlapping overlays.

Manual regression checks:

- Single-click spaces on a normal desktop.
- Push the pointer to the top edge, use the native menu, and move away.
- Repeat after switching spaces, locking/unlocking, and changing displays.
- Invoke Siri with the pointer away from the bar; check that its notch overlay
  covers the bar and that the bar becomes clickable again after dismissal.
- Check Siri on each display and with the native menu already visible.
- Check normal fullscreen behavior (`show_in_fullscreen` remains unchanged).

# Notch-aware window title

`truncate-to-notch.patch` adds `truncate_to_notch = true` for left-side items
on top bars. The layout uses the display's safe area from `NSScreen` and the
item's position after the items to its left. On a display without a notch it
reserves room for visible center and right items instead.

Core Text adds a single `…` only when the label must be shortened. The full
label is preserved for queries and the title's hover popup. The Nix check phase
runs `tests/text-truncation.c` for fitting text, ellipsis placement, and very
narrow widths.
