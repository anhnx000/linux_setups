# macOS dev experience

Bản chuyển các recipe Linux trong repo sang macOS: CLI hiện đại, prompt Starship,
tmux tự lưu session, theme Warp, cấu hình Zed. Không có installer: chạy từng lệnh
sau khi đọc, mọi thứ cài bằng Homebrew ở cấp user, **không cần `sudo`**.

Mốc thử nghiệm: **macOS 27.0.1, Apple Silicon (arm64), Homebrew 5.1**, ngày
2026-11-29. Các bước đã chạy tay trên một máy thật.

## Đối chiếu với recipe Linux

| Recipe Linux | macOS | Ghi chú |
| --- | --- | --- |
| `ubuntu-dev-experience --cli` | `brew install` (bên dưới) | Không ghim SHA-256 như bản Linux; Homebrew tự kiểm checksum của bottle. Tên lệnh là `bat`, `fd` (không phải `batcat`, `fdfind`). |
| `ubuntu-dev-experience --zsh` | [zsh/modern-cli.zsh](zsh/modern-cli.zsh) | fzf ≥ 0.48 dùng `source <(fzf --zsh)` thay cho file trong `/usr/share/doc`. |
| `ubuntu-dev-experience --tmux`, `tmux` | [tmux/tmux.conf](tmux/tmux.conf) | Cùng bộ plugin tpm. |
| `ubuntu-dev-experience --gnome` (key repeat) | `defaults write -g` | Xem mục Bàn phím. |
| `desktop/macos-tahoe-ubuntu/warp`, `desktop/gnome-catppuccin-dark/warp` | `~/.warp/themes/` | Thư mục theme của Warp trên macOS (Linux: `~/.local/share/warp-terminal/themes`). |
| `desktop/macos-tahoe-ubuntu/zed` | [zed/settings.json](zed/settings.json) | macOS không cho app gọi thẳng "SF Mono"/"SF Pro Text"; dùng `.SystemUIFont` cho UI và JetBrains Mono cho code. |
| `shell/zsh` | Như Linux, bỏ bước `apt` | macOS mặc định dùng zsh; Oh My Zsh clone giống hệt. |
| Gitleaks (README gốc) | `brew install gitleaks` | Cùng bản 8.30.1 tại thời điểm thử. |
| `claude-human-voice` | `bash claude/claude-human-voice/install.sh` | Giống Linux: symlink vào `~/.claude/skills/human-voice`. |
| `opencode` | `brew install opencode` | Chỉ CLI (2.4.1). `services/opencode/start-web.sh` cần `ss`, `flock`, `/proc` nên không chạy trên macOS, và viết cho OpenCode 1. |
| `paseo` | `npm install -g @getpaseo/cli@<reviewed-version>` | Thử với 0.18.1. Kéo theo gói native (`node-pty`, `esbuild`, `sherpa-onnx`). Cấu hình daemon như README Linux; trên Mac không dùng systemd. |
| `VSCode` | Cursor (đã có) | Lệnh `code` có thể đang trỏ vào Cursor; `settings.json` là mẫu, merge tay. |

Không chuyển vì chỉ có trên Linux hoặc macOS đã có sẵn: zram, preload, TLP, fwupd,
Flatpak, extension GNOME (Tiling Shell, Blur my Shell, GSConnect), NVIDIA driver,
`ibusBamboo_Install` (macOS có sẵn bộ gõ Tiếng Việt Telex), `open-in-warp-setup`
(Nautilus), `GNOME_Terminal_Theme`, `screenshot_ubuntu_setting` (macOS: Cmd+Shift+5).
Tiling cửa sổ dùng app có sẵn như Magnet, Rectangle hoặc Moom.

Unit systemd của `claude-remote-control` cũng không chuyển: trên Mac chạy tay `claude remote-control`
hoặc `/remote-control` trong phiên.

## Cài đặt

```bash
brew install eza bat fd fzf zoxide mise lazydocker starship tmux ripgrep gitleaks
brew install --cask warp zed font-meslo-lg-nerd-font font-jetbrains-mono font-jetbrains-mono-nerd-font
```

Cần Nerd Font cho icon của eza/Starship: font thường (kể cả `JetBrains Mono`) hiện
icon thành `?`. Trong Warp đặt font `JetBrainsMono Nerd Font` (cùng kiểu chữ,
thêm icon) hoặc `MesloLGS NF`.

Terminal.app cũng cần Nerd Font (mặc định SF Mono). Dùng bản **Mono** để icon rộng
đúng một ô:

```bash
osascript -e 'tell application "Terminal" to set font name of settings set "Basic" to "JetBrainsMonoNFM-Regular"'
```

Đổi `"Basic"` thành profile mặc định của bạn (`defaults read com.apple.Terminal "Default Window Settings"`).
Tab đang mở giữ font cũ cho tới khi mở tab mới.

### Zsh: Starship thay Powerlevel10k

Sao lưu trước, rồi sửa `~/.zshrc` bằng editor:

```bash
cp -p ~/.zshrc ~/.zshrc.bak.$(date +%Y%m%d-%H%M%S)
```

1. Xoá (hoặc comment) khối `p10k-instant-prompt` ở đầu file.
2. Đổi `ZSH_THEME="powerlevel10k/powerlevel10k"` thành `ZSH_THEME=""`.
3. Xoá (hoặc comment) các dòng `source .../powerlevel10k.zsh-theme` và `source ~/.p10k.zsh`.
4. Xoá mọi `eval "$(starship init zsh)"` cũ, rồi nối khối CLI vào **cuối** file:

```bash
cat dev/macos-dev-experience/zsh/modern-cli.zsh >> ~/.zshrc
[ -f ~/.config/starship.toml ] || starship preset nerd-font-symbols -o ~/.config/starship.toml
zsh -n ~/.zshrc && exec zsh
```

Sau khi Starship chạy ổn, dọn P10k (giữ một bản nén cấu hình cũ):

```bash
mkdir -p ~/.local/share/archive
tar -czf ~/.local/share/archive/p10k-config-$(date +%Y%m%d).tar.gz -C ~ .p10k.zsh
rm -rf "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ~/.cache/p10k-* ~/.p10k.zsh
brew uninstall powerlevel10k 2>/dev/null
```

Rồi xoá hẳn các dòng P10k đã comment trong `~/.zshrc`.

Lỗi đã gặp: `~/.zshrc` vừa `starship init` vừa `source` P10k ngay sau đó, nên P10k
đè mất Starship. Chỉ giữ một prompt, và Starship phải khởi tạo sau cùng.

### tmux

```bash
git clone --depth=1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
[ -f ~/.tmux.conf ] && cp -p ~/.tmux.conf ~/.tmux.conf.bak.$(date +%Y%m%d-%H%M%S)
[ -f ~/.tmux.conf ] || cp dev/macos-dev-experience/tmux/tmux.conf ~/.tmux.conf
~/.tmux/plugins/tpm/bin/install_plugins
```

Nếu đã có `~/.tmux.conf`, chỉ chép khối plugin vào thay vì ghi đè.

### Warp

```bash
mkdir -p ~/.warp/themes
cp -n desktop/macos-tahoe-ubuntu/warp/macos_tahoe_dark.yaml desktop/gnome-catppuccin-dark/warp/catppuccin_*.yaml ~/.warp/themes/
```

Áp dụng giống `desktop/macos-tahoe-ubuntu/install.sh` (theme macOS Tahoe Dark, không làm
tối pane không hoạt động), trừ độ đục: giữ 100% như mặc định
của Warp và cửa sổ Finder. Bản Linux dùng 88% để giả kính mờ; trên macOS chữ của
cửa sổ phía sau lộ qua nền, khó đọc. Cấu hình Warp trên
macOS nằm ở `~/.warp/settings.toml` (Linux: `~/.config/warp-terminal/settings.toml`);
Warp tự nạp lại khi file đổi.

```bash
S=~/.warp/settings.toml
cp -p "$S" "$S.bak.$(date +%Y%m%d-%H%M%S)"
T="$HOME/.warp/themes/macos_tahoe_dark.yaml"
sed -i '' "/^\[appearance.themes\]/,/^\[/ s|^theme = .*|theme = { custom = { name = \"macOS Tahoe Dark\", path = \"$T\" } }|" "$S"
sed -i '' 's/^override_opacity = .*/override_opacity = 100/' "$S"
sed -i '' 's/uniform_padding = 100.0/uniform_padding = 4.0/' "$S"   # lề app toàn màn hình (Claude Code, vim, tmux)
sed -i '' 's/^should_dim_inactive_panes = true$/should_dim_inactive_panes = false/' "$S"
sed -i '' 's/^font_name = .*/font_name = "JetBrainsMono Nerd Font"/; s/^ai_font_name = .*/ai_font_name = "JetBrainsMono Nerd Font"/' "$S"
```

`sed -i ''` là cú pháp BSD sed của macOS. Nếu `settings.toml` chưa có các khoá
trên (Warp chỉ ghi khoá đã từng đổi), chọn theme trong Settings → Appearance →
Themes bằng tay. Đừng kiểm file bằng `tomllib` của Python:
Warp ghi bảng inline nhiều dòng (TOML 1.1) nên Python 3.12 báo lỗi dù Warp vẫn
đọc được.

### Zed

```bash
mkdir -p ~/.config/zed
[ -f ~/.config/zed/settings.json ] || cp dev/macos-dev-experience/zed/settings.json ~/.config/zed/settings.json
```

Lệnh `zed` được cask link sẵn vào `/opt/homebrew/bin`.

### Bàn phím

Tương đương delay 250ms / lặp 25ms của bản GNOME (đơn vị 15ms): `InitialKeyRepeat`
15 ≈ 225ms, `KeyRepeat` 2 ≈ 30ms. Đăng xuất/đăng nhập để áp dụng.

```bash
defaults read -g InitialKeyRepeat; defaults read -g KeyRepeat   # xem giá trị hiện tại
defaults write -g InitialKeyRepeat -int 15
defaults write -g KeyRepeat -int 2
```

### host-terminal (ttyd + tmux qua launchd)

macOS không có systemd; dùng LaunchAgent, **không tự chạy khi đăng nhập**
(`RunAtLoad` false). `start-host-terminal.sh` của recipe Linux dùng nguyên.

```bash
brew install ttyd
install -d -m700 ~/.config ~/.local/bin ~/Library/LaunchAgents
install -m600 services/host-terminal/host-terminal.env.example ~/.config/host-terminal.env
# Sửa file env: username riêng, mật khẩu ngẫu nhiên ≥ 16 ký tự.
install -m755 services/host-terminal/start-host-terminal.sh ~/.local/bin/
install -m755 dev/macos-dev-experience/host-terminal/host-terminal-launchd.sh ~/.local/bin/
sed "s|__HOME__|$HOME|g" dev/macos-dev-experience/host-terminal/local.host-terminal.plist \
  > ~/Library/LaunchAgents/local.host-terminal.plist
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.host-terminal.plist
launchctl kickstart gui/$(id -u)/local.host-terminal      # chạy
launchctl kill TERM gui/$(id -u)/local.host-terminal      # dừng
tmux -L host-terminal kill-server                         # đóng phiên tmux còn lại
```

Mở `http://127.0.0.1:2352`. Đã thử: chỉ nghe loopback, không có mật khẩu trả 401.
Log lỗi: `~/Library/Logs/host-terminal.log`.

### code-server (Docker Desktop)

Làm theo `services/code-server/README.md`. Trên Docker Desktop for Mac, UID 1000 của
container vẫn ghi được vào thư mục bind mount nên không cần sửa image. Image
`codercom/code-server:4.144.0` có bản arm64. Đã thử: chỉ publish `127.0.0.1:8080`,
chưa đăng nhập bị chuyển về `/login`. Mật khẩu trong
`services/code-server/config/code-server/config.yaml` (nên `chmod 600`).

## Sau khi cài

- `ls`/`ll`/`la`/`lt` (eza), `z <thư mục>`, `zi`; Ctrl+T tìm file, Ctrl+R lịch sử.
- `starship preset --list`, `starship explain`.
- tmux: `prefix + I` cài plugin, `prefix + Ctrl-s` / `prefix + Ctrl-r` lưu / khôi phục.

## Hoàn tác

```bash
cp ~/.zshrc.bak.<thời-gian> ~/.zshrc
cp ~/.warp/settings.toml.bak.<thời-gian> ~/.warp/settings.toml
rm ~/.tmux.conf    # hoặc cp ~/.tmux.conf.bak.<thời-gian> ~/.tmux.conf
rm -rf ~/.tmux/plugins
defaults delete -g InitialKeyRepeat; defaults delete -g KeyRepeat
brew uninstall eza bat fzf zoxide mise lazydocker
brew uninstall --cask zed
brew uninstall opencode; npm uninstall -g @getpaseo/cli
rm ~/.claude/skills/human-voice
launchctl bootout gui/$(id -u)/local.host-terminal; rm ~/Library/LaunchAgents/local.host-terminal.plist ~/.local/bin/{start-host-terminal.sh,host-terminal-launchd.sh}
docker image rm code-server-local:4.144.0
```
