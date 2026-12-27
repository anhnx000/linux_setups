# code-server trên loopback

Recipe dùng image chính thức `codercom/code-server:4.144.0`, bản phát hành đã
[đối chiếu ngày 2026-11-05](https://github.com/coder/code-server/releases/tag/v4.144.0).
Đây là bản cập nhật từ `4.133.0`; chưa build hay chạy thử container.

## Chạy

Cần Docker và user hiện tại có UID/GID `1000:1000`
(kiểm tra bằng `id`). Image dùng UID cố định, bỏ bước `fixuid`/`sudo` của
entrypoint upstream để áp dụng `no-new-privileges` và bỏ mọi Linux capability.
Máy có UID khác cần điều chỉnh image và quyền thư mục trước khi chạy.

```bash
# Từ thư mục recipe; các thư mục này chỉ chứa dữ liệu cục bộ, không commit.
install -d -m700 config local workspace
docker compose config --quiet
docker compose up -d --build
```

Mở `http://127.0.0.1:8080`. Mật khẩu ngẫu nhiên nằm trong
`config/code-server/config.yaml`; giữ file này riêng tư và giữ `auth: password`.
Nếu tái sử dụng cấu hình cũ, kiểm tra nó trước khi khởi động. Dừng bằng
`docker compose down`; thư mục dữ liệu vẫn còn.

## Quyền truy cập

Container chỉ mount `workspace/` làm thư mục làm việc, cùng config và state
riêng của editor. Chỉ đưa những file cần dùng vào workspace đó.
Không mount thư mục home, SSH keys, cookie trình duyệt hoặc Docker socket.
Quyền điều khiển Docker daemon có thể cho phép sửa toàn bộ host, như
[tài liệu Docker](https://docs.docker.com/engine/security/) giải thích.

Bản này giữ zsh có sẵn trong image; các bootstrap script oh-my-zsh, theme và
Miniconda tải từ nhánh `master`/`latest` đã được bỏ. Nếu cần môi trường khác,
bổ sung vào Dockerfile bằng nguồn và phiên bản đã kiểm tra.
`.dockerignore` loại dữ liệu và mật khẩu cục bộ khỏi build context.

Port chỉ publish lên loopback của host. Không đổi sang `0.0.0.0` hoặc tạo public
tunnel. Dùng SSH nếu cần truy cập từ xa.
Xem [hướng dẫn bảo mật upstream](https://coder.com/docs/code-server/guide).
