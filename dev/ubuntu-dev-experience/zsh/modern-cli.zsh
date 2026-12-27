# --- modern CLI (eza, bat, fd, fzf, zoxide, mise) ---
alias ls='eza --group-directories-first --icons=auto'
alias ll='eza -lh --git --group-directories-first --icons=auto'
alias la='eza -lah --git --group-directories-first --icons=auto'
alias lt='eza --tree --level=2 --icons=auto'
alias bat='batcat'
alias fd='fdfind'
export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'batcat --color=always --style=numbers --line-range=:200 {}'"
[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[ -f /usr/share/doc/fzf/examples/completion.zsh ] && source /usr/share/doc/fzf/examples/completion.zsh
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"    # z <thư mục>, zi = chọn bằng fzf
command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"   # prompt (thay Powerlevel10k)
