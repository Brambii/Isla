class_name Player
extends Node3D
## Personaje: movimiento normalizado, salto con gravedad, cámara suavizada con dt
## y animación por cuadros clave (AnimationPlayer). Unidades 3 y 5.

const WALK_SPEED := 6.0
const RUN_SPEED := 10.0
const GRAVITY := -28.0
const JUMP_SPEED := 10.0
const MAX_RADIUS := 24.0
const CAM_OFFSET := Vector3(0.0, 7.0, 10.0)
const CAM_SMOOTH := 5.0

var camera: Camera3D
var active := true
var invuln := 0.0
var vel_y := 0.0
var on_ground := true

var _model: Node3D
var _anim: AnimationPlayer
var _limbs: Array[Node3D] = []


func _ready() -> void:
	_build_model()
	_build_animation()


func _process(delta: float) -> void:
	if active:
		_move(delta)
	if invuln > 0.0:
		invuln -= delta
		_model.visible = int(invuln * 12.0) % 2 == 0
	else:
		_model.visible = true
	_follow_camera(delta)


func _move(delta: float) -> void:
	var input := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	# Normalizado: en diagonal el vector mide 1, no 1.41
	if input.length() > 0.0:
		input = input.normalized()
	var speed := RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	position.x += input.x * speed * delta
	position.z += input.y * speed * delta
	var flat := Vector2(position.x, position.z)
	if flat.length() > MAX_RADIUS:
		flat = flat.normalized() * MAX_RADIUS
		position.x = flat.x
		position.z = flat.y

	# Salto con gravedad: v += g*dt ; y += v*dt (no depende de los FPS)
	var ground := Terrain.height_at(position.x, position.z)
	if on_ground and Input.is_key_pressed(KEY_SPACE):
		vel_y = JUMP_SPEED
		on_ground = false
	if on_ground:
		position.y = ground
	else:
		vel_y += GRAVITY * delta
		position.y += vel_y * delta
		if position.y <= ground and vel_y <= 0.0:
			position.y = ground
			vel_y = 0.0
			on_ground = true

	# Girar el modelo hacia donde camina
	if input.length() > 0.0:
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(-input.x, -input.y), 1.0 - exp(-12.0 * delta))

	# Animación: caminar (la velocidad de la animación sigue la velocidad del personaje)
	if input.length() > 0.0 and on_ground:
		if not _anim.is_playing():
			_anim.play("walk")
		_anim.speed_scale = speed / WALK_SPEED
	elif _anim.is_playing():
		_anim.stop()
		for l in _limbs:
			l.rotation.x = 0.0


func _follow_camera(delta: float) -> void:
	if camera == null:
		return
	# Suavizado independiente de los FPS: t = 1 - e^(-k*dt)
	var target := position + CAM_OFFSET
	camera.global_position = camera.global_position.lerp(target, 1.0 - exp(-CAM_SMOOTH * delta))
	camera.look_at(position + Vector3(0.0, 1.2, 0.0))


func snap_camera() -> void:
	camera.global_position = position + CAM_OFFSET
	camera.look_at(position + Vector3(0.0, 1.2, 0.0))


func hit(from: Vector3) -> void:
	invuln = 1.5
	var away := (position - from)
	away.y = 0.0
	if away.length() > 0.01:
		position += away.normalized() * 2.5


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.7
	return m


func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.position = pos
	mi.material_override = _mat(color)
	parent.add_child(mi)


func _limb(limb_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var pivot := Node3D.new()
	pivot.name = limb_name
	pivot.position = pos
	_box(pivot, Vector3(0.0, -size.y / 2.0, 0.0), size, color)
	_model.add_child(pivot)
	_limbs.append(pivot)


func _build_model() -> void:
	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)
	var skin := Color(0.95, 0.75, 0.6)
	_box(_model, Vector3(0.0, 1.0, 0.0), Vector3(0.6, 0.8, 0.35), Color(0.2, 0.4, 0.9))
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.56
	head.mesh = sm
	head.position = Vector3(0.0, 1.7, 0.0)
	head.material_override = _mat(skin)
	_model.add_child(head)
	_box(_model, Vector3(0.0, 1.68, -0.3), Vector3(0.1, 0.1, 0.1), Color(0.9, 0.5, 0.4))
	_limb("ArmL", Vector3(-0.45, 1.35, 0.0), Vector3(0.18, 0.6, 0.18), skin)
	_limb("ArmR", Vector3(0.45, 1.35, 0.0), Vector3(0.18, 0.6, 0.18), skin)
	_limb("LegL", Vector3(-0.17, 0.6, 0.0), Vector3(0.22, 0.6, 0.22), Color(0.15, 0.15, 0.3))
	_limb("LegR", Vector3(0.17, 0.6, 0.0), Vector3(0.22, 0.6, 0.22), Color(0.15, 0.15, 0.3))


## Animación por cuadros clave: piernas y brazos oscilan en rotation.x, en contrafase.
func _build_animation() -> void:
	_anim = AnimationPlayer.new()
	_anim.name = "AnimationPlayer"
	add_child(_anim)
	var a := Animation.new()
	a.length = 0.8
	a.loop_mode = Animation.LOOP_LINEAR
	_swing(a, "Model/LegL:rotation:x", 0.8)
	_swing(a, "Model/LegR:rotation:x", -0.8)
	_swing(a, "Model/ArmL:rotation:x", -0.6)
	_swing(a, "Model/ArmR:rotation:x", 0.6)
	var lib := AnimationLibrary.new()
	lib.add_animation("walk", a)
	_anim.add_animation_library("", lib)


func _swing(a: Animation, path: String, amp: float) -> void:
	var tr := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(tr, NodePath(path))
	a.track_insert_key(tr, 0.0, amp)
	a.track_insert_key(tr, 0.4, -amp)
	a.track_insert_key(tr, 0.8, amp)
	a.track_set_interpolation_type(tr, Animation.INTERPOLATION_CUBIC)
