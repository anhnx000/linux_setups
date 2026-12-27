# Terminal host trong trình duyệt

Recipe chạy `ttyd` và tmux dưới user của máy host, chỉ tại
`http://127.0.0.1:2352`. Người đăng nhập có quyền shell của user đó.
Chỉ bật khi bạn thật sự cần truy cập shell qua trình duyệt.

## Chuẩn bị

Cần `ttyd` và `tmux` từ kho gói của bản phân phối. `ttyd -O` kiểm tra Origin của
WebSocket, `-W` cho phép gõ lệnh. Xem
[tham số upstream](https://github.com/tsl0922/ttyd/blob/main/man/ttyd.man.md).

```bash
install -d -m700 ~/.config ~/.config/systemd/user ~/.local/bin
install -m600 host-terminal.env.example ~/.config/host-terminal.env
# Sửa file env: username riêng, mật khẩu ngẫu nhiên ít nhất 16 ký tự.
# Không đưa mật khẩu vào dòng lệnh hoặc commit.
install -m644 start-host-terminal.sh ~/.local/bin/start-host-terminal.sh
install -m644 host-terminal.service ~/.config/systemd/user/host-terminal.service
systemctl --user daemon-reload
systemctl --user start host-terminal.service
```

Service yêu cầu file env tồn tại; launcher từ chối mật khẩu placeholder hoặc quá
ngắn. Không tự bật cùng đăng nhập. Muốn chạy lâu dài, có thể dùng
`systemctl --user enable host-terminal.service` sau khi kiểm tra đăng nhập.

## Phạm vi bảo mật

Loopback chặn kết nối mạng trực tiếp nhưng các tiến trình cùng máy vẫn tiếp cận
được port. Mật khẩu mạnh và kiểm tra Origin vẫn cần thiết. Giữ loopback, không
tạo tunnel công khai. Dùng SSH nếu cần truy cập từ xa.

Basic auth không mã hóa đường truyền HTTP. `ttyd -c` nhận credential qua argv;
user có quyền đọc process list vẫn có thể thấy nó. `-d 1` giảm nguy cơ ghi
credential vào journal nhưng không khắc phục giới hạn argv. Recipe không phù hợp
nếu yêu cầu bảo mật cấm đưa secret vào tham số tiến trình; khi đó dùng SSH hoặc
proxy xác thực.

Service dùng tmux socket riêng `host-terminal` để tránh tái sử dụng server từ
terminal khác. `NoNewPrivileges=yes` chặn nâng quyền qua sudo/setuid khi server
tmux được service tạo; không attach vào server do bạn tự tạo bên ngoài nếu cần
giữ giới hạn đó. Nó không cô lập file user đọc được hoặc ngăn gửi dữ liệu ra ngoài.

```bash
systemctl --user status host-terminal.service
systemctl --user stop host-terminal.service
journalctl --user -u host-terminal.service -f
```

Dừng service có thể để lại tmux và lệnh đang chạy. Kiểm tra
`tmux -L host-terminal ls` rồi đóng phiên `host-term` khi đã lưu xong.
