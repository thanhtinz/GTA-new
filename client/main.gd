extends Node

## Man hinh khung Muc 2: dung toan bo giao dien tu code trong _ready
## (tranh phu thuoc vao .tscn phuc tap). Chua co gameplay:
## nhan vat, map, xe, NPC va online la cac muc sau.

var status_label: Label


func _ready() -> void:
	_build_ui()
	_report_config_status()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.name = "Background"
	background.color = Color(0.07, 0.09, 0.13, 1.0)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	center.add_child(vbox)

	var title := Label.new()
	title.name = "TitleLabel"
	title.text = SharedConstants.GAME_NAME
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.24, 1.0))
	vbox.add_child(title)

	var build_label := Label.new()
	build_label.name = "BuildLabel"
	build_label.text = SharedConstants.BUILD_LABEL
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build_label.add_theme_font_size_override("font_size", 28)
	build_label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98, 1.0))
	vbox.add_child(build_label)

	var version_label := Label.new()
	version_label.name = "VersionLabel"
	version_label.text = "Phien ban " + SharedConstants.GAME_VERSION
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version_label.add_theme_font_size_override("font_size", 22)
	version_label.add_theme_color_override("font_color", Color(0.62, 0.68, 0.78, 1.0))
	vbox.add_child(version_label)

	status_label = Label.new()
	status_label.name = "StatusLabel"
	status_label.text = "Trang thai: dang nap cau hinh..."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color(0.55, 0.9, 0.6, 1.0))
	vbox.add_child(status_label)


func _report_config_status() -> void:
	var result: Dictionary = ConfigLoader.load_config("res://data/game_config.json")
	if result["ok"]:
		var cfg: Dictionary = result["config"]
		status_label.text = "Trang thai: cau hinh OK - phong %d nguoi, %d tick/giay, cong %d" % [
			cfg["max_players"], cfg["tick_rate"], cfg["server_port"]
		]
	else:
		status_label.text = "Trang thai: LOI CAU HINH - " + "; ".join(result["errors"])
		push_error("SA client: loi cau hinh: " + "; ".join(result["errors"]))
