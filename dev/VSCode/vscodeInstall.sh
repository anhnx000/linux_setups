#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} != --install || $# -ne 1 ]]; then
  printf 'Usage: bash %s --install\nInstalls the official VS Code stable Snap with classic confinement.\n' "$0"
  exit 0
fi
(( EUID != 0 )) || { echo 'Run as your desktop user, not root.' >&2; exit 1; }
command -v snap >/dev/null || {
  echo 'snap is unavailable. Use the official Debian package; see README.md.' >&2; exit 1;
}
sudo snap install code --classic --channel=latest/stable
