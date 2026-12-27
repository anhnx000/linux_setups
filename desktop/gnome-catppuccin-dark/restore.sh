#!/usr/bin/env bash
# Restore the settings saved by install.sh.
#
#   bash restore.sh                     # oldest backup = the state before the first install.sh run
#   bash restore.sh /path/to/backup-dir # a specific backup
#
# Built themes stay in ~/.themes (unused once restored); delete them by hand if wanted.
set -Eeuo pipefail
[[ "$EUID" -ne 0 ]] || { echo "Run as the desktop user, without sudo." >&2; exit 1; }
[[ ! -L "$HOME/.config/gtk-4.0" ]] || { echo "Refusing to replace a symlinked gtk-4.0 directory." >&2; exit 1; }

STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-catppuccin-dark"
B="${1:-$(find "$STATE_DIR" -maxdepth 1 -type d -name 'backup-*' 2>/dev/null | sort | head -n 1)}"
[[ -n "$B" && -f "$B/interface.dconf" ]] || { echo "no backup found in $STATE_DIR" >&2; exit 1; }
# Validate the whole backup before the first reset. Empty dconf dumps are valid.
for file in interface.dconf color.dconf terminal-profiles.dconf user-theme-name.txt; do
  [[ -f "$B/$file" && -r "$B/$file" ]] || { echo "Incomplete backup: missing $file" >&2; exit 1; }
done
[[ -d "$B/gtk-4.0" ]] || { echo "Incomplete backup: missing gtk-4.0 directory" >&2; exit 1; }
TP=/org/gnome/terminal/legacy/profiles:

dconf reset -f /org/gnome/desktop/interface/
dconf load /org/gnome/desktop/interface/ < "$B/interface.dconf"
dconf reset -f /org/gnome/settings-daemon/plugins/color/
dconf load /org/gnome/settings-daemon/plugins/color/ < "$B/color.dconf"
dconf reset -f "$TP/"
dconf load "$TP/" < "$B/terminal-profiles.dconf"

name="$(cat "$B/user-theme-name.txt" 2>/dev/null || true)"
if [[ -n "$name" ]]; then
  dconf write /org/gnome/shell/extensions/user-theme/name "$name"
else
  dconf reset /org/gnome/shell/extensions/user-theme/name
fi

# Backups made before button-layout was saved do not have this file: leave the buttons alone then
if [[ -f "$B/button-layout.txt" ]]; then
  layout="$(cat "$B/button-layout.txt")"
  if [[ -n "$layout" ]]; then
    dconf write /org/gnome/desktop/wm/preferences/button-layout "$layout"
  else
    dconf reset /org/gnome/desktop/wm/preferences/button-layout
  fi
fi

G4="$HOME/.config/gtk-4.0"
rm -rf -- "$G4/assets" "$G4/gtk.css" "$G4/gtk-dark.css"
if [[ -d "$B/gtk-4.0" ]] && [[ -n "$(ls -A "$B/gtk-4.0")" ]]; then
  mkdir -p "$G4"
  cp -a "$B/gtk-4.0/." "$G4/"
fi

echo "Restored from $B. Reopen apps (or log out and in) to see the old look."
