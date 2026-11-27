extends Node3D

## Scene choi 3D toi thieu cua Muc 3 (diem vao rieng, khong thay main.tscn):
##   godot --path client res://player_test.tscn
## Chi gom: mat dat phang tam (plane + StaticBody) de test di chuyen,
## nhan vat, camera nguoi thu ba, joystick + nut cam ung.
## Map khu pho that la Muc 4 - o day khong trang tri map.
##
## Quyet dinh nay va ly do giu nguyen main.tscn ghi o docs/MUC-3-NHAN-VAT.md.

var input_provider: InputProvider
var player: PlayerCharacter
var camera_rig: CameraRig
var touch_controls: TouchControls


func _ready() -> void:
	_build_environment()
	_build_ground()

	input_provider = InputProvider.new()
	input_provider.name = "InputProvider"
	add_child(input_provider)

	player = PlayerCharacter.new()
	player.name = "Player"
	player.input_provider = input_provider
	# Diem xuat phat lay tu config dung chung (spawn y = 1.0, roi xuong dat).
	var spawn: Vector3 = Vector3(0.0, 1.0, 0.0)
	var result: Dictionary = ConfigLoader.load_config("res://data/game_config.json")
	if result["ok"]:
		var s: Dictionary = result["config"]["spawn"]
		spawn = Vector3(float(s["x"]), float(s["y"]), float(s["z"]))
	player.position = spawn
	add_child(player)

	camera_rig = CameraRig.new()
	camera_rig.name = "CameraRig"
	camera_rig.input_provider = input_provider
	camera_rig.target = player
	add_child(camera_rig)
	player.camera_rig = camera_rig
	# Dat camera ngay sau lung nhan vat tu khung dau, tranh khung dau o goc mac dinh.
	camera_rig.global_position = player.global_position + Vector3(0.0, SharedConstants.CAMERA_HEIGHT, 0.0)

	touch_controls = TouchControls.new()
	touch_controls.name = "TouchControls"
	touch_controls.input_provider = input_provider
	add_child(touch_controls)

	_build_hud_label()


func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	sun.light_energy = 1.1
	add_child(sun)

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.35, 0.55, 0.8)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.75, 0.85)
	env.ambient_light_energy = 0.6
	we.environment = env
	add_child(we)


func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60.0, 1.0, 60.0)
	shape.shape = box
	shape.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(shape)

	var mi := MeshInstance3D.new()
	mi.name = "GroundMesh"
	var bm := BoxMesh.new()
	bm.size = Vector3(60.0, 1.0, 60.0)
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.45, 0.3)
	mi.material_override = mat
	mi.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(mi)

	add_child(body)


func _build_hud_label() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HudLayer"
	add_child(layer)
	var label := Label.new()
	label.name = "MucLabel"
	label.text = "MUC 3 - NHAN VAT (dat phang tam de test di chuyen)"
	label.position = Vector2(16.0, 12.0)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(label)
