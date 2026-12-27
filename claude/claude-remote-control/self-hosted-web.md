# Claude Code TUI qua trình duyệt

Không dùng lại mẫu ttyd cũ của thư mục này: mẫu đó mở terminal writable trên
loopback mà không xác thực. Loopback vẫn tiếp cận được từ tiến trình cùng máy,
và một route tunnel cấu hình nhầm có thể đưa shell ra ngoài.

Dùng [recipe host-terminal](../../services/host-terminal/README.md) để có mật khẩu bắt buộc,
kiểm tra Origin của WebSocket và bind cố định `127.0.0.1`. Sau khi đăng nhập
terminal, chuyển tới thư mục cần làm việc rồi chạy `claude` với permission mode
mặc định. Không bật `bypassPermissions`.

Recipe host-terminal nói rõ giới hạn của basic auth và việc ttyd nhận credential
qua argv. Nếu không chấp nhận cách đó, dùng SSH.
Không tải binary ttyd vào `/tmp` rồi chạy mà chưa xác minh nguồn và checksum;
ưu tiên gói của bản phân phối. Xem [upstream ttyd](https://github.com/tsl0922/ttyd)
và [các tùy chọn](https://github.com/tsl0922/ttyd/blob/main/man/ttyd.man.md).

Truy cập điện thoại qua Internet cần lớp xác thực và mã hoá riêng. Không đổi
bind thành `0.0.0.0` hoặc tạo public tunnel.
[Remote Control chính thức](README.md) là một lựa chọn khác; dữ liệu hội thoại vẫn đi qua Anthropic.

Port 2350 từng được dùng trong bản mẫu cũ, không phải một dịch vụ đã được kiểm
tra đang chạy. Lần rà soát 2026-11-05 chỉ sửa tài liệu, không bật/tắt dịch vụ host.
