extends RefCounted
## Génération de la ville de Neon State — v0.2 : crépuscule doré, fenêtres allumées,
## routes détaillées, lampadaires lumineux, néons verticaux.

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
	_crosswalks(root)
	_lamps(root)
	_bounds(root)
	return rects

static func _environment(root: Node3D) -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.10, 0.14, 0.34)
	sky_mat.sky_horizon_color = Color(0.98, 0.52, 0.28)
	sky_mat.sky_curve = 0.12
	sky_mat.ground_bottom_color = Color(0.08, 0.07, 0.12)
	sky_mat.ground_horizon_color = Color(0.55, 0.35, 0.35)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.5, 0.62)
	env.ambient_light_energy = 1.1
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_bloom = 0.15
	env.fog_enabled = true
	env.fog_light_color = Color(0.45, 0.3, 0.4)
	env.fog_density = 0.002
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-11, 35, 0)
	sun.light_color = Color(1.0, 0.72, 0.45)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 180.0
	root.add_child(sun)

static func _ground(root: Node3D) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 900)
	mi.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.06, 0.065, 0.08)
	mat.metallic = 0.35
	mat.roughness = 0.4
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
	bm.size = Vector3(CELL - ROAD, 0.12, CELL - ROAD)
	sw.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.19, 0.19, 0.23)
	mat.roughness = 0.85
	sw.material_override = mat
	sw.position = Vector3(ox, 0.06, oz)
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
	var base := rng.randf_range(0.13, 0.3)
	mat.albedo_color = Color(base, base * 1.05, base * 1.35)
	mat.roughness = 0.7
	mat.metallic = 0.15
	if rng.randf() < 0.3:
		mat.metallic = 0.6
		mat.roughness = 0.25
	mi.material_override = mat
	mi.position.y = h / 2.0
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(w, h, d)
	cs.shape = bs
	cs.position.y = h / 2.0
	body.add_child(cs)
	var win_mat := StandardMaterial3D.new()
	win_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	win_mat.albedo_color = Color(1.0, 0.85, 0.55)
	var strips := rng.randi_range(2, 4)
	for k in range(strips):
		var win := MeshInstance3D.new()
		var wb := BoxMesh.new()
		wb.size = Vector3(w * 0.86, 0.4, 0.12)
		win.mesh = wb
		win.material_override = win_mat
		win.position = Vector3(0, h * (0.3 + 0.6 * float(k) / float(strips)), d / 2.0 + 0.08)
		body.add_child(win)
		var win2 := win.duplicate()
		win2.rotation.y = PI / 2.0
		win2.position = Vector3(w / 2.0 + 0.08, win.position.y, 0)
		win2.scale = Vector3(d / w, 1, 1)
		body.add_child(win2)
	if rng.randf() < 0.5:
		for k in range(rng.randi_range(1, 2)):
			var ac := MeshInstance3D.new()
			var ab := BoxMesh.new()
			ab.size = Vector3(rng.randf_range(1.5, 3.0), 1.0, rng.randf_range(1.5, 3.0))
			ac.mesh = ab
			var am := StandardMaterial3D.new()
			am.albedo_color = Color(0.25, 0.25, 0.3)
			ac.material_override = am
			ac.position = Vector3(rng.randf_range(-w / 3.0, w / 3.0), h + 0.5, rng.randf_range(-d / 3.0, d / 3.0))
			body.add_child(ac)
	if rng.randf() < 0.75:
		var cols := [Color(1, 0.1, 0.6), Color(0.1, 0.9, 1), Color(1, 0.5, 0.1), Color(0.6, 0.2, 1), Color(0.2, 1, 0.5)]
		var nm := StandardMaterial3D.new()
		nm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		nm.albedo_color = cols[rng.randi_range(0, cols.size() - 1)]
		var neon := MeshInstance3D.new()
		var nb := BoxMesh.new()
		if rng.randf() < 0.5:
			nb.size = Vector3(w * 0.7, 0.5, 0.15)
			neon.position = Vector3(0, rng.randf_range(h * 0.5, h * 0.9), d / 2.0 + 0.12)
		else:
			nb.size = Vector3(0.15, h * 0.35, 0.7)
			neon.position = Vector3(w / 2.0 + 0.12, rng.randf_range(h * 0.35, h * 0.75), 0)
		neon.mesh = nb
		neon.material_override = nm
		body.add_child(neon)
	rects.append(Rect2(x - w * 0.5, z - d * 0.5, w, d))

static func _roads(root: Node3D) -> void:
	var yellow := StandardMaterial3D.new()
	yellow.albedo_color = Color(0.85, 0.7, 0.2)
	yellow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.85, 0.85, 0.85)
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var road_len := CELL * CELLS
	for i in range(CELLS + 1):
		var c := -HALF + i * CELL
		var mv := MeshInstance3D.new()
		var bv := BoxMesh.new()
		bv.size = Vector3(0.35, 0.02, road_len)
		mv.mesh = bv
		mv.material_override = yellow
		mv.position = Vector3(c, 0.03, 0)
		root.add_child(mv)
		var mh := MeshInstance3D.new()
		var bh := BoxMesh.new()
		bh.size = Vector3(road_len, 0.02, 0.35)
		mh.mesh = bh
		mh.material_override = yellow
		mh.position = Vector3(0, 0.03, c)
		root.add_child(mh)
		for side in [-1.0, 1.0]:
			var sv := MeshInstance3D.new()
			var sbv := BoxMesh.new()
			sbv.size = Vector3(0.18, 0.02, road_len)
			sv.mesh = sbv
			sv.material_override = white
			sv.position = Vector3(c + side * (ROAD / 2.0 - 0.6), 0.03, 0)
			root.add_child(sv)
			var sh := MeshInstance3D.new()
			var sbh := BoxMesh.new()
			sbh.size = Vector3(road_len, 0.02, 0.18)
			sh.mesh = sbh
			sh.material_override = white
			sh.position = Vector3(0, 0.03, c + side * (ROAD / 2.0 - 0.6))
			root.add_child(sh)

static func _crosswalks(root: Node3D) -> void:
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.9, 0.9, 0.9)
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in range(2, 5):
		for j in range(2, 5):
			var x := -HALF + i * CELL
			var z := -HALF + j * CELL
			for k in range(5):
				var off := -4.0 + 2.0 * float(k)
				var s1 := MeshInstance3D.new()
				var b1 := BoxMesh.new()
				b1.size = Vector3(0.7, 0.02, 3.2)
				s1.mesh = b1
				s1.material_override = white
				s1.position = Vector3(x + off, 0.04, z + ROAD / 2.0 + 1.8)
				root.add_child(s1)
				var s2 := MeshInstance3D.new()
				var b2 := BoxMesh.new()
				b2.size = Vector3(0.7, 0.02, 3.2)
				s2.mesh = b2
				s2.material_override = white
				s2.position = Vector3(x + off, 0.04, z - ROAD / 2.0 - 1.8)
				root.add_child(s2)
				var s3 := MeshInstance3D.new()
				var b3 := BoxMesh.new()
				b3.size = Vector3(3.2, 0.02, 0.7)
				s3.mesh = b3
				s3.material_override = white
				s3.position = Vector3(x + ROAD / 2.0 + 1.8, 0.04, z + off)
				root.add_child(s3)
				var s4 := MeshInstance3D.new()
				var b4 := BoxMesh.new()
				b4.size = Vector3(3.2, 0.02, 0.7)
				s4.mesh = b4
				s4.material_override = white
				s4.position = Vector3(x - ROAD / 2.0 - 1.8, 0.04, z + off)
				root.add_child(s4)

static func _lamps(root: Node3D) -> void:
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.16, 0.16, 0.2)
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb_mat.albedo_color = Color(1.0, 0.92, 0.75)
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
			sm.radius = 0.24
			sm.height = 0.48
			bulb.mesh = sm
			bulb.material_override = bulb_mat
			bulb.position = Vector3(x, 5.1, z)
			root.add_child(bulb)
			if i % 2 == 0 and j % 2 == 0 and i <= 4 and j <= 4:
				var li := OmniLight3D.new()
				li.omni_range = 17.0
				li.light_energy = 1.8
				li.light_color = Color(1.0, 0.78, 0.5)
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
