# Omarchy shell overrides

This directory tracks personal Omarchy shell configuration.

## Workspace indicators

`plugins/mees.workspaces/` is a user-owned clone of Omarchy's workspace bar widget. It always displays slots 1–9 on each monitor, plus 0 when slot 10 exists. It reads Omarchy’s monitor assignments from `$XDG_STATE_HOME/omarchy/monitors/workspaces` (default `~/.local/state/omarchy/monitors/workspaces`) so clicks and highlights match Super+number.

The live files at `~/.config/omarchy/plugins/mees.workspaces/` are symlinked to this directory. Keep the live `mees.workspaces` directory itself as a real directory: Omarchy only discovers plugins from real directories.

To change the visible default workspaces, edit `permanentSlots` in `plugins/mees.workspaces/Workspaces.qml`, then apply it with:

```sh
omarchy restart shell
```

`shell.json` selects this widget in the bar layout (`"id": "mees.workspaces"`).
