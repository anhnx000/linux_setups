#!/usr/bin/env bash
# Build a dark Colloid GTK theme (vinceliuice/Colloid-gtk-theme) with a Catppuccin flavour
# for GNOME 46 / GTK 4.14 (Ubuntu 24.04), then install it for the current user.
#
#   bash build-colloid-theme.sh mocha    -> Colloid-Dark-Catppuccin-Mocha  (higher contrast, default)
#   bash build-colloid-theme.sh black    -> Colloid-Dark-Black             (neutral near-black, no blue tint)
#   bash build-colloid-theme.sh charcoal -> Colloid-Dark-Charcoal          (neutral dark grey, lighter than black)
#   bash build-colloid-theme.sh sonoma   -> Colloid-Dark-Sonoma            (macOS 14 Sonoma dark colours, 2023)
#   bash build-colloid-theme.sh frappe   -> Colloid-Dark-Catppuccin        (softer, lower contrast)
#
# Re-implements the steps of Colloid's install.sh + assets.sh for this one variant
# (gnome-shell, gtk-3.0, gtk-4.0, libadwaita) instead of running the upstream installer.
#
# Writes: ~/.themes/<theme name>/ and ~/.config/gtk-4.0/{gtk.css,assets}.
# Existing entries are moved into a private persistent backup, including direct builds.
#
# Environment:
#   COLLOID_SRC  Colloid checkout (default ~/.local/src/Colloid-gtk-theme, cloned if missing)
#   SASSC        sassc binary (default: sassc on PATH; install with `sudo apt install sassc`)
#   TEXT         main text colour on dark surfaces (default #e6e9ef, black: #e8e8e8, charcoal: #e6e6e6, sonoma: #e5e5e5; Catppuccin's own "text"
#                is #cdd6f4 Mocha / #c6d0f5 Frappé, which looks faint on some screens)
#   TEXT_SECONDARY_ALPHA, TEXT_DISABLED_ALPHA, DIM_LABEL_OPACITY  see "Brighter text" below
set -Eeuo pipefail
[[ "$EUID" -ne 0 ]] || { echo "Run as the desktop user, without sudo." >&2; exit 1; }
[[ ! -L "$HOME/.config/gtk-4.0" ]] || { echo "Refusing to replace a symlinked gtk-4.0 directory." >&2; exit 1; }

FLAVOR="${1:-mocha}"
COLLOID_SRC="${COLLOID_SRC:-$HOME/.local/src/Colloid-gtk-theme}"
COLLOID_URL="https://github.com/vinceliuice/Colloid-gtk-theme.git"
COLLOID_REF="fe11342f37f124f1b29d44cf33e9a06053f4bba2"   # 2026-08-23, the commit this was tested with
SASSC="${SASSC:-$(command -v sassc || true)}"
SASSC_OPT=(-M -t expanded)
GS_VERSION="46-0"

[[ -n "$SASSC" ]] || { echo "sassc not found: sudo apt install sassc (or set SASSC=/path/to/sassc)" >&2; exit 1; }

if [[ ! -d "$COLLOID_SRC/src/sass" ]]; then
  mkdir -p "$(dirname "$COLLOID_SRC")"
  git clone --quiet "$COLLOID_URL" "$COLLOID_SRC"
  git -C "$COLLOID_SRC" checkout --quiet "$COLLOID_REF"
fi
head_ref="$(git -C "$COLLOID_SRC" rev-parse HEAD 2>/dev/null || echo unknown)"
[[ "$head_ref" == "$COLLOID_REF" ]] || { echo "Refusing untested Colloid revision: expected $COLLOID_REF, got $head_ref" >&2; exit 1; }
[[ -z "$(git -C "$COLLOID_SRC" status --porcelain --untracked-files=normal -- src)" ]] || {
  echo "Colloid src has local changes; review them or use a clean pinned checkout." >&2; exit 1;
}

# Both flavours start from Colloid's catppuccin palette. $white is the text colour on dark
# surfaces; it is replaced by the flavour's own "text" colour.
PALETTE_OVERRIDES=()
LINKS_DARK=""
CARD_SURFACE=0
TEXT_DEFAULT='#e6e9ef'
BUTTON_COLORS=()   # window buttons; empty = the palette's red/yellow/green
case "$FLAVOR" in
  mocha)
    # Greys and accents replaced by Catppuccin Mocha:
    # window = base, sidebar/titlebar = mantle, panel/osd = crust, cards/entries = surface0.
    NAME="Colloid-Dark-Catppuccin-Mocha"
    ACCENT_DARK='#1e66f5'; ACCENT_LIGHT='#89b4fa'
    BG_LIGHT='#eff1f5'; BG_DARK='#1e1e2e'; BG_DARK_ALT='#313244'
    PALETTE_OVERRIDES=(
      'grey-650:#313244' 'grey-700:#1e1e2e' 'grey-750:#181825' 'grey-800:#11111b'
      'red-light:#f38ba8' 'pink-light:#f5c2e7' 'purple-light:#cba6f7' 'blue-light:#89b4fa'
      'teal-light:#94e2d5' 'green-light:#a6e3a1' 'yellow-light:#f9e2af' 'orange-light:#fab387'
    )
    LINKS_DARK='#89dceb'   # Mocha "sky"
    CARD_SURFACE=1         # libadwaita cards use surface0 instead of 4% white (ΔE vs window 6.3 vs 2.2)
    ;;
  black)
    # Mocha's accents on neutral greys: every blue-tinted grey is replaced.
    # window #161616, sidebar/titlebar #101010, panel/osd #0a0a0a, cards/entries #262626.
    NAME="Colloid-Dark-Black"
    ACCENT_DARK='#1e66f5'; ACCENT_LIGHT='#89b4fa'
    BG_LIGHT='#f0f0f0'; BG_DARK='#161616'; BG_DARK_ALT='#262626'
    TEXT_DEFAULT='#e8e8e8'
    PALETTE_OVERRIDES=(
      'grey-050:#f0f0f0' 'grey-100:#e8e8e8' 'grey-150:#dfdfdf' 'grey-200:#d0d0d0' 'grey-250:#c0c0c0'
      'grey-300:#b0b0b0' 'grey-350:#a0a0a0' 'grey-400:#909090' 'grey-450:#808080' 'grey-500:#707070'
      'grey-550:#5c5c5c' 'grey-600:#484848'
      'grey-650:#262626' 'grey-700:#161616' 'grey-750:#101010' 'grey-800:#0a0a0a'
      'grey-850:#080808' 'grey-900:#050505' 'grey-950:#030303' 'black:#0a0a0a'
      'red-light:#f38ba8' 'pink-light:#f5c2e7' 'purple-light:#cba6f7' 'blue-light:#89b4fa'
      'teal-light:#94e2d5' 'green-light:#a6e3a1' 'yellow-light:#f9e2af' 'orange-light:#fab387'
    )
    LINKS_DARK='#89dceb'
    CARD_SURFACE=1
    ;;
  charcoal)
    # Neutral dark greys, lighter than black, with Frappé's softer accents.
    # window/titlebar #242424, sidebar #222222, panel/osd #1c1c1c, cards/entries #303030.
    NAME="Colloid-Dark-Charcoal"
    ACCENT_DARK='#1e66f5'; ACCENT_LIGHT='#8caaee'
    BG_LIGHT='#f0f0f0'; BG_DARK='#242424'; BG_DARK_ALT='#303030'
    TEXT_DEFAULT='#e6e6e6'
    PALETTE_OVERRIDES=(
      'grey-050:#f0f0f0' 'grey-100:#e8e8e8' 'grey-150:#dfdfdf' 'grey-200:#d0d0d0' 'grey-250:#c0c0c0'
      'grey-300:#b0b0b0' 'grey-350:#a0a0a0' 'grey-400:#909090' 'grey-450:#808080' 'grey-500:#707070'
      'grey-550:#5c5c5c' 'grey-600:#484848'
      'grey-650:#303030' 'grey-700:#242424' 'grey-750:#222222' 'grey-800:#1c1c1c'
      'grey-850:#181818' 'grey-900:#141414' 'grey-950:#101010' 'black:#101010'
    )
    CARD_SURFACE=1
    ;;
  sonoma)
    # macOS 14 Sonoma (2023) dark mode: neutral greys, Apple's dark system colours, traffic-light
    # buttons. window #1e1e1e, sidebar/titlebar #282828 (lighter than the window, as on macOS),
    # panel/osd #161616, cards/entries #323232.
    NAME="Colloid-Dark-Sonoma"
    ACCENT_DARK='#007aff'; ACCENT_LIGHT='#0a84ff'
    BG_LIGHT='#f5f5f5'; BG_DARK='#1e1e1e'; BG_DARK_ALT='#323232'
    TEXT_DEFAULT='#e5e5e5'
    PALETTE_OVERRIDES=(
      'grey-050:#f5f5f5' 'grey-100:#ececec' 'grey-150:#e0e0e0' 'grey-200:#d0d0d0' 'grey-250:#c0c0c0'
      'grey-300:#b0b0b0' 'grey-350:#a0a0a0' 'grey-400:#909090' 'grey-450:#808080' 'grey-500:#707070'
      'grey-550:#5c5c5c' 'grey-600:#484848'
      'grey-650:#323232' 'grey-700:#1e1e1e' 'grey-750:#282828' 'grey-800:#161616'
      'grey-850:#121212' 'grey-900:#0e0e0e' 'grey-950:#0a0a0a' 'black:#0a0a0a'
      'red-light:#ff453a' 'pink-light:#ff375f' 'purple-light:#bf5af2' 'blue-light:#0a84ff'
      'teal-light:#64d2ff' 'green-light:#32d74b' 'yellow-light:#ffd60a' 'orange-light:#ff9f0a'
    )
    BUTTON_COLORS=('close:#ff5f57' 'min:#febc2e' 'max:#28c840')
    LINKS_DARK='#419cff'
    CARD_SURFACE=1
    ;;
  frappe|catppuccin)
    NAME="Colloid-Dark-Catppuccin"
    ACCENT_DARK='#1e66f5'; ACCENT_LIGHT='#8caaee'
    BG_LIGHT='#eff1f5'; BG_DARK='#292c3c'; BG_DARK_ALT='#303446'   # upstream leaves dark_alt unset
    ;;
  *) echo "usage: $0 [mocha|black|charcoal|sonoma|frappe]" >&2; exit 1 ;;
esac
WHITE_ORIG='#eff1f5'
# Brighter text. WCAG contrast on Mocha base #1e1e2e:
#   main text #e6e9ef 13.5:1 (Catppuccin text #cdd6f4: 11.3:1); not pure white, to limit halation
#   secondary 85% 10.1:1 (Colloid 70%: 6.2:1), disabled 60% 5.7:1 (Colloid 50%: 3.9:1)
#   libadwaita dim labels 0.7 (upstream 0.55)
TEXT="${TEXT:-$TEXT_DEFAULT}"
TEXT_SECONDARY_ALPHA="${TEXT_SECONDARY_ALPHA:-0.85}"
TEXT_DISABLED_ALPHA="${TEXT_DISABLED_ALPHA:-0.6}"
TEXT_SECONDARY_DISABLED_ALPHA="${TEXT_SECONDARY_DISABLED_ALPHA:-0.42}"
DIM_LABEL_OPACITY="${DIM_LABEL_OPACITY:-0.7}"
DEST="$HOME/.themes/$NAME"

BUILD="$(mktemp -d)"
trap 'rm -rf -- "$BUILD"' EXIT
S="$BUILD/src"
cp -r "$COLLOID_SRC/src" "$S"

PALETTE="$S/sass/_color-palette-catppuccin.scss"
sed -i "s/^\$white: ${WHITE_ORIG};/\$white: ${TEXT};/" "$PALETTE"
grep -q "^\$white: ${TEXT};" "$PALETTE"
for kv in "${PALETTE_OVERRIDES[@]}"; do
  key="${kv%%:*}"; val="${kv#*:}"
  sed -i "s/^\$${key}: #[0-9a-fA-F]\{6\};/\$${key}: ${val};/" "$PALETTE"
  grep -q "^\$${key}: ${val};" "$PALETTE" || { echo "palette override failed: $kv" >&2; exit 1; }
done
for kv in "${BUTTON_COLORS[@]}"; do
  key="${kv%%:*}"; val="${kv#*:}"
  sed -i "s/^\$button-${key}: .*/\$button-${key}: ${val};/" "$PALETTE"
  grep -q "^\$button-${key}: ${val};" "$PALETTE" || { echo "button colour override failed: $kv" >&2; exit 1; }
done
if [[ -n "$LINKS_DARK" ]]; then
  sed -i "/^\$links:/s/#99d1db/${LINKS_DARK}/" "$PALETTE"
  grep -q "^\$links:.*${LINKS_DARK}" "$PALETTE"
fi
COLORS="$S/sass/_colors.scss"
sed -i "s/@return rgba(\$white, 0.7); }/@return rgba(\$white, ${TEXT_SECONDARY_ALPHA}); }/; \
        s/@return rgba(\$white, 0.5); }/@return rgba(\$white, ${TEXT_DISABLED_ALPHA}); }/; \
        s/@return rgba(\$white, 0.32); }/@return rgba(\$white, ${TEXT_SECONDARY_DISABLED_ALPHA}); }/" "$COLORS"
for a in "$TEXT_SECONDARY_ALPHA" "$TEXT_DISABLED_ALPHA" "$TEXT_SECONDARY_DISABLED_ALPHA"; do
  grep -qF "@return rgba(\$white, $a); }" "$COLORS" || { echo "text alpha patch failed: $a" >&2; exit 1; }
done
LA_COLORS="$S/sass/libadwaita/_colors.scss"
sed -i "s/^[$]dim_label_opacity: 0\.55;/\$dim_label_opacity: ${DIM_LABEL_OPACITY};/" "$LA_COLORS"
grep -qF "\$dim_label_opacity: ${DIM_LABEL_OPACITY};" "$LA_COLORS" || { echo "dim label patch failed" >&2; exit 1; }
if [[ "$CARD_SURFACE" == 1 ]]; then
  DEF="$S/sass/libadwaita/_defaults.scss"
  sed -i "/@define-color card_bg_color/s/\$base, \$fill)/\$base, \$surface)/" "$DEF"
  grep -q 'card_bg_color #{if($variant == .light., $base, $surface)}' "$DEF"
fi

# tweaks: catppuccin palette + colour scheme, default (blue) accent
cp "$S/sass/_tweaks.scss" "$S/sass/_tweaks-temp.scss"
sed -i "/\@import/s/color-palette-default/color-palette-catppuccin/" "$S/sass/_tweaks-temp.scss"
sed -i "/\$colorscheme:/s/default/catppuccin/" "$S/sass/_tweaks-temp.scss"

# GNOME Shell 46 widgets
cp "$S/sass/gnome-shell/_common.scss" "$S/sass/gnome-shell/_common-temp.scss"
sed -i "/widgets/s/40-0/${GS_VERSION}/" "$S/sass/gnome-shell/_common-temp.scss"
sed -i "/extensions/s/40-0/46-0/" "$S/sass/gnome-shell/_common-temp.scss"

OUT="$BUILD/out/$NAME"
mkdir -p "$OUT"/{gnome-shell,gtk-3.0,gtk-4.0}

cat > "$OUT/index.theme" <<EOF
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=$NAME
Comment=An Flat Gtk+ theme based on Elegant Design
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=$NAME
MetacityTheme=$NAME
IconTheme=Yaru-blue-dark
CursorTheme=Colloid-cursors
ButtonLayout=close,minimize,maximize:menu
EOF

cp "$S/main/gnome-shell/pad-osd.css" "$OUT/gnome-shell/"
"$SASSC" "${SASSC_OPT[@]}" "$S/main/gnome-shell/gnome-shell-Dark.scss" "$OUT/gnome-shell/gnome-shell.css"
"$SASSC" "${SASSC_OPT[@]}" "$S/main/gtk-3.0/gtk-Dark.scss" "$OUT/gtk-3.0/gtk.css"
"$SASSC" "${SASSC_OPT[@]}" "$S/main/gtk-3.0/gtk-Dark.scss" "$OUT/gtk-3.0/gtk-dark.css"
"$SASSC" "${SASSC_OPT[@]}" "$S/main/gtk-4.0/gtk-Dark.scss" "$OUT/gtk-4.0/gtk.css"
"$SASSC" "${SASSC_OPT[@]}" "$S/main/gtk-4.0/gtk-Dark.scss" "$OUT/gtk-4.0/gtk-dark.css"

# assets (same colour substitutions as Colloid's assets.sh)
mkdir -p "$OUT/gnome-shell/assets"
cp "$S/assets/gnome-shell/theme/"*.svg "$OUT/gnome-shell/assets"
cp -r "$S/assets/gtk/assets" "$OUT/gtk-3.0"
cp -r "$S/assets/gtk/assets" "$OUT/gtk-4.0"
cp "$S/assets/gtk/thumbnail-Dark.svg" "$OUT/gtk-3.0/thumbnail.png"
cp "$S/assets/gtk/thumbnail-Dark.svg" "$OUT/gtk-4.0/thumbnail.png"

sed -i "s/#5b9bf8/${ACCENT_LIGHT}/g; s/#3c84f7/${ACCENT_DARK}/g" "$OUT/gnome-shell/assets/"*.svg
sed -i "s/#5b9bf8/${ACCENT_LIGHT}/g; s/#3c84f7/${ACCENT_DARK}/g; s/#ffffff/${BG_LIGHT}/g; s/#2c2c2c/${BG_DARK}/g; s/#3c3c3c/${BG_DARK_ALT}/g" \
  "$OUT/"{gtk-3.0,gtk-4.0}/assets/*.svg
sed -i "s/#2c2c2c/${BG_DARK}/g; s/#5b9bf8/${ACCENT_LIGHT}/g" "$OUT/"{gtk-3.0,gtk-4.0}/thumbnail.png

cp "$S/assets/gnome-shell/common-assets/"*.svg "$OUT/gnome-shell/assets"
cp "$S/assets/gnome-shell/assets-Dark/"*.svg "$OUT/gnome-shell/assets"
cp "$S/assets/gtk/symbolics/"*.svg "$OUT/gtk-3.0/assets"
cp "$S/assets/gtk/symbolics/"*.svg "$OUT/gtk-4.0/assets"

# libadwaita apps read ~/.config/gtk-4.0/gtk.css (fixed dark colours, as install.sh does)
LA="$BUILD/out/libadwaita"
mkdir -p "$LA"
cp -r "$S/assets/gtk/assets" "$LA"
cp "$S/assets/gtk/symbolics/"*.svg "$LA/assets"
"$SASSC" "${SASSC_OPT[@]}" "$S/main/libadwaita/libadwaita-Dark.scss" "$LA/gtk.css"

# GTK 4.14 does not parse CSS variables, oklab()/color-mix(), space-separated RGB() or percentage
# opacity, and prints a warning for each (~57 per GTK4 app start). It drops those declarations
# anyway, so removing them keeps the rendering identical and silences the warnings.
strip_gtk414() {
  python3 -I - "$1" <<'PY'
import re, sys
path = sys.argv[1]
bad = re.compile(r"var\(--|oklab\(|color-mix\(|RGB\(\d+ \d+ \d+ ?/|^\s*--[\w-]+\s*:|opacity:\s*[\d.]+%")
lines = open(path, encoding="utf-8").read().split("\n")
kept = [l for l in lines if not bad.search(l)]
open(path, "w", encoding="utf-8").write("\n".join(kept))
print(f"{path.rsplit('/out/', 1)[-1]}: removed {len(lines) - len(kept)} lines GTK 4.14 cannot parse")
PY
}
strip_gtk414 "$LA/gtk.css"
strip_gtk414 "$OUT/gtk-4.0/gtk.css"
strip_gtk414 "$OUT/gtk-4.0/gtk-dark.css"

# install
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/gnome-catppuccin-dark/build-backups"
BACKUP="$(umask 077; mkdir -p -- "$BACKUP_ROOT"; mktemp -d "$BACKUP_ROOT/backup-$(date +%Y%m%d-%H%M%S)-XXXXXXXX")"
mkdir -m 700 "$BACKUP/theme" "$BACKUP/gtk-4.0"
echo "Previous theme/CSS backup (retain until verified): $BACKUP"
mkdir -p "$HOME/.themes"
if [[ -e "$DEST" || -L "$DEST" ]]; then
  mv -- "$DEST" "$BACKUP/theme/$NAME"
fi
cp -r "$OUT" "$DEST"
mkdir -p "$HOME/.config/gtk-4.0"
for entry in assets gtk.css gtk-dark.css; do
  if [[ -e "$HOME/.config/gtk-4.0/$entry" || -L "$HOME/.config/gtk-4.0/$entry" ]]; then
    mv -- "$HOME/.config/gtk-4.0/$entry" "$BACKUP/gtk-4.0/$entry"
  fi
done
cp -r "$LA/assets" "$HOME/.config/gtk-4.0/assets"
cp "$LA/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"

echo "Installed ~/.themes/$NAME and libadwaita css in ~/.config/gtk-4.0"
