class_name Terrain
extends MeshInstance3D
## Terreno de la isla construido a mano con ArrayMesh (Unidad 3).

const SIZE := 64.0
const RES := 64
const ISLAND_R := 28.0


## Altura del terreno en (x, z). La usan el mesh, el personaje, los objetos y los obstáculos.
static func height_at(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var fall := smoothstep(0.0, 0.6, clampf(1.0 - r / ISLAND_R, 0.0, 1.0))
	var h := 2.5 + 1.5 * sin(x * 0.2) * cos(z * 0.17) + 0.6 * sin(x * 0.45 + z * 0.3)
	return h * fall - 0.4


func _ready() -> void:
	mesh = _build_mesh()
	material_override = _make_material()


func _build_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var step := SIZE / RES
	var e := 0.1
	for iz in RES + 1:
		for ix in RES + 1:
			var x := -SIZE / 2.0 + ix * step
			var z := -SIZE / 2.0 + iz * step
			var y := height_at(x, z)
			verts.append(Vector3(x, y, z))
			# Normal por diferencias finitas: n = (-dh/dx, 1, -dh/dz) normalizada
			var n := Vector3(
				height_at(x - e, z) - height_at(x + e, z),
				2.0 * e,
				height_at(x, z - e) - height_at(x, z + e)).normalized()
			normals.append(n)
			colors.append(_color_for(y, n))
			uvs.append(Vector2(ix, iz) / RES * 10.0)
	for iz in RES:
		for ix in RES:
			var a := iz * (RES + 1) + ix
			var b := a + 1
			var c := a + RES + 1
			var d := c + 1
			# Godot usa el sentido horario como cara frontal
			indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


func _color_for(y: float, n: Vector3) -> Color:
	if y < 0.5:
		return Color(0.86, 0.78, 0.5) # arena
	if n.y < 0.8:
		return Color(0.5, 0.48, 0.45) # roca en pendientes
	return Color(0.25, 0.6, 0.25).lerp(Color(0.45, 0.7, 0.3), clampf((y - 0.5) / 3.0, 0.0, 1.0)) # pasto


func _make_material() -> StandardMaterial3D:
	# Textura generada: ruido gris que se multiplica por el color de vértice
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for py in 128:
		for px in 128:
			var v := 0.75 + 0.25 * rng.randf()
			img.set_pixel(px, py, Color(v, v, v))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.roughness = 0.9
	mat.metallic = 0.0
	return mat
