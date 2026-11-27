# SA Online Mobile — Mục 3: Nhân vật, camera, điều khiển mobile

Mục 3 thêm nhân vật di chuyển được, camera người thứ ba và điều khiển
cảm ứng, trên một mặt đất phẳng tạm chỉ để test. Chưa có map khu phố
(Mục 4), xe (Mục 5), NPC (Mục 6), hub thật (Mục 7) hay online (Mục 8).

## Quyết định đã chốt ở Mục 3

| Hạng mục | Chốt |
|---|---|
| Scene chơi 3D | Scene riêng `client/player_test.tscn` (script `client/player_test.gd`) — giữ nguyên `main.tscn` làm màn khung Mục 2, tránh phá cổng test cũ |
| Nhân vật | `CharacterBody3D` dựng 100% từ code (`client/scripts/player.gd`), không asset ngoài: capsule va chạm + thân capsule xanh, đầu cầu, visor tối đánh dấu mặt (-Z), hai chân hộp |
| Lớp input | `client/scripts/input_provider.gd` — nhân vật/camera không đọc `Input` trực tiếp; mọi nguồn (phím, cảm ứng, input giả cho test) đi qua lớp này |
| Nút CHẠY | **Toggle**: bấm một lần = chạy, bấm lại = đi bộ (giữ nút trong lúc lái joystick bằng tay kia rất khó trên mobile) |
| Camera | `client/scripts/camera_rig.gd`: rig bám nhân vật → YawPivot → PitchPivot → SpringArm3D → Camera3D |

Cách chạy scene Mục 3:

```bash
godot --path client res://player_test.tscn
bash tests/run_tests.sh
xvfb-run -a godot --path client --resolution 1280x720 res://tools/capture_player.tscn
```

## Thông số (đều nằm ở `shared/constants.gd`, không rải số cứng trong code)

| Thông số | Giá trị |
|---|---|
| Tốc độ đi bộ `PLAYER_WALK_SPEED` | 3.2 m/s |
| Tốc độ chạy `PLAYER_RUN_SPEED` | 6.0 m/s |
| Lực nhảy `PLAYER_JUMP_VELOCITY` | 5.2 m/s (độ cao nhảy ≈ 1.04 m) |
| Trọng lực `PLAYER_GRAVITY` | 13.0 m/s² |
| Tốc độ xoay thân `PLAYER_TURN_RATE` | 12.0 /s (lerp góc ngắn nhất) |
| Tay camera `CAMERA_ARM_LENGTH` / `CAMERA_HEIGHT` | 5.0 m / 1.7 m |
| Pitch camera | kẹp −55° … +12°, bắt đầu −12° (dương nhỏ để camera không chui xuống đất; SpringArm còn tự rút khi gặp đất/vật cản) |
| Độ nhạy xoay `LOOK_SENSITIVITY` | 0.005 rad/px |
| Joystick | nền bán kính 84 px, knob đi tối đa 56 px (`JOYSTICK_MAX_TRAVEL`) |

## Cách điều khiển

### Mobile (cảm ứng)
- **Joystick ảo trái**: chạm trong vùng nền để lái; đẩy càng xa đi càng
  nhanh (vector tỉ lệ), đẩy hết cỡ + nút CHẠY = chạy nhanh. Nhả tay knob
  về tâm, nhân vật dừng.
- **Nút NHAY** (phải, dưới): bấm để nhảy.
- **Nút CHAY** (phải): toggle chạy/đi bộ, bật thì nút ngả vàng.
- **Vuốt ở vùng còn lại** (chủ yếu nửa phải): xoay camera — vuốt phải
  camera vòng phải, vuốt lên camera lên cao nhìn xuống.

### Desktop (để test)
- WASD di chuyển theo hướng camera, Space nhảy, Shift (giữ) chạy.
- Chuột: giữ kéo vùng trái = joystick, giữ kéo vùng phải = xoay camera
  (dùng chung đường xử lý với cảm ứng).

Quy ước vector di chuyển qua InputProvider: `x > 0` = sang phải,
`y < 0` = tiến theo hướng camera; độ lớn luôn bị kẹp ≤ 1 ở mọi đường ra.

## Kết quả test (đo thật trong lượt làm Mục 3)

Lệnh: `bash tests/run_tests.sh` — đọc toàn bộ output:

```text
TEST SUMMARY: 39 passed, 0 failed, 39 total (expected 39)
Exit code: 0
```

39 check = 23 check Mục 2 (vẫn pass nguyên) + 16 check Mục 3:
đứng yên trên sàn sau khi rơi từ spawn; tiến thẳng đúng hướng camera và
đúng khoảng quãng đường kỳ vọng (0.5 s × 3.2 m/s ≈ 1.6 m, chấp nhận
1.1–2.2 m); không lệch ngang khi tiến; bỏ input là dừng; input giả quá
giới hạn bị kẹp ≤ 1; đi chéo khớp hướng vector; thả từ 5 m rơi chạm đất
và đứng đúng độ cao nghỉ; nhảy rời đất, lên cao > 0.35 m rồi rơi chạm
đất lại; knob joystick bị kẹp đúng bán kính tối đa và vector hết cỡ = 1;
nhả joystick về tâm và vector = 0; camera yaw đổi đúng chiều và đúng
lượng khi kéo; pitch bị kẹp ở cả hai biên.

### Negative control (chứng minh bộ test biết FAIL)

1. Chèn tạm check cố ý sai `NEGATIVE_CONTROL.intentional_fail` (nâng số
   kỳ vọng lên 40): kết quả **FAIL đúng check đó** —
   `39 passed, 1 failed, 40 total`, **exit code 1**.
2. Gỡ negative control (grep xác nhận không còn dấu vết), chạy lại:
   `39 passed, 0 failed, 39 total (expected 39)`, exit code 0.

### Ảnh kiểm chứng

`docs/shots/muc3-character.png` (1280×720, Xvfb + `tools/capture_player.tscn`,
chỉ giữ local như ảnh Mục 2). Đã kiểm bằng mắt: nhân vật đứng giữa khung
trên đất phẳng, chân chạm đất không chìm, joystick trái và hai nút
CHAY/NHAY bên phải hiện rõ, nhãn Mục 3 ở góc trên trái, UI không che
nhân vật, ảnh không đen.

## Lỗi đã phát hiện và sửa ngay trong Mục 3

1. **Class toàn cục chưa được quét**: lần chạy đầu, các script mới có
   `class_name` (InputProvider, PlayerCharacter, CameraRig, TouchControls)
   báo parse error "Could not find type" vì cache class của editor chưa
   có chúng. Đã chạy một lượt editor headless (`--headless --editor
   --quit`) để Godot quét lại; chạy game sau đó sạch lỗi. (Khi clone repo:
   mở project bằng editor một lần, hoặc chạy lệnh trên, là hết.)
2. **Test rơi tự do thoát vòng chờ quá sớm**: bản đầu của test thả rơi
   đọc `is_on_floor()` ngay sau khi dịch chuyển nhân vật lên 5 m — cờ
   này còn giữ trạng thái "đang đứng đất" của khung trước nên vòng chờ
   thoát ở frame 0 và check độ cao nghỉ fail (đo được y = 4.84 thay vì
   ~0). Đã sửa test: chờ 2 physics frame cho cờ sàn cập nhật rồi mới
   vào vòng chờ chạm đất, và chờ thêm 10 frame cho nhân vật ổn định
   trước khi so độ cao nghỉ. Sau sửa: 39/39 PASS.

## Chưa kiểm chứng (nói thẳng)

- **Cảm ứng thật trên điện thoại**: joystick/nút/vuốt mới được kiểm bằng
  test headless (bơm thẳng vào API của TouchControls/InputProvider) và
  bằng chuột trong ảnh chụp; chưa có bản APK (Mục 2 đã ghi: máy chưa có
  export templates + Android SDK) nên chưa chạm thử trên máy thật —
  độ bám tay, kích thước nút khi cầm thật phải chờ bản build Android.
- **Hiệu năng trên máy thật**: scene hiện tại rất nhẹ (1 nhân vật, 1 mặt
  đất) nên số FPS trong sandbox (OpenGL llvmpipe) không đại diện cho
  điện thoại; đo hiệu năng thật để ở mục đóng gói.
- Xoay thân có lerp nên hướng visor bắt kịp hướng di chuyển sau vài
  frame — đã kiểm bằng mắt qua logic test hướng di chuyển, chưa có
  ảnh chụp lúc đang rẽ để soi độ mượt.

## Cổng qua mục

Mục 3 đạt khi: nhân vật đi/chạy/nhảy đúng vật lý qua test headless
39/39 kèm negative control FAIL đúng chỗ, camera + joystick có test
bao phủ, ảnh chụp soi mắt đạt, và tài liệu này được duyệt. Chưa qua
Mục 4 trong lượt này, chưa push GitHub phần Mục 3.
