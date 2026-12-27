# Ubuntu dev experience

Các tinh chỉnh làm máy Ubuntu dễ dùng hơn hằng ngày cho dev: CLI hiện đại,
prompt Starship, zram, tmux tự lưu session, tiling cửa sổ, kết nối điện thoại.
Bổ sung cho các recipe giao diện (`desktop/macos-tahoe-ubuntu`,
`desktop/gnome-catppuccin-dark`) và shell (`shell/zsh`, `shell/tmux`). Bản macOS:
[`dev/macos-dev-experience`](../macos-dev-experience/).

Mốc thử nghiệm: **Ubuntu 24.04.5 / GNOME 46 (Wayland)**, x86_64,
ngày 2026-11-07. Áp dụng từng bước trên một máy thật; script được gộp lại
sau đó và mới chỉ kiểm tra tĩnh (`bash -n`). Script từ chối chạy trên phiên bản
Ubuntu khác hoặc kiến trúc khác x86_64.

## Cách dùng

Đọc script trước khi chạy. Mỗi nhóm chỉ chạy khi có cờ tương ứng; `sudo` được
hỏi theo từng bước, không chạy cả script bằng `sudo`.

```bash
bash dev/ubuntu-dev-experience/install.sh --help
bash dev/ubuntu-dev-experience/install.sh --cli --zsh      # chỉ CLI + prompt
bash dev/ubuntu-dev-experience/install.sh --all            # mọi nhóm trừ --power
bash dev/ubuntu-dev-experience/install.sh --power          # TLP, xem cảnh báo bên dưới
```

| Cờ | Làm gì | Ghi chú |
| --- | --- | --- |
| `--cli` | APT: `eza`, `bat`, `fd-find`, `fzf`, `zoxide`. Binary vào `~/.local/bin`: mise, lazydocker, Starship | Binary ghim phiên bản và SHA-256 của release chính thức; không dùng `curl \| sh`. Tạo `~/.config/starship.toml` từ preset `nerd-font-symbols` nếu chưa có. |
| `--system` | zram (zstd, 25% RAM, ưu tiên hơn swap đĩa), preload, fwupd, Flatpak + Flathub (cấp user) | Backup `/etc/default/zramswap` nếu có. fwupd chỉ liệt kê bản cập nhật, không flash firmware. |
| `--power` | TLP + tlp-rdw | **Gỡ `power-profiles-daemon`**, mất nút chọn chế độ năng lượng trong Quick Settings. Không nằm trong `--all`. |
| `--gnome` | Key repeat nhanh (delay 250ms, lặp mỗi 25ms); extension Tiling Shell, GSConnect qua `gext` (pipx) | Trên Wayland phải đăng xuất/đăng nhập lại. GSConnect cần app KDE Connect trên Android. |
| `--tmux` | tpm + tmux-sensible, tmux-resurrect, tmux-continuum ([tmux/plugins.conf](tmux/plugins.conf)) | Backup `~/.tmux.conf`; bỏ qua nếu đã có tpm. Session tự lưu và khôi phục sau reboot. |
| `--zsh` | Đổi prompt Powerlevel10k sang Starship, thêm [zsh/modern-cli.zsh](zsh/modern-cli.zsh) vào `~/.zshrc` | Backup `~/.zshrc`; các dòng P10k chỉ bị comment, không xoá; `ZSH_THEME=""`. Chạy lại không thêm trùng. |

Cần Nerd Font cho icon của eza/Starship; script không cài font.

## Vì sao chọn công cụ này

| Lựa chọn | Thay cho | Lý do |
| --- | --- | --- |
| Starship | Powerlevel10k | P10k đã ngừng phát triển tính năng; Starship còn được duy trì, cấu hình bằng một file TOML. Thời gian mở shell đo được tương đương (~0.4s). |
| Clipboard Indicator | Pano | Pano nặng hơn, cần thêm thư viện và hay vỡ khi GNOME lên bản. Recipe không cài extension clipboard; dùng bản đang có. |
| Docker | Podman | Hệ sinh thái (compose, lazydocker, VS Code) đầy đủ hơn. |
| TLP | auto-cpufreq | Có trong kho Ubuntu, không cần script cài ngoài. Hai công cụ xung đột nhau, chỉ dùng một. |

## Sau khi cài

- Alias: `ls`/`ll`/`la`/`lt` (eza), `bat`, `fd`; `z <thư mục>` và `zi` (zoxide).
  Ctrl+T tìm file có xem trước, Ctrl+R tìm lịch sử lệnh (fzf). `cat` giữ nguyên.
- Đổi giao diện prompt: `starship preset --list`, rồi ví dụ
  `starship preset catppuccin-powerline -o ~/.config/starship.toml`.
  `starship explain` cho biết từng phần trên prompt là module nào.
  Tài liệu: <https://starship.rs/config/>.
- tmux: `prefix + I` cài plugin mới, `prefix + Ctrl-s` / `prefix + Ctrl-r` lưu / khôi phục tay.

## Hoàn tác

```bash
cp ~/.zshrc.bak.<thời-gian> ~/.zshrc               # về lại P10k
cp ~/.tmux.conf.bak.<thời-gian> ~/.tmux.conf
sudo apt remove tlp tlp-rdw && sudo apt install power-profiles-daemon
sudo apt remove zram-tools preload
gext uninstall tilingshell@ferrarodomenico.com gsconnect@andyholmes.github.io
gsettings reset org.gnome.desktop.peripherals.keyboard repeat-interval
gsettings reset org.gnome.desktop.peripherals.keyboard delay
rm ~/.local/bin/{mise,lazydocker,starship}
```

## Sự cố đã gặp

`apt update` báo `NO_PUBKEY 5AC01A19A09FA9A6` cho repo Warp: Warp đã xoay khoá
ký. Tải lại khoá, **kiểm fingerprint có chứa `5AC01A19A09FA9A6`** rồi mới thay:

```bash
curl -fsSL https://releases.warp.dev/linux/keys/warp.asc -o /tmp/warp.asc
gpg --show-keys --with-colons /tmp/warp.asc | grep -i 5AC01A19A09FA9A6
gpg --dearmor < /tmp/warp.asc | sudo tee /etc/apt/trusted.gpg.d/warpdotdev.gpg >/dev/null
```

Đường dẫn khoá phải khớp `Signed-By` trong `/etc/apt/sources.list.d/warpdotdev.sources`.

## Nâng phiên bản

Đổi `*_VER`, `*_URL`, `*_SHA` ở đầu `install.sh`. Lấy SHA-256 từ file checksum
của chính release đó (`SHASUMS256.txt` của mise, `checksums.txt` của
lazydocker, `*.sha256` của Starship), không tự tính từ file vừa tải.
