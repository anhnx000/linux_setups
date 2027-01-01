# Con trỏ chuột thứ hai trên cùng màn hình

Cho script hoặc agent một con trỏ riêng, không giành chuột thật. Dùng MPX có
sẵn trong X11, không cần màn hình ảo, nên ứng dụng đang mở và đăng nhập giữ nguyên.

Đã thử trên Ubuntu 24.04 / GNOME 46, phiên X11: bấm vào cửa sổ Tk và Edge, chuột
thật và cửa sổ đang dùng không đổi.

## Cài

Không cần `sudo`. Ubuntu Desktop thường có sẵn `xinput`, `libxi6`, `libxtst6`.

```bash
install -Dm755 desktop/claude-mouse/claude-mouse ~/.local/bin/claude-mouse
```

## Dùng

```bash
claude-mouse up            # hiện con trỏ thứ hai
claude-mouse move 800 400  # toạ độ pixel của màn hình
claude-mouse click         # 1 trái (mặc định), 2 giữa, 3 phải
claude-mouse scroll 3      # số âm là cuộn lên
claude-mouse status
claude-mouse down          # gỡ
```

Con trỏ mất khi đăng xuất, lần sau chạy lại `up`.

## Giới hạn

- Chỉ chạy trên X11. Wayland thì chọn "Ubuntu on Xorg" ở màn hình đăng nhập.
- Không có lệnh gõ phím. IBus (thử với Bamboo) dùng chung bộ đệm cho mọi bàn
  phím, gõ cùng lúc là chữ hai bên trộn vào nhau.
- Vài ứng dụng cũ không hiểu hai con trỏ, có thể phản ứng lạ khi cả hai cùng bấm.
