# Linux / Ubuntu setups

Các recipe độc lập cho Ubuntu/Linux: installer, dotfile và ghi chú. Đọc README
trong từng thư mục trước khi dùng; không có lệnh "cài tất cả". Recipe cũ được
giữ để tái hiện môi trường cũ, không mặc định tương thích Ubuntu hiện tại.

## Trước khi dùng

Đọc lệnh trước khi chạy. Không tắt sandbox, kiểm tra TLS hay logging để làm theo
một recipe. Xem [phạm vi bảo mật](SECURITY.md).

Nhiều recipe chỉ được kiểm tra tĩnh, chưa chạy trên mọi phần cứng và phiên bản.
Mốc đã thử ghi trong README của từng thư mục.

## Chọn recipe

| Thư mục | Recipe | Lưu ý |
| --- | --- | --- |
| `desktop/` | `gnome-catppuccin-dark`, `macos-tahoe-ubuntu`, `GNOME_Terminal_Theme`, `GUI_ubuntu`, `open-in-warp-setup`, `ibusBamboo_Install`, `screenshot_ubuntu_setting`, `gnome-hide-lockscreen-name`, `claude-mouse` | Giao diện GNOME và tích hợp desktop. Sao lưu cấu hình trước khi áp dụng. `macos-tahoe-ubuntu` và `gnome-catppuccin-dark` cho Ubuntu 24.04 / GNOME 46; recipe Gruvbox cũ nằm ở `desktop/GUI_ubuntu/gruvbox-legacy`. Open in Warp có mốc thử nghiệm Ubuntu 24.04 / Nautilus 46.4. |
| `shell/` | `zsh` (Zsh, Oh My Zsh), `tmux` | Prompt Starship và plugin tmux nằm ở `dev/ubuntu-dev-experience` (Ubuntu) và `dev/macos-dev-experience` (macOS). |
| `dev/` | `ubuntu-dev-experience`, `macos-dev-experience`, `VSCode`, `python` (Anaconda, pdb++) | `ubuntu-dev-experience`: Ubuntu 24.04 / GNOME 46, CLI hiện đại, Starship, zram, tmux plugins, tiling; chọn nhóm bằng cờ, `--power` (TLP) gỡ power-profiles-daemon. `macos-dev-experience` là bản macOS (Homebrew, không cần `sudo`). Dùng môi trường dự án; tránh thay Python hệ thống. |
| `services/` | `opencode`, `code-server`, `host-terminal`, `paseo`, `portainer`, `deepseek-harness-web`, `system-alerts` | Dịch vụ web tự host; `system-alerts` báo CPU/RAM/GPU quá 90% lên điện thoại (ntfy, Telegram). Xem xác thực, địa chỉ bind, quyền dữ liệu và điều kiện sử dụng trước khi bật. |
| `claude/` | `claude-debian`, `claude-human-voice`, `claude-remote-control`, `claude-viral-setup` | Không đưa dữ liệu riêng tư vào dịch vụ bạn chưa tin. `claude-viral-setup` cài plugin/skill nổi tiếng theo nhóm, kèm đánh giá xịn hay hype. |
| Gốc repo | `NVIDIA_Driver_Install`, `Download_Google_Drive_File`, `clean_code.md` | NVIDIA ghim driver 510 (legacy), có cảnh báo riêng; không tự nâng phiên bản. Chỉ tải file công khai; checklist clean code là tài liệu tham khảo. |

Phần lớn shell script dùng `bash path/to/script.sh`. Chỉ dùng `./script.sh`
khi file có quyền thực thi và README tương ứng chỉ dẫn như vậy. Không dùng
`sudo` cho toàn script chỉ vì một bước bên trong cần quyền quản trị.

## Quét secret trước khi commit

[Gitleaks 8.30.1](https://github.com/gitleaks/gitleaks/releases/tag/v8.30.1)
là bản release được đối chiếu trong đợt rà soát này.
Ví dụ sau dành cho **Linux x86_64**; các kiến trúc khác
phải dùng đúng asset và checksum của release. Đọc lệnh trước khi chạy:

```bash
(
  set -euo pipefail
  tools_tmp=$(mktemp -d)
  trap 'rm -rf -- "$tools_tmp"' EXIT
  cd "$tools_tmp"
  curl --fail --show-error --location --proto '=https' --tlsv1.2 \
    --output gitleaks.tar.gz \
    https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz
  printf '%s  %s\n' \
    551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb \
    gitleaks.tar.gz | sha256sum --check --strict
  tar -xzf gitleaks.tar.gz gitleaks
  mkdir -p "$HOME/.local/bin"
  install -m 0755 gitleaks "$HOME/.local/bin/gitleaks"
)
# Bảo đảm ~/.local/bin có trong PATH, sau đó kiểm tra:
gitleaks version

# Chạy trong repo, mỗi máy một lần. Kiểm tra hook có sẵn trước khi thay hooksPath.
git config --get core.hooksPath
git config --local core.hooksPath .githooks

# Quét lịch sử và nội dung staged; luôn che giá trị trong output.
gitleaks git --redact --no-banner .
gitleaks git --pre-commit --staged --redact --no-banner .
```

Hook chặn commit nếu thiếu gitleaks hoặc scanner thất bại. Hook cục bộ không tự
bật sau khi clone; không thay thế kiểm tra nội dung thủ công. Gitleaks không
phát hiện mọi dữ liệu riêng tư, địa chỉ máy hay tên dự án.
Không ghi thông tin thật vào repo: dùng `/path/to/folder`, `<user>`,
`example.com` và địa chỉ IP mẫu dành cho tài liệu.

## Kiểm tra thay đổi

Không chạy installer để thử. Với shell, dùng `bash -n path/to/changed-script.sh`
và [ShellCheck](https://github.com/koalaman/shellcheck) nếu có. Với Python, parse
bằng `ast.parse` để tránh import GUI hay tạo bytecode. Với Node, dùng
`node --check path/to/file.mjs`. Kiểm tra bảo mật riêng của OpenCode chạy bằng
`node --test services/opencode/security.test.mjs`, chỉ dùng helper và fixture tạm.
Cuối cùng chạy `git diff --check` và quét secret trên nội dung chuẩn bị commit.
Không có build hay test suite chung cho các recipe.
