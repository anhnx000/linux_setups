#!/usr/bin/env bash
# Cài extension ẩn tên người dùng trên lock screen GNOME 46. Không cần sudo.
set -euo pipefail

uuid=hide-lockscreen-name@local
src=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/extension
dest="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/$uuid"

mkdir -p "$dest"
install -m 0644 "$src/metadata.json" "$src/extension.js" "$dest/"

echo "Đã chép vào $dest"
echo "Nạp lại GNOME Shell (X11: Alt+F2, gõ r; Wayland: đăng xuất rồi vào lại), sau đó chạy:"
echo "  gnome-extensions enable $uuid"
