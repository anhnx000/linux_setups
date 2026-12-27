# GNOME Terminal theme with Gogh

The old recipe executed a shortened remote URL immediately. This wrapper now
runs an inspected local [Gogh checkout](https://github.com/Gogh-Co/Gogh) and backs
up GNOME Terminal profiles first. Do not run it with `sudo`.

```bash
git clone https://github.com/Gogh-Co/Gogh.git /path/to/Gogh
# Inspect gogh.sh, apply-colors.sh and the selected theme before applying.
git -C /path/to/Gogh log -1 --oneline
bash desktop/GNOME_Terminal_Theme/GNOMETerminalTheme.sh --apply /path/to/Gogh
```

Review and record the checkout's commit before applying it. The upstream script
can run other local scripts and fetch resources; inspecting only this wrapper is
not sufficient. Profile backups are private files under
`${XDG_STATE_HOME:-$HOME/.local/state}/gnome-terminal-theme/`.

To restore a selected backup in your own desktop session:

```bash
dconf load /org/gnome/terminal/legacy/ < /path/to/profiles.backup.dconf
```

Restore merges the saved values; themes that created additional profiles may
need those profiles removed manually through Terminal Preferences. This recipe
was checked statically, not applied to a live desktop.
