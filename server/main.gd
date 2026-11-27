extends Node

## Khung server Muc 2: khoi dong, in log cau hinh, san sang cho Muc 8.
## Chua mo cong mang va chua dong bo nguoi choi (Muc 8).
## Chay kiem tra nhanh: godot --headless --path server -- --self-test
## (che do self-test in log xong tu thoat; khong co co nay server chay cho).

var _self_test: bool = false


func _ready() -> void:
	_self_test = "--self-test" in OS.get_cmdline_user_args()

	var result: Dictionary = ConfigLoader.load_config("res://data/game_config.json")
	var port: int = SharedConstants.DEFAULT_SERVER_PORT
	var tick_rate: int = SharedConstants.TICK_RATE
	var max_players: int = SharedConstants.MAX_PLAYERS
	if result["ok"]:
		var cfg: Dictionary = result["config"]
		port = cfg["server_port"]
		tick_rate = cfg["tick_rate"]
		max_players = cfg["max_players"]
	else:
		push_warning("SA server: dung cau hinh mac dinh tu shared/constants.gd. Loi doc game_config.json: " + "; ".join(result["errors"]))

	print("[SA-SERVER] %s server v%s dang khoi dong..." % [SharedConstants.GAME_NAME, SharedConstants.GAME_VERSION])
	print("[SA-SERVER] Cong cau hinh: %d | Tick rate: %d/giay | Phong toi da: %d nguoi" % [port, tick_rate, max_players])
	print("[SA-SERVER] Trang thai: KHUNG MUC 2 SAN SANG (dong bo online la Muc 8)")

	if _self_test:
		print("[SA-SERVER] Self-test: boot OK, thoat.")
		get_tree().quit(0)
