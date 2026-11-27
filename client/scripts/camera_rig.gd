class_name CameraRig
extends Node3D

## Camera nguoi thu ba (Muc 3): rig bam theo nhan vat o do cao CAMERA_HEIGHT,
## YawPivot xoay ngang, PitchPivot xoay doc, SpringArm3D giu khoang cach va
## tu rut ngan khi gap vat can (ke ca mat dat) de camera khong chui xuong dat.
##
## Quy uoc xoay (doc InputProvider.consume_look_delta, don vi pixel):
##   keo sang phai (dx > 0) -> yaw giam (camera vong sang phai quanh nhan vat)
##   keo len (dy < 0) -> pitch giam (camera len cao, nhin xuong)
## Pitch luon bi kep trong [CAMERA_PITCH_MIN_DEG, CAMERA_PITCH_MAX_DEG].

var input_provider: InputProvider
var target: Node3D

var yaw: float = 0.0
var pitch: float = deg_to_rad(SharedConstants.CAMERA_PITCH_START_DEG)

var _yaw_pivot: Node3D
var _pitch_pivot: Node3D
var _spring_arm: SpringArm3D
var camera: Camera3D


func _ready() -> void:
	_yaw_pivot = Node3D.new()
	_yaw_pivot.name = "YawPivot"
	add_child(_yaw_pivot)

	_pitch_pivot = Node3D.new()
	_pitch_pivot.name = "PitchPivot"
	_yaw_pivot.add_child(_pitch_pivot)

	_spring_arm = SpringArm3D.new()
	_spring_arm.name = "SpringArm"
	_spring_arm.spring_length = SharedConstants.CAMERA_ARM_LENGTH
	_spring_arm.margin = 0.3
	_pitch_pivot.add_child(_spring_arm)

	camera = Camera3D.new()
	camera.name = "Camera3D"
	_spring_arm.add_child(camera)

	_apply_rotation()


func _process(_delta: float) -> void:
	if input_provider != null:
		var d: Vector2 = input_provider.consume_look_delta()
		if d != Vector2.ZERO:
			yaw -= d.x * SharedConstants.LOOK_SENSITIVITY
			pitch = clampf(
				pitch + d.y * SharedConstants.LOOK_SENSITIVITY,
				deg_to_rad(SharedConstants.CAMERA_PITCH_MIN_DEG),
				deg_to_rad(SharedConstants.CAMERA_PITCH_MAX_DEG)
			)
	_apply_rotation()


func _physics_process(_delta: float) -> void:
	if target != null:
		global_position = target.global_position + Vector3(0.0, SharedConstants.CAMERA_HEIGHT, 0.0)


func _apply_rotation() -> void:
	if _yaw_pivot != null:
		_yaw_pivot.rotation.y = yaw
	if _pitch_pivot != null:
		_pitch_pivot.rotation.x = pitch
