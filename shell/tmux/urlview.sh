#!/usr/bin/env bash
# Read the chosen pane into a private temporary file, then remove it when urlview exits.
set -euo pipefail
umask 077
[[ $# -eq 1 ]] || { echo "Usage: $0 <pane-id>" >&2; exit 2; }
buffer="$(mktemp "${TMPDIR:-/tmp}/tmux-urlview.XXXXXXXX")"
trap 'rm -f -- "$buffer"' EXIT
tmux capture-pane -p -t "$1" > "$buffer"
urlview "$buffer"
