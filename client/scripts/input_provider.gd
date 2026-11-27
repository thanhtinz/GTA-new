class_name InputProvider
extends Node

## Lop gop input dung chung cho nhan vat va camera (Muc 3).
## Moi nguon deu di qua day, nhan vat/camera khong doc Input truc tiep:
##   - Ban phim desktop: WASD di chuyen, Space nhay, Shift chay.
##   - Cam ung mobile: TouchControls goi set_touch_move / set_touch_run /
##     press_jump / add_look_delta.
##   - Test headless: bat fake_enabled roi bom input gia bang cac ham
##     set_fake_* / press_jump / add_look_delta; nguon that bi bo qua.
##
## Quy uoc vector di chuyen (Vector2):
##   x > 0 = sang phai, y < 0 = tien len (theo huong camera), y > 0 = lui.
##   Do lon luon bi kep <= 1 o moi duong ra.

var fake_enabled: bool = false

var _fake_move: Vector2 = Vector2.ZERO
var _fake_run: bool = false
var _touch_move: Vector2 = Vector2.ZERO
var _touch_run: bool = false
var _jump_queued: bool = false
var _look_delta: Vector2 = Vector2.ZERO
var _space_was_pressed: bool = false


func _process(_delta: float) -> void:
	if fake_enabled:
		return
	# Bat canh len cua phim Space de xep hang mot lan nhay.
	var space_now: bool = Input.is_physical_key_pressed(KEY_SPACE)
	if space_now and not _space_was_pressed:
		_jump_queued = true
	_space_was_pressed = space_now


func get_move_vector() -> Vector2:
	if fake_enabled:
		return _fake_move.limit_length(1.0)
	var v: Vector2 = _touch_move
	var kx: float = 0.0
	var ky: float = 0.0
	if Input.is_physical_key_pressed(KEY_D):
		kx += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		kx -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		ky += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		ky -= 1.0
	v += Vector2(kx, ky)
	return v.limit_length(1.0)


func is_running() -> bool:
	if fake_enabled:
		return _fake_run
	if _touch_run:
		return true
	return Input.is_physical_key_pressed(KEY_SHIFT)


## Nhan vat goi mot lan moi physics frame; tra true dung mot lan cho moi
## lan bam (nut cam ung, phim Space, hoac input gia trong test).
func consume_jump_requested() -> bool:
	var was: bool = _jump_queued
	_jump_queued = false
	return was


func press_jump() -> void:
	_jump_queued = true


func add_look_delta(delta_px: Vector2) -> void:
	_look_delta += delta_px


## Camera goi moi frame de lay va xoa phan xoay tich luy.
func consume_look_delta() -> Vector2:
	var d: Vector2 = _look_delta
	_look_delta = Vector2.ZERO
	return d


# --- Nguon cam ung (TouchControls goi) ---

func set_touch_move(v: Vector2) -> void:
	_touch_move = v.limit_length(1.0)


func set_touch_run(on: bool) -> void:
	_touch_run = on


# --- Input gia cho test headless ---

func set_fake_move(v: Vector2) -> void:
	_fake_move = v


func set_fake_run(on: bool) -> void:
	_fake_run = on
