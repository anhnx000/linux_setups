# Giao diện macOS Tahoe cho Ubuntu (GNOME 46)

Làm Ubuntu trông giống macOS 26 Tahoe ở mức GNOME cho phép: cửa sổ kiểu Mac, nền kính mờ,
góc bo tròn, icon, con trỏ, font và terminal kiểu Mac. Thanh trên cùng, dock và vị trí nút
cửa sổ **giữ nguyên** trừ khi bạn bật tuỳ chọn.

Đã áp dụng trên: Ubuntu 24.04, GNOME Shell 46, Wayland, Intel + NVIDIA. Các bước được
làm tay trên máy đó rồi gom vào `install.sh`; bản thân script chỉ được kiểm tra cú pháp
(`bash -n`), chưa chạy lại từ đầu trên máy sạch.

## Có gì

| Phần | Cài đặt |
| --- | --- |
| Theme cửa sổ (GTK3, GTK4, libadwaita) | [MacTahoe](https://github.com/vinceliuice/MacTahoe-gtk-theme) bản tối, bản blur (trong suốt hơn), giữ bo góc khi phóng to |
| Icon, con trỏ | [MacTahoe icon + cursors](https://github.com/vinceliuice/MacTahoe-icon-theme) |
| Kính mờ | Extension [Blur my Shell](https://extensions.gnome.org/extension/3193/blur-my-shell/): thanh trên cùng, overview, màn hình khoá, nền sau Files và Warp. **Không** làm mờ dock. Thanh trên cùng lấy màu từ hình nền (bỏ lớp phủ đen, sáng 95%, nén vùng sáng cho chữ dễ đọc) và tự đổi theo khi đổi hình nền |
| Hình nền | `wallpaper/sunset-clouds.png` (3840×2160), tác giả repo tạo bằng AI, dùng tự do. Script không tự đặt, xem [Hình nền](#hình-nền) |
| Góc bo tròn | Extension [Rounded Window Corners Reborn](https://extensions.gnome.org/extension/7048/rounded-window-corners-reborn/): mọi cửa sổ, kể cả app không theo theme (Chrome, VS Code), giữ bo góc khi phóng to |
| Font | SF Pro Text / SF Mono nếu bạn đã tự cài, nếu không thì Inter / DejaVu Sans Mono. Khử răng cưa grayscale như macOS. `fontconfig/60-macos-fonts.conf` đổi các tên font Mac mà app và web hay gọi (`-apple-system`, `system-ui`, `Helvetica Neue`, `Menlo`, `Segoe UI`…) sang font trên |
| Warp | Theme `warp/macos_tahoe_dark.yaml` (màu hệ thống của Apple ở chế độ tối), độ đục 88%, không làm tối pane không hoạt động. **Không đổi font** |
| Zed | `zed/settings.json`: font giao diện SF Pro Text, font code SF Mono (chỉ chép khi chưa có file cấu hình) |
| Sao lưu | `install.sh` lưu cấu hình cũ trước khi đổi, `restore.sh` trả lại |

## Font của Apple

Bộ SF Pro / SF Mono / New York **không đi kèm repo này**. Giấy phép của Apple chỉ cho dùng chúng
để làm giao diện cho sản phẩm chạy trên nền tảng Apple. Nếu bạn đã tự cài chúng vào
`~/.local/share/fonts` thì script dùng luôn. Nếu không, script dùng Inter, font mã nguồn mở
có dáng gần SF Pro và đủ dấu tiếng Việt:

```bash
sudo apt install fonts-inter
```

## Cài

```bash
sudo apt install sassc libglib2.0-dev-bin libxml2-utils git   # để build theme
bash install.sh
```

`install.sh` tải mã nguồn MacTahoe vào `~/.local/src` ở commit đã thử và chạy installer gốc
của tác giả với quyền người dùng thường (ghi vào `~/.themes`, `~/.local/share/icons`,
`~/.config/gtk-4.0`). Đọc installer gốc trước khi chạy. Hai extension được tải từ
extensions.gnome.org đúng bản cho GNOME đang chạy.

Tuỳ chọn:

```bash
SHELL_THEME=1 bash install.sh   # thanh trên cùng cũng dùng MacTahoe (cần extension User Themes)
DOCK_BOTTOM=1 bash install.sh   # dock xuống đáy, ở giữa, tự ẩn
MAC_BUTTONS=1 bash install.sh   # nút đóng / thu nhỏ / phóng to bên trái
BLUR_APPS="org.gnome.Nautilus" bash install.sh   # app nào được làm mờ nền (WM class), rỗng = không app nào
PANEL_BRIGHTNESS=0.6 bash install.sh  # độ sáng thanh trên cùng (0-1, mặc định 0.95), giảm khi hình nền sáng
PANEL_WALLPAPER=0 bash install.sh     # không đụng tới màu thanh trên cùng
WARP=0 FONTS=0 EXTENSIONS=0 bash install.sh      # bỏ qua từng phần
```

Sau khi cài: **đăng xuất rồi đăng nhập lại một lần**. Trên Wayland, extension mới cài, con trỏ và
thanh trên cùng chỉ nhận sau lần đăng nhập mới. App đang chạy ngầm như Files (`nautilus`) giữ
giao diện cũ tới khi tắt hẳn: `nautilus -q`.

VS Code đặt font riêng, đổi tay trong `settings.json`:

```json
"editor.fontFamily": "SF Mono, Menlo, monospace",
"terminal.integrated.fontFamily": "SF Mono"
```

## Hình nền

```bash
mkdir -p ~/.local/share/backgrounds
cp wallpaper/sunset-clouds.png ~/.local/share/backgrounds/
uri="file://$HOME/.local/share/backgrounds/sunset-clouds.png"
/usr/bin/gsettings set org.gnome.desktop.background picture-uri "$uri"
/usr/bin/gsettings set org.gnome.desktop.background picture-uri-dark "$uri"
```

## Khôi phục

```bash
bash restore.sh                     # về trạng thái trước lần chạy install.sh đầu tiên
bash restore.sh /path/to/backup-dir # về một bản sao lưu cụ thể
```

Bản sao lưu nằm ở `~/.local/share/macos-tahoe-ubuntu/backup-<ngày giờ>/`. Theme, icon và
extension đã cài vẫn để lại, không dùng nữa thì xoá tay (đường dẫn ghi ở đầu `restore.sh`).

## Chỉnh nhanh

- Mức mờ, độ sáng, thêm app được làm mờ: app **Extensions** → Blur my Shell → ⚙️ → *Applications*.
  WM class của một app xem trong file `.desktop` của nó (`StartupWMClass=`).
- Thanh trên cùng: Blur my Shell → ⚙️ → *Pipelines* → *Panel: wallpaper*, sửa *brightness*. Chữ trên
  thanh luôn màu sáng, hình nền rất sáng (trời trắng, tuyết) thì giảm xuống khoảng 0.5-0.6. Về như cũ:
  `dconf reset /org/gnome/shell/extensions/blur-my-shell/panel/style-panel` và đặt lại
  `panel/pipeline` thành `'pipeline_default'`.
- Bán kính góc bo, viền, đổ bóng: Extensions → Rounded Window Corners Reborn → ⚙️.
- Độ trong suốt Warp: Settings → Appearance → Window Opacity, hoặc `override_opacity` trong
  `~/.config/warp-terminal/settings.toml`.
- Máy chậm hay cửa sổ giật: phần làm mờ nền app tốn GPU nhất, tắt riêng nó:
  `dconf write /org/gnome/shell/extensions/blur-my-shell/applications/blur false`

## Giới hạn

- GNOME không có kính lỏng thật (khúc xạ, làm mờ nền ở cấp hệ thống) như macOS 26. Ở đây chỉ là
  trong suốt + làm mờ phía sau.
- Làm mờ nền app (Blur my Shell) và góc bo (Rounded Window Corners) cùng xử lý một cửa sổ: phần mờ
  có thể lộ góc vuông sau góc bo. Nếu thấy, bỏ app đó khỏi `BLUR_APPS`.
- MacTahoe tự bo góc app GTK; Rounded Window Corners mặc định bỏ qua app libadwaita để không bo
  hai lần.
- Blur my Shell bản 80 (extensions.gnome.org) dùng cùng Multi Monitors Bar: mở khoá màn hình xong
  GNOME đứng hình, phải giữ nút nguồn. Khi khoá, Multi Monitors Bar trả lại style cũ của thanh trên
  cùng, trong đó còn `border-radius` của Blur my Shell; lúc mở khoá Blur my Shell thêm một bản nữa
  rồi tự gọi lại chính nó không dừng. Upstream đã sửa ở
  [#1377](https://github.com/aunetx/blur-my-shell/pull/1377) và
  [#1378](https://github.com/aunetx/blur-my-shell/pull/1378), có trong bản sau 80. Trong lúc chờ:
  tắt Multi Monitors Bar, hoặc trong `components/panel/panel_style.js` của Blur my Shell đổi
  `.replace(actors.radius_style ?? '', '')` thành
  `.replace(/border-radius:\s*\d+px\s+\d+px\s+\d+px\s+\d+px\s*;?/g, '')`, rồi `Alt+F2` → `r` (X11)
  hoặc đăng xuất. Nhận ra lỗi này: `journalctl -b -1` có `gkr-pam: unlocked login keyring`, ngay sau
  là `Power key pressed`, và không có dòng tắt máy nào.
- Ảnh nền nhiều màu làm hiệu ứng kính rõ hơn; có sẵn ảnh nền trong
  `~/.local/src/MacTahoe-gtk-theme/wallpaper`.
- Chụp màn hình kiểu macOS: xem [`screenshot_ubuntu_setting`](../screenshot_ubuntu_setting/).

## Nguồn

- MacTahoe GTK theme và icon theme của vinceliuice (GPL-3.0), commit ghim trong `install.sh`.
- Màu terminal lấy theo màu hệ thống chế độ tối của Apple (Human Interface Guidelines, Color).
