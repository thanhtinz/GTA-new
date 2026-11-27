class_name PlayerCharacter
extends CharacterBody3D

## Nhan vat nguoi choi (Muc 3) - dung toan bo tu code, khong asset ngoai:
## capsule va cham + than/head/chan la mesh khoi don gian lam placeholder
## sach quyen. Mat nhan vat huong -Z (visier toi o phia -Z).
##
## Di chuyen doc qua InputProvider (khong doc Input truc tiep) va xoay
## theo huong camera (camera_rig.yaw). Moi thong so lay tu SharedConstants.

var input_provider: InputProvider
var camera_rig: CameraRig

var _body_root: Node3D


func _ready() -> void:
	floor_snap_length = 0.3
	_build_body()


func _build_body() -> void:
	var shape := CollisionShape3D.new()
	shape.name = "Collision"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.9, 0.0)
	add_child(shape)

	_body_root = Node3D.new()
	_body_root.name = "Body"
	add_child(_body_root)

	# Than: capsule xanh duong, tam o do cao 1.05.
	_add_mesh("Torso", _capsule_mesh(0.34, 1.5), Vector3(0.0, 1.05, 0.0),
		Color(0.16, 0.38, 0.85))
	# Dau: cau mau da, tam 1.92.
	_add_mesh("Head", _sphere_mesh(0.26), Vector3(0.0, 1.92, 0.0),
		Color(0.92, 0.72, 0.55))
	# Visier toi o mat truoc (-Z): dau hieu nhan huong nhan vat.
	_add_mesh("Visor", _box_mesh(Vector3(0.34, 0.09, 0.06)), Vector3(0.0, 1.95, -0.23),
		Color(0.08, 0.08, 0.1))
	# Hai chan: hop toi mau.
	_add_mesh("LegL", _box_mesh(Vector3(0.16, 0.6, 0.2)), Vector3(-0.13, 0.3, 0.0),
		Color(0.13, 0.13, 0.18))
	_add_mesh("LegR", _box_mesh(Vector3(0.16, 0.6, 0.2)), Vector3(0.13, 0.3, 0.0),
		Color(0.13, 0.13, 0.18))


func _add_mesh(mesh_name: String, mesh: Mesh, pos: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.name = mesh_name
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	mi.position = pos
	_body_root.add_child(mi)


func _capsule_mesh(radius: float, height: float) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	return m


func _sphere_mesh(radius: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	return m


func _box_mesh(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


func _physics_process(delta: float) -> void:
	var move_vec: Vector2 = Vector2.ZERO
	var running: bool = false
	if input_provider != null:
		move_vec = input_provider.get_move_vector()
		running = input_provider.is_running()

	var cam_yaw: float = 0.0
	if camera_rig != null:
		cam_yaw = camera_rig.yaw

	# Vector input (x: phai, y: lui) -> huong the gioi theo goc camera.
	var raw_dir: Vector3 = Vector3(move_vec.x, 0.0, move_vec.y).rotated(Vector3.UP, cam_yaw)
	var strength: float = clampf(raw_dir.length(), 0.0, 1.0)

	if strength > 0.001:
		var dir: Vector3 = raw_dir.normalized()
		var speed: float = SharedConstants.PLAYER_RUN_SPEED if running else SharedConstants.PLAYER_WALK_SPEED
		velocity.x = dir.x * speed * strength
		velocity.z = dir.z * speed * strength
		# Than xoay ve huong di chuyen; mat nhan vat la -Z nen cong thuc
		# goc la atan2(-x, -z). Lerp theo goc ngan nhat cho muot.
		var target_yaw: float = atan2(-dir.x, -dir.z)
		var t: float = clampf(SharedConstants.PLAYER_TURN_RATE * delta, 0.0, 1.0)
		rotation.y = lerp_angle(rotation.y, target_yaw, t)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	# Trong luc va nhay.
	if is_on_floor():
		if velocity.y < 0.0:
			velocity.y = -0.1
		if input_provider != null and input_provider.consume_jump_requested():
			velocity.y = SharedConstants.PLAYER_JUMP_VELOCITY
	else:
		velocity.y -= SharedConstants.PLAYER_GRAVITY * delta
		# Van tieu thu lenh nhay thua khi dang o tren khong de khong
		# nhay doi luc cham dat ngoai y muon.
		if input_provider != null:
			input_provider.consume_jump_requested()

	move_and_slide()
