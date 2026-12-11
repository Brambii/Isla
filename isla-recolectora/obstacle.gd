class_name Obstacle
extends Node3D
## Obstáculo que recorre una curva Bézier (ida y vuelta) o B-spline cerrada (Unidad 2).

enum Kind { BEZIER, BSPLINE }

var kind := Kind.BEZIER
var points: Array[Vector3] = []
var speed := 0.2 # Bézier: t por segundo. B-spline: tramos por segundo.
var radius := 1.1

var _s := 0.0
var _body: Node3D


func _ready() -> void:
	_body = Node3D.new()
	add_child(_body)
	var sphere := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sphere.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.1, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(0.6, 0.0, 0.0)
	mat.roughness = 0.4
	sphere.material_override = mat
	_body.add_child(sphere)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = radius * 1.05
	tm.outer_radius = radius * 1.5
	ring.mesh = tm
	ring.material_override = mat
	_body.add_child(ring)
	_update_position()


func _process(delta: float) -> void:
	_s += speed * delta
	_update_position()
	_body.rotation.y += 3.0 * delta
	_body.rotation.x += 1.5 * delta


func _update_position() -> void:
	var p: Vector3
	if kind == Kind.BEZIER:
		p = Curves.bezier(points[0], points[1], points[2], points[3], pingpong(_s, 1.0))
	else:
		p = Curves.bspline_closed(points, _s)
	p.y = Terrain.height_at(p.x, p.z) + radius
	position = p
