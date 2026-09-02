#!/usr/bin/env bash

PROJECT_DIRS=(
  "$HOME/ubunty/apps"
  "$HOME/Repos"
  "$HOME/Playground"
)

SELECTED_DIR=$(fdfind . -t d ~/ubunty/apps/ ~/ ~/Repos ~/Playground --min-depth 1 --max-depth 1| fzf --prompt="Select workspace > ")

# User hit Esc / nothing selected
if [ -z "$SELECTED_DIR" ]; then
  echo "No workspace selected, aborting."
  exit 1
fi

# Resolve to absolute path & make sure it exists
TARGET_DIR=$(cd "$SELECTED_DIR" 2>/dev/null && pwd) || {
  echo "Directory does not exist: $SELECTED_DIR"
  exit 1
}

KITTY_SOCKET="unix:/tmp/kitty-developing"

TAB_NAME=$(basename "$TARGET_DIR" | tr . _)

echo "TAB_NAME=$TAB_NAME" >&2
kitty @ --to "$KITTY_SOCKET" ls | jq -r '.[] | .tabs[] | .id, .title' >&2

TAB_EXISTS="$(
  kitty @ --to "$KITTY_SOCKET" ls \
  | jq -r --arg name "$TAB_NAME" \
      '.[] | .tabs[] | select(.title == $name) | .id' \
  | head -n 1
)"

echo "TAB_EXISTS=[$TAB_EXISTS]" >&2

if [ -n "$TAB_EXISTS" ]; then
    # Tab exists → navigate / focus it
    kitty @ --to "$KITTY_SOCKET" focus-tab --match "title:$TAB_NAME"
    exit 0
fi

# Check if a kitty instance is running (remote control will succeed)
if kitty @ --to "$KITTY_SOCKET" ls >/dev/null 2>&1; then
  # Kitty is running → open a new tab in that instance
  if [ $# -eq 0 ]; then
    kitty @ --to "$KITTY_SOCKET" launch --type=tab --tab-title "$TAB_NAME" --cwd="$TARGET_DIR" >/dev/null 2>&1 &
  else
    kitty @ --to "$KITTY_SOCKET" launch --type=tab --tab-title "$TAB_NAME" --cwd="$TARGET_DIR" bash -lc "$*" >/dev/null 2>&1 &
  fi
  # Ugly, but otherwise the bash scropts exits before finishing
  sleep 0.05
else
  # No kitty instance → start a new window in that directory
  if [ $# -eq 0 ]; then
    setsid nohup kitty \
      --listen-on "$KITTY_SOCKET" \
      --directory "$TARGET_DIR" \
      --title "$TAB_NAME" \
      </dev/null >/dev/null 2>&1 &
  else
    setsid nohup kitty \
      --listen-on "$KITTY_SOCKET" \
      --directory "$TARGET_DIR" \
      --title "$TAB_NAME" \
      bash -lc "$*" \
      </dev/null >/dev/null 2>&1 &
  fi
  # Ugly, but otherwise the bash scropts exits before finishing
  sleep 0.2
  kitty @ --to "$KITTY_SOCKET" set-tab-title --match id:1 "$TAB_NAME"
fi

