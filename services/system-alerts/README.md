# system-alerts

Báo lên điện thoại (và popup desktop) khi máy sắp quá tải, khi mất mạng rồi có
mạng lại, hoặc khi một script cần báo gấp. Hai lệnh, không cần `sudo`:

- `notify-push`: gửi một tin tới desktop (`notify-send`), ntfy và/hoặc Telegram.
  Script nào cũng gọi được, ví dụ báo backup lỗi.
- `resource-watch`: systemd user timer chạy mỗi phút, đo CPU, RAM, GPU NVIDIA và
  VRAM. Vượt ngưỡng (mặc định 90%) 3 lần liền thì báo, kèm 3 tiến trình tốn nhất.
  Cùng một chỉ số không báo lại trong 30 phút; hết quá tải thì báo nhẹ một tin.
  Cùng timer đó kiểm tra mạng (xem [Mất mạng](#mất-mạng)).

Máy không có GPU NVIDIA thì bỏ qua phần GPU.

Đã kiểm trên Ubuntu 24.04.5, bash 5.2.21, GPU NVIDIA: chạy hai lệnh với một
server HTTP giả trên localhost (ntfy và Telegram), chạy installer trong HOME giả
với `systemctl` giả, cài thật với kênh desktop, và gửi thật qua ntfy.sh (đọc lại
tin bằng `https://ntfy.sh/<topic>/json?poll=1`). Telegram mới thử với server giả.
Cấu hình xong hãy chạy `install.sh --test`.

## Cài

```bash
bash services/system-alerts/install.sh
```

Installer chép hai lệnh vào `~/.local/bin`, unit vào `~/.config/systemd/user`,
tạo `~/.config/system-alerts/config` (quyền 600) nếu chưa có, rồi bật timer.
Cần `curl`, `python3`, `libnotify-bin`.

## Chọn kênh lên điện thoại

Sửa `~/.config/system-alerts/config`, điền một hoặc cả hai kênh:

| Kênh | Cấu hình | Lưu ý |
| --- | --- | --- |
| ntfy | `NTFY_TOPIC`, tuỳ chọn `NTFY_URL`, `NTFY_TOKEN` | Cài app ntfy, subscribe đúng topic. Trên ntfy.sh ai biết topic cũng đọc được: dùng tên dài ngẫu nhiên (`openssl rand -hex 16`) hoặc server tự host có token. |
| Telegram | `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` | Tạo bot qua @BotFather, nhắn bot một tin, lấy `chat.id` từ `getUpdates`. |

Thử kênh:

```bash
bash services/system-alerts/install.sh --test
```

Tin báo quá tải ghi tên máy (`hostname -s`). Không muốn tên máy đi ra ngoài thì
đặt `HOST_LABEL` trong config.

Token được đưa cho `curl` qua stdin (`-K -`) nên không hiện trong `ps`. File
config chỉ được đọc theo dòng `KEY=VALUE`, không bị `source`.

## Báo từ script khác

```bash
notify-push -u critical -t warning "Backup lỗi" "Ổ đích đã đầy, $(date +%H:%M)"
```

`-u critical` cho ntfy priority 5 (kêu cả khi điện thoại ở chế độ im lặng nếu
app cho phép) và Telegram có chuông; `-u low` gửi im lặng. Mã thoát: `0` có ít
nhất một kênh điện thoại nhận, `1` mọi kênh đã cấu hình đều lỗi (thử lại được),
`3` chưa cấu hình kênh điện thoại nên chỉ có popup desktop. Script cần chắc người
dùng thấy tin khi vắng máy thì coi `3` là chưa gửi được.

Script đã tự bật popup desktop thì thêm `-n` để chỉ đẩy lên điện thoại, tránh
hai popup cho một tin. Ví dụ hook nhận tin ở `$1`:

```bash
#!/usr/bin/env bash
# Ẩn tên miền trong tin lỗi trước khi gửi qua server ntfy công cộng
msg=$(printf '%s' "${1:-}" | sed -E 's/[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}/[host]/g')
exec "$HOME/.local/bin/notify-push" -n -u critical -t warning "Script lỗi" "$msg"
```

## Báo khi Claude Code chờ lúc vắng máy

`examples/claude-notify.sh` là hook `Notification`/`Stop` cho Claude Code trên
GNOME. Đang ngồi máy thì hiện popup desktop như thường. Vắng máy (khoá màn hình,
hoặc không đụng phím chuột 5 phút, đổi bằng `CLAUDE_NOTIFY_AWAY_MS`) thì chỉ khi
Claude cần trả lời hay duyệt quyền mới đẩy lên điện thoại qua `notify-push -n`;
báo "xong việc" lúc vắng máy thì bỏ cho đỡ ồn. Tin gửi đi chỉ mang tên thư mục
project, tên miền trong tin bị thay bằng `[host]`. Cần `jq` và `gdbus`. Claude chạy
qua SSH thì hook không biết người dùng ở đâu nên im lặng; đặt `CLAUDE_NOTIFY_SSH=phone`
để khi đó luôn đẩy lên điện thoại.

```bash
install -Dm755 examples/claude-notify.sh ~/.claude/hooks/notify.sh
```

Rồi thêm vào `~/.claude/settings.json`:

```json
{ "hooks": {
  "Notification": [ { "hooks": [ { "type": "command", "command": "~/.claude/hooks/notify.sh input", "timeout": 10, "async": true } ] } ],
  "Stop":         [ { "hooks": [ { "type": "command", "command": "~/.claude/hooks/notify.sh stop",  "timeout": 10, "async": true } ] } ]
} }
```

## Ngưỡng

Trong cùng file config: `CPU_LIMIT`, `RAM_LIMIT`, `GPU_LIMIT`, `GPU_MEM_LIMIT`
(phần trăm, `0` để tắt từng mục), `CONSECUTIVE`, `COOLDOWN_MIN`, `SAMPLE_SEC`,
`RECOVERY_NOTICE`. Xem [config.example](config.example).

- CPU tính từ `/proc/stat` trong `SAMPLE_SEC` giây, iowait tính là rảnh.
- RAM = `1 - MemAvailable / MemTotal`, nên page cache không bị tính là đầy.
- GPU lấy giá trị lớn nhất giữa các card. Khi dGPU laptop đang ngủ (runtime PM
  `suspended`) thì không gọi `nvidia-smi`, để không đánh thức card mỗi phút.

Xem số đo hiện tại và log:

```bash
VERBOSE=1 resource-watch
journalctl --user -u resource-watch.service -n 20
```

## Mất mạng

Lúc mất mạng thì không gì tới được điện thoại. `resource-watch` ghi lại mỗi lần
mất mạng (hai lần chạy liền, khoảng 1 phút, không gọi được `NET_CHECK_URL`) rồi báo
theo `NET_REPORT`:

- `digest` (mặc định): mỗi ngày một tin lúc `NET_DIGEST_AT` (mặc định 08:45), liệt
  kê các lần mất mạng trong 24 giờ trước đó (08:45 hôm qua đến 08:45 hôm nay), mỗi
  lần mất từ mấy giờ đến mấy giờ, bao lâu.
  Không mất lần nào thì vẫn gửi một tin báo không mất lần nào (chỉ tính lúc máy
  bật). Máy tắt hoặc mất mạng lúc 08:45 thì gửi ở lần chạy đầu tiên có mạng sau đó. Tin gửi im lặng (`-u low`), không có popup desktop.
- `instant`: popup desktop lúc mất mạng, có mạng lại thì đẩy lên điện thoại ngay.

Tin do script ghép từ `net.log`, không cần dịch vụ nào khác. Gửi lỗi thì tin chờ
trong `net.pending`, lần chạy sau gửi lại.

Mặc định kiểm tra chính server ntfy (mất mạng hay ntfy sập đều là "không báo được").
Mỗi lần mất mạng nằm trong `~/.local/state/system-alerts/net.log` (`start end`, epoch):

```bash
awk '{printf "%s → %s  %d phút\n", strftime("%F %H:%M",$1), strftime("%H:%M",$2), ($2-$1)/60}' \
  ~/.local/state/system-alerts/net.log
```

Muốn điện thoại kêu ngay lúc máy rớt mạng thì cần một bên ngoài máy theo dõi, ví dụ
dịch vụ "dead man's switch" (máy ping mỗi phút, ngừng ping thì dịch vụ báo). Phần
này chưa có ở đây. Tắt hẳn bằng `NET_WATCH=0`.

## Gỡ

```bash
bash services/system-alerts/install.sh --uninstall
```

Config (có token) được giữ lại; xoá tay `~/.config/system-alerts` nếu không dùng nữa.
