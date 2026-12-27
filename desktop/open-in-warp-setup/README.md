# Open in Warp — menu chuột phải cho Nautilus (GNOME)

Thêm dòng **Open in Warp** vào menu chuột phải trong file manager, để mở Warp Terminal
ngay tại thư mục đang đứng.

Tham khảo ý tưởng: <https://github.com/hexplor/open-in-warp>
(README gốc dùng `warp-terminal --directory "$DIR"` — **flag này không có trên bản đã test** trên
bản Warp mới, xem phần [Ghi chú](#ghi-chú-về-warp---directory) ở cuối.)

Đã test trên: Ubuntu 24.04, GNOME Nautilus 46.4, Warp Terminal (bản .deb chính thức).

---

## Có 2 cách, chọn 1 (hoặc cài cả 2)

| | Cách A — Nautilus script | Cách B — Nautilus extension |
|---|---|---|
| Vị trí trong menu | Chuột phải → **Scripts** → *Open in Warp* | Chuột phải → **Open in Warp** (cấp đầu) |
| Cần `sudo` | Không | Có (`python3-nautilus`) |
| Chuột phải vào nền folder | Được | Được |
| Chuột phải vào 1 folder cụ thể | Được | Được |

Cách A ít thay đổi hệ thống hơn. Cách B cần cài `python3-nautilus`.

---

## Cài nhanh (dùng script có sẵn)

```bash
git clone <repo-của-bạn> /path/to/linux_setups   # hoặc copy thư mục này sang máy mới
cd /path/to/linux_setups/open-in-warp-setup

chmod +x install.sh

./install.sh               # chỉ cách A (không cần sudo)
# hoặc
./install.sh --extension   # cách A + cách B
```

Sau khi chạy xong, mở Nautilus và chuột phải trong 1 folder bất kỳ.

---

## Cài thủ công (nếu muốn hiểu từng bước)

### Yêu cầu

```bash
command -v nautilus        # phải có -> GNOME
command -v warp-terminal   # phải có -> chưa có thì tải ở https://www.warp.dev/download
```

### Cách A — Nautilus script (không cần sudo)

```bash
mkdir -p ~/.local/share/nautilus/scripts
cp "files/Open in Warp" ~/.local/share/nautilus/scripts/
chmod +x ~/.local/share/nautilus/scripts/"Open in Warp"
nautilus -q          # restart Nautilus để nó nạp lại
```

> Tên file chính là chữ hiện trong menu. Muốn đổi thành `Mở bằng Warp` thì đổi tên file.

Mã nguồn: [`files/Open in Warp`](files/Open%20in%20Warp). Script cần Python 3 để
parse URI và URL-encode đường dẫn. Tên thư mục có khoảng trắng, `%`, `&`, `#` hay
ký tự tiếng Việt được truyền dưới dạng một tham số, không ghép thành lệnh shell.
Chỉ URI `file://` cục bộ được chấp nhận; thư mục mạng dùng cách khác.

Giải thích vài chỗ:

- Nautilus truyền tên các item đang chọn qua `$1, $2, ...`, và thư mục đang mở qua biến
  môi trường `NAUTILUS_SCRIPT_CURRENT_URI` (dạng `file:///home/...`, có URL-encode).
- `pgrep -x warp` bắt tiến trình `/opt/warpdotdev/warp-terminal/warp` khi Warp đã chạy.
  Warp là single-instance, nên lần thứ 2 trở đi phải dùng deep link `warp://action/new_window?path=`
  thì mới mở đúng thư mục.
- `setsid ... &` để Warp không bị kill khi Nautilus đóng script.

### Cách B — Nautilus extension (dòng riêng ở cấp đầu, cần sudo)

```bash
sudo apt install -y python3-nautilus

mkdir -p ~/.local/share/nautilus-python/extensions
cp files/open-in-warp.py ~/.local/share/nautilus-python/extensions/
nautilus -q
```

File `files/open-in-warp.py` implement `Nautilus.MenuProvider` với 2 hook:

- `get_file_items()` — khi chuột phải **vào** 1 folder (chọn file thì lấy folder cha).
- `get_background_items()` — khi chuột phải vào **nền trống** của folder đang mở.

---

## Kiểm tra / gỡ lỗi

```bash
# chạy tay xem có mở Warp không
bash "${XDG_DATA_HOME:-$HOME/.local/share}/nautilus/scripts/Open in Warp" /path/to/folder

# extension có được nạp không (xem log Nautilus)
nautilus -q && nautilus 2>&1 | grep -i -E "warp|nautilus-python"
```

Menu không hiện:

- Chưa `chmod +x` file script → Nautilus bỏ qua.
- Chưa `nautilus -q` sau khi copy file.
- Với cách B: thiếu `python3-nautilus`, hoặc file `.py` có lỗi cú pháp (Nautilus im lặng bỏ qua).

Warp mở nhưng **sai thư mục**: bản Warp của bạn có thể chưa hỗ trợ deep link
`warp://action/new_window`. Sửa script, bỏ nhánh `if` đi và chỉ để:

```bash
cd "$DIR" || exit 1
setsid warp-terminal >/dev/null 2>&1 &
```

---

## Gỡ cài đặt

```bash
rm -f ~/.local/share/nautilus/scripts/"Open in Warp"
rm -f ~/.local/share/nautilus-python/extensions/open-in-warp.py
nautilus -q
```

---

## Ghi chú về Warp `--directory`

README của `hexplor/open-in-warp` dùng:

```bash
warp-terminal --directory "$DIR"
```

Trên bản Warp dùng khi test recipe này (`warp-terminal --help`), **không có** flag này —
CLI giờ chỉ có các subcommand `agent / mcp / run / login / ...` và các option
`--api-key`, `--output-format`, `--debug`, `--crash-recovery-mechanism`.
Vì vậy script ở đây dùng `cd` + deep link `warp://` thay thế.

Trước khi copy sang máy mới, chạy lại `warp-terminal --help` để xem bản Warp ở đó có gì khác.

## Bảo mật và khả năng tương thích

Không chạy toàn bộ `install.sh` bằng `sudo`. Installer kiểm tra option và yêu cầu
user desktop; chỉ bước cài package extension dùng sudo. Đường dẫn tự động dùng
`${XDG_DATA_HOME:-$HOME/.local/share}`; các lệnh cài thủ công ở trên dùng vị trí
mặc định. Python extension cũng encode đường dẫn trong deep link.

Cú pháp `warp://action/new_window?path=...` được mô tả trong
[tài liệu URI chính thức của Warp](https://docs.warp.dev/terminal/more-features/uri-scheme).
Các thay đổi ngày 05/11/2026 chỉ được kiểm tra tĩnh; mốc test GUI vẫn là
Ubuntu 24.04/Nautilus 46.4 ở đầu tài liệu.
