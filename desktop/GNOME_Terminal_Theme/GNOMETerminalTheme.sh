#!/usr/bin/env bash
# Apply an inspected local Gogh checkout; never execute a downloaded short URL.
set -euo pipefail
umask 077

if [[ $# -ne 2 || ${1:-} != --apply ]]; then
  printf 'Usage: bash %s --apply /path/to/Gogh\n' "$0"
  exit 0
fi
(( EUID != 0 )) || { echo 'Run in your desktop session as a regular user.' >&2; exit 1; }
gogh_dir=$(realpath -e -- "$2")
[[ -f $gogh_dir/gogh.sh ]] || { echo 'No gogh.sh in the supplied checkout.' >&2; exit 1; }
command -v dconf >/dev/null || { echo 'dconf is required to back up terminal profiles.' >&2; exit 1; }
backup_dir=${XDG_STATE_HOME:-$HOME/.local/state}/gnome-terminal-theme
mkdir -p -- "$backup_dir"
backup=$(mktemp -- "$backup_dir/profiles.XXXXXXXX.dconf")
dconf dump /org/gnome/terminal/legacy/ > "$backup"
printf 'Terminal profile backup: %s\n' "$backup"
cd -- "$gogh_dir"
bash ./gogh.sh
