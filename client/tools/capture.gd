extends Node

## Chup man hinh khung client de kiem chung bang mat (Muc 2).
## Chay (can man hinh ao Xvfb, khong dung --headless):
##   xvfb-run -a godot --path client res://tools/capture.tscn
## Anh luu ve docs/shots/muc2-client.png o goc repo.

const OUTPUT_RELATIVE: String = "../docs/shots/muc2-client.png"


func _ready() -> void:
	var scene: PackedScene = load("res://main.tscn")
	if scene == null:
		push_error("Capture: khong nap duoc res://main.tscn")
		get_tree().quit(1)
		return
	add_child(scene.instantiate())
	# Cho UI dung xong va it nhat mot khung hinh duoc ve.
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var image: Image = get_viewport().get_texture().get_image()
	var output_path: String = ProjectSettings.globalize_path("res://") + OUTPUT_RELATIVE
	var err: Error = image.save_png(output_path)
	if err != OK:
		push_error("Capture: luu anh that bai, ma loi " + str(err))
		get_tree().quit(1)
		return
	print("CAPTURE OK: " + output_path + " (" + str(image.get_width()) + "x" + str(image.get_height()) + ")")
	get_tree().quit(0)
