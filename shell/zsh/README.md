# Zsh and optional Oh My Zsh

Run these steps as your regular user. Only the APT package installation needs
`sudo`.
Back up the current shell configuration first.

```bash
sudo apt update
sudo apt install zsh git
zsh --version
```

## Oh My Zsh

The [upstream project](https://github.com/ohmyzsh/ohmyzsh) documents installation
and configuration. Clone its source for review rather than executing a remote
script or shortened URL directly:

```bash
git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
git -C "$HOME/.oh-my-zsh" log -1 --oneline
```

If that directory already exists, inspect it; do not delete it to rerun the
recipe. Review and record the checkout's commit before loading it. To make a
backup without overwriting an earlier backup:

```bash
if [ -f "$HOME/.zshrc" ]; then
  cp --archive --no-clobber "$HOME/.zshrc" "$HOME/.zshrc.before-oh-my-zsh"
fi
```

Edit `~/.zshrc` with your normal editor, without `sudo`, and merge these settings
with the existing configuration. Shell startup code executes with your account's
permissions whenever the shell starts:

```zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)
source "$ZSH/oh-my-zsh.sh"
```

Test in a new `zsh` session first. Keep a working Bash session open while testing.
If policy permits a default-shell change, check `command -v zsh` and `/etc/shells`,
then select the listed Zsh path using `chsh -s /usr/bin/zsh` on Ubuntu. Log out and
back in to apply the change. Do not change the root account's shell.

## Prompt: Starship (Powerlevel10k removed)

Powerlevel10k is no longer used in this repo: upstream reports limited support
and no new features. The prompt is now [Starship](https://starship.rs), set up by
`ubuntu-dev-experience --zsh` on Ubuntu and `macos-dev-experience` on macOS. Leave
`ZSH_THEME=""` so Oh My Zsh does not draw a second prompt.

To migrate an existing P10k setup, archive its config, then remove the theme:

```bash
tar -czf ~/p10k-config-$(date +%Y%m%d).tar.gz -C ~ .p10k.zsh
rm -rf "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ~/.cache/p10k-* ~/.p10k.zsh
```

Also delete the `p10k-instant-prompt` block, `ZSH_THEME="powerlevel10k/..."` and
any `source ~/.p10k.zsh` line from `~/.zshrc` after backing it up.

## Optional plugins

Optional plugin sources:

```bash
git clone https://github.com/zsh-users/zsh-autosuggestions.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
```

After reviewing those checkouts, update the existing `plugins` entry, placing
syntax highlighting last:

```zsh
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
```

Avoid credentials in shell commands and history. These optional plugins execute
locally; review their updates before loading new code into a work shell.
