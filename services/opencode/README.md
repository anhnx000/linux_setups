# OpenCode web cục bộ có xác thực

`start-web.sh` chạy OpenCode ở `127.0.0.1:2351` với basic auth ngẫu nhiên, và
proxy đăng nhập ở loopback port `2349`. Cấu hình project dùng `permission: ask`.
Không tự mở trình duyệt, khởi động cùng hệ thống hoặc publish ra LAN/Internet.

Đây là recipe cho CLI/config OpenCode 1, chưa xác nhận với OpenCode 2. Trước khi
nâng phiên bản, đối chiếu [web](https://opencode.ai/docs/web/),
[permissions](https://opencode.ai/docs/permissions/) và
[config](https://opencode.ai/docs/config/) theo đúng bản đang dùng.
Ngày rà soát: 2026-11-05. Mới kiểm tra tĩnh, chưa chạy server.

## Chuẩn bị và chạy

Cần Node.js được hỗ trợ, `opencode`, `curl`, `ss`, `flock` và `base64` trên PATH.
Đọc script và project config trước khi bật. Tạo mật khẩu riêng ít nhất 16 ký tự
bằng đoạn Bash sau; secret không xuất hiện trong argv hoặc history:

```bash
cd /path/to/linux_setups/opencode
read -r -s -p 'Password: ' login_password; printf '\n'
printf '%s' "$login_password" | node auth.mjs set-password '<user>'
unset login_password
bash start-web.sh
```

Mở `http://localhost:2349`. Nếu muốn mở phiên đã có, đặt
`OPENCODE_SESSION_ID=ses_<session-id>` khi khởi động. Không commit URL phiên,
export hội thoại hoặc dữ liệu global DB. Đổi cổng bằng `OPENCODE_PORT` và
`OPENCODE_UPSTREAM_PORT`; chúng phải khác nhau. `OPENCODE_BRAND` đổi nhãn giao diện.

```bash
bash start-web.sh stop
```

Script từ chối port đang bận, không dùng `fuser -k`. Khi dừng, PID phải khớp cả
thời điểm khởi tạo trong `/proc`; PID file của bản script cũ thiếu thông tin
được bỏ qua, cần tự kiểm tra tiến trình cũ trước khi dừng nó.

## Xác thực và giới hạn

Credentials, log, PID và secret upstream nằm trong `.run/` (thư mục `0700`,
file mới `0600`, được gitignore). Auth store chứa scrypt hash và khóa HMAC, không
lưu plaintext password. Đổi mật khẩu bằng lệnh stdin ở trên sẽ xoay khóa ký,
thu hồi session cũ trong proxy đang chạy. Giữ cả auth store và secret upstream riêng tư.

Proxy kiểm tra Host/Origin cho HTTP và WebSocket, cookie HttpOnly/SameSite=Strict,
giới hạn thử đăng nhập và chỉ cho redirect về đường dẫn cùng origin. Cả hai port
chỉ dùng loopback; cookie không có Secure vì recipe dùng HTTP cục bộ. Không cấu
hình public tunnel hoặc reverse proxy Internet cho recipe này.

Loopback không cô lập các tiến trình cùng máy. OpenCode vẫn có quyền của user
và có thể gửi nội dung workspace tới provider. Mật khẩu và `permission: ask`
không thay thế sandbox.

## Kiểm tra không bật server

```bash
bash -n start-web.sh
node --check auth.mjs
node --check brand-proxy.mjs
node --test security.test.mjs
```

Các regression test chỉ dùng hàm thuần và file tạm, không mở port hoặc gọi provider.
