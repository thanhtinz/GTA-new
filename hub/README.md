# Hub — khung Mục 2

Hub là phần riêng, tách khỏi client chơi game và server phòng chơi (đặc tả Mục 1).
Ở Mục 2 hub chỉ là **khung mô tả + module khung**, chưa có đăng nhập thật.

## Luồng hub (chốt ở Mục 1, làm thật ở Mục 7)

1. Người chơi mở game → hub hiện màn đăng nhập.
2. Hub kiểm tra tài khoản, trả danh sách nhân vật + danh sách server.
3. Người chơi chọn nhân vật (nam/nữ, ngoại hình cơ bản) và server.
4. Hub cấp một **vé vào phòng có thời hạn ngắn**.
5. Client dùng vé kết nối thẳng tới server phòng; server kiểm chứng vé rồi cho vào.
6. Hub còn giữ: gara xe, túi đồ, danh sách bạn bè của tài khoản.

## Ranh giới

- Hub **không** can thiệp diễn biến trong phòng chơi.
- Tiền, cấp độ, vật phẩm chỉ do server phòng ghi (server authoritative, Mục 1).
- Hub không đọc file nội bộ của client/server; phần dùng chung đi qua `shared/`.

## Trạng thái Mục 2

- `scripts/hub_module.gd`: module khung khai báo các chức năng hub dưới dạng
  hàm mô tả (stub) — chưa nối mạng, chưa có tài khoản thật.
- Đăng nhập thật, tạo nhân vật, chọn server, gara: **Mục 7**.
