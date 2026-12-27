# Portainer — web UI cho Docker containers & images

[Portainer](https://www.portainer.io/) CE chạy dưới dạng container, cho phép xem và
quản lý containers, images, volumes, networks của Docker daemon trên máy chính qua
giao diện web.

## Cài

Từ thư mục này:

```bash
docker compose up -d
```

Mở http://localhost:9000

Lần đầu vào sẽ tạo tài khoản admin (đặt password) và chọn environment `Docker`.

## Lưu ý

- `portainer_data/` (thư mục dữ liệu) được tạo ngay cạnh file compose này, bị
  `.gitignore` — không commit dữ liệu chứa credential của Portainer.
- Bind `127.0.0.1:9000` chỉ phục vụ máy này. Muốn mở ra LAN / Cloudflare Tunnel,
  đổi bind sang `0.0.0.0:9000:9000` và cân nhắc đặt sau xác thực của tunnel.
- `portainer/portainer-ce:latest` — pin tag (ví dụ `2.21.5`) nếu muốn tái lập
  được phiên bản.
- Image mới hơn có thể yêu cầu cổng HTTPS 9443; nếu cổng 9000 không phản hồi,
  thử mở https://localhost:9443.

## Quản lý

```bash
docker compose logs -f        # xem log
docker compose down           # dừng (không xóa dữ liệu)
docker compose pull           # lấy image mới rồi up lại
```