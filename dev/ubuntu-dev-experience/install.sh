#!/usr/bin/env bash
# Ubuntu 24.04 / GNOME 46 developer-experience setup.
# Each group runs only when its flag is given. See README.md before running.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
STAMP="$(date +%F-%H%M%S)"

# Pinned user-space binaries (version, URL, SHA-256 from the official release).
MISE_VER=v2026.11.3
MISE_URL="https://github.com/jdx/mise/releases/download/$MISE_VER/mise-$MISE_VER-linux-x64"
MISE_SHA=c2f7e814cb39f60b7f67a0ff36cb805e94128bf2dff09d175309d0f095b8cc3b
LAZYDOCKER_VER=0.25.2
LAZYDOCKER_URL="https://github.com/jesseduffield/lazydocker/releases/download/v$LAZYDOCKER_VER/lazydocker_${LAZYDOCKER_VER}_Linux_x86_64.tar.gz"
LAZYDOCKER_SHA=0d9dbfc26068b218e7ed84b104748cadc6e3cf733c0afd35465306fb39b9523c
STARSHIP_VER=v1.27.0
STARSHIP_URL="https://github.com/starship/starship/releases/download/$STARSHIP_VER/starship-x86_64-unknown-linux-musl.tar.gz"
STARSHIP_SHA=10c8eb4cb3b761d9bf59ea828444c2dab36c900b7d69a69e08814b286969df89

GNOME_EXTENSIONS=(
  tilingshell@ferrarodomenico.com
  gsconnect@andyholmes.github.io
)

usage() {
  cat <<'EOF'
Usage: bash install.sh [groups...]

  --cli      eza, bat, fd, fzf, zoxide (APT); mise, lazydocker, starship (~/.local/bin)
  --system   zram (zstd, 25% RAM), preload, fwupd, Flatpak + Flathub (user)
  --power    TLP (REMOVES power-profiles-daemon and the GNOME power-mode toggle)
  --gnome    faster key repeat, Tiling Shell + GSConnect extensions (via gext/pipx)
  --tmux     tpm + tmux-sensible/resurrect/continuum appended to ~/.tmux.conf
  --zsh      Starship prompt instead of Powerlevel10k + modern CLI aliases in ~/.zshrc
  --all      every group above except --power
EOF
}

log() { printf '\n==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

check_os() {
  [[ $EUID -ne 0 ]] || die "run as your normal user; sudo is requested per step"
  [[ $(uname -m) == x86_64 ]] || die "pinned binaries are x86_64 only"
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ ${VERSION_ID:-} == 24.04 ]] || die "tested on Ubuntu 24.04 only (found ${VERSION_ID:-unknown})"
}

fetch_verified() { # url sha256 dest
  curl --fail --show-error --silent --location --proto '=https' --tlsv1.2 -o "$3" "$1"
  printf '%s  %s\n' "$2" "$3" | sha256sum --check --strict --quiet
}

do_cli() {
  log "CLI tools"
  sudo apt-get install -y eza bat fd-find fzf zoxide
  mkdir -p "$BIN"
  local tmp; tmp=$(mktemp -d)
  fetch_verified "$MISE_URL" "$MISE_SHA" "$tmp/mise"
  install -m 0755 "$tmp/mise" "$BIN/mise"
  fetch_verified "$LAZYDOCKER_URL" "$LAZYDOCKER_SHA" "$tmp/lazydocker.tgz"
  tar -xzf "$tmp/lazydocker.tgz" -C "$tmp" lazydocker
  install -m 0755 "$tmp/lazydocker" "$BIN/lazydocker"
  fetch_verified "$STARSHIP_URL" "$STARSHIP_SHA" "$tmp/starship.tgz"
  tar -xzf "$tmp/starship.tgz" -C "$tmp" starship
  install -m 0755 "$tmp/starship" "$BIN/starship"
  rm -rf -- "$tmp"
  if [[ ! -f $HOME/.config/starship.toml ]]; then
    mkdir -p "$HOME/.config"
    "$BIN/starship" preset nerd-font-symbols -o "$HOME/.config/starship.toml"
  fi
  "$BIN/mise" --version; "$BIN/lazydocker" --version | head -1; "$BIN/starship" --version | head -1
}

do_system() {
  log "zram, preload, fwupd, Flatpak"
  sudo apt-get install -y zram-tools preload fwupd flatpak gnome-software-plugin-flatpak
  if [[ -f /etc/default/zramswap ]]; then
    sudo cp /etc/default/zramswap "/etc/default/zramswap.bak.$STAMP"
  fi
  printf 'ALGO=zstd\nPERCENT=25\nPRIORITY=100\n' | sudo tee /etc/default/zramswap >/dev/null
  sudo systemctl restart zramswap
  flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  swapon --show
  fwupdmgr get-updates || true   # list only; never flashes firmware
}

do_power() {
  log "TLP (replaces power-profiles-daemon)"
  sudo apt-get install -y tlp tlp-rdw
  sudo systemctl enable --now tlp
  sudo tlp-stat -s | grep -E 'State|Mode|Power source' || true
}

do_gnome() {
  log "GNOME keyboard + extensions"
  gsettings set org.gnome.desktop.peripherals.keyboard repeat-interval 25
  gsettings set org.gnome.desktop.peripherals.keyboard delay 250
  command -v pipx >/dev/null || sudo apt-get install -y pipx
  [[ -x $BIN/gext ]] || pipx install gnome-extensions-cli
  "$BIN/gext" install "${GNOME_EXTENSIONS[@]}"
  echo "Log out and back in (Wayland) to load new extensions."
}

do_tmux() {
  log "tmux plugins"
  command -v tmux >/dev/null || sudo apt-get install -y tmux
  [[ -d $HOME/.tmux/plugins/tpm ]] ||
    git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  touch "$HOME/.tmux.conf"
  if grep -q 'tmux-plugins/tpm' "$HOME/.tmux.conf"; then
    echo "$HOME/.tmux.conf already has tpm, skipped"
  else
    cp "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak.$STAMP"
    cat "$HERE/tmux/plugins.conf" >> "$HOME/.tmux.conf"
  fi
  # install_plugins needs a running server
  tmux new-session -d -s _tpm_install 2>/dev/null || true
  tmux source-file "$HOME/.tmux.conf"
  "$HOME/.tmux/plugins/tpm/bin/install_plugins"
  tmux kill-session -t _tpm_install 2>/dev/null || true
}

do_zsh() {
  log "zsh: Starship + modern CLI aliases"
  local rc="$HOME/.zshrc"
  [[ -f $rc ]] || die "$rc not found (install zsh/oh-my-zsh first)"
  if grep -q 'modern CLI' "$rc"; then
    echo "$rc already configured, skipped"; return
  fi
  cp "$rc" "$rc.bak.$STAMP"
  # Comment out (never delete) Powerlevel10k lines; oh-my-zsh theme off.
  sed -i \
    -e '/p10k-instant-prompt/,/^fi$/ s/^/# /' \
    -e '/powerlevel10k\.zsh-theme/ s/^/# /' \
    -e '/^\[\[ ! -f ~\/\.p10k\.zsh/ s/^/# /' \
    -e 's/^ZSH_THEME=.*/ZSH_THEME=""/' \
    "$rc"
  { echo; cat "$HERE/zsh/modern-cli.zsh"; } >> "$rc"
  zsh -n "$rc"
  echo "Backup: $rc.bak.$STAMP — open a new terminal to see Starship."
}

main() {
  [[ $# -gt 0 ]] || { usage; exit 1; }
  local groups=()
  for arg in "$@"; do
    case $arg in
      --cli|--system|--power|--gnome|--tmux|--zsh) groups+=("${arg#--}") ;;
      --all) groups+=(cli system gnome tmux zsh) ;;
      -h|--help) usage; exit 0 ;;
      *) usage; die "unknown option: $arg" ;;
    esac
  done
  check_os
  if printf '%s\n' "${groups[@]}" | grep -qvE '^(gnome|tmux|zsh)$'; then
    sudo apt-get update
  fi
  local g
  for g in cli system power gnome tmux zsh; do
    if printf '%s\n' "${groups[@]}" | grep -qx "$g"; then "do_$g"; fi
  done
  log "Done"
}

main "$@"
