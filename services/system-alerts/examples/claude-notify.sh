#!/usr/bin/env bash
# Claude Code hook -> GNOME notification at the desk, the phone (ntfy via notify-push) when away.
# Usage: notify.sh stop|input  (hook JSON on stdin)
input=$(cat)
AWAY_MS=${CLAUDE_NOTIFY_AWAY_MS:-300000}   # no keyboard/mouse this long (5 min) counts as away

# Started outside the desktop (tmux, systemd): talk to the user's session bus directly.
[[ -z ${DBUS_SESSION_BUS_ADDRESS:-} && -S /run/user/$UID/bus ]] && export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$UID/bus

# Over SSH the user sits at another machine and this desk says nothing about them:
# no popup here, and the phone only with CLAUDE_NOTIFY_SSH=phone.
if [[ -n ${SSH_CONNECTION:-} ]]; then
  [[ ${CLAUDE_NOTIFY_SSH:-} == phone ]] || exit 0
  force_away=1
fi

# Away = screen locked, idle >= AWAY_MS, or no GNOME session answering.
locked=$(gdbus call --session --dest org.gnome.ScreenSaver --object-path /org/gnome/ScreenSaver \
  --method org.gnome.ScreenSaver.GetActive 2>/dev/null)
idle=$(gdbus call --session --dest org.gnome.Mutter.IdleMonitor --object-path /org/gnome/Mutter/IdleMonitor/Core \
  --method org.gnome.Mutter.IdleMonitor.GetIdletime 2>/dev/null | grep -o '[0-9]\+' | tail -1)
away=${force_away:-0}
[[ $locked == "(true,)" || -z $idle ]] && away=1
[[ -n $idle ]] && (( idle >= AWAY_MS )) && away=1

project=$(basename "$(jq -r '.cwd // empty' <<<"$input")")
case "${1:-}" in
  stop)  title="Claude Code xong việc"; body="${project:-session} — sẵn sàng nhận lệnh tiếp"; urgency=normal ;;
  input) title="Claude Code cần bạn"; body="$(jq -r '.message // "Đang chờ bạn trả lời"' <<<"$input")"; body="${project:+[$project] }$body"; urgency=critical ;;
  *) exit 0 ;;
esac

if (( away )); then
  # Phone only when Claude is waiting on the user; "done" stays quiet to avoid noise.
  [[ $1 == input && -x $HOME/.local/bin/notify-push ]] || exit 0
  # The push goes through a public ntfy server: mask host names; only the folder name is sent.
  body=$(printf '%s' "$body" | sed -E 's/[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}/[host]/g')
  exec "$HOME/.local/bin/notify-push" -n -u critical -t robot "$title" "$body" >/dev/null 2>&1
fi

# At the desk. Inside Warp the warp@claude-code-warp plugin already notifies; avoid duplicates.
[[ ${TERM_PROGRAM:-} == WarpTerminal ]] && exit 0
notify-send --app-name="Claude Code" --hint=string:desktop-entry:claude-code --icon=utilities-terminal --urgency="$urgency" \
  --expire-time=8000 "$title" "$body"
