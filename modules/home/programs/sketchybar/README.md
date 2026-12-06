# Preview checkout changes

From the repo root, enter the Lua debugging shell and start the preview:

```nu
nix develop .#sketchybar
sketchybar-preview
```

You can also enter this directory with direnv enabled and run
`sketchybar-preview` there. The preview reads the checkout instead of the Nix
store, so SketchyBar's existing hotload watcher sees Lua edits. `inspect` is
available to the preview and Lua REPL, but is not installed in the managed bar.
The preview uses the active Home Manager settings, including height and enabled
integrations. If your settings are elsewhere, set `SKETCHYBAR_SETTINGS` to the
path to your `bar_config.lua` before running the command.

Starting the preview temporarily stops the Home Manager bar. Press Ctrl-C to
stop the preview and restore the managed bar. Entering the dev shell alone does
not stop the bar or change your system configuration.
