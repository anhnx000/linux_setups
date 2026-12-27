# Claude Desktop chính thức trên Ubuntu/Debian

Anthropic hiện cung cấp Linux beta cho Ubuntu 22.04+ và Debian 12+, kiến trúc
amd64/arm64. Recipe đã chuyển từ kho repackaging sang kho APT chính thức theo
[hướng dẫn Anthropic](https://support.claude.com/en/articles/10065433-install-claude-desktop),
đối chiếu ngày 2026-11-05. Installer mới được kiểm tra tĩnh.

## Cài đặt

Script cần `curl`, `gpg`,
`sudo` và APT có sẵn; nó kiểm tra OS/kiến trúc, tải khóa qua HTTPS và đối chiếu
fingerprint trước khi ghi cấu hình hệ thống:

```bash
cd /path/to/linux_setups/claude-debian
less install-claude-desktop.sh
bash install-claude-desktop.sh
```

Fingerprint đã kiểm: `31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE`.
Nếu upstream đổi khóa, script dừng; kiểm lại nguồn chính thức trước khi cập nhật
fingerprint. Không bỏ qua kiểm tra để cài cho xong.

Script thêm keyring `/usr/share/keyrings/claude-desktop-archive-keyring.asc` và
`/etc/apt/sources.list.d/claude-desktop.list`, rồi cài `claude-desktop` qua APT.
Bản mới đến qua cập nhật gói của hệ thống; không khóa vào một bản app cũ.

## Máy đã cài bản không chính thức

Script dừng nếu file nguồn APT hiện có khác nội dung nó sẽ ghi. Rà các nguồn
Claude trong `/etc/apt/sources.list` và `/etc/apt/sources.list.d/`, phiên bản gói
`apt-cache policy claude-desktop`, rồi chọn cách chuyển và giữ bản sao
config trước khi sửa. Không thêm đồng thời hai kho cung cấp cùng tên gói.

Repo [aaddrick/claude-desktop-debian](https://github.com/aaddrick/claude-desktop-debian)
vẫn là lựa chọn bên thứ ba, nhưng đã đổi cách đóng gói và tên gói. Các chỉ dẫn
cũ về repackage Windows, kho `aaddrick.github.io`, `--doctor` và backend Cowork
không áp dụng nguyên trạng cho app chính thức.

Không tắt AppArmor, sandbox Electron hay keyring để ép app
chạy. KVM/Cowork và kết nối MCP là các quyền riêng, cần xem xét
trước khi bật.
