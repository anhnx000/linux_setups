#!/usr/bin/env bash
# Legacy Arch/Gruvbox recipe. Inspect both local source checkouts before invoking this.
# Ubuntu/GNOME 46 users should read desktop/macos-tahoe-ubuntu/ or desktop/gnome-catppuccin-dark/ instead.
set -euo pipefail
umask 077
[[ "$EUID" -ne 0 ]] || { echo "Run as the desktop user, without sudo." >&2; exit 1; }
: "${WHITE_SUR_SRC:?Set WHITE_SUR_SRC to a reviewed WhiteSur-icon-theme checkout}"
: "${GRUVBOX_SRC:?Set GRUVBOX_SRC to a reviewed Gruvbox-GTK-Theme checkout}"
[[ -f "$WHITE_SUR_SRC/install.sh" && -d "$GRUVBOX_SRC/themes/Gruvbox-Dark-BL/gtk-4.0" ]] || {
  echo "The reviewed sources do not match this legacy recipe's layout." >&2; exit 1;
}
[[ ! -L "$HOME/.config/gtk-4.0" ]] || { echo "Refusing symlinked gtk-4.0 directory." >&2; exit 1; }

backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/gtk-theme/backups"
mkdir -p -- "$backup_root"
backup="$(mktemp -d "$backup_root/backup-$(date +%Y%m%d-%H%M%S)-XXXXXXXX")"
for path in .themes .icons .local/share/icons .config/gtk-4.0; do
  if [[ -e "$HOME/$path" || -L "$HOME/$path" ]]; then
    mkdir -p "$backup/$(dirname "$path")"
    cp -a -- "$HOME/$path" "$backup/$path"
  fi
done
echo "Backup (retain until the theme is verified): $backup"

# No package manager or network installer is run. These are the local sources you reviewed.
(cd "$WHITE_SUR_SRC" && bash install.sh -a -b)
mkdir -p "$HOME/.themes" "$HOME/.config/gtk-4.0"
cp -a -- "$GRUVBOX_SRC/themes/." "$HOME/.themes/"
cp -a -- "$GRUVBOX_SRC/themes/Gruvbox-Dark-BL/gtk-4.0/." "$HOME/.config/gtk-4.0/"
