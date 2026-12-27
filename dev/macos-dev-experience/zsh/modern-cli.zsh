# --- modern CLI (eza, bat, fd, fzf, zoxide, mise) — macOS / Homebrew ---
# Append to the END of ~/.zshrc (after Oh My Zsh and any other prompt setup).
alias ls='eza --group-directories-first --icons=auto'
alias ll='eza -lh --git --group-directories-first --icons=auto'
alias la='eza -lah --git --group-directories-first --icons=auto'
alias lt='eza --tree --level=2 --icons=auto'
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
command -v fzf >/dev/null && source <(fzf --zsh)              # Ctrl+T file, Ctrl+R history
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"    # z <dir>, zi = pick with fzf
command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)" # prompt (replaces Powerlevel10k)
