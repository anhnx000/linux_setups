# Phạm vi bảo mật

Repo công khai chứa ví dụ cài đặt và cấu hình. Mọi lệnh trong repo đều cần được
đọc trước khi dùng. Chạy được trên một bản Ubuntu không có nghĩa là phù hợp với
máy khác.

## Dữ liệu riêng tư

Không commit credential, cookie, khóa riêng, token, HAR, log hội thoại, tên máy,
đường dẫn cá nhân, IP mạng nội bộ hoặc tên dự án. File `*.env.example` chỉ chứa
placeholder. `.gitignore` không bảo vệ file đã tracked và không tác động đến
repo khác khi chép ví dụ sang đó. Kiểm tra từng file staged trước khi push;
tránh `git add .` khi còn file riêng trên máy.

Các công cụ AI có thể đọc file, thực thi lệnh và truyền ngữ cảnh đến nhà cung
cấp. Chọn quyền theo tác vụ; giữ bước duyệt thao tác. Skill và prompt là hướng
dẫn cho mô hình, không phải cơ chế kiểm soát truy cập. Tự động gửi tin nhắn
thừa hưởng quyền của tài khoản đăng nhập; chỉ chạy trong phạm vi bạn đã xem kỹ.

## Installer và truy cập từ xa

Ưu tiên kho Ubuntu hoặc nhà phát hành chính thức. Khi tải file, kiểm checksum
hoặc chữ ký theo nguồn chính thức; không bỏ kiểm tra TLS và không pipe nội dung
vừa tải thẳng vào shell. Checksum lấy cùng nguồn giúp kiểm tra tính toàn vẹn,
không thay thế việc tin cậy nhà phát hành.

Để dịch vụ ở `127.0.0.1` khi chỉ dùng trên máy. Truy cập từ xa cần
xác thực đủ mạnh và mã hóa đường truyền. Localhost vẫn có thể
bị tiến trình trên máy truy cập; cấu hình origin, host và mật khẩu vẫn cần
thiết. Docker socket và mount rộng có thể cho container quyền điều khiển host.
Chỉ mount thư mục cần cho tác vụ, không mount credential hoặc toàn bộ home.

Recipe driver NVIDIA cũ cần môi trường đúng phiên bản.
Không nâng từng thành phần riêng lẻ; kiểm ma trận tương thích và sao lưu trước
khi thay đổi hệ thống. Dùng VM hoặc máy thử khi cần kiểm installer.

## Nếu lỡ đưa dữ liệu nhạy cảm lên GitHub

Thu hồi hoặc xoay vòng credential trước. Xóa ở commit mới vẫn để lại dữ liệu
trong lịch sử, fork và bản clone. Muốn xoá hẳn phải viết lại lịch sử.

Không tạo issue công khai kèm secret hay dữ liệu riêng tư. Hướng dẫn xử lý lịch
sử của GitHub ở [tài liệu chính thức](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).
