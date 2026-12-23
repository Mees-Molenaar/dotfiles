# dotfiles

On Omarchy, run `./install.sh` from a checkout you intend to keep. It links
Hyprland, the Omarchy bar and workspace widget, Neovim, Herdr, Claude Code
instructions, shared skills (`~/.agents/skills/`), and Bash aliases. It does not install packages or
set up Kitty or LeftWM.

The installer is safe to rerun. It prints a backup directory under
`~/.local/state/dotfiles/` (or `$XDG_STATE_HOME/dotfiles/`) if it replaces
anything. To undo, remove the installed symlinks and move the originals back
from `config/`, `claude/`, `agents/`, or `home/` in that backup; restore
`home/.bashrc` if needed. Unrelated skills and Omarchy plugins are left in place.

Open a new Bash or Neovim session after installing. Run `hyprctl reload`
and `hyprctl configerrors` to apply and check Hyprland, `omarchy restart shell`
to load the bar widget, and `herdr server reload-config` if Herdr is running.
Some app settings tools replace symlinks when saving; rerun the installer if
that happens (it backs up the replacement file).
