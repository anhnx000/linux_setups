# Ẩn tên người dùng trên lock screen GNOME

Extension nhỏ cho Ubuntu 24.04 / GNOME Shell 46, ẩn dòng tên dưới avatar khi
khoá máy. Avatar và ô mật khẩu giữ nguyên.

## Cài

```bash
bash desktop/gnome-hide-lockscreen-name/install.sh
```

Nạp lại GNOME Shell (X11: `Alt+F2`, gõ `r`; Wayland: đăng xuất rồi vào lại), sau đó:

```bash
gnome-extensions enable hide-lockscreen-name@local
```

Khi đang mở khoá, `gnome-extensions info` báo `INACTIVE` là đúng: extension chỉ
chạy ở chế độ `unlock-dialog`.

## Vì sao cần extension

- GNOME không có tuỳ chọn tắt dòng tên này.
- Sửa CSS của theme không có tác dụng: User Themes bị tắt khi khoá máy.

## Giới hạn

- Không ẩn avatar.
- Không ảnh hưởng màn hình đăng nhập GDM sau khi khởi động.
- Dùng API nội bộ của GNOME Shell (`AuthPrompt.setUser`, `_userWell`), chỉ khai
  báo cho bản 46. Kiểm tra lại trước khi thêm phiên bản khác.

## Gỡ

```bash
gnome-extensions disable hide-lockscreen-name@local
rm -r ~/.local/share/gnome-shell/extensions/hide-lockscreen-name@local
```
