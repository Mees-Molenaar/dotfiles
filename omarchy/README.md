# Omarchy shell overrides

This directory tracks personal Omarchy shell configuration.

## Workspace indicators

`plugins/mees.workspaces/` is a user-owned clone of Omarchy's workspace bar widget. It displays workspaces 1–9 by default.

The live files at `~/.config/omarchy/plugins/mees.workspaces/` are symlinked to this directory. Keep the live `mees.workspaces` directory itself as a real directory: Omarchy only discovers plugins from real directories.

To change the visible default workspaces, edit the `ids` array in `plugins/mees.workspaces/Workspaces.qml`, then apply it with:

```sh
omarchy restart shell
```

`shell.json` selects this widget in the bar layout (`"id": "mees.workspaces"`).
