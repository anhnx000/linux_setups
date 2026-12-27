#!/usr/bin/env bash
# macOS Tahoe look for Ubuntu 24.04 / GNOME 46: MacTahoe GTK + libadwaita theme (dark, blur,
# rounded maximised windows), MacTahoe icons and cursors, Blur my Shell, Rounded Window Corners
# Reborn, macOS fonts, a macOS Warp theme and Zed font settings. Current settings are saved
# first; undo with restore.sh.
#
#   bash install.sh
#
# The top bar (Shell) theme, the dock and the window button layout are left as they are unless
# asked for:
#   SHELL_THEME=1      also use MacTahoe for the top bar (needs the User Themes extension)
#   DOCK_BOTTOM=1      move Ubuntu Dock to the bottom, centred, auto-hide
#   MAC_BUTTONS=1      close/minimise/maximise on the left
#
# Other environment (optional):
#   SRC_DIR=~/.local/src          where the MacTahoe checkouts live (cloned if missing)
#   BLUR_APPS="org.gnome.Nautilus dev.warp.Warp"   WM classes that get a blurred background
#   PANEL_WALLPAPER=1             top bar takes its colour from the blurred wallpaper; 0 leaves it alone
#   PANEL_BRIGHTNESS=0.95         brightness (0-1) of that bar; lower it for bright wallpapers
#   WARP_OPACITY=88               Warp window opacity (%); WARP=0 leaves Warp untouched
#   FONTS=0                       leave fonts untouched
#   EXTENSIONS=0                  do not download/enable GNOME Shell extensions
set -Eeuo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GSETTINGS=/usr/bin/gsettings; [[ -x "$GSETTINGS" ]] || GSETTINGS=gsettings   # avoid conda's gsettings
SRC_DIR="${SRC_DIR:-$HOME/.local/src}"
GTK_URL="https://github.com/vinceliuice/MacTahoe-gtk-theme.git"
GTK_REF="1e45e19f510edb8cde18fa84d6cd5319f60b086b"    # 2026-09-28, the commit this was tested with
ICON_URL="https://github.com/vinceliuice/MacTahoe-icon-theme.git"
ICON_REF="839848b9a8a38a92a6936e30c4abe35cc6f2546d"   # 2026-09-10
SHELL_THEME="${SHELL_THEME:-0}"
DOCK_BOTTOM="${DOCK_BOTTOM:-0}"
MAC_BUTTONS="${MAC_BUTTONS:-0}"
BLUR_APPS="${BLUR_APPS:-org.gnome.Nautilus dev.warp.Warp}"
PANEL_WALLPAPER="${PANEL_WALLPAPER:-1}"
PANEL_BRIGHTNESS="${PANEL_BRIGHTNESS:-0.95}"
[[ "$PANEL_BRIGHTNESS" =~ ^(0(\.[0-9]+)?|1(\.0+)?)$ ]] || { echo "PANEL_BRIGHTNESS must be 0-1" >&2; exit 1; }
WARP="${WARP:-1}"
WARP_OPACITY="${WARP_OPACITY:-88}"
FONTS="${FONTS:-1}"
EXTENSIONS="${EXTENSIONS:-1}"
STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/macos-tahoe-ubuntu"
BACKUP="$STATE_DIR/backup-$(date +%Y%m%d-%H%M%S)-$$"
BMS=/org/gnome/shell/extensions/blur-my-shell
BMS_UUID="blur-my-shell@aunetx"
RWC_UUID="rounded-window-corners@fxgn"
RWC_SCHEMA="org.gnome.shell.extensions.rounded-window-corners-reborn"
EXT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions"

(( EUID != 0 )) || { echo "Run as your desktop user, without sudo." >&2; exit 1; }

missing=()
command -v sassc >/dev/null || missing+=(sassc)
command -v glib-compile-resources >/dev/null || missing+=(libglib2.0-dev-bin)
command -v xmllint >/dev/null || missing+=(libxml2-utils)
command -v git >/dev/null || missing+=(git)
if (( ${#missing[@]} )); then
  # The upstream installer would call sudo apt itself; install them first instead.
  echo "Missing build tools: sudo apt install ${missing[*]}" >&2; exit 1
fi

# 1. Back up what this script changes
mkdir -p "$BACKUP"
dconf dump /org/gnome/desktop/interface/ > "$BACKUP/interface.dconf"
dconf dump /org/gnome/desktop/wm/preferences/ > "$BACKUP/wm.dconf"
dconf dump /org/gnome/shell/extensions/dash-to-dock/ > "$BACKUP/dock.dconf"
dconf dump "$BMS/" > "$BACKUP/blur-my-shell.dconf"
dconf read /org/gnome/shell/enabled-extensions > "$BACKUP/enabled-extensions.txt" || true
dconf read /org/gnome/shell/extensions/user-theme/name > "$BACKUP/user-theme-name.txt" || true
for d in gtk-3.0 gtk-4.0 fontconfig zed; do
  [[ -e "$HOME/.config/$d" ]] && cp -a "$HOME/.config/$d" "$BACKUP/$d"
done
[[ -f "$HOME/.config/warp-terminal/settings.toml" ]] && cp -a "$HOME/.config/warp-terminal/settings.toml" "$BACKUP/warp-settings.toml"
echo "Backup: $BACKUP"

# 2. MacTahoe sources at the tested commits
checkout() {   # url ref dir
  if [[ ! -d "$3/.git" ]]; then
    git clone --quiet "$1" "$3"
  fi
  git -C "$3" fetch --quiet --depth 1 origin "$2" 2>/dev/null || true
  git -C "$3" checkout --quiet "$2" 2>/dev/null \
    || echo "note: $3 could not check out $2, using $(git -C "$3" rev-parse --short HEAD)" >&2
}
mkdir -p "$SRC_DIR"
checkout "$GTK_URL" "$GTK_REF" "$SRC_DIR/MacTahoe-gtk-theme"
checkout "$ICON_URL" "$ICON_REF" "$SRC_DIR/MacTahoe-icon-theme"

# 3. Themes (all per-user: ~/.themes, ~/.local/share/icons, ~/.config/gtk-4.0)
#    -c dark: dark only; -l: libadwaita; -b: more transparent for Blur my Shell;
#    --round: keep rounded corners on maximised windows
(cd "$SRC_DIR/MacTahoe-gtk-theme" && ./install.sh -c dark -l -b --round </dev/null)
(cd "$SRC_DIR/MacTahoe-icon-theme" && ./install.sh </dev/null)
(cd "$SRC_DIR/MacTahoe-icon-theme/cursors" && ./install.sh)

I=org.gnome.desktop.interface
$GSETTINGS set $I color-scheme 'prefer-dark'
$GSETTINGS set $I gtk-theme 'MacTahoe-Dark'
$GSETTINGS set $I icon-theme 'MacTahoe-dark'
$GSETTINGS set $I cursor-theme 'MacTahoe-cursors'
[[ "$SHELL_THEME" == 1 ]] && dconf write /org/gnome/shell/extensions/user-theme/name "'MacTahoe-Dark'"
[[ "$MAC_BUTTONS" == 1 ]] && $GSETTINGS set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:appmenu'
if [[ "$DOCK_BOTTOM" == 1 ]]; then
  D=/org/gnome/shell/extensions/dash-to-dock
  dconf write $D/dock-position "'BOTTOM'"; dconf write $D/extend-height false
  dconf write $D/dock-fixed false; dconf write $D/autohide true; dconf write $D/intellihide true
fi

# GTK settings.ini files saying "prefer light" contradict the dark colour scheme
mkdir -p "$HOME/.config/gtk-3.0"
if [[ -f "$HOME/.config/gtk-3.0/settings.ini" ]]; then
  sed -i 's/^gtk-application-prefer-dark-theme=0$/gtk-application-prefer-dark-theme=1/' "$HOME/.config/gtk-3.0/settings.ini"
fi
[[ -f "$HOME/.config/gtk-4.0/settings.ini" ]] && sed -i '/^gtk-application-prefer-dark-theme=/d' "$HOME/.config/gtk-4.0/settings.ini"

# 4. Extensions: Blur my Shell and Rounded Window Corners Reborn from extensions.gnome.org
shell_major="$(gnome-shell --version | grep -oE '[0-9]+' | head -n1)"
enable_ext() {   # uuid; on Wayland a freshly installed extension only loads after the next login
  gnome-extensions enable "$1" 2>/dev/null && return
  python3 -I - "$1" <<'PY'
import ast, subprocess, sys
key = "/org/gnome/shell/enabled-extensions"
cur = subprocess.run(["dconf", "read", key], capture_output=True, text=True).stdout.strip()
lst = ast.literal_eval(cur) if cur else []
if sys.argv[1] not in lst:
    lst.append(sys.argv[1])
    subprocess.run(["dconf", "write", key, str(lst)], check=True)
PY
  echo "$1 will start after you log out and back in"
}
install_ext() {   # uuid
  [[ -d "$EXT_DIR/$1" ]] && return
  local info url tmp
  info="$(curl -fsSL "https://extensions.gnome.org/extension-info/?uuid=$1&shell_version=$shell_major")"
  url="$(printf '%s' "$info" | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["download_url"])')"
  tmp="$(mktemp -d)"
  curl -fsSL "https://extensions.gnome.org$url" -o "$tmp/ext.zip"
  gnome-extensions install --force "$tmp/ext.zip"
  rm -rf -- "$tmp"
}
if [[ "$EXTENSIONS" == 1 ]]; then
  install_ext "$BMS_UUID"; install_ext "$RWC_UUID"

  dconf write $BMS/dash-to-dock/blur false   # leave the dock as it is
  dconf write $BMS/panel/blur true
  if [[ "$PANEL_WALLPAPER" == 1 ]]; then
    # The default darkens the bar twice: pipeline brightness 0.6, then a 50% black overlay
    # (style-panel 4 = auto picks dark-panel). Drop the overlay and use a brighter pipeline.
    if /usr/bin/python3 -I "$HERE/panel-pipeline.py" "$EXT_DIR/$BMS_UUID/schemas" "$PANEL_BRIGHTNESS"; then
      dconf write $BMS/panel/pipeline-auto-mode false
      dconf write $BMS/panel/static-blur true
      dconf write $BMS/panel/style-panel 0
      dconf write $BMS/panel/pipeline "'pipeline_panel_wallpaper'"
    else
      echo "warning: top bar pipeline not set (needs python3-gi)" >&2
    fi
  fi
  dconf write $BMS/overview/blur true
  dconf write $BMS/lockscreen/blur true
  if [[ -n "$BLUR_APPS" ]]; then
    printf -v apps "'%s', " $BLUR_APPS
    dconf write $BMS/applications/blur true
    dconf write $BMS/applications/enable-all false
    dconf write $BMS/applications/whitelist "[${apps%, }]"
    dconf write $BMS/applications/opacity 230
  fi
  enable_ext "$BMS_UUID"

  # Keep rounded corners when maximised, like MacTahoe --round
  RWC_SCHEMAS="$EXT_DIR/$RWC_UUID/schemas"
  if [[ -d "$RWC_SCHEMAS" ]]; then
    cur="$($GSETTINGS --schemadir "$RWC_SCHEMAS" get $RWC_SCHEMA global-rounded-corner-settings)"
    old="'maximized': <false>"; new="'maximized': <true>"
    $GSETTINGS --schemadir "$RWC_SCHEMAS" set $RWC_SCHEMA global-rounded-corner-settings "${cur/"$old"/"$new"}"
  fi
  enable_ext "$RWC_UUID"
fi

# 5. Fonts: SF Pro / SF Mono if you installed them yourself, Inter / DejaVu Sans Mono otherwise
if [[ "$FONTS" == 1 ]]; then
  if fc-list | grep -q 'SF Pro Text'; then UI="SF Pro Text"; else UI="Inter"; fi
  if fc-list | grep -q 'SF Mono'; then MONO="SF Mono"; else MONO="DejaVu Sans Mono"; fi
  fc-list | grep -q "$UI" || echo "font $UI not found: sudo apt install fonts-inter" >&2
  $GSETTINGS set $I font-name "$UI 11"
  $GSETTINGS set $I document-font-name "$UI 11"
  $GSETTINGS set $I monospace-font-name "$MONO 12"
  $GSETTINGS set $I font-antialiasing 'grayscale'   # macOS renders without subpixel colour
  $GSETTINGS set $I font-hinting 'slight'
  $GSETTINGS set org.gnome.desktop.wm.preferences titlebar-font "$UI Semibold 11"
  mkdir -p "$HOME/.config/fontconfig/conf.d"
  cp "$HERE/fontconfig/60-macos-fonts.conf" "$HOME/.config/fontconfig/conf.d/"
  fc-cache -f >/dev/null
  echo "Fonts: $UI / $MONO"
fi

# 6. Warp: macOS colours and translucency (font left alone)
WARP_SETTINGS="$HOME/.config/warp-terminal/settings.toml"
WARP_THEMES="${XDG_DATA_HOME:-$HOME/.local/share}/warp-terminal/themes"
if [[ "$WARP" == 1 && -f "$WARP_SETTINGS" ]]; then
  mkdir -p "$WARP_THEMES"
  cp "$HERE/warp/macos_tahoe_dark.yaml" "$WARP_THEMES/"
  theme_line="theme = { custom = { name = \"macOS Tahoe Dark\", path = \"$WARP_THEMES/macos_tahoe_dark.yaml\" } }"
  sed -i "/^\[appearance.themes\]/,/^\[/ s|^theme = .*|$theme_line|" "$WARP_SETTINGS"
  sed -i "s/^override_opacity = .*/override_opacity = $WARP_OPACITY/" "$WARP_SETTINGS"
  sed -i 's/^should_dim_inactive_panes = true$/should_dim_inactive_panes = false/' "$WARP_SETTINGS"
  grep -q 'macOS Tahoe Dark' "$WARP_SETTINGS" \
    || echo "Warp: select \"macOS Tahoe Dark\" in Settings > Appearance > Themes" >&2
fi

# 7. Zed: macOS fonts (only when there is no settings file yet)
if [[ ! -e "$HOME/.config/zed/settings.json" ]]; then
  mkdir -p "$HOME/.config/zed"
  cp "$HERE/zed/settings.json" "$HOME/.config/zed/settings.json"
fi

echo "Done. Log out and back in once so the extensions, cursor and theme load everywhere."
