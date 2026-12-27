#!/usr/bin/env bash
# The service supplies credentials through a required, private EnvironmentFile.
set -euo pipefail
umask 077
: "${HOST_TERM_CRED:?Set HOST_TERM_CRED in the private EnvironmentFile}"
HOST_TERM_PORT=${HOST_TERM_PORT:-2352}
if ! [[ "$HOST_TERM_PORT" =~ ^[1-9][0-9]{0,4}$ ]] || (( HOST_TERM_PORT > 65535 )); then
  echo "Invalid port" >&2; exit 1
fi
[[ "$HOST_TERM_CRED" == *:* ]] || { echo "Credentials must be username:password" >&2; exit 1; }
username=${HOST_TERM_CRED%%:*}
password=${HOST_TERM_CRED#*:}
[[ -n "$username" && ${#password} -ge 16 && "$password" != *CHANGE_ME* ]] || { echo "Choose a unique password with at least 16 characters" >&2; exit 1; }
command -v ttyd >/dev/null || { echo "ttyd is required" >&2; exit 1; }
command -v tmux >/dev/null || { echo "tmux is required" >&2; exit 1; }
# ttyd accepts its basic-auth credential only as an argument. Keep error-only
# logging (-d 1); see README for the local process-list exposure limitation.
exec ttyd -d 1 -p "$HOST_TERM_PORT" -i 127.0.0.1 -O -W \
  -c "$HOST_TERM_CRED" -t fontSize=15 -t titleFixed="Host Terminal" \
  tmux -L host-terminal new -A -s host-term
