extends Node

## Chup man hinh scene 3D Muc 3 de kiem chung bang mat.
## Chay (can man hinh ao Xvfb, khong dung --headless):
##   xvfb-run -a godot --path client --resolution 1280x720 res://tools/capture_player.tscn
## Anh luu ve docs/shots/muc3-character.png o goc repo.

const OUTPUT_RELATIVE: String = "../docs/shots/muc3-character.png"


func _ready() -> void:
	var scene: PackedScene = load("res://player_test.tscn")
	if scene == null:
		push_error("CapturePlayer: khong nap duoc res://player_test.tscn")
		get_tree().quit(1)
		return
	add_child(scene.instantiate())
	# Cho nhan vat roi cham dat va camera on dinh sau lung.
	for i in 60:
		await get_tree().physics_frame
	for i in 5:
		await get_tree().process_frame

	var image: Image = get_viewport().get_texture().get_image()
	var output_path: String = ProjectSettings.globalize_path("res://") + OUTPUT_RELATIVE
	var err: Error = image.save_png(output_path)
	if err != OK:
		push_error("CapturePlayer: luu anh that bai, ma loi " + str(err))
		get_tree().quit(1)
		return
	print("CAPTURE OK: " + output_path + " (" + str(image.get_width()) + "x" + str(image.get_height()) + ")")
	get_tree().quit(0)
