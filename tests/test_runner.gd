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
const EXPECTED_CHECKS: int = 23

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
