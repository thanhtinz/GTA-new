class_name ConfigLoader
extends RefCounted

## Doc va kiem chung file cau hinh game (data/game_config.json).
## Kiem tra nhieu lop, sai lop nao bao loi ro lop do, khong crash:
##   Lop 1: file ton tai va doc duoc.
##   Lop 2: noi dung la JSON hop le, goc la Dictionary.
##   Lop 3: du cac truong bat buoc, dung kieu du lieu.
##   Lop 4: gia tri nam trong khoang cho phep theo dac ta Muc 1.
## Ket qua tra ve: {"ok": bool, "config": Dictionary, "errors": Array[String]}
## Khi ok = false, "config" la Dictionary rong va "errors" liet ke moi loi.

const REQUIRED_FIELDS: Array[String] = [
	"game_name", "max_players", "tick_rate", "server_port", "spawn",
]


static func load_config(path: String) -> Dictionary:
	var errors: Array[String] = []

	# Lop 1: file ton tai.
	if not FileAccess.file_exists(path):
		errors.append("Khong tim thay file cau hinh: " + path)
		return {"ok": false, "config": {}, "errors": errors}

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		errors.append("Khong mo duoc file cau hinh: " + path)
		return {"ok": false, "config": {}, "errors": errors}
	var text: String = file.get_as_text()

	# Lop 2: JSON hop le, goc la Dictionary.
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		errors.append("Noi dung cau hinh khong phai JSON object hop le")
		return {"ok": false, "config": {}, "errors": errors}
	var raw: Dictionary = parsed

	# Lop 3: du truong, dung kieu.
	for field in REQUIRED_FIELDS:
		if not raw.has(field):
			errors.append("Thieu truong bat buoc: " + field)
	if errors.size() > 0:
		return {"ok": false, "config": {}, "errors": errors}

	if typeof(raw["game_name"]) != TYPE_STRING or (raw["game_name"] as String).is_empty():
		errors.append("game_name phai la chuoi khac rong")
	if typeof(raw["max_players"]) != TYPE_FLOAT:
		errors.append("max_players phai la so")
	if typeof(raw["tick_rate"]) != TYPE_FLOAT:
		errors.append("tick_rate phai la so")
	if typeof(raw["server_port"]) != TYPE_FLOAT:
		errors.append("server_port phai la so")
	if typeof(raw["spawn"]) != TYPE_DICTIONARY:
		errors.append("spawn phai la object {x, y, z}")
	elif not _is_valid_spawn(raw["spawn"]):
		errors.append("spawn phai co x, y, z deu la so")
	if errors.size() > 0:
		return {"ok": false, "config": {}, "errors": errors}

	# JSON parse tra so thanh float; chuan hoa ve int cho cac truong nguyen.
	var config: Dictionary = {
		"game_name": raw["game_name"],
		"max_players": int(raw["max_players"]),
		"tick_rate": int(raw["tick_rate"]),
		"server_port": int(raw["server_port"]),
		"spawn": {
			"x": float(raw["spawn"]["x"]),
			"y": float(raw["spawn"]["y"]),
			"z": float(raw["spawn"]["z"]),
		},
	}

	# Lop 4: khoang gia tri theo dac ta Muc 1.
	if config["max_players"] < 1 or config["max_players"] > SharedConstants.MAX_PLAYERS:
		errors.append("max_players phai trong khoang 1..%d" % SharedConstants.MAX_PLAYERS)
	if config["tick_rate"] < 1 or config["tick_rate"] > 60:
		errors.append("tick_rate phai trong khoang 1..60")
	if config["server_port"] < 1024 or config["server_port"] > 65535:
		errors.append("server_port phai trong khoang 1024..65535")
	if errors.size() > 0:
		return {"ok": false, "config": {}, "errors": errors}

	return {"ok": true, "config": config, "errors": errors}


static func _is_valid_spawn(spawn: Dictionary) -> bool:
	for axis in ["x", "y", "z"]:
		if not spawn.has(axis):
			return false
		if typeof(spawn[axis]) != TYPE_FLOAT and typeof(spawn[axis]) != TYPE_INT:
			return false
	return true
