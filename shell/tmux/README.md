# Install Tmux

---
[***@nabang1010***](https://github.com/nabang1010)

## Install Tmux

```bash
sudo apt install tmux
```

## Command

### Tmux List All Session

```bash
tmux ls
```

### Tmux New Session

```bash
tmux new -s NAME_SESSION
```

### Tmux Attach Session

```bash
tmux a -t NAME_SESSION
```

### Tmux Kill Session

```bash
tmux kill-session -t NAME_SESSION
```

### Tmux Kill Server

```bash
tmux kill-server
```

### Clone tmux cpu

```bash
git clone https://github.com/nabang1010/tmux-cpu.git ~/clone/path
```

### Reload tmux

```bash
tmux source-file ~/.tmux.conf
```

## URL viewer and privacy

The `prefix + u` binding in `.tmux.conf` requires `urlview` and this helper:

```bash
install -d -m 700 "${XDG_CONFIG_HOME:-$HOME/.config}/tmux"
install -m 600 urlview.sh "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/urlview.sh"
```

The helper captures the selected pane into a unique file with owner-only permissions and
removes it when `urlview` exits. Terminal output can include private data and credentials;
review a URL before opening it. `kill-server` terminates every session on that tmux server.
