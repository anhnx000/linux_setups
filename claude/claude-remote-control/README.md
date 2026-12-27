# Claude Code Remote Control

Remote Control nối phiên Claude Code trên máy với web/mobile qua Anthropic.
Lệnh và file vẫn được xử lý ở máy này, nhưng transcript và hoạt động tool được
đồng bộ qua máy chủ Anthropic. Chỉ bật khi bạn chấp nhận
điều đó.
Nguồn: [tài liệu chính thức](https://code.claude.com/docs/en/remote-control),
đối chiếu ngày 2026-11-05.

## Chạy thủ công trước

Đăng nhập, chấp nhận workspace trust và đọc
`CLAUDE.md`, MCP config trong workspace trước khi chạy:

```bash
cd /path/to/project
claude remote-control --permission-mode default
```

`default` giữ bước duyệt tool. Dừng bằng Ctrl+C. Không nên dùng
`bypassPermissions`; deny rules trong prompt hoặc settings không thay thế sandbox. Kiểm tra `claude remote-control --help` theo
phiên bản đã cài trước khi dùng các tùy chọn khác.

## systemd user service tùy chọn

Chỉ tạo service sau khi chạy thủ công thành công.
Mẫu không bật linger hoặc tự khởi động cùng đăng nhập. Nó giả định CLI ở
`~/.local/bin/claude`; dùng `command -v claude` để sửa đường dẫn nếu cần.

Lưu thành `~/.config/systemd/user/claude-rc@.service`:

```ini
[Unit]
Description=Claude Remote Control (%I)
After=network.target

[Service]
Type=simple
WorkingDirectory=%f
Environment=PATH=%h/.local/bin:/usr/local/bin:/usr/bin:/bin
Environment=TERM=xterm-256color
ExecStart=%h/.local/bin/claude remote-control --permission-mode default
UMask=0077
NoNewPrivileges=yes
StandardOutput=null
StandardError=journal
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
```

`%f` giải mã instance thành đường dẫn tuyệt đối khi dùng `systemd-escape --path`.
Không chạy hai server cùng workspace nếu chúng có thể sửa chung file.

```bash
project_dir=/path/to/project
unit="claude-rc@$(systemd-escape --path "$project_dir").service"
systemctl --user daemon-reload
systemctl --user start "$unit"
systemctl --user status "$unit"
# Khi xong:
systemctl --user stop "$unit"
```

Lưu ý: `NoNewPrivileges` chặn nâng quyền qua sudo/setuid nhưng không giới hạn
những file user đã đọc được. Chỉ chia sẻ thư mục cần dùng và giữ
credentials, khóa SSH, log, session export ngoài repo công khai.

## Báo lên điện thoại

Khi phiên đang bật Remote Control, Claude gửi được thông báo lên ứng dụng Claude
trên điện thoại bằng tool `PushNotification`. Cần cho ứng dụng Claude quyền gửi
thông báo. Đóng phiên hoặc tắt máy thì không còn thông báo.

Thêm vào `CLAUDE.md` để Claude chỉ báo việc cần làm ngay:

```markdown
- Máy sắp quá tải hoặc cần tôi quyết gấp: gửi PushNotification lên điện thoại,
  kèm giờ và lý do. Tin thường thì không gửi.
```

## Giới hạn tài nguyên khi chạy agent

Nhiều agent chạy cùng lúc có thể làm máy hết RAM và tắt luôn phiên Claude.
Thêm vào `CLAUDE.md`:

```markdown
- Không bật nhiều agent cùng lúc. Kiểm tra CPU và RAM trước khi bật agent hoặc
  chạy việc nặng; tổng mức dùng không vượt 90%, đang vượt thì không bật thêm.
```

Kiểm tra nhanh trên máy:

```bash
uptime                                          # tải, so với số nhân ở nproc
free -h                                         # RAM còn dùng được, swap
ps -eo pid,rss,pcpu,comm --sort=-rss | head     # tiến trình tốn RAM nhất
```

Nếu cần giao diện TUI trong trình duyệt, xem [recipe ttyd](self-hosted-web.md).
