#!/usr/bin/env bash
# Apply a soft Catppuccin dark look to GNOME 46 (Ubuntu 24.04): GTK + Shell theme, icons,
# Night Light, a GNOME Terminal profile and a Warp theme. Current settings are saved first;
# undo with restore.sh.
#
#   bash install.sh            # Catppuccin Mocha (default, higher contrast)
#   bash install.sh black      # neutral near-black, no blue tint
#   bash install.sh charcoal   # neutral dark grey, lighter than black
#   bash install.sh sonoma     # macOS 14 Sonoma (2023) dark colours
#   bash install.sh frappe     # Catppuccin Frappé (softer, lower contrast)
#
# Environment (optional):
#   NIGHT_LIGHT=0             leave Night Light untouched
#   NIGHT_LIGHT_TEMP=5000     colour temperature in K (higher = less yellow)
#   NIGHT_LIGHT_FROM=19.0     start hour, NIGHT_LIGHT_TO=6.5 end hour
#   ICONS=Yaru-blue-dark      icon theme
#   BUTTON_LAYOUT=":minimize,maximize,close"   window buttons (left:right); "" leaves them untouched
#   COLLOID_SRC, SASSC        passed to build-colloid-theme.sh
set -Eeuo pipefail
umask 077
[[ "$EUID" -ne 0 ]] || { echo "Run as the desktop user, without sudo." >&2; exit 1; }
[[ ! -L "$HOME/.config/gtk-4.0" ]] || { echo "Refusing to replace a symlinked gtk-4.0 directory." >&2; exit 1; }

FLAVOR="${1:-mocha}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Use the system gsettings: a conda/anaconda gsettings earlier on PATH talks to a memory backend.
GSETTINGS=/usr/bin/gsettings; [[ -x "$GSETTINGS" ]] || GSETTINGS=gsettings
NIGHT_LIGHT="${NIGHT_LIGHT:-1}"
NIGHT_LIGHT_TEMP="${NIGHT_LIGHT_TEMP:-5000}"
NIGHT_LIGHT_FROM="${NIGHT_LIGHT_FROM:-19.0}"
NIGHT_LIGHT_TO="${NIGHT_LIGHT_TO:-6.5}"
ICONS="${ICONS:-Yaru-blue-dark}"
BUTTON_LAYOUT="${BUTTON_LAYOUT-:minimize,maximize,close}"
STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-catppuccin-dark"
BACKUP="$STATE_DIR/backup-$(date +%Y%m%d-%H%M%S)-$$"
USER_THEME_EXT="user-theme@gnome-shell-extensions.gcampax.github.com"
TP=/org/gnome/terminal/legacy/profiles:
GNOME_TERMINAL_DEFAULT_PROFILE="b1dcc9dd-5262-4d8d-a863-c897e6d979b9"   # built-in default uuid

case "$FLAVOR" in
  mocha)
    THEME="Colloid-Dark-Catppuccin-Mocha"; TERM_NAME="Catppuccin Mocha"; WARP_FILE="catppuccin_mocha.yaml"
    BG='#1E1E2E'; FG='#E6E9EF'; CURSOR='#F5E0DC'; HL='#585B70'
    PALETTE="['#45475A','#F38BA8','#A6E3A1','#F9E2AF','#89B4FA','#F5C2E7','#94E2D5','#BAC2DE','#585B70','#F38BA8','#A6E3A1','#F9E2AF','#89B4FA','#F5C2E7','#94E2D5','#A6ADC8']"
    ;;
  black)
    THEME="Colloid-Dark-Black"; TERM_NAME="Neutral Black"; WARP_FILE="neutral_black.yaml"
    BG='#101010'; FG='#E8E8E8'; CURSOR='#E8E8E8'; HL='#484848'
    PALETTE="['#3A3A3A','#F38BA8','#A6E3A1','#F9E2AF','#89B4FA','#F5C2E7','#94E2D5','#C0C0C0','#5C5C5C','#F38BA8','#A6E3A1','#F9E2AF','#89B4FA','#F5C2E7','#94E2D5','#A8A8A8']"
    ;;
  charcoal)
    THEME="Colloid-Dark-Charcoal"; TERM_NAME="Charcoal"; WARP_FILE="charcoal.yaml"
    BG='#242424'; FG='#E6E6E6'; CURSOR='#E6E6E6'; HL='#484848'
    PALETTE="['#484848','#E78284','#A6D189','#E5C890','#8CAAEE','#F4B8E4','#81C8BE','#C0C0C0','#5C5C5C','#E78284','#A6D189','#E5C890','#8CAAEE','#F4B8E4','#81C8BE','#A8A8A8']"
    ;;
  sonoma)
    THEME="Colloid-Dark-Sonoma"; TERM_NAME="macOS Sonoma"; WARP_FILE="macos_sonoma.yaml"
    BG='#1E1E1E'; FG='#E5E5E5'; CURSOR='#0A84FF'; HL='#3F638B'
    PALETTE="['#3A3A3C','#FF453A','#32D74B','#FFD60A','#0A84FF','#BF5AF2','#64D2FF','#D1D1D6','#636366','#FF6961','#30DB5B','#FFD426','#409CFF','#DA8FFF','#70D7FF','#FFFFFF']"
    ;;
  frappe)
    THEME="Colloid-Dark-Catppuccin"; TERM_NAME="Catppuccin Frappé"; WARP_FILE="catppuccin_frappe.yaml"
    BG='#303446'; FG='#E6E9EF'; CURSOR='#F2D5CF'; HL='#626880'
    PALETTE="['#51576D','#E78284','#A6D189','#E5C890','#8CAAEE','#F4B8E4','#81C8BE','#B5BFE2','#626880','#E78284','#A6D189','#E5C890','#8CAAEE','#F4B8E4','#81C8BE','#A5ADCE']"
    ;;
  *) echo "usage: $0 [mocha|black|charcoal|sonoma|frappe]" >&2; exit 1 ;;
esac

# 1. Back up what this script changes
mkdir -p "$BACKUP"
dconf dump /org/gnome/desktop/interface/ > "$BACKUP/interface.dconf"
dconf dump /org/gnome/settings-daemon/plugins/color/ > "$BACKUP/color.dconf"
dconf dump "$TP/" > "$BACKUP/terminal-profiles.dconf"
dconf read /org/gnome/shell/extensions/user-theme/name > "$BACKUP/user-theme-name.txt" || true
dconf read /org/gnome/desktop/wm/preferences/button-layout > "$BACKUP/button-layout.txt"
mkdir -p "$BACKUP/gtk-4.0"
for f in gtk.css gtk-dark.css assets; do
  if [[ -e "$HOME/.config/gtk-4.0/$f" || -L "$HOME/.config/gtk-4.0/$f" ]]; then
    cp -a "$HOME/.config/gtk-4.0/$f" "$BACKUP/gtk-4.0/"
  fi
done
echo "Backup: $BACKUP"

# 2. Build and install the GTK / Shell theme
bash "$HERE/build-colloid-theme.sh" "$FLAVOR"

# 3. Desktop settings
$GSETTINGS set org.gnome.desktop.interface color-scheme 'prefer-dark'
$GSETTINGS set org.gnome.desktop.interface gtk-theme "$THEME"
if [[ -d "/usr/share/icons/$ICONS" || -d "$HOME/.local/share/icons/$ICONS" || -d "$HOME/.icons/$ICONS" ]]; then
  $GSETTINGS set org.gnome.desktop.interface icon-theme "$ICONS"
else
  echo "icon theme $ICONS not found, icons left unchanged" >&2
fi

# Window buttons: the theme draws them as coloured dots, this sets their side and order
if [[ -n "$BUTTON_LAYOUT" ]]; then
  $GSETTINGS set org.gnome.desktop.wm.preferences button-layout "$BUTTON_LAYOUT"
fi

# Top bar / overview need the User Themes extension (Ubuntu: sudo apt install gnome-shell-extensions)
dconf write /org/gnome/shell/extensions/user-theme/name "'$THEME'"
if gnome-extensions info "$USER_THEME_EXT" >/dev/null 2>&1; then
  gnome-extensions enable "$USER_THEME_EXT" || true
else
  echo "User Themes extension not found: the top bar keeps its theme until it is installed and enabled" >&2
fi

if [[ "$NIGHT_LIGHT" == 1 ]]; then
  C=org.gnome.settings-daemon.plugins.color
  $GSETTINGS set $C night-light-enabled true
  $GSETTINGS set $C night-light-schedule-automatic false
  $GSETTINGS set $C night-light-schedule-from "$NIGHT_LIGHT_FROM"
  $GSETTINGS set $C night-light-schedule-to "$NIGHT_LIGHT_TO"
  $GSETTINGS set $C night-light-temperature "$NIGHT_LIGHT_TEMP"
fi

# 4. GNOME Terminal profile (reused if a profile with the same name exists), set as default
mapfile -t ids < <(dconf read "$TP/list" | tr -d "[]' " | tr ',' '\n' | sed '/^$/d')
(( ${#ids[@]} )) || ids=("$GNOME_TERMINAL_DEFAULT_PROFILE")
uuid=""
for id in "${ids[@]}"; do
  [[ "$(dconf read "$TP/:$id/visible-name")" == "'$TERM_NAME'" ]] && uuid="$id"
done
if [[ -z "$uuid" ]]; then
  uuid="$(cat /proc/sys/kernel/random/uuid)"
  ids+=("$uuid")
  printf -v joined "'%s'," "${ids[@]}"
  dconf write "$TP/list" "[${joined%,}]"
  # A new profile keeps the font of the current default one
  prev="$(dconf read "$TP/default" | tr -d "'")"
  for key in font use-system-font; do
    val="$(dconf read "$TP/:${prev:-$GNOME_TERMINAL_DEFAULT_PROFILE}/$key")"
    if [[ -n "$val" ]]; then dconf write "$TP/:$uuid/$key" "$val"; fi
  done
fi
P="$TP/:$uuid"
dconf write "$P/visible-name" "'$TERM_NAME'"
dconf write "$P/use-theme-colors" false
dconf write "$P/background-color" "'$BG'"
dconf write "$P/foreground-color" "'$FG'"
dconf write "$P/palette" "$PALETTE"
dconf write "$P/bold-is-bright" false
dconf write "$P/bold-color-same-as-fg" true
dconf write "$P/cursor-colors-set" true
dconf write "$P/cursor-background-color" "'$CURSOR'"
dconf write "$P/cursor-foreground-color" "'$BG'"
dconf write "$P/highlight-colors-set" true
dconf write "$P/highlight-background-color" "'$HL'"
dconf write "$P/highlight-foreground-color" "'$FG'"
dconf write "$TP/default" "'$uuid'"

# 5. Warp theme file (select it in Warp: Settings > Appearance > Themes)
WARP_THEMES="${XDG_DATA_HOME:-$HOME/.local/share}/warp-terminal/themes"
if command -v warp-terminal >/dev/null 2>&1 || [[ -d "$(dirname "$WARP_THEMES")" ]]; then
  mkdir -p "$WARP_THEMES"
  cp "$HERE/warp/$WARP_FILE" "$WARP_THEMES/"
  echo "Warp theme copied: select \"$TERM_NAME\" in Warp Settings > Appearance > Themes"
fi

echo "Done: $THEME. Reopen GTK4/libadwaita apps (Files, Settings...) to pick up the new colours."
