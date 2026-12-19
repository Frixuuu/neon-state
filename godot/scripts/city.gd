extends RefCounted
## Ville Neon State v0.3 — crépuscule, fenêtres MultiMesh, étoiles, feux tricolores,
## voitures garées, néons clignotants.

const CELL := 60.0
const CELLS := 6
const ROAD := 14.0
const HALF := CELL * CELLS / 2.0

static func build(root: Node3D) -> Dictionary:
	var rects: Array = []
	var bulbs: Array = []
	var neons: Array = []
	var win_t: Array = []
	var win_c: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261219
	_environment(root)
	_stars(root)
	_ground(root)
	for cx in range(CELLS):
		for cz in range(CELLS):
			var ox := -HALF + cx * CELL + CELL / 2.0
			var oz := -HALF + cz * CELL + CELL / 2.0
			_block(root, ox, oz, rng, rects, win_t, win_c, neons)
	_windows(root, win_t, win_c)
	_roads(root)
	_crosswalks(root)
	_traffic_lights(root, bulbs)
	_parked_cars(root, rng)
	_lamps(root)
	_bounds(root)
	return {"rects": rects, "bulbs": bulbs, "neons": neons}

static func _environment(root: Node3D) -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.06, 0.08, 0.22)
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
	env.glow_intensity = 0.7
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

static func _stars(root: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := BoxMesh.new()
	sm.size = Vector3(1.4, 1.4, 1.4)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.9, 0.93, 1.0)
	sm.material = mat
	mm.mesh = sm
	var n := 220
	mm.instance_count = n
	for i in range(n):
		var y := rng.randf_range(0.3, 1.0)
		var th := rng.randf() * TAU
		var hr := sqrt(1.0 - y * y)
		var pos := Vector3(cos(th) * hr, y, sin(th) * hr) * 500.0
		var s := rng.randf_range(0.5, 1.6)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s, s)), pos))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	root.add_child(mmi)

static func _ground(root: Node3D) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 900)
	mi.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.06, 0.065, 0.08)
	mat.metallic = 0.4
	mat.roughness = 0.35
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

static func _block(root: Node3D, ox: float, oz: float, rng: RandomNumberGenerator, rects: Array, win_t: Array, win_c: Array, neons: Array) -> void:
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
		_building(root, ox + s.x, oz + s.y, w, d, h, rng, rects, win_t, win_c, neons)

static func _building(root: Node3D, x: float, z: float, w: float, d: float, h: float, rng: RandomNumberGenerator, rects: Array, win_t: Array, win_c: Array, neons: Array) -> void:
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
	var floors := clampi(int((h - 2.0) / 3.0), 2, 12)
	var cols := clampi(int((w - 2.0) / 1.4), 2, 11)
	for fl in range(floors):
		var wy := 1.9 + float(fl) * 3.0
		if wy > h - 1.0:
			break
		for c in range(cols):
			if rng.randf() < 0.25:
				continue
			var col: Color
			if rng.randf() < 0.62:
				col = Color(1.0, 0.82, 0.5) if rng.randf() < 0.7 else Color(0.7, 0.85, 1.0)
			else:
				col = Color(0.09, 0.1, 0.14)
			var lx := (float(c) - float(cols - 1) / 2.0) * 1.4
			win_t.append(Transform3D(Basis(), Vector3(x + lx, wy, z + d / 2.0 + 0.06)))
			win_c.append(col)
			win_t.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(x + w / 2.0 + 0.06, wy, z + lx)))
			win_c.append(col)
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
	if rng.randf() < 0.8:
		var cols_n := [Color(1, 0.1, 0.6), Color(0.1, 0.9, 1), Color(1, 0.5, 0.1), Color(0.6, 0.2, 1), Color(0.2, 1, 0.5)]
		var nm := StandardMaterial3D.new()
		nm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		nm.albedo_color = cols_n[rng.randi_range(0, cols_n.size() - 1)]
		nm.set_meta("on", true)
		neons.append(nm)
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

static func _windows(root: Node3D, transforms: Array, colors: Array) -> void:
	if transforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var wm := BoxMesh.new()
	wm.size = Vector3(0.6, 0.8, 0.08)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	wm.material = mat
	mm.mesh = wm
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	root.add_child(mmi)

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

static func _traffic_lights(root: Node3D, bulbs: Array) -> void:
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.16, 0.16, 0.2)
	for i in range(2, 5):
		for j in range(2, 5):
			var x := -HALF + i * CELL + ROAD / 2.0 + 0.7
			var z := -HALF + j * CELL + ROAD / 2.0 + 0.7
			var pole := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.09
			pm.bottom_radius = 0.11
			pm.height = 4.6
			pole.mesh = pm
			pole.material_override = pole_mat
			pole.position = Vector3(x, 2.3, z)
			root.add_child(pole)
			var box := MeshInstance3D.new()
			var bb := BoxMesh.new()
			bb.size = Vector3(0.5, 1.35, 0.35)
			box.mesh = bb
			var bm2 := StandardMaterial3D.new()
			bm2.albedo_color = Color(0.1, 0.1, 0.12)
			box.material_override = bm2
			box.position = Vector3(x, 4.1, z)
			root.add_child(box)
			var trio: Array = []
			var cols := [Color(1, 0.12, 0.12), Color(1, 0.8, 0.1), Color(0.15, 1, 0.25)]
			for k in range(3):
				var bulb := MeshInstance3D.new()
				var sm2 := SphereMesh.new()
				sm2.radius = 0.13
				sm2.height = 0.26
				bulb.mesh = sm2
				var m2 := StandardMaterial3D.new()
				m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m2.albedo_color = cols[k]
				bulb.material_override = m2
				bulb.position = Vector3(x, 4.45 - float(k) * 0.38, z + 0.2)
				root.add_child(bulb)
				trio.append(m2)
			bulbs.append(trio)

static func _car_mesh(root: Node3D, pos: Vector3, yaw: float, col: Color) -> void:
	var body := StaticBody3D.new()
	root.add_child(body)
	body.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.0, 1.3, 4.2)
	cs.shape = bs
	cs.position.y = 0.65
	body.add_child(cs)
	var b := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.9, 0.5, 4.0)
	b.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = 0.7
	m.roughness = 0.3
	b.material_override = m
	b.position.y = 0.65
	body.add_child(b)
	var cab := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(1.6, 0.45, 1.8)
	cab.mesh = cm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.1, 0.14, 0.22, 0.9)
	gm.metallic = 0.5
	gm.roughness = 0.1
	cab.material_override = gm
	cab.position.y = 1.1
	body.add_child(cab)
	for i in range(4):
		var w := MeshInstance3D.new()
		var wm := CylinderMesh.new()
		wm.top_radius = 0.32
		wm.bottom_radius = 0.32
		wm.height = 0.22
		w.mesh = wm
		var tm := StandardMaterial3D.new()
		tm.albedo_color = Color(0.05, 0.05, 0.06)
		w.material_override = tm
		w.rotation = Vector3(0, 0, PI / 2.0)
		w.position = Vector3(-0.95 if i % 2 == 0 else 0.95, 0.32, 1.3 if i < 2 else -1.3)
		body.add_child(w)

static func _parked_cars(root: Node3D, rng: RandomNumberGenerator) -> void:
	var cols := [Color(0.75, 0.72, 0.7), Color(0.2, 0.35, 0.6), Color(0.75, 0.15, 0.15), Color(0.15, 0.5, 0.3), Color(0.8, 0.65, 0.2), Color(0.3, 0.3, 0.35)]
	for k in range(14):
		var vert := rng.randf() < 0.5
		var ri := rng.randi_range(0, CELLS)
		var along := -HALF + rng.randi_range(0, CELLS - 1) * CELL + rng.randf_range(10.0, CELL - 10.0)
		var lane := (ROAD / 2.0 - 1.4) * (1.0 if rng.randf() < 0.5 else -1.0)
		if vert:
			_car_mesh(root, Vector3(-HALF + ri * CELL + lane, 0, along), 0.0 if rng.randf() < 0.5 else PI, cols[rng.randi_range(0, cols.size() - 1)])
		else:
			_car_mesh(root, Vector3(along, 0, -HALF + ri * CELL + lane), PI / 2.0 if rng.randf() < 0.5 else -PI / 2.0, cols[rng.randi_range(0, cols.size() - 1)])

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
