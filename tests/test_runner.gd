extends Node

## Bo test Muc 2 - chay bang Godot headless trong client project:
##   godot --headless --path client res://tests/test_main.tscn
## Bao phu: (1) config nap dung + tu choi config sai,
## (2) protocol encode/decode roundtrip, (3) hang so shared khop Muc 1,
## (4) main scene khoi tao khong loi va dung nhan.
## Moi check in "PASS: <ten>" hoac "FAIL: <ten>"; tong ket o cuoi;
## exit code 0 khi tat ca pass, 1 khi co fail.

## So check ky vong; them/bot check thi sua so nay trong cung thay doi
## de viec sut giam so luong test bi lo ngay trong output.
## Muc 2: 23 check. Muc 3 them 16 check nhan vat/camera/joystick -> 39.
const EXPECTED_CHECKS: int = 39

var _passed: int = 0
var _failed: int = 0


func check(test_name: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("PASS: " + test_name)
	else:
		_failed += 1
		print("FAIL: " + test_name)


func _ready() -> void:
	_test_config_valid()
	_test_config_invalid()
	_test_protocol()
	_test_constants()
	await _test_main_scene()
	await _test_player_world()

	var total: int = _passed + _failed
	print("TEST SUMMARY: %d passed, %d failed, %d total (expected %d)" % [
		_passed, _failed, total, EXPECTED_CHECKS
	])
	if total != EXPECTED_CHECKS:
		print("FAIL: so check chay duoc (%d) khac so ky vong (%d)" % [total, EXPECTED_CHECKS])
		_failed += 1
	get_tree().quit(0 if _failed == 0 else 1)


func _test_config_valid() -> void:
	var result: Dictionary = ConfigLoader.load_config("res://data/game_config.json")
	check("config_valid.ok", result["ok"] == true)
	if not result["ok"]:
		return
	var cfg: Dictionary = result["config"]
	check("config_valid.max_players", cfg["max_players"] == 30)
	check("config_valid.tick_rate", cfg["tick_rate"] == 20)
	check("config_valid.server_port", cfg["server_port"] == 7777)
	var spawn: Dictionary = cfg["spawn"]
	check("config_valid.spawn", spawn["x"] == 0.0 and spawn["y"] == 1.0 and spawn["z"] == 0.0)


func _test_config_invalid() -> void:
	var missing: Dictionary = ConfigLoader.load_config("res://tests/fixtures/bad_config_missing_field.json")
	check("config_missing_field.rejected", missing["ok"] == false)
	check("config_missing_field.has_errors", (missing["errors"] as Array).size() > 0)

	var range_bad: Dictionary = ConfigLoader.load_config("res://tests/fixtures/bad_config_out_of_range.json")
	check("config_out_of_range.rejected", range_bad["ok"] == false)

	var no_file: Dictionary = ConfigLoader.load_config("res://data/khong_ton_tai.json")
	check("config_no_file.rejected", no_file["ok"] == false)


func _test_protocol() -> void:
	var packet: Dictionary = Protocol.make_packet("ping", 7, {"message": "hello", "value": 42})
	var bytes: PackedByteArray = Protocol.encode_packet(packet)
	check("protocol.encode_non_empty", bytes.size() > 0)

	var decoded: Dictionary = Protocol.decode_packet(bytes)
	check("protocol.roundtrip_type", decoded.get("type", "") == "ping")
	check("protocol.roundtrip_seq", int(decoded.get("seq", -1)) == 7)
	var data: Dictionary = decoded.get("data", {})
	check("protocol.roundtrip_data", data.get("message", "") == "hello" and int(data.get("value", -1)) == 42)

	var garbage: Dictionary = Protocol.decode_packet("khong phai json".to_utf8_buffer())
	check("protocol.garbage_rejected", garbage.is_empty())

	var bad_bytes: PackedByteArray = Protocol.encode_packet({"type": "ping"})
	check("protocol.invalid_encode_rejected", bad_bytes.is_empty())


func _test_constants() -> void:
	check("constants.max_players_in_spec_range", SharedConstants.MAX_PLAYERS >= 20 and SharedConstants.MAX_PLAYERS <= 30)
	check("constants.room_full_players", SharedConstants.ROOM_FULL_PLAYERS == 20)
	var result: Dictionary = ConfigLoader.load_config("res://data/game_config.json")
	var cfg: Dictionary = result["config"]
	check("constants.tick_rate_matches_config", SharedConstants.TICK_RATE == int(cfg.get("tick_rate", -1)))
	check("constants.port_matches_config", SharedConstants.DEFAULT_SERVER_PORT == int(cfg.get("server_port", -1)))


func _test_main_scene() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check("main_scene.loads", scene != null)
	if scene == null:
		return
	var instance: Node = scene.instantiate()
	add_child(instance)
	await get_tree().process_frame
	await get_tree().process_frame

	var title: Label = instance.find_child("TitleLabel", true, false) as Label
	check("main_scene.title_text", title != null and title.text == SharedConstants.GAME_NAME)
	var build_label: Label = instance.find_child("BuildLabel", true, false) as Label
	check("main_scene.build_text", build_label != null and build_label.text == SharedConstants.BUILD_LABEL)
	var status: Label = instance.find_child("StatusLabel", true, false) as Label
	check("main_scene.status_config_ok", status != null and status.text.contains("cau hinh OK"))

	remove_child(instance)
	instance.queue_free()


# --- Muc 3: nhan vat / camera / dieu khien (physics headless) ---

func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _test_player_world() -> void:
	var scene: PackedScene = load("res://player_test.tscn")
	if scene == null:
		check("player_world.loads", false)
		return
	var world: Node = scene.instantiate()
	add_child(world)
	var player: CharacterBody3D = world.get("player")
	var provider: Node = world.get("input_provider")
	var rig: Node = world.get("camera_rig")
	var touch: Node = world.get("touch_controls")
	provider.set("fake_enabled", true)

	# (1) Roi tu spawn xuong dat va dung yen tren san.
	await _wait_physics(45)
	check("player.settled_on_floor", player.is_on_floor())
	var rest_y: float = player.global_position.y

	# (2) Tien thang theo huong camera mac dinh (yaw = 0 -> -Z) trong 30 frame
	# = 0.5 giay x 3.2 m/s = 1.6 m ky vong.
	var start: Vector3 = player.global_position
	provider.call("set_fake_move", Vector2(0.0, -1.0))
	await _wait_physics(30)
	var dz: float = player.global_position.z - start.z
	var dx: float = player.global_position.x - start.x
	check("player.forward_distance", dz >= -2.2 and dz <= -1.1)
	check("player.forward_no_strafe", absf(dx) < 0.05)

	# (3) Bo input -> dung lai ngay.
	provider.call("set_fake_move", Vector2.ZERO)
	await _wait_physics(10)
	var hvel: Vector2 = Vector2(player.velocity.x, player.velocity.z)
	check("player.stops_without_input", hvel.length() < 0.01)

	# (4) Input gia vuot gioi han bi kep do lon <= 1.
	provider.call("set_fake_move", Vector2(2.0, -2.0))
	var clamped_vec: Vector2 = provider.call("get_move_vector")
	check("provider.fake_move_clamped", clamped_vec.length() <= 1.001)

	# (5) Di cheo: huong khop vector (1, -1) chuan hoa.
	start = player.global_position
	provider.call("set_fake_move", Vector2(1.0, -1.0))
	await _wait_physics(30)
	dx = player.global_position.x - start.x
	dz = player.global_position.z - start.z
	check("player.diagonal_direction", dx > 0.7 and dz < -0.7 and absf(dx + dz) < 0.25)
	provider.call("set_fake_move", Vector2.ZERO)
	await _wait_physics(5)

	# (6) Tha tu tren cao: roi, cham dat, dung yen dung do cao nghi.
	player.global_position = Vector3(8.0, 5.0, 8.0)
	player.velocity = Vector3.ZERO
	# Cho 2 physics frame de trang thai san cu (truoc khi dich chuyen) bi
	# xoa - neu khong, is_on_floor() van con true du nhan vat dang o tren khong.
	await _wait_physics(2)
	var frames: int = 0
	while not player.is_on_floor() and frames < 180:
		await _wait_physics(1)
		frames += 1
	check("player.fall_lands_on_floor", player.is_on_floor())
	# Cho nhan vat on dinh han ve do cao nghi roi moi so voi rest_y o spawn
	# (khung dau tien cham dat chua phai do cao nghi cuoi cung).
	await _wait_physics(10)
	check("player.fall_rest_height", absf(player.global_position.y - rest_y) < 0.05)

	# (7) Nhay: roi khoi dat, len cao, roi xuong cham dat lai.
	provider.call("press_jump")
	var max_y: float = player.global_position.y
	var left_floor: bool = false
	for i in 45:
		await _wait_physics(1)
		max_y = maxf(max_y, player.global_position.y)
		if not player.is_on_floor():
			left_floor = true
	check("player.jump_rises", left_floor and max_y > rest_y + 0.35)
	frames = 0
	while not player.is_on_floor() and frames < 180:
		await _wait_physics(1)
		frames += 1
	check("player.jump_lands_again", player.is_on_floor())

	# (8) Joystick ao: day qua ban kinh -> knob bi kep dung ban kinh toi da,
	# vector vao provider co do lon 1; nha tay -> ve tam va dung.
	provider.set("fake_enabled", false)
	var base_center: Vector2 = touch.get("base_center")
	touch.call("set_joystick_from_position", base_center + Vector2(200.0, 0.0))
	var knob: Vector2 = touch.call("joystick_knob_offset")
	check("joystick.knob_clamped_to_radius",
		absf(knob.length() - SharedConstants.JOYSTICK_MAX_TRAVEL) < 0.01)
	var joy_vec: Vector2 = provider.call("get_move_vector")
	check("joystick.full_tilt_vector", joy_vec.length() > 0.99 and joy_vec.x > 0.99)
	touch.call("release_joystick")
	var knob_after: Vector2 = touch.call("joystick_knob_offset")
	var vec_after: Vector2 = provider.call("get_move_vector")
	check("joystick.release_recenters", knob_after == Vector2.ZERO and vec_after == Vector2.ZERO)

	# (9) Camera: keo phai -> yaw giam dung luong; pitch bi kep hai bien.
	provider.call("add_look_delta", Vector2(100.0, 0.0))
	await get_tree().process_frame
	await get_tree().process_frame
	var yaw_now: float = rig.get("yaw")
	check("camera.yaw_turns_right", yaw_now < -0.45 and yaw_now > -0.55)
	provider.call("add_look_delta", Vector2(0.0, 100000.0))
	await get_tree().process_frame
	await get_tree().process_frame
	var pitch_max: float = rig.get("pitch")
	check("camera.pitch_clamped_max",
		absf(pitch_max - deg_to_rad(SharedConstants.CAMERA_PITCH_MAX_DEG)) < 0.001)
	provider.call("add_look_delta", Vector2(0.0, -100000.0))
	await get_tree().process_frame
	await get_tree().process_frame
	var pitch_min: float = rig.get("pitch")
	check("camera.pitch_clamped_min",
		absf(pitch_min - deg_to_rad(SharedConstants.CAMERA_PITCH_MIN_DEG)) < 0.001)

	remove_child(world)
	world.queue_free()
