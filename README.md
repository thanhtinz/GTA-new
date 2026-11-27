# SA Online Mobile (tên tạm)

Game thế giới mở online trên mobile, lấy cảm hứng thành phố thập niên 90.
Code, hub và server tự viết mới 100% bằng Godot 4.4 + GDScript.
Repo GitHub: `thanhtinz/GTA-new`.

## Trạng thái

- Mục 1: Đặc tả và kiến trúc — xong, đã duyệt.
- Mục 2: Khung dự án — xong (xem `docs/MUC-2-KHUNG-DU-AN.md`).
- Các mục sau làm lần lượt, xong mục nào test + sửa hết lỗi mục đó mới qua mục khác.

## Cấu trúc

```text
client/   Godot project của ứng dụng chơi (Android trước)
server/   Godot project của server phòng chơi (headless)
hub/      Khung hub: đăng nhập, nhân vật, chọn server, gara (làm thật ở Mục 7)
shared/   Hằng số, giao thức gói tin, bộ đọc cấu hình — dùng chung qua symlink
assets/   Xe / nhân vật / NPC / props; prototype tách riêng, xem ASSET_INDEX.md
data/     Cấu hình game (game_config.json)
docs/     Tài liệu từng mục + ảnh kiểm chứng
tests/    Bộ test Godot headless + fixtures
```

`client/` và `server/` dùng `shared/`, `data/`, `tests/` qua symlink tương đối
(`client/shared -> ../shared` …) để chỉ có một bản duy nhất ở gốc repo.

**Lưu ý GitHub:** bản snapshot trên GitHub không lưu symlink. Sau khi clone
repo, chạy `bash scripts/setup_links.sh` một lần để tạo lại các symlink trên
trước khi mở client/server. Ảnh kiểm chứng trong `docs/shots/` là file nhị
phân, chỉ giữ ở bản local, không đẩy lên GitHub.

## Chạy nhanh

```bash
# Sau khi clone: tao lai symlink (chi can 1 lan)
bash scripts/setup_links.sh

# Test (23 check)
bash tests/run_tests.sh

# Client
godot --path client

# Server (self-test: in log boot rồi thoát)
godot --headless --path server -- --self-test
```
