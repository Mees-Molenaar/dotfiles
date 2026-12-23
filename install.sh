#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config=${XDG_CONFIG_HOME:-$HOME/.config}
claude=${CLAUDE_DIR:-$HOME/.claude}
backup=

save() {
  local name=$1
  if [[ -z $backup ]]; then
    local state=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles
    mkdir -p -- "$state"
    backup=$(mktemp -d "$state/backup.XXXXXXXX")
    printf 'Backups: %s\n' "$backup"
  fi
  mkdir -p -- "$(dirname -- "$backup/$name")"
}

link() {
  local src=$repo/$1 dest=$2 name=$3
  if [[ ! -e $src ]]; then
    printf 'Missing source: %s\n' "$src" >&2
    exit 1
  fi
  if [[ -L $dest && $(readlink -- "$dest") == "$src" ]]; then
    return
  fi
  mkdir -p -- "$(dirname -- "$dest")"
  if [[ -e $dest || -L $dest ]]; then
    save "$name"
    mv -- "$dest" "$backup/$name"
  fi
  if ! ln -sT -- "$src" "$dest"; then
    if [[ -n $backup && ( -e $backup/$name || -L $backup/$name ) ]]; then
      mv -nT -- "$backup/$name" "$dest"
    fi
    exit 1
  fi
  printf 'Linked %s -> %s\n' "$dest" "$src"
}

for file in .luarc.json autostart.lua bindings.lua hyprland.lua hyprsunset.conf input.lua looknfeel.lua monitors.lua xdph.conf; do
  link "hypr/$file" "$config/hypr/$file" "config/hypr/$file"
done
for file in manifest.json Workspaces.qml; do
  plugin=omarchy/plugins/mees.workspaces
  link "$plugin/$file" "$config/$plugin/$file" "config/$plugin/$file"
done
link omarchy/shell.json "$config/omarchy/shell.json" config/omarchy/shell.json
link nvim "$config/nvim" config/nvim
link herdr/config.toml "$config/herdr/config.toml" config/herdr/config.toml

link claude-config/CLAUDE.md "$claude/CLAUDE.md" claude/CLAUDE.md
for skill in "$repo"/claude-config/skills/*/; do
  name=$(basename -- "$skill")
  link "claude-config/skills/$name" "$HOME/.agents/skills/$name" "agents/skills/$name"
  # Remove only the link created by the previous version of this installer.
  old=$claude/skills/$name
  if [[ -L $old && $(readlink -- "$old") == "$repo/claude-config/skills/$name" ]]; then
    unlink -- "$old"
    printf 'Removed old link %s\n' "$old"
  fi
done

link shell/.aliases "$HOME/.aliases" home/.aliases
aliases_line='[[ -r "$HOME/.aliases" ]] && source "$HOME/.aliases"'
if ! grep -Fxq -- "$aliases_line" "$HOME/.bashrc" 2>/dev/null; then
  if [[ -e $HOME/.bashrc ]]; then
    save home/.bashrc
    cp -p -- "$HOME/.bashrc" "$backup/home/.bashrc"
  fi
  printf '\n# Personal aliases from dotfiles\n%s\n' "$aliases_line" >> "$HOME/.bashrc"
  printf 'Added alias loading to %s\n' "$HOME/.bashrc"
fi
