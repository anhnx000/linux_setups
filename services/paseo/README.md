# Paseo trên máy Linux

[Paseo](https://github.com/getpaseo/paseo) điều phối coding agent chạy dưới user
cục bộ. Trước khi dùng, xem kỹ provider, kết nối
và loại dữ liệu sẽ gửi đi. Agent và terminal có thể đọc file mà user đọc được;
không đưa credentials hay dữ liệu riêng tư vào repo công khai.

## Cài phiên bản đã review

Recipe cũ ghi `0.5.0` và CLI flags từ bản đó. Các lệnh dưới đã đối chiếu với
[tài liệu hiện tại](https://github.com/getpaseo/paseo/blob/main/public-docs/index.md)
ngày 2026-11-05; chưa cài hoặc khởi động daemon trong lần rà soát này.

```bash
# Chỉ đọc metadata; chọn bản tương thích.
npm view @getpaseo/cli version engines dist.integrity --json
# Thay placeholder bằng bản đã chọn trước khi chạy:
npm install -g '@getpaseo/cli@<reviewed-version>'
paseo --version
paseo daemon --help
```

Không giả định `--allow-scripts` là yêu cầu chung của npm. Review dependency và
install script theo phiên bản npm, Node và Paseo đang dùng. Tránh cài bằng sudo.

## Cấu hình cục bộ

Dùng CLI mới thay cho unit `paseo start --foreground --web-ui` của bản cũ:

```bash
paseo daemon config set daemon.listen 127.0.0.1:6767
paseo daemon config set daemon.relay.enabled false
paseo daemon config set features.webUi.enabled true
paseo daemon set-password
# Đặt mật khẩu ngẫu nhiên riêng, không đưa vào argv, URL hoặc shell history.
paseo daemon start
paseo daemon status
# Khi xong:
paseo daemon stop
```

Mở `http://127.0.0.1:6767`. Xem
[cấu hình upstream](https://github.com/getpaseo/paseo/blob/main/public-docs/configuration.md)
và [CLI](https://github.com/getpaseo/paseo/blob/main/public-docs/cli.md) theo đúng
bản đã chọn. Daemon đang chạy cần restart sau khi đổi listen/auth/web UI.
Các lệnh chỉnh config có thể reload daemon cũ: kiểm tra trạng thái trước khi dùng.

Không tự bật relay, tự cài systemd service hoặc tạo public tunnel.
Giữ các permission mode có bước duyệt tool; không đặt full access/bypass làm mặc định.

Xem [đánh giá phạm vi truy cập](security-exposure.md) trước khi cho thiết bị khác
kết nối. Chưa kiểm tra service, port, mật khẩu hoặc trạng thái host thực tế.
