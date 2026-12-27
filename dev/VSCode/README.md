# Visual Studio Code on Ubuntu

The
[official Linux guide](https://code.visualstudio.com/docs/setup/linux) documents
the signed Debian repository and the stable Snap. This script uses the official
Snap, which updates automatically and requires classic confinement (broad host
access). It does not install or reconfigure Snap itself.

```bash
bash dev/VSCode/vscodeInstall.sh --install
```

`settings.json` is a sample, not an installer. Back up your user settings and
merge only the entries you need. SSH host mappings, local project identifiers,
and machine-specific schemas have been removed from the shared sample.

The sample enables Workspace Trust prompts, visible suspicious Unicode, delete
and Git sync confirmations. It disables VS Code telemetry and the Red Hat
extension's telemetry setting. Third-party extensions have their own data flows;
review them before enabling them. See the
[telemetry documentation](https://code.visualstudio.com/docs/configure/telemetry)
and [Workspace Trust guide](https://code.visualstudio.com/docs/editing/workspaces/workspace-trust).

`extensions.json` contains optional recommendations only. Install extensions
individually after reviewing their publisher and permissions. Cloud AI, writing
assistants and activity tracking extensions are deliberately omitted; enable
such tools only if you accept sending the relevant data externally.

## Updates hanging on debconf questions

The `.deb` package (`code`) asks two debconf questions during upgrades, which can leave
Software Updater or unattended upgrades waiting in the background.
`vscode-debconf-preseed.sh` answers them in advance: keep the Microsoft repository and leave
the optional Copilot command disabled. It needs `sudo` and does not change telemetry.

```bash
bash dev/VSCode/vscode-debconf-preseed.sh
```
