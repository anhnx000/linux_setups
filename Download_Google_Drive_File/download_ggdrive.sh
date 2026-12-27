#!/usr/bin/env bash
# Public Google Drive files only; never import browser session cookies.
set -euo pipefail
umask 077

if [[ ${1:-} == --help || $# -gt 2 ]]; then
  printf 'Usage: bash %s [FILE_ID OUTPUT_FILE]\n' "$0"
  exit 0
fi
file_id=${1:-}
output=${2:-}
[[ -n $file_id ]] || read -r -p 'Google Drive file ID: ' file_id
[[ -n $output ]] || read -r -p 'Output file: ' output
[[ $file_id =~ ^[A-Za-z0-9_-]+$ ]] || { echo 'Invalid file ID.' >&2; exit 1; }
[[ -n $output && ! -e $output && ! -L $output ]] || {
  echo 'Choose an output path that does not already exist.' >&2; exit 1;
}
command -v gdown >/dev/null || { echo 'Install gdown in a virtual environment; see README.md.' >&2; exit 1; }
output_dir=$(dirname -- "$output")
[[ -d $output_dir ]] || { echo 'Output directory does not exist.' >&2; exit 1; }
temporary=$(mktemp -d -- "$output_dir/.gdrive-download.XXXXXXXX")
trap 'rm -rf -- "$temporary"' EXIT
gdown "https://drive.google.com/uc?id=$file_id" --no-cookies -O "$temporary/download"
# Publish atomically and fail if another process created the destination meanwhile.
ln --no-target-directory -- "$temporary/download" "$output"
printf 'Saved: %s\n' "$output"
