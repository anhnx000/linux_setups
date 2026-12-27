#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} != --install || $# -ne 1 ]]; then
  printf 'Usage: bash %s --install\nAdds the third-party Bamboo PPA and installs ibus-bamboo.\n' "$0"
  exit 0
fi
(( EUID != 0 )) || { echo 'Run as your desktop user, not root.' >&2; exit 1; }
# shellcheck disable=SC1091
source /etc/os-release
[[ ${ID:-} == ubuntu ]] || { echo 'This PPA recipe targets Ubuntu only.' >&2; exit 1; }
command -v add-apt-repository >/dev/null || {
  echo 'add-apt-repository is missing; install software-properties-common first.' >&2; exit 1;
}
sudo add-apt-repository ppa:bamboo-engine/ibus-bamboo
sudo apt-get update
sudo apt-get install --install-recommends ibus ibus-bamboo
printf 'Installation complete. Save your work, then log out and back in before selecting Bamboo.\n'
