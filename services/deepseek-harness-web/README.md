# DeepSeek Harness Web — localhost:3080, public qua Cloudflare Tunnel

Web UI của [deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)
(repo local: `~/work/deepseek-harness`) chạy dưới **systemd --user**, public ra
Internet qua Cloudflare Tunnel tại https://deepseek-harness.example.com.

## Cài

Trước khi cài, sửa `deepseek-harness.example.com` trong `dsh-web.service` thành
domain tunnel thật của bạn và kiểm tra đường dẫn node (`%h` = `$HOME`).

```bash
install -m644 dsh-web.service ~/.config/systemd/user/dsh-web.service
systemctl --user daemon-reload
systemctl --user enable --now dsh-web.service
```

Mở http://localhost:3080 (máy chính) hoặc https://deepseek-harness.example.com
(qua tunnel).

## Vì sao chạy với cờ như vậy

`ExecStart` gồm 2 điểm quan trọng so với `dsh web` mặc định:

- `--trusted-host deepseek-harness.example.com` — DSH có browser-trust fence
  chặn mọi `/api` request có Host không phải loopback (chống DNS rebinding /
  cross-site). Không thêm authority của tunnel thì **toàn bộ API trả 403** khi
  vào qua tunnel, chỉ load được trang tĩnh.
- `env -u DISPLAY -u WAYLAND_DISPLAY` — directory-picker tự resolve backend lúc
  boot: có display → backend `native` (dialog hệ điều hành, chỉ dùng được khi
  ngồi tại máy); không display → backend `browse` (file tree trong app, dùng
  được từ xa). Native picker cũng bị fence chặn vì `host.pickDirectory` là
  privileged RPC pin loopback (`packages/client/connection/src/index.ts`),
  `--trusted-host` không override được. Chạy không DISPLAY để picker dùng được
  cả local lẫn tunnel.

Đổi node path trong unit nếu nvm nâng version
(`ls ~/.nvm/versions/node/`).

## Quản lý

```bash
systemctl --user status dsh-web.service
systemctl --user restart dsh-web.service
journalctl --user -u dsh-web.service -f
```

## ⚠️ Bảo mật

Tunnel public web này = public một agent harness có shell/bash tool trên máy.
Cloudflare Access (Zero Trust) nên bật trước domain để giới hạn ai vào được;
không thì bất kỳ ai biết URL đều dùng được agent.
