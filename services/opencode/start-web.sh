#!/usr/bin/env bash
# Local, authenticated OpenCode stack. Does not kill unrelated port listeners.
set -euo pipefail
umask 077
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
PORT="${OPENCODE_PORT:-2349}"
UPSTREAM_PORT="${OPENCODE_UPSTREAM_PORT:-2351}"
BRAND="${OPENCODE_BRAND:-OpenCode}"
HOST="${OPENCODE_CANONICAL_HOST:-localhost}"
for port in "$PORT" "$UPSTREAM_PORT"; do
  if ! [[ "$port" =~ ^[1-9][0-9]{0,4}$ ]] || ((port > 65535)); then
    echo "Invalid port" >&2; exit 1
  fi
done
[[ "$PORT" != "$UPSTREAM_PORT" ]] || { echo "Ports must differ" >&2; exit 1; }
[[ "$HOST" == localhost || "$HOST" == 127.0.0.1 ]] || { echo "Only loopback hosts are supported" >&2; exit 1; }
[[ $# -eq 0 || ($# -eq 1 && $1 == stop) ]] || { echo "Usage: bash start-web.sh [stop]" >&2; exit 1; }
mkdir -p "$ROOT/.run"
chmod 700 "$ROOT/.run"
command -v flock >/dev/null || { echo "flock is required" >&2; exit 1; }
exec 9>"$ROOT/.run/stack.lock"
flock -n 9 || { echo "Another stack operation is running" >&2; exit 1; }
LOG_WEB="$ROOT/.run/opencode-web.log"
LOG_PROXY="$ROOT/.run/brand-proxy.log"
PID_WEB="$ROOT/.run/opencode-web.pid"
PID_PROXY="$ROOT/.run/brand-proxy.pid"
AUTH_STORE="$ROOT/.run/auth.json"
UPSTREAM_SECRET="$ROOT/.run/upstream-password"

# Linux /proc start time prevents stale PID files killing a reused PID.
proc_start() {
  local info
  local -a fields
  IFS= read -r info < "/proc/$1/stat" || return 1
  info=${info##*) }
  read -r -a fields <<< "$info"
  printf '%s\n' "${fields[19]}"
}
record_pid() { printf '%s %s\n' "$2" "$(proc_start "$2")" > "$1"; }
cleanup_pid() {
  local f=$1 p started current
  [[ -f "$f" ]] || return 0
  read -r p started < "$f" || true
  if [[ ${p:-} =~ ^[1-9][0-9]*$ && ${started:-} =~ ^[0-9]+$ ]]; then
    current=$(proc_start "$p" 2>/dev/null || true)
    if [[ "$current" == "$started" ]]; then
      kill "$p" 2>/dev/null || true
      for _ in {1..20}; do
        kill -0 "$p" 2>/dev/null || break
        sleep 0.1
      done
    fi
  fi
  rm -f "$f"
}
if [[ ${1:-} == stop ]]; then
  cleanup_pid "$PID_PROXY"
  cleanup_pid "$PID_WEB"
  echo "Stopped recorded stack processes."
  exit 0
fi
for tool in node opencode curl ss; do
  command -v "$tool" >/dev/null || { echo "$tool is required" >&2; exit 1; }
done
if [[ ! -f "$AUTH_STORE" ]]; then
  echo "Create credentials as described in README.md (password on stdin)." >&2
  exit 1
fi
chmod 600 "$AUTH_STORE"
cleanup_pid "$PID_PROXY"
cleanup_pid "$PID_WEB"
if [[ -n $(ss -H -ltn "( sport = :${PORT} or sport = :${UPSTREAM_PORT} )") ]]; then
  echo "A requested port is occupied; stop its owner explicitly or choose other ports." >&2
  exit 1
fi
if [[ ! -f "$UPSTREAM_SECRET" ]]; then
  node -e 'process.stdout.write(require("crypto").randomBytes(24).toString("hex"))' > "$UPSTREAM_SECRET"
fi
chmod 600 "$UPSTREAM_SECRET"
UPSTREAM_PASS="$(cat "$UPSTREAM_SECRET")"
[[ -n "$UPSTREAM_PASS" ]] || { echo "Empty upstream password" >&2; exit 1; }
SESSION_PATH=/
if [[ -n ${OPENCODE_SESSION_ID:-} ]]; then
  [[ "$OPENCODE_SESSION_ID" =~ ^ses_[a-zA-Z0-9]+$ ]] || { echo "Invalid session ID" >&2; exit 1; }
  SERVER_B64="$(printf 'http://%s:%s' "$HOST" "$PORT" | base64 -w0)"
  SESSION_PATH="/server/${SERVER_B64}/session/${OPENCODE_SESSION_ID}"
fi
started=false
finish() {
  if [[ "$started" != true ]]; then
    cleanup_pid "$PID_PROXY"
    cleanup_pid "$PID_WEB"
  fi
}
trap finish EXIT
OPENCODE_SERVER_USERNAME=opencode OPENCODE_SERVER_PASSWORD="$UPSTREAM_PASS" \
  nohup opencode web --port "$UPSTREAM_PORT" --hostname 127.0.0.1 9>&- >"$LOG_WEB" 2>&1 &
web_pid=$!
record_pid "$PID_WEB" "$web_pid"
ready=false
for _ in {1..50}; do
  kill -0 "$web_pid" 2>/dev/null || break
  code="$(curl -s --noproxy '*' -m 2 -o /dev/null -w '%{http_code}' "http://127.0.0.1:${UPSTREAM_PORT}/" || true)"
  if [[ "$code" == 401 ]]; then ready=true; break; fi
  sleep 0.2
done
[[ "$ready" == true ]] || { echo "Authenticated upstream did not become ready; see $LOG_WEB" >&2; exit 1; }
OPENCODE_UPSTREAM="http://127.0.0.1:${UPSTREAM_PORT}" \
OPENCODE_UPSTREAM_USER=opencode OPENCODE_UPSTREAM_PASSWORD="$UPSTREAM_PASS" \
BRAND_PROXY_PORT="$PORT" OPENCODE_BRAND="$BRAND" OPENCODE_CANONICAL_HOST="$HOST" \
OPENCODE_SESSION_PATH="$SESSION_PATH" OPENCODE_AUTH_STORE="$AUTH_STORE" \
  nohup node "$ROOT/brand-proxy.mjs" 9>&- >"$LOG_PROXY" 2>&1 &
proxy_pid=$!
record_pid "$PID_PROXY" "$proxy_pid"
sleep 0.5
kill -0 "$proxy_pid" 2>/dev/null || { echo "Proxy failed; see $LOG_PROXY" >&2; exit 1; }
started=true
URL="http://${HOST}:${PORT}${SESSION_PATH}"
printf 'OpenCode UI: %s\nStop: bash %q stop\nLogs: %s | %s\n' "$URL" "$ROOT/start-web.sh" "$LOG_WEB" "$LOG_PROXY"
