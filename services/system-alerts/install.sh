#!/usr/bin/env bash
# Install notify-push + resource-watch for the current user (no sudo).
#   bash install.sh             install, create config if missing, enable the timer
#   bash install.sh --test      send one test alert through every configured channel
#   bash install.sh --uninstall stop the timer and remove the installed files (config kept)
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
bin=$HOME/.local/bin
units=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
confdir=${XDG_CONFIG_HOME:-$HOME/.config}/system-alerts
state=${XDG_STATE_HOME:-$HOME/.local/state}/system-alerts

case ${1:-} in
  --uninstall)
    systemctl --user disable --now resource-watch.timer 2>/dev/null || true
    rm -f "$bin/notify-push" "$bin/resource-watch" "$units/resource-watch.service" "$units/resource-watch.timer"
    rm -rf "$state"
    systemctl --user daemon-reload
    echo "Removed. Config left at $confdir/config"
    exit 0 ;;
  --test)
    label=$(sed -n 's/^HOST_LABEL=["'\'']\{0,1\}\([^"'\'']*\).*/\1/p' "$confdir/config" 2>/dev/null | tail -1)
    exec "$bin/notify-push" -u normal -t bell "Thử thông báo từ ${label:-$(hostname -s)}" "Nếu thấy tin này trên điện thoại là kênh đã chạy. $(date '+%H:%M')" ;;
  "") ;;
  *) sed -n '2,5p' "$0"; exit 2 ;;
esac

missing=()
for c in curl python3 notify-send systemctl; do command -v "$c" >/dev/null || missing+=("$c"); done
if (( ${#missing[@]} )); then
  echo "Missing: ${missing[*]}. On Ubuntu: sudo apt install curl python3 libnotify-bin" >&2
  exit 1
fi
command -v nvidia-smi >/dev/null || echo "nvidia-smi not found: GPU checks are skipped."

install -d -m 0755 "$bin" "$units"
install -m 0755 "$here/bin/notify-push" "$here/bin/resource-watch" "$bin/"
install -m 0644 "$here/systemd/resource-watch.service" "$here/systemd/resource-watch.timer" "$units/"

install -d -m 0700 "$confdir"
if [[ ! -e $confdir/config ]]; then
  install -m 0600 "$here/config.example" "$confdir/config"
  echo "Created $confdir/config: add an ntfy topic or Telegram bot, then run: bash install.sh --test"
else
  chmod 600 "$confdir/config"
fi

systemctl --user daemon-reload
systemctl --user enable --now resource-watch.timer
echo "Timer on. Check with: systemctl --user list-timers resource-watch.timer"
