#!/usr/bin/env bash
# Restore the settings saved by install.sh.
#
#   bash restore.sh                     # oldest backup = the state before the first install.sh run
#   bash restore.sh /path/to/backup-dir # a specific backup
#
# Installed themes, icons, cursors and extensions stay on disk (unused once restored).
# Remove them by hand if wanted: ~/.themes/MacTahoe-*, ~/.local/share/icons/MacTahoe*,
# ~/.local/share/gnome-shell/extensions/rounded-window-corners@fxgn
set -Eeuo pipefail

STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/macos-tahoe-ubuntu"
B="${1:-$(find "$STATE_DIR" -maxdepth 1 -type d -name 'backup-*' 2>/dev/null | sort | head -n 1)}"
[[ -n "$B" && -f "$B/interface.dconf" ]] || { echo "no backup found in $STATE_DIR" >&2; exit 1; }

load() {   # dconf-dir file
  [[ -f "$2" ]] || return 0
  dconf reset -f "$1"
  dconf load "$1" < "$2"
}
load /org/gnome/desktop/interface/ "$B/interface.dconf"
load /org/gnome/desktop/wm/preferences/ "$B/wm.dconf"
load /org/gnome/shell/extensions/dash-to-dock/ "$B/dock.dconf"
load /org/gnome/shell/extensions/blur-my-shell/ "$B/blur-my-shell.dconf"

ext="$(cat "$B/enabled-extensions.txt" 2>/dev/null || true)"
[[ -n "$ext" ]] && dconf write /org/gnome/shell/enabled-extensions "$ext"
name="$(cat "$B/user-theme-name.txt" 2>/dev/null || true)"
if [[ -n "$name" ]]; then
  dconf write /org/gnome/shell/extensions/user-theme/name "$name"
else
  dconf reset /org/gnome/shell/extensions/user-theme/name
fi

# Folders that existed before install.sh are put back as they were
for d in gtk-3.0 gtk-4.0 fontconfig zed; do
  if [[ -e "$B/$d" ]]; then
    rm -rf -- "$HOME/.config/$d"
    cp -a "$B/$d" "$HOME/.config/$d"
  fi
done
[[ -e "$B/fontconfig" ]] || rm -f -- "$HOME/.config/fontconfig/conf.d/60-macos-fonts.conf"
fc-cache -f >/dev/null 2>&1 || true

[[ -f "$B/warp-settings.toml" ]] && cp -a "$B/warp-settings.toml" "$HOME/.config/warp-terminal/settings.toml"

echo "Restored from $B. Log out and back in to see the old look everywhere."
