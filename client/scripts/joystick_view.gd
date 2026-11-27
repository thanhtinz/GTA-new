class_name JoystickView
extends Control

## Lop ve joystick ao (base + knob) bang _draw, khong dung anh ngoai.
## TouchControls cap nhat base_center va knob_offset; view chi ve lai.

var base_center: Vector2 = Vector2.ZERO
var knob_offset: Vector2 = Vector2.ZERO:
	set(value):
		knob_offset = value
		queue_redraw()
var base_radius: float = SharedConstants.JOYSTICK_BASE_RADIUS
var knob_radius: float = 34.0


func _ready() -> void:
	# Nhan moi su kien o lop duoi (TouchControls xu ly qua _input).
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	if base_center == Vector2.ZERO:
		return
	draw_circle(base_center, base_radius, Color(1, 1, 1, 0.10))
	draw_arc(base_center, base_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.45), 3.0)
	draw_circle(base_center + knob_offset, knob_radius, Color(1, 1, 1, 0.38))
	draw_arc(base_center + knob_offset, knob_radius, 0.0, TAU, 40, Color(1, 1, 1, 0.7), 2.0)
