extends RefCounted
## Génération de la ville de Neon State (nuit, néons, lampadaires).

const CELL := 60.0
const CELLS := 6
const ROAD := 14.0
const HALF := CELL * CELLS / 2.0

static func build(root: Node3D) -> Array:
	var rects: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261219
	_environment(root)
	_ground(root)
	for cx in range(CELLS):
		for cz in range(CELLS):
			var ox := -HALF + cx * CELL + CELL / 2.0
			var oz := -HALF + cz * CELL + CELL / 2.0
			_block(root, ox, oz, rng, rects)
	_roads(root)
	_lamps(root)
	_bounds(root)
	return rects

static func _environment(root: Node3D) -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.04, 0.04, 0.14)
	sky_mat.sky_horizon_color = Color(0.25, 0.1, 0.3)
	sky_mat.ground_bottom_color = Color(0.03, 0.03, 0.06)
	sky_mat.ground_horizon_color = Color(0.2, 0.1, 0.25)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.35, 0.5)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.1
	env.fog_enabled = true
	env.fog_light_color = Color(0.08, 0.06, 0.15)
	env.fog_density = 0.004
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 40, 0)
	sun.light_color = Color(0.6, 0.65, 1.0)
	sun.light_energy = 0.35
	sun.shadow_enabled = true
	root.add_child(sun)

static func _ground(root: Node3D) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 900)
	mi.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.045, 0.05, 0.07)
	mi.material_override = mat
	root.add_child(mi)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(900, 1, 900)
	cs.shape = bs
	cs.position = Vector3(0, -0.5, 0)
	body.add_child(cs)
	root.add_child(body)

static func _block(root: Node3D, ox: float, oz: float, rng: RandomNumberGenerator, rects: Array) -> void:
	var sw := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(CELL - ROAD, 0.1, CELL - ROAD)
	sw.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.13, 0.13, 0.17)
	sw.material_override = mat
	sw.position = Vector3(ox, 0.05, oz)
	root.add_child(sw)
	var n := rng.randi_range(1, 3)
	var slots: Array = [Vector2(0, 0)]
	if n == 2:
		slots = [Vector2(-10, 0), Vector2(10, 0)]
	elif n >= 3:
		slots = [Vector2(-11, -10), Vector2(11, -10), Vector2(0, 11)]
	for s in slots:
		var w := rng.randf_range(13.0, 18.0)
		var d := rng.randf_range(13.0, 18.0)
		var h := rng.randf_range(10.0, 55.0)
		_building(root, ox + s.x, oz + s.y, w, d, h, rng, rects)

static func _building(root: Node3D, x: float, z: float, w: float, d: float, h: float, rng: RandomNumberGenerator, rects: Array) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(x, 0, z)
	root.add_child(body)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	var base := rng.randf_range(0.06, 0.14)
	mat.albedo_color = Color(base, base * 1.1, base * 1.6)
	if rng.randf() < 0.55:
		mat.emission_enabled = true
		mat.emission = Color(0.05, 0.09, 0.2)
		mat.emission_energy_multiplier = 1.0
	mi.material_override = mat
	mi.position.y = h / 2.0
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(w, h, d)
	cs.shape = bs
	cs.position.y = h / 2.0
	body.add_child(cs)
	if rng.randf() < 0.6:
		var neon := MeshInstance3D.new()
		var nb := BoxMesh.new()
		nb.size = Vector3(w * 0.7, 0.5, 0.15)
		neon.mesh = nb
		var nm := StandardMaterial3D.new()
		nm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var cols := [Color(1, 0.1, 0.6), Color(0.1, 0.9, 1), Color(1, 0.6, 0.1), Color(0.6, 0.2, 1)]
		nm.albedo_color = cols[rng.randi_range(0, cols.size() - 1)]
		neon.material_override = nm
		neon.position = Vector3(0, rng.randf_range(h * 0.4, h * 0.85), d / 2.0 + 0.1)
		body.add_child(neon)
	rects.append(Rect2(x - w * 0.5, z - d * 0.5, w, d))

static func _roads(root: Node3D) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.65, 0.2)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var road_len := CELL * CELLS
	for i in range(CELLS + 1):
		var c := -HALF + i * CELL
		var mv := MeshInstance3D.new()
		var bv := BoxMesh.new()
		bv.size = Vector3(0.35, 0.02, road_len)
		mv.mesh = bv
		mv.material_override = mat
		mv.position = Vector3(c, 0.03, 0)
		root.add_child(mv)
		var mh := MeshInstance3D.new()
		var bh := BoxMesh.new()
		bh.size = Vector3(road_len, 0.02, 0.35)
		mh.mesh = bh
		mh.material_override = mat
		mh.position = Vector3(0, 0.03, c)
		root.add_child(mh)

static func _lamps(root: Node3D) -> void:
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.15, 0.15, 0.18)
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb_mat.albedo_color = Color(1.0, 0.8, 0.5)
	for i in range(CELLS + 1):
		for j in range(CELLS + 1):
			var x := -HALF + i * CELL + 7.5
			var z := -HALF + j * CELL + 7.5
			var pole := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.08
			pm.bottom_radius = 0.1
			pm.height = 5.0
			pole.mesh = pm
			pole.material_override = pole_mat
			pole.position = Vector3(x, 2.5, z)
			root.add_child(pole)
			var bulb := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.22
			sm.height = 0.44
			bulb.mesh = sm
			bulb.material_override = bulb_mat
			bulb.position = Vector3(x, 5.1, z)
			root.add_child(bulb)
			if i % 2 == 0 and j % 2 == 0 and i <= 4 and j <= 4:
				var li := OmniLight3D.new()
				li.omni_range = 14.0
				li.light_energy = 1.3
				li.light_color = Color(1.0, 0.72, 0.45)
				li.position = Vector3(x, 5.0, z)
				root.add_child(li)

static func _bounds(root: Node3D) -> void:
	var lim := HALF + 30.0
	for k in range(4):
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		if k < 2:
			bs.size = Vector3(lim * 2.0 + 8.0, 30.0, 4.0)
		else:
			bs.size = Vector3(4.0, 30.0, lim * 2.0 + 8.0)
		cs.shape = bs
		cs.position = Vector3(0, 15, 0)
		body.add_child(cs)
		if k == 0:
			body.position = Vector3(0, 0, -lim)
		elif k == 1:
			body.position = Vector3(0, 0, lim)
		elif k == 2:
			body.position = Vector3(-lim, 0, 0)
		else:
			body.position = Vector3(lim, 0, 0)
		root.add_child(body)
