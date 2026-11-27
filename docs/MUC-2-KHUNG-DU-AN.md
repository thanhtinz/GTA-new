# SA Online Mobile — Mục 2: Khung dự án Godot

Mục 2 dựng khung dự án chạy được theo đặc tả Mục 1: cấu trúc thư mục thật,
client + server Godot boot được, shared + data dùng chung, bộ test có cổng đạt.
Chưa có gameplay: nhân vật, map, xe, NPC, hub thật và online là các mục sau.

## Quyết định đã chốt ở Mục 2

| Hạng mục | Chốt |
|---|---|
| Engine | Godot 4.4.1 (bản có sẵn trong sandbox, chạy headless được) |
| Ngôn ngữ | **GDScript** cho cả client và server — một ngôn ngữ duy nhất theo Mục 1 |
| Nền tảng đích đầu tiên | **Android** (iOS để sau MVP, đúng đề xuất mặc định của Mục 1) |
| Cửa sổ client | Ngang 1280×720, renderer `mobile`, stretch `canvas_items` |
| Tên hiển thị tạm | SA Online Mobile, phiên bản khung 0.2.0 |
| Repo đích | `thanhtinz/GTA-new` — đã push snapshot Mục 2 sau khi Tín duyệt (xem mục "Đẩy lên GitHub" ở cuối file) |

## Cấu trúc thật đã tạo

```text
gta-new/
  README.md, .gitignore
  client/            Godot project: project.godot, main.tscn (vo toi thieu),
                     main.gd (dung UI tu code trong _ready), icon.svg,
                     tools/capture.gd + capture.tscn (chup anh kiem chung)
  server/            Godot project headless: project.godot, main.tscn, main.gd
                     (in log khoi dong + cong cau hinh, co --self-test)
  hub/               README.md (luong hub) + scripts/hub_module.gd (module khung)
  shared/            constants.gd, protocol.gd, config_loader.gd
  assets/            vehicles/ characters/ npc/ props/ prototype/ (rong, .gitkeep)
                     + ASSET_INDEX.md (quy tac license, prototype tach release)
  data/              game_config.json
  docs/              MUC-2-KHUNG-DU-AN.md (file nay), shots/muc2-client.png
  tests/             test_main.tscn, test_runner.gd, run_tests.sh,
                     fixtures/ (2 file config sai co chu dich)
```

`client/` và `server/` dùng chung `shared/`, `data/`, `tests/` qua **symlink
tương đối** (`client/shared -> ../shared`, `client/data -> ../data`,
`client/tests -> ../tests`, `server/shared`, `server/data`) — chỉ một bản duy
nhất ở gốc repo, đúng quy tắc phụ thuộc của Mục 1, không sao chép trùng.

## Phần dùng chung (shared/)

- `constants.gd`: tên game, phiên bản, `MAX_PLAYERS = 30`, `ROOM_FULL_PLAYERS = 20`
  (khớp dải 20–30 người/phòng của Mục 1), `TICK_RATE = 20`, cổng server 7777,
  cổng hub 8080, `PROTOCOL_VERSION = 1`.
- `protocol.gd`: gói tin là Dictionary `{v, type, seq, data}`, mã hoá JSON UTF-8.
  Encode từ chối gói sai định dạng (trả rỗng); decode từ chối JSON rác / thiếu
  trường / sai phiên bản (trả Dictionary rỗng), có chuẩn hoá số nguyên sau parse.
- `config_loader.gd`: đọc cấu hình với 4 lớp kiểm tra — file tồn tại → JSON hợp
  lệ → đủ trường + đúng kiểu → giá trị trong khoảng cho phép. Sai lớp nào trả
  `ok = false` kèm danh sách lỗi rõ ràng, không crash.

## Cách chạy

```bash
# Bo test (trong client project, headless)
bash tests/run_tests.sh
# = godot --headless --path client res://tests/test_main.tscn

# Client (cua so)
godot --path client

# Server kiem tra boot (in log xong tu thoat)
godot --headless --path server -- --self-test

# Chup anh kiem chung client
xvfb-run -a godot --path client --resolution 1280x720 res://tools/capture.tscn
```

## Kết quả test (đo thật trong lượt làm Mục 2)

### Bộ test chính

Lệnh: `bash tests/run_tests.sh` — đọc toàn bộ output:

```text
TEST SUMMARY: 23 passed, 0 failed, 23 total (expected 23)
Exit code: 0
```

23 check gồm: config nạp đúng (5), config sai bị từ chối — thiếu trường /
ngoài khoảng / file không tồn tại (4), protocol encode/decode roundtrip +
từ chối gói rác (6), hằng số shared khớp đặc tả Mục 1 và khớp config (4),
main scene khởi tạo + đúng nhãn tên game / nhãn bản dựng / trạng thái cấu
hình OK (4).

Lưu ý nhỏ: khi test đưa JSON rác vào decode, engine Godot tự in một dòng
`ERROR: Parse JSON failed...` ra log — đó là tiếng ồn của `JSON.parse_string`,
không phải crash; decode vẫn trả rỗng đúng thiết kế và check vẫn PASS.

### Negative control (chứng minh bộ test biết FAIL)

Theo skill `verify_test_harness_can_fail`:

1. Chèn tạm 1 check cố ý sai `NEGATIVE_CONTROL.intentional_fail` (và nâng số
   check kỳ vọng lên 24): kết quả **FAIL đúng check đó** —
   `TEST SUMMARY: 23 passed, 1 failed, 24 total`, **exit code 1**.
2. Gỡ negative control, chạy lại: `23 passed, 0 failed, 23 total (expected 23)`,
   exit code 0. Đã grep xác nhận không còn dấu vết `NEGATIVE` trong file test.
3. Sau mọi sửa đổi cuối, chạy lại lần nữa để chốt: vẫn **23/23 PASS, exit 0**.

### Server boot

`godot --headless --path server -- --self-test` — exit code 0, log thật:

```text
[SA-SERVER] SA Online Mobile server v0.2.0 dang khoi dong...
[SA-SERVER] Cong cau hinh: 7777 | Tick rate: 20/giay | Phong toi da: 30 nguoi
[SA-SERVER] Trang thai: KHUNG MUC 2 SAN SANG (dong bo online la Muc 8)
[SA-SERVER] Self-test: boot OK, thoat.
```

Số 7777 / 20 / 30 được đọc từ `data/game_config.json` thật qua ConfigLoader
(không phải in cứng): đổi config là log đổi theo, có test bảo chứng ở nhóm
`constants.*_matches_config`.

### Client chạy + ảnh kiểm chứng

- Client chạy headless (`--quit-after 5`): exit code 0, không lỗi.
- Ảnh chụp: `docs/shots/muc2-client.png` (1280×720, chụp bằng Xvfb + capture
  scene). Đã kiểm bằng mắt: nền xanh đen, tiêu đề vàng "SA Online Mobile",
  dòng "MUC 2 - KHUNG DU AN", "Phien ban 0.2.0", và dòng trạng thái xanh lá
  "Trang thai: cau hinh OK - phong 30 nguoi, 20 tick/giay, cong 7777" — đủ
  nhãn, không đen, không lệch.
- Trong sandbox không có GPU Vulkan nên Godot tự lùi về OpenGL (llvmpipe) khi
  chụp — chỉ ảnh hưởng môi trường chụp, không ảnh hưởng project.

## Lỗi đã phát hiện và sửa ngay trong Mục 2

1. **Server trỏ sai file cấu hình**: bản đầu `server/main.gd` đọc
   `res://shared/server_config.json` (file không tồn tại, sẽ luôn rơi về mặc
   định kèm cảnh báo). Đã sửa: thêm symlink `server/data -> ../data` và đọc
   `res://data/game_config.json` như client; boot log sau sửa lấy đúng số từ
   config thật.
2. **`.gitignore` chặn `*.import`**: Godot cần các file `.import` đi cùng asset
   trong repo; đã gỡ dòng này và ghi chú lý do trong file.

## Chưa kiểm chứng (nói thẳng)

- **Chưa build APK Android**: máy hiện **chưa cài Godot export templates**
  (không có thư mục `export_templates` của Godot 4.4), nên Mục 2 chưa xuất
  được file APK để cài lên điện thoại thật. Project đã cấu hình sẵn hướng
  Android (renderer mobile, ngang 1280×720, ETC2/ASTC import), nhưng "chạy
  trên thiết bị đích" theo cổng test Mục 1 phải chờ cài export templates +
  Android SDK — đề xuất làm ở đầu mục đóng gói hoặc một mục phụ riêng khi
  được duyệt.
- ~~Chưa push GitHub~~ Đã push sau khi Tín duyệt Mục 2 — xem mục dưới.
- Hub mới là khung mô tả + module stub; server chưa mở cổng mạng — đúng phạm
  vi Mục 2 (hub thật ở Mục 7, đồng bộ online ở Mục 8 theo bảng mục của task).

## Đẩy lên GitHub (sau khi Tín duyệt Mục 2)

- Đẩy bằng snapshot `push_files` lên `thanhtinz/GTA-new` (repo rỗng trước khi đẩy).
- **Symlink không lên GitHub** (snapshot không hỗ trợ symlink): các symlink
  `client/shared`, `client/data`, `client/tests`, `server/shared`, `server/data`
  được tạo lại sau khi clone bằng `scripts/setup_links.sh`. Các bản thật ở gốc
  `shared/`, `data/`, `tests/` lên GitHub bình thường.
- **Ảnh nhị phân không lên GitHub**: `docs/shots/muc2-client.png` chỉ giữ ở
  bản local. Thư mục `.godot/` (cache của editor) cũng không lên, đúng `.gitignore`.

## Cổng qua mục

Mục 2 đạt khi: khung chạy được (đã chứng minh bằng test + boot log + ảnh),
bộ test 23/23 PASS kèm negative control FAIL đúng chỗ, và tài liệu này được
duyệt. Chưa qua Mục 3 trong lượt này.
