# pdb++ trong môi trường dự án

Dùng [pdb++](https://github.com/pdbpp/pdbpp) thay cho `pdb` khi cần tô màu,
completion và xem biến trong Python. Cài vào venv của dự án để tránh sửa Python
do Ubuntu quản lý:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install pdbpp
python -m pdb /path/to/script.py
```

Trên Ubuntu, cần gói `python3-venv` nếu lệnh tạo venv báo thiếu `ensurepip`.
Ghi lại phiên bản đã kiểm thử trong dependencies của dự án. Debugger có thể
hiện biến chứa token hoặc dữ liệu riêng tư; không commit log hay ảnh chụp phiên
debug vào repo công khai.

Nguồn: [Python Packaging User Guide](https://packaging.python.org/en/latest/guides/installing-using-pip-and-virtual-environments/).
