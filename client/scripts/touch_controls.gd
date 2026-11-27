class_name TouchControls
extends CanvasLayer

## Dieu khien cam ung mobile (Muc 3), dung toan bo tu code:
##   - Joystick ao ben trai: cham trong vung nen thi dieu khien,
##     knob bi kep trong JOYSTICK_MAX_TRAVEL, nha tay knob ve tam va
##     nhan vat dung lai.
##   - Nut NHAY ben phai duoi: bam la xep hang mot lan nhay.
##   - Nut CHAY ben phai: che do TOGGLE (bam mot lan = chay, bam lai = di bo)
##     - da chon toggle vi giu nut vua chay vua lai joystick rat kho tren mobile.
##   - Vuot o vung con lai (nua phai) = xoay camera.
## Chuot (desktop) dung chung duong xu ly nay: giu keo o vung trai la
## joystick, keo o vung phai la xoay camera; phim WASD/Space/Shift van
## dung duoc song song qua InputProvider.
##
## Moi ket qua deu day vao InputProvider, lop nay khong cham vao nhan vat.

const MOUSE_INDEX: int = -1

var input_provider: InputProvider

var base_center: Vector2 = Vector2.ZERO

var _view: JoystickView
var _jump_button: Button
var _run_button: Button
var _joy_touch: int = -999  # -999 = khong co nguon nao dang giu joystick
var _look_touch: int = -999
var _look_last_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	base_center = Vector2(130.0, size.y - 140.0)

	_view = JoystickView.new()
	_view.name = "JoystickView"
	_view.base_center = base_center
	add_child(_view)

	_run_button = _make_button("CHAY", Rect2(size.x - 300.0, size.y - 130.0, 110.0, 80.0))
	_run_button.toggle_mode = true
	_run_button.toggled.connect(_on_run_toggled)

	_jump_button = _make_button("NHAY", Rect2(size.x - 170.0, size.y - 140.0, 130.0, 100.0))
	_jump_button.pressed.connect(_on_jump_pressed)


func _make_button(text: String, rect: Rect2) -> Button:
	var b := Button.new()
	b.name = "Btn" + text
	b.text = text
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size", 26)
	add_child(b)
	return b


func _on_jump_pressed() -> void:
	if input_provider != null:
		input_provider.press_jump()


func _on_run_toggled(on: bool) -> void:
	if input_provider != null:
		input_provider.set_touch_run(on)
	_run_button.modulate = Color(1.0, 0.85, 0.3) if on else Color.WHITE


# --- API joystick (dung chung cho _input va test headless) ---

## Dat joystick theo vi tri cham tuyet doi tren man hinh.
func set_joystick_from_position(pos: Vector2) -> void:
	var raw: Vector2 = pos - base_center
	var clamped: Vector2 = raw.limit_length(SharedConstants.JOYSTICK_MAX_TRAVEL)
	if _view != null:
		_view.knob_offset = clamped
	if input_provider != null:
		input_provider.set_touch_move(clamped / SharedConstants.JOYSTICK_MAX_TRAVEL)


func release_joystick() -> void:
	_joy_touch = -999
	if _view != null:
		_view.knob_offset = Vector2.ZERO
	if input_provider != null:
		input_provider.set_touch_move(Vector2.ZERO)


func joystick_knob_offset() -> Vector2:
	if _view == null:
		return Vector2.ZERO
	return _view.knob_offset


# --- Xu ly dau vao ---

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		if t.pressed:
			_handle_press(t.index, t.position)
		else:
			_handle_release(t.index)
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event
		_handle_drag(d.index, d.position, d.relative)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_handle_press(MOUSE_INDEX, mb.position)
			else:
				_handle_release(MOUSE_INDEX)
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		_handle_drag(MOUSE_INDEX, mm.position, mm.relative)


func _handle_press(index: int, pos: Vector2) -> void:
	if _is_on_button(pos):
		return
	if pos.distance_to(base_center) <= SharedConstants.JOYSTICK_BASE_RADIUS + 30.0 and _joy_touch == -999:
		_joy_touch = index
		set_joystick_from_position(pos)
	elif _look_touch == -999:
		_look_touch = index
		_look_last_pos = pos


func _handle_release(index: int) -> void:
	if index == _joy_touch:
		release_joystick()
	if index == _look_touch:
		_look_touch = -999


func _handle_drag(index: int, pos: Vector2, relative: Vector2) -> void:
	if index == _joy_touch:
		set_joystick_from_position(pos)
	elif index == _look_touch:
		if input_provider != null:
			input_provider.add_look_delta(relative)
		_look_last_pos = pos


func _is_on_button(pos: Vector2) -> bool:
	if _jump_button != null and _jump_button.get_global_rect().has_point(pos):
		return true
	if _run_button != null and _run_button.get_global_rect().has_point(pos):
		return true
	return false
