# Phạm vi bảo mật khi dùng Paseo

Đây là hướng dẫn cho recipe, không phải kết quả pentest. Các mô tả
trước đây về mật khẩu đang dùng, cổng đang mở, tunnel đã cấu hình và mức an toàn
của máy đã được bỏ vì repo không đủ bằng chứng để xác nhận chúng.

## Quyền mà client nhận được

Client có thể điều khiển coding agent và terminal với quyền của user chạy daemon.
Giới hạn thực tế phụ thuộc provider, permission mode, sandbox và workspace.
Chiếm được phiên có thể gây đọc/sửa file hoặc thực thi lệnh. Mật khẩu không
biến quyền shell đó thành một ứng dụng chỉ đọc.

Loopback giảm khả năng kết nối từ mạng, nhưng tiến trình cùng máy vẫn tiếp cận
được daemon. Host allowlist, Origin/CORS, xác thực và mã hóa giải quyết các phần
khác nhau; không xem một cấu hình là bảo đảm tuyệt đối. Các giới hạn kết nối
được mô tả trong [security upstream](https://github.com/getpaseo/paseo/blob/main/public-docs/security.md).

## Giới hạn quyền

- Giữ quyền duyệt tool; chỉ dùng provider bạn tin.
- Giữ bind loopback, mật khẩu mạnh, relay tắt nếu không cần. Không mở
  tunnel hoặc route Internet công khai.
- Giới hạn thư mục làm việc. Không mount Docker socket hoặc chia sẻ home,
  keyring, cookie trình duyệt, SSH keys và phiên đăng nhập của ứng dụng khác.
- Xem file, issue, trang web và tin nhắn mà agent đọc là nội dung không tin cậy.
  Prompt không thay thế kiểm soát quyền ở tool, sandbox hay hệ điều hành.
- Log, pairing URL/QR, token và `~/.paseo/` có thể chứa thông tin nhạy cảm.
  Không commit chúng; không dán toàn bộ log vào issue công khai.

Nếu cần kết nối từ thiết bị khác, chọn giải pháp có khả năng thu hồi phiên.
Không tắt firewall để công cụ chạy được.

## Kiểm tra trước khi dùng từ xa

Trên một môi trường thử, xác minh API và WebSocket không có/sai
credential bị từ chối, hostname và Origin lạ bị chặn, mật khẩu thay đổi thu hồi
được phiên theo thiết kế, và không có route tới dịch vụ shell khác.
Tài liệu này không khẳng định các phép kiểm đó đã được chạy trên máy hiện tại.

Nguồn: [kết nối upstream](https://github.com/getpaseo/paseo/blob/main/public-docs/connectivity.md)
và [chính sách bảo mật dự án](https://github.com/getpaseo/paseo/blob/main/SECURITY.md).
