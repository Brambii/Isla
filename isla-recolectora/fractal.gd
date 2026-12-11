class_name Fractal
extends Node3D
## Árboles fractales: cada rama genera 2 ramas hijas más cortas y delgadas (regla recursiva).
## Con max_depth = n hay 2^(n+1) - 1 ramas por árbol.

@export var max_depth := 5

var _branches: Array[Transform3D] = []
var _leaves: Array[Transform3D] = []


func plant(pos: Vector3, rng: RandomNumberGenerator, size: float) -> void:
	_grow(pos, Vector3.UP, size, 0.18 * size, max_depth, rng.randf() * TAU)


## Regla recursiva: dibuja una rama y, si queda profundidad, llama a _grow dos veces.
func _grow(origin: Vector3, dir: Vector3, length: float, thick: float, depth: int, phi: float) -> void:
	var bs := Basis(Quaternion(Vector3.UP, dir)).scaled_local(Vector3(thick, length, thick))
	_branches.append(Transform3D(bs, origin + dir * length * 0.5))
	var tip := origin + dir * length
	if depth == 0:
		_leaves.append(Transform3D(Basis.from_scale(Vector3.ONE * length * 1.8), tip))
		return
	var axis := dir.cross(Vector3.RIGHT)
	if axis.length() < 0.01:
		axis = dir.cross(Vector3.FORWARD)
	axis = axis.normalized()
	for k in 2:
		var angle := 0.55 if k == 0 else -0.55
		var d := dir.rotated(axis, angle).rotated(dir, phi)
		_grow(tip, d, length * 0.72, thick * 0.7, depth - 1, phi + 1.7)


## Convierte todas las ramas y hojas en dos MultiMesh (2 draw calls para todos los árboles).
func finish() -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.5
	cyl.bottom_radius = 0.5
	cyl.height = 1.0
	cyl.radial_segments = 6
	cyl.rings = 1
	cyl.material = _mat(Color(0.4, 0.26, 0.15))
	var leaf := SphereMesh.new()
	leaf.radius = 0.5
	leaf.height = 1.0
	leaf.radial_segments = 8
	leaf.rings = 4
	leaf.material = _mat(Color(0.2, 0.65, 0.3))
	_add_multi(_branches, cyl)
	_add_multi(_leaves, leaf)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m


func _add_multi(xforms: Array[Transform3D], m: Mesh) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	add_child(mi)
