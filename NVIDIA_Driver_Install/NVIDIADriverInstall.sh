#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} != --install-legacy-510 || $# -ne 1 ]]; then
  printf 'Legacy recipe: NVIDIA driver 510.\n'
  printf 'Use ubuntu-drivers devices to inspect the current recommendation.\n'
  printf 'Usage (legacy systems only): bash %s --install-legacy-510\n' "$0"
  exit 0
fi
(( EUID != 0 )) || { echo 'Run as a regular user, not root.' >&2; exit 1; }
# shellcheck disable=SC1091
source /etc/os-release
[[ ${ID:-} == ubuntu ]] || { echo 'This recipe targets Ubuntu only.' >&2; exit 1; }
apt-cache policy nvidia-driver-510
sudo apt-get --simulate install nvidia-driver-510
# Keep APT's interactive confirmation; inspect any transitional package selection.
sudo apt-get install nvidia-driver-510
