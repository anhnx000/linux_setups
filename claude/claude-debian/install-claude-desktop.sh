#!/usr/bin/env bash
# Official Anthropic Linux APT repository; review, then run manually.
set -euo pipefail
umask 077
for tool in curl gpg sudo dpkg apt-get; do
  command -v "$tool" >/dev/null || { echo "$tool is required" >&2; exit 1; }
done
# shellcheck source=/dev/null
source /etc/os-release
case "${ID:-}" in
  ubuntu) [[ ${VERSION_ID%%.*} -ge 22 ]] || { echo "Ubuntu 22.04+ required" >&2; exit 1; } ;;
  debian) [[ ${VERSION_ID%%.*} -ge 12 ]] || { echo "Debian 12+ required" >&2; exit 1; } ;;
  *) echo "Only supported Ubuntu/Debian targets are accepted" >&2; exit 1 ;;
esac
arch=$(dpkg --print-architecture)
[[ "$arch" == amd64 || "$arch" == arm64 ]] || { echo "Only amd64/arm64 are supported" >&2; exit 1; }
key_target=/usr/share/keyrings/claude-desktop-archive-keyring.asc
source_target=/etc/apt/sources.list.d/claude-desktop.list
source_line="deb [arch=$arch signed-by=$key_target] https://downloads.claude.ai/claude-desktop/apt/stable stable main"
if [[ -e "$source_target" ]] && ! cmp -s "$source_target" <(printf '%s\n' "$source_line"); then
  echo "Existing APT source differs: $source_target. Review/migrate it manually; no files changed." >&2
  exit 1
fi
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
curl --proto '=https' --tlsv1.2 -fsSL https://downloads.claude.ai/claude-desktop/key.asc -o "$work/key.asc"
# Fingerprint published in Anthropic's Linux installation guide, checked 2026-11-05.
expected=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE
gpg --batch --homedir "$work" --with-colons --show-keys "$work/key.asc" > "$work/key-info"
primary_count=$(awk -F: '$1 == "pub" {count++} END {print count+0}' "$work/key-info")
[[ "$primary_count" == 1 ]] || { echo "Expected exactly one primary signing key" >&2; exit 1; }
actual=$(awk -F: '$1 == "fpr" {print $10; exit}' "$work/key-info")
[[ "$actual" == "$expected" ]] || { echo "Signing-key fingerprint mismatch; nothing installed" >&2; exit 1; }
printf '%s\n' "$source_line" > "$work/claude-desktop.list"
sudo install -d -m755 /usr/share/keyrings
sudo install -m644 "$work/key.asc" "$key_target"
sudo install -m644 "$work/claude-desktop.list" "$source_target"
sudo apt-get update
sudo apt-get install claude-desktop
printf 'Installed official Claude Desktop. Launch: claude-desktop\n'
