#!/bin/bash
# launchd wrapper: load the private env file, then run the recipe launcher.
set -euo pipefail
set -a; . "$HOME/.config/host-terminal.env"; set +a
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
exec "$HOME/.local/bin/start-host-terminal.sh"
