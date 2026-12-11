extends Node3D
## Arma la isla y controla las reglas: objetos, obstáculos, colisiones y estados.

const TOTAL_ITEMS := 12
const TIME_LIMIT := 90.0
const LIVES := 3

var player: Player
var hud: HUD
var items: Array[Node3D] = []
var obstacles: Array[Obstacle] = []
var score := 0
var lives := LIVES
var time_left := TIME_LIMIT
var state := HUD.PLAYING
var _t := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	_make_environment()
	var terrain := Terrain.new()
	terrain.name = "Terrain"
	add_child(terrain)
	_make_water()
	_make_trees(rng)
	_make_items(rng)
	_make_obstacles()
	_make_player()
	_make_hud()


func _process(delta: float) -> void:
	_t += delta
	for i in items.size():
		var it := items[i]
		it.rotation.y += 2.0 * delta
		it.position.y = float(it.get_meta("base_y")) + 0.15 * sin(_t * 3.0 + i)

	if Input.is_key_pressed(KEY_R):
		get_tree().reload_current_scene()
		return

	if state == HUD.PLAYING:
		time_left -= delta
		var chest := player.position + Vector3(0.0, 0.9, 0.0)
		# Recoger objetos (distancia entre centros < 1.3)
		for i in range(items.size() - 1, -1, -1):
			if chest.distance_to(items[i].position) < 1.3:
				items[i].queue_free()
				items.remove_at(i)
				score += 1
		# Choque con obstáculos (suma de radios)
		for ob in obstacles:
			if player.invuln <= 0.0 and chest.distance_to(ob.position) < ob.radius + 0.45:
				lives -= 1
				player.hit(ob.position)
		if score >= TOTAL_ITEMS:
			_end(HUD.WON)
		elif lives <= 0 or time_left <= 0.0:
			_end(HUD.LOST)

	hud.score = score
	hud.total = TOTAL_ITEMS
	hud.time_left = maxf(time_left, 0.0)
	hud.time_total = TIME_LIMIT
	hud.lives = maxi(lives, 0)
	hud.state = state


func _end(new_state: int) -> void:
	state = new_state
	player.active = false
	for ob in obstacles:
		ob.set_process(false)


func _make_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	# Sol: luz direccional con sombras
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)


func _make_water() -> void:
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120.0, 120.0)
	pm.subdivide_width = 120
	pm.subdivide_depth = 120
	water.mesh = pm
	var sm := ShaderMaterial.new()
	sm.shader = load("res://water.gdshader")
	water.material_override = sm
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)


func _make_trees(rng: RandomNumberGenerator) -> void:
	var fractal := Fractal.new()
	fractal.name = "Fractal"
	fractal.max_depth = 5
	add_child(fractal)
	var planted := 0
	while planted < 14:
		var a := rng.randf() * TAU
		var r := rng.randf_range(6.0, 23.0)
		var x := cos(a) * r
		var z := sin(a) * r
		var h := Terrain.height_at(x, z)
		if h > 0.9:
			fractal.plant(Vector3(x, h, z), rng, rng.randf_range(1.6, 2.4))
			planted += 1
	fractal.finish()


func _make_items(rng: RandomNumberGenerator) -> void:
	var tm := TorusMesh.new()
	tm.inner_radius = 0.2
	tm.outer_radius = 0.45
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.1)
	mat.metallic = 0.8
	mat.roughness = 0.3
	mat.emission_enabled = true
	mat.emission = Color(0.5, 0.35, 0.0)
	var placed := 0
	while placed < TOTAL_ITEMS:
		var a := rng.randf() * TAU
		var r := rng.randf_range(3.0, 22.0)
		var x := cos(a) * r
		var z := sin(a) * r
		var h := Terrain.height_at(x, z)
		if h < 0.7:
			continue
		var item := Node3D.new()
		item.position = Vector3(x, h + 0.9, z)
		item.set_meta("base_y", h + 0.9)
		var mi := MeshInstance3D.new()
		mi.mesh = tm
		mi.material_override = mat
		mi.rotation.x = PI / 2.0 # de pie, como moneda
		item.add_child(mi)
		add_child(item)
		items.append(item)
		placed += 1


func _make_obstacles() -> void:
	var o1 := Obstacle.new()
	o1.kind = Obstacle.Kind.BEZIER
	o1.points.assign([Vector3(-16, 0, -8), Vector3(-4, 0, -20), Vector3(6, 0, 12), Vector3(16, 0, 2)])
	o1.speed = 0.18
	var o2 := Obstacle.new()
	o2.kind = Obstacle.Kind.BEZIER
	o2.points.assign([Vector3(14, 0, -14), Vector3(0, 0, -4), Vector3(-10, 0, 4), Vector3(-14, 0, 14)])
	o2.speed = 0.22
	var o3 := Obstacle.new()
	o3.kind = Obstacle.Kind.BSPLINE
	o3.points.assign([Vector3(12, 0, 0), Vector3(6, 0, 10), Vector3(-6, 0, 12), Vector3(-12, 0, 2), Vector3(-5, 0, -10), Vector3(7, 0, -11)])
	o3.speed = 0.6
	for ob in [o1, o2, o3]:
		add_child(ob)
		obstacles.append(ob)


func _make_player() -> void:
	player = Player.new()
	player.name = "Player"
	player.position = Vector3(0.0, Terrain.height_at(0.0, 3.0), 3.0)
	add_child(player)
	# Luz puntual con sombras que acompaña al personaje
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0, 2.5, 0.0)
	lamp.light_color = Color(1.0, 0.8, 0.5)
	lamp.light_energy = 1.5
	lamp.omni_range = 8.0
	lamp.shadow_enabled = true
	player.add_child(lamp)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 200.0
	add_child(cam)
	cam.make_current()
	player.camera = cam
	player.snap_camera()


func _make_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = HUD.new()
	layer.add_child(hud)
