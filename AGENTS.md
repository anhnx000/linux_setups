# Agent Instructions

- This repository is a collection of independent Ubuntu/Linux setup notes, dotfiles, and installers; there is no root package manifest, build system, CI workflow, or shared test suite. OpenCode has focused security regression tests.
- Recipes are grouped by topic under `desktop/`, `shell/`, `dev/`, `services/` and `claude/`; `NVIDIA_Driver_Install` and `Download_Google_Drive_File` stay at the root. Treat each recipe directory as separate and read its local `README.md` before changing or running it; the root `README.md` lists the groups and contains no additional workflow.
- Many recipes are version-specific and stale by design: for example, the NVIDIA driver recipe pins 510, and `desktop/macos-tahoe-ubuntu`/`desktop/gnome-catppuccin-dark` pin upstream theme commits. Do not silently generalize or upgrade these commands without checking compatibility.
- Installation scripts can add APT repositories, require `sudo`, change files under `$HOME`, or alter system configuration. Inspect commands before execution and never run them as a test on the host.
- Most tracked shell scripts are not executable (`0644`); run them explicitly with `bash path/to/script.sh` or make executability an intentional change. `desktop/open-in-warp-setup/install.sh` is the maintained exception and supports `./install.sh` or `./install.sh --extension`.
- The Open in Warp recipe is tested on Ubuntu 24.04/GNOME Nautilus 46.4; its extension path requires `python3-nautilus` and `sudo`, while the script-only path does not.
- For shell-only edits, use `bash -n path/to/changed-script.sh`; use `shellcheck` when available, and verify documentation commands against the target Ubuntu/software version. For OpenCode authentication/request checks, run `node --test services/opencode/security.test.mjs` (pure helpers and temporary fixtures; no server).
- Secrets are scanned by a gitleaks pre-commit hook in `.githooks/` (enable with `git config core.hooksPath .githooks`). Use placeholders such as `/path/to/folder`, `<user>`, `example.com` instead of real paths, usernames, domains or emails.
- The hook fails closed when gitleaks is unavailable. Scan staged content and history with redaction before publishing. Do not stage unrelated working changes or private local files.
- `.claude/` is ignored local Claude state; do not add or commit files from it.
