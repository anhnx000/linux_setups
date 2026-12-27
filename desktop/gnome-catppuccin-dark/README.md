# Giao diện tối Catppuccin cho GNOME (Ubuntu 24.04)

Giao diện tối dịu mắt để ngồi máy lâu: nền xám xanh (không đen tuyền, không ám vàng), chữ sáng rõ,
các vùng cửa sổ tách nhau đủ để nhìn ra ngay.

![Xem trước: app GTK3 bên trái, app GTK4/libadwaita bên phải](images/mocha-preview.png)

Đã test trên: Ubuntu 24.04, GNOME Shell 46, GTK 4.14 / libadwaita 1.5, X11.

Các thay đổi bảo mật ngày 05/11/2026 chỉ được kiểm tra tĩnh. Không chạy các script
bằng `sudo`: chúng thay cấu hình của user đang đăng nhập. Bản sao lưu mới có quyền
riêng tư; `restore.sh` kiểm tra đủ file trước khi reset. Khôi phục trả lại toàn bộ
các nhánh dconf đã lưu, nên có thể ghi đè những chỉnh sửa desktop sau ngày sao lưu.

## Có gì

| Phần | Cài đặt |
| --- | --- |
| Theme cửa sổ (GTK3, GTK4, libadwaita) và thanh trên cùng | [Colloid](https://github.com/vinceliuice/Colloid-gtk-theme) dựng lại với bảng màu Catppuccin **Mocha** (mặc định) hoặc **Frappé**, bản **Black** nền đen xám trung tính, bản **Charcoal** xám đậm trung tính, hay bản **Sonoma** theo màu tối của macOS 14 (2023) |
| Chữ | Sáng hơn bản gốc: chữ chính `#e6e9ef` (Black: `#e8e8e8`, Charcoal: `#e6e6e6`, Sonoma: `#e5e5e5`), chữ phụ 85%, chữ mờ 60% |
| Nút cửa sổ | Ba chấm tròn góc trên bên phải: thu nhỏ (vàng), phóng to (xanh lá), đóng (đỏ). Xem [Nút cửa sổ](#nút-cửa-sổ) |
| Icon | `Yaru-blue-dark` (có sẵn trên Ubuntu) |
| Night Light | Bật 19:00–06:30, **5000K** |
| GNOME Terminal | Profile "Catppuccin Mocha" / "Catppuccin Frappé" / "Neutral Black" / "Charcoal" / "macOS Sonoma", đặt làm mặc định |
| Warp | File theme trong `warp/`, chọn trong Warp |
| Sao lưu | `install.sh` lưu cấu hình cũ trước khi đổi, `restore.sh` trả lại |

## Cài

```bash
sudo apt install sassc git gnome-shell-extensions   # sassc để build, gnome-shell-extensions có User Themes

bash install.sh            # Catppuccin Mocha (tương phản cao hơn)
bash install.sh black      # nền đen xám trung tính, không ánh xanh tím
bash install.sh charcoal   # xám đậm trung tính, sáng hơn black
bash install.sh sonoma     # tông tối của macOS 14 Sonoma (2023)
bash install.sh frappe     # Catppuccin Frappé (dịu hơn, các vùng ít tách nhau)
```

Tuỳ chọn qua biến môi trường:

```bash
NIGHT_LIGHT_TEMP=5500 bash install.sh                    # bớt vàng hơn nữa
NIGHT_LIGHT_FROM=20.0 NIGHT_LIGHT_TO=6.0 bash install.sh # đổi giờ bật / tắt
NIGHT_LIGHT=0 bash install.sh                            # không đụng tới Night Light
BUTTON_LAYOUT= bash install.sh                           # không đụng tới vị trí nút cửa sổ
```

Sau khi cài:

- Mở lại các app GTK4 / libadwaita (Files, Settings…) để nhận màu mới.
- Thanh trên cùng cần extension **User Themes**. Nếu vừa cài `gnome-shell-extensions`, đăng xuất rồi đăng nhập
  lại, sau đó chạy lại `bash install.sh`.
- Warp: Settings → Appearance → Themes → chọn "Catppuccin Mocha" (bản `black`: "Neutral Black", bản `charcoal`: "Charcoal", bản `sonoma`: "macOS Sonoma").
- `build-colloid-theme.sh` chuyển theme cùng tên và các file GTK4 sẵn có vào bản sao
  lưu riêng tư, bền qua reboot trước khi thay thế, kể cả khi chạy builder trực tiếp.
- Chạy `install.sh` để có sao lưu trước khi build. Builder từ chối thư mục `gtk-4.0`
  là symlink và từ chối source Colloid sai commit hoặc có chỉnh sửa chưa được review.

## Khôi phục

```bash
bash restore.sh                     # về trạng thái trước lần chạy install.sh đầu tiên
bash restore.sh /path/to/backup-dir # về một bản sao lưu cụ thể
```

Bản sao lưu nằm ở `~/.local/share/gnome-catppuccin-dark/backup-<ngày giờ>/`. Theme đã build vẫn để lại trong
`~/.themes`, không dùng nữa thì xoá tay.

Builder còn lưu riêng theme và CSS cũ trong
`${XDG_STATE_HOME:-$HOME/.local/state}/gnome-catppuccin-dark/build-backups/backup-<ngày giờ>-<mã>/`.
Đường dẫn chính xác được in trước khi thay file; thư mục backup có quyền `0700`.
`theme/<tên-theme>/` giữ nguyên theme cùng tên trước lần build, còn
`gtk-4.0/` giữ các entry `assets`, `gtk.css`, `gtk-dark.css` đã tồn tại.
`restore.sh` khôi phục cấu hình desktop từ backup của installer; nó không tự chọn
theme từ backup riêng của builder. Để lấy lại một theme custom, chọn backup đúng
lần build, chuyển theme mới đang ở `~/.themes/<tên-theme>` ra nơi khác rồi chuyển
`theme/<tên-theme>` từ backup về vị trí đó. Với CSS, cũng chuyển các entry mới
ra nơi khác trước khi chép lại entry cũ bằng `cp -a`; không chép gộp asset cũ/mới.

## Nút cửa sổ

Theme Colloid vẽ ba nút thành chấm tròn. Bảng dưới là màu của bản Mocha và Black. Bản Sonoma dùng
`#febc2e`, `#28c840`, `#ff5f57`:

| Nút | Cửa sổ đang dùng | Cửa sổ không được focus |
| --- | --- | --- |
| Thu nhỏ | vàng `#f9e2af` | xám |
| Phóng to | xanh lá `#a6e3a1` | xám |
| Đóng | đỏ `#f38ba8` | xám |

Ký hiệu bên trong chấm chỉ hiện khi rê chuột vào. App tự vẽ thanh tiêu đề có thể không theo kiểu này.

Vị trí và thứ tự nằm ở `button-layout`: bên trái dấu `:` là góc trái, bên phải là góc phải.
`install.sh` đặt cả ba ở góc phải, đúng mặc định của Ubuntu. Đổi riêng phần này:

```bash
/usr/bin/gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'   # góc phải
/usr/bin/gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'   # góc trái, kiểu macOS
```

## Chỉnh nhanh

**Độ ám vàng buổi tối**: Settings → Displays (Màn hình) → Night Light → thanh *Color Temperature*. Kéo sang phải
(số K cao hơn) là bớt vàng. Bằng lệnh:

```bash
/usr/bin/gsettings set org.gnome.settings-daemon.plugins.color night-light-temperature 5000
/usr/bin/gsettings set org.gnome.settings-daemon.plugins.color night-light-enabled false   # tắt hẳn
```

**Độ sáng chữ**: build lại với giá trị khác, ví dụ trở về màu chữ gốc của Catppuccin:

```bash
TEXT='#cdd6f4' TEXT_SECONDARY_ALPHA=0.7 TEXT_DISABLED_ALPHA=0.5 DIM_LABEL_OPACITY=0.55 \
  bash build-colloid-theme.sh mocha
```

GTK3 và thanh trên cùng chỉ đọc lại theme khi tên theme đổi. Sau khi build lại cùng tên, đổi qua theme khác
rồi đổi về (hoặc đăng xuất / đăng nhập).

## Vì sao chọn như vậy

**Catppuccin**: chọn theo mức độ được dùng trong khoảng 2 năm gần đây (số liệu xem tháng 11/2026).

- Dotfyle (cấu hình Neovim công khai): Catppuccin đứng thứ nhất (~965 cấu hình), Tokyo Night thứ hai (~875).
- VS Code Marketplace: Catppuccin 1,48 triệu lượt cài, chỉ số *trending monthly* 2,72, cao nhất trong nhóm theme
  tối màu pastel (Tokyo Night, Nord, Gruvbox, Rosé Pine, Everforest). One Dark Pro và Dracula có tổng lượt cài
  lớn hơn vì ra đời lâu, nhưng màu gắt hơn.
- Everforest đã thử trước nhưng ám vàng khi đi cùng Night Light.

**Mocha thay vì Frappé**: đo độ khác màu CIEDE2000 (ΔE, khoảng 2 là mắt vừa nhận ra) giữa các vùng hay nằm cạnh nhau.

| Cặp màu | Frappé | Mocha |
| --- | --- | --- |
| Nền cửa sổ / thẻ, ô nhập | 2,7 | 6,3 |
| Nền cửa sổ / thanh bên | 2,2 | 2,4 |
| Nút chính / nút thường | 46,7 | 54,3 |
| Đỏ / cam | 16,1 | 25,9 |

Thẻ và danh sách libadwaita dùng màu `surface0` của Catppuccin thay vì lớp trắng 4% của Colloid.

**Black**: dành cho ai thấy Mocha ngả xanh tím. Giữ màu nhấn và ba chấm nút cửa sổ của Mocha, thay toàn bộ màu
xám ánh xanh: nền cửa sổ `#161616`, thanh bên và thanh tiêu đề `#101010`, thanh trên cùng `#0a0a0a`, thẻ và ô nhập
`#262626`, nền terminal `#101010`.

**Charcoal**: phẳng và trung tính như Black nhưng sáng hơn, dành cho ai thấy Frappé quá xanh còn Black quá tối. Nền cửa sổ
và thanh tiêu đề `#242424`, thanh bên `#222222`, thanh trên cùng `#1c1c1c`, thẻ và ô nhập `#303030`, nền terminal
`#242424`. Màu nhấn và ba chấm nút cửa sổ lấy của Frappé.

**Sonoma**: xám trung tính và màu hệ thống chế độ tối của Apple. Nền cửa sổ `#1e1e1e`, thanh tiêu đề `#282828`, thẻ và ô
nhập `#323232`, màu nhấn `#0a84ff`. Các mức xám là gần đúng, chọn bằng mắt. Chỉ đổi màu; muốn cả icon, con trỏ, font và nền mờ
kiểu Mac thì xem [`macos-tahoe-ubuntu`](../macos-tahoe-ubuntu/).

**Chữ sáng hơn**: độ tương phản WCAG trên nền Mocha `#1e1e2e`.

| Loại chữ | Bản gốc | Ở đây |
| --- | --- | --- |
| Chữ chính | `#cdd6f4`: 11,3:1 | `#e6e9ef`: 13,5:1 |
| Chữ phụ (mô tả, thanh trên cùng) | 70%: 6,2:1 | 85%: 10,1:1 |
| Chữ mờ / bị tắt | 50%: 3,9:1 | 60%: 5,7:1 |

Không dùng trắng tinh để tránh chữ bị loá trên nền tối.

**Night Light 5000K**: Night Light giảm kênh xanh dương, làm màu nhấn bị xám đi. Độ đậm (chroma) của màu xanh nhấn:

| | Tắt | 5000K | 4500K |
| --- | --- | --- | --- |
| Mocha `#89b4fa` | 39,4 | 22,6 | 15,6 |

Ở 4500K nút chính gần như cùng màu nút thường; 5000K giữ được màu mà vẫn bớt ánh xanh buổi tối.
Ảnh dưới mô phỏng 5000K (trên: tắt, dưới: bật).

![Mô phỏng Night Light 5000K](images/mocha-nightlight-5000k.png)

## Ghi chú kỹ thuật

- `build-colloid-theme.sh` không chạy `install.sh` của Colloid. Script tự làm lại các bước build cho một biến thể
  tối (sass → css, đổi màu asset) từ mã nguồn Colloid ghim ở commit `fe11342f` (23/08/2026). Thư mục mã nguồn
  mặc định `~/.local/src/Colloid-gtk-theme`, tự clone nếu chưa có (`COLLOID_SRC` để đổi).
- GTK 4.14 trên Ubuntu 24.04 không hiểu CSS variable, `oklab()`, `color-mix()` mà libadwaita css mới sinh ra, nên
  mỗi app GTK4 in ~57 cảnh báo. Script bỏ các dòng đó (GTK cũng bỏ qua chúng), giao diện không đổi, hết cảnh báo.
- Máy có Anaconda / conda: `gsettings` trong PATH có thể là bản của conda, đọc sai giá trị. Script dùng
  `/usr/bin/gsettings`.
- VS Code bản `.deb` hỏi 2 câu debconf khi nâng cấp, làm Software Updater treo ngầm. [`dev/VSCode/vscode-debconf-preseed.sh`](../../dev/VSCode/vscode-debconf-preseed.sh)
  trả lời sẵn hai câu đó, giữ Microsoft repo và tắt cài lệnh Copilot tuỳ chọn.
  Script cần `sudo` và không tắt telemetry.

## Công cụ đi kèm

| File | Dùng để |
| --- | --- |
| `tools/preview_gtk3.py` | Dựng một cửa sổ GTK3 mẫu với theme bất kỳ ra PNG, không cần chụp màn hình: `python3 tools/preview_gtk3.py out.png Colloid-Dark-Catppuccin-Mocha` |
| `tools/preview_adw.py` | Như trên cho app libadwaita (đọc `~/.config/gtk-4.0/gtk.css`): `python3 tools/preview_adw.py out.png` |
| `tools/nightlight_delta.py` | Tính hệ số màu Night Light theo nhiệt độ, ΔE giữa các cặp màu, mô phỏng Night Light lên ảnh |

Chạy các script Python bằng python hệ thống (`/usr/bin/python3`, cần `python3-gi`, `gir1.2-adw-1`, `python3-pil`).

## Nguồn

- [Colloid GTK theme](https://github.com/vinceliuice/Colloid-gtk-theme)
- [Catppuccin palette](https://github.com/catppuccin/catppuccin)
- [Dotfyle: Neovim colorscheme xếp hạng](https://www.dotfyle.com/neovim/colorscheme/top)
- [VS Code Marketplace](https://marketplace.visualstudio.com/)
- [GitKraken: 10 best VS Code color themes 2025](https://www.gitkraken.com/blog/10-best-vs-code-color-themes-2025)
- [It's FOSS: dark GTK themes](https://itsfoss.com/dark-gtk-themes.md)
- [LookAway: dark mode có tốt cho mắt không](https://www.lookaway.app/blog/2025/08/14/is-dark-mode-better-for-your-eyes)
