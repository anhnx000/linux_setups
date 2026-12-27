# Desktop notes

`tweak.md` documents Ubuntu 22.04 GNOME Tweaks. Install only the extensions you
need and check that they support your GNOME version; extension code runs in your
desktop session.

`gruvbox-legacy/gtk-theme.sh` is a legacy Gruvbox recipe, originally using Arch's `yay`;
`gruvbox-legacy/gtk-3.0` and `gtk-4.0` are its `settings.ini` files.
It no longer installs packages or downloads and executes upstream code automatically.
After inspecting compatible local checkouts, set `WHITE_SUR_SRC` and `GRUVBOX_SRC`
to their absolute paths before running `bash desktop/GUI_ubuntu/gruvbox-legacy/gtk-theme.sh`.
The script makes a private persistent backup under
`${XDG_STATE_HOME:-$HOME/.local/state}/gtk-theme/backups/` and prints its unique path.
Keep it until the theme has been checked after login or reboot. A theme installer
still runs code from the checkout you supply.

For Ubuntu 24.04/GNOME 46, read the separate
[`macos-tahoe-ubuntu`](../macos-tahoe-ubuntu/README.md) or
[`gnome-catppuccin-dark`](../gnome-catppuccin-dark/README.md) recipes.
