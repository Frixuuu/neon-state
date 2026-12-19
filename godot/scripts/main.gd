extends Node3D
## Neon State 3D — jeu principal : état, caméra, tir, police, HUD.

const CITY := preload("res://scripts/city.gd")
const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const VEHICLE_SCRIPT := preload("res://scripts/vehicle.gd")

var money := 500
var wanted := 0
var health := 100.0
var in_vehicle := false
var cam_yaw := 0.0
var cam_pitch := 0.35
var cam := Camera3D.new()
var player
var car
var building_rects: Array = []
var traffic_bulbs: Array = []
var neon_mats: Array = []
var flicker_timer := 0.0
var peds: Array = []
var police_cars: Array = []
var traffic: Array = []
var police_timer := 0.0
var decay_timer := 0.0
var toast_time := 0.0

var lbl_money: Label
var lbl_stars: Label
var lbl_state: Label
var lbl_toast: Label
var lbl_help: Label
var bar_fill: ColorRect
var cross: Label

func _ready() -> void:
	randomize()
	var city_data: Dictionary = CITY.build(self)
	building_rects = city_data["rects"]
	traffic_bulbs = city_data["bulbs"]
	neon_mats = city_data["neons"]
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	add_child(player)
	player.global_position = Vector3(4, 0.3, 4)
	car = CharacterBody3D.new()
	car.set_script(VEHICLE_SCRIPT)
	add_child(car)
	car.global_position = Vector3(3, 0.3, 9)
	car.yaw = 0.0
	_spawn_peds(40)
	_spawn_traffic(10)
	_make_hud()
	add_child(cam)
	cam.current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_toast("Bienvenue à Neon State — ZQSD bouger, F voiture, clic tirer")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and not in_vehicle:
			cam_yaw -= event.relative.x * 0.003
			cam_pitch = clampf(cam_pitch + event.relative.y * 0.002, -0.2, 1.0)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			elif not in_vehicle:
				_shoot()
	elif event is InputEventKey and event.pressed:
		if event.physical_keycode == KEY_F:
			_toggle_vehicle()
		elif event.physical_keycode == KEY_F11:
			if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				_toast("Fenêtré")
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				_toast("Plein écran — F11 pour revenir")
		elif event.physical_keycode == KEY_ESCAPE:
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta: float) -> void:
	var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var right := Vector3(-cos(cam_yaw), 0, sin(cam_yaw))
	var mv := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		mv += fwd
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		mv -= fwd
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		mv += right
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		mv -= right
	player.move_vec = mv
	for c in police_cars:
		if is_instance_valid(c):
			if in_vehicle:
				c.chase_point = car.global_position
			else:
				c.chase_point = player.global_position
	var target_pos: Vector3 = car.global_position if in_vehicle else player.global_position
	for c in police_cars:
		if is_instance_valid(c) and c.global_position.distance_to(target_pos) < 2.8:
			health -= 15.0 * delta
	police_timer -= delta
	if wanted > 0 and police_timer <= 0.0 and police_cars.size() < wanted + 1:
		police_timer = 3.0
		_spawn_police()
	var cop_near := false
	for c in police_cars:
		if is_instance_valid(c) and c.global_position.distance_to(target_pos) < 45.0:
			cop_near = true
	if wanted > 0:
		if cop_near:
			decay_timer = 0.0
		else:
			decay_timer += delta
			if decay_timer > 12.0:
				decay_timer = 0.0
				wanted -= 1
				if wanted == 0:
					for c in police_cars:
						if is_instance_valid(c):
							c.queue_free()
					police_cars.clear()
					_toast("😌 Tu les as semés !")
	_update_peds(delta)
	_update_traffic()
	_update_city_fx(delta)
	if health <= 0.0:
		_die()

func _process(delta: float) -> void:
	if toast_time > 0.0:
		toast_time -= delta
		lbl_toast.visible = toast_time > 0.0
	if wanted == 0 and health < 100.0:
		health = minf(health + 2.0 * delta, 100.0)
	var target: Vector3
	if in_vehicle:
		cam_yaw = lerp_angle(cam_yaw, car.yaw, minf(1.0, 3.0 * delta))
		target = car.global_position + Vector3(0, 1.4, 0)
	else:
		target = player.global_position + Vector3(0, 1.6, 0)
	var dist := 7.5 if in_vehicle else 5.5
	var dir := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	cam.global_position = target - dir * (cos(cam_pitch) * dist) + Vector3(0, sin(cam_pitch) * dist, 0)
	cam.look_at(target + dir * 3.0)
	if in_vehicle:
		cam.fov = 75.0 + minf(14.0, absf(car.speed) * 0.45)
	elif cam.fov != 75.0:
		cam.fov = 75.0
	_update_hud()

func _toggle_vehicle() -> void:
	if in_vehicle:
		in_vehicle = false
		car.driven = false
		var side := Vector3(cos(car.yaw), 0, -sin(car.yaw)) * 2.4
		player.global_position = car.global_position + side
		player.visible = true
		_toast("À pied")
	elif player.global_position.distance_to(car.global_position) < 4.5:
		in_vehicle = true
		car.driven = true
		player.visible = false
		_toast("En voiture ! (Échap = souris)")
	else:
		_toast("Approche-toi de ta voiture (pastille violette)")

func _shoot() -> void:
	var from := cam.global_position
	var dir := -cam.global_transform.basis.z
	var to := from + dir * 120.0
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [player.get_rid(), car.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var end := to
	if hit:
		end = hit.position
	var hit_ped := -1
	for i in range(peds.size()):
		var p: Dictionary = peds[i]
		if p["dead"]:
			continue
		var pp: Vector3 = p["node"].global_position + Vector3(0, 1, 0)
		var t := clampf((pp - from).dot(dir), 0.0, 120.0)
		var closest := from + dir * t
		if closest.distance_to(pp) < 1.2 and from.distance_to(pp) < from.distance_to(end) + 1.5:
			hit_ped = i
			break
	_tracer(from + dir * 1.5, end)
	if hit_ped >= 0:
		_kill_ped(hit_ped)
	elif hit and hit.collider and "is_police" in hit.collider and hit.collider.is_police:
		hit.collider.hp -= 25.0
		if hit.collider.hp <= 0.0:
			police_cars.erase(hit.collider)
			hit.collider.queue_free()
			money += 150
			_wanted_add(1)
			_toast("🚔 Voiture de police détruite +$150")

func _tracer(a: Vector3, b: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	im.surface_add_vertex(a)
	im.surface_add_vertex(b)
	im.surface_end()
	mi.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 0.9, 0.4)
	mi.material_override = mat
	add_child(mi)
	var tw := create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 0.001, 0.12)
	tw.tween_callback(mi.queue_free)

func _kill_ped(i: int) -> void:
	var p: Dictionary = peds[i]
	if p["dead"]:
		return
	p["dead"] = true
	var n: Node3D = p["node"]
	n.rotation_degrees = Vector3(80, n.rotation_degrees.y, 0)
	n.position.y = 0.3
	_wanted_add(1)
	_toast("☠️ Crime commis — la police arrive !")

func _spawn_peds(n: int) -> void:
	for i in range(n):
		var root := Node3D.new()
		var shirt := Color(randf(), randf(), randf())
		var torso := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(0.5, 0.65, 0.3)
		torso.mesh = tb
		var mat := StandardMaterial3D.new()
		mat.albedo_color = shirt
		mat.roughness = 0.8
		torso.material_override = mat
		torso.position.y = 1.15
		root.add_child(torso)
		var head := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.18
		hm.height = 0.36
		head.mesh = hm
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.9, 0.75, 0.6)
		head.material_override = hmat
		head.position.y = 1.62
		root.add_child(head)
		var pants := Color(randf_range(0.1, 0.3), randf_range(0.1, 0.3), randf_range(0.15, 0.35))
		var limbs: Array = []
		for side in [-1.0, 1.0]:
			var leg := MeshInstance3D.new()
			var lb := BoxMesh.new()
			lb.size = Vector3(0.16, 0.6, 0.18)
			leg.mesh = lb
			var lm := StandardMaterial3D.new()
			lm.albedo_color = pants
			leg.material_override = lm
			leg.position = Vector3(0.12 * side, 0.42, 0)
			root.add_child(leg)
			var arm := MeshInstance3D.new()
			var ab := BoxMesh.new()
			ab.size = Vector3(0.12, 0.55, 0.15)
			arm.mesh = ab
			var am2 := StandardMaterial3D.new()
			am2.albedo_color = shirt.darkened(0.25)
			arm.material_override = am2
			arm.position = Vector3(0.34 * side, 1.15, 0)
			root.add_child(arm)
			if side < 0:
				limbs = [leg, arm]
			else:
				limbs.append(leg)
				limbs.append(arm)
		add_child(root)
		var road_i := randi_range(0, CITY.CELLS)
		var along := randf_range(-160.0, 160.0)
		var lane := randf_range(8.2, 9.8) * (1.0 if randf() < 0.5 else -1.0)
		var pos: Vector3
		var dir: Vector3
		if randf() < 0.5:
			pos = Vector3(-CITY.HALF + road_i * CITY.CELL + lane, 0, along)
			dir = Vector3(0, 0, 1) if randf() < 0.5 else Vector3(0, 0, -1)
		else:
			pos = Vector3(along, 0, -CITY.HALF + road_i * CITY.CELL + lane)
			dir = Vector3(1, 0, 0) if randf() < 0.5 else Vector3(-1, 0, 0)
		root.global_position = pos
		peds.append({"node": root, "dir": dir, "speed": randf_range(1.2, 2.2), "dead": false, "t": 6.0, "phase": randf() * TAU, "ll": limbs[0], "la": limbs[1], "rl": limbs[2], "ra": limbs[3]})

func _update_peds(delta: float) -> void:
	for p in peds:
		if not is_instance_valid(p["node"]):
			continue
		if p["dead"]:
			p["t"] -= delta
			if p["t"] <= 0.0:
				p["node"].queue_free()
			continue
		var n: Node3D = p["node"]
		var np: Vector3 = n.global_position + p["dir"] * p["speed"] * delta
		if absf(np.x) > 170.0 or absf(np.z) > 170.0 or _inside_building(np):
			p["dir"] = -p["dir"]
		else:
			n.global_position = np
		n.rotation.y = atan2(p["dir"].x, p["dir"].z)
		p["phase"] += p["speed"] * 5.0 * delta
		var swing := sin(p["phase"]) * 0.5
		p["ll"].rotation.x = swing
		p["rl"].rotation.x = -swing
		p["la"].rotation.x = -swing * 0.7
		p["ra"].rotation.x = swing * 0.7

func _inside_building(p: Vector3) -> bool:
	for r in building_rects:
		if p.x > r.position.x - 1.0 and p.x < r.end.x + 1.0 and p.z > r.position.y - 1.0 and p.z < r.end.y + 1.0:
			return true
	return false

func _spawn_police() -> void:
	var c := CharacterBody3D.new()
	c.set_script(VEHICLE_SCRIPT)
	c.is_police = true
	add_child(c)
	var ang := randf() * TAU
	c.global_position = _target_pos() + Vector3(sin(ang), 0, cos(ang)) * (50.0 + randf() * 20.0)
	c.yaw = randf() * TAU
	c.max_speed = 18.0 + wanted * 2.0
	police_cars.append(c)
	_toast("🚔 Police en vue !")

func _spawn_traffic(n: int) -> void:
	var cols := [Color(0.75, 0.72, 0.7), Color(0.2, 0.35, 0.6), Color(0.75, 0.15, 0.15), Color(0.15, 0.5, 0.3), Color(0.8, 0.65, 0.2), Color(0.3, 0.3, 0.35)]
	for i in range(n):
		var c := CharacterBody3D.new()
		c.set_script(VEHICLE_SCRIPT)
		c.body_color = cols[randi_range(0, cols.size() - 1)]
		add_child(c)
		var road_i := randi_range(0, CITY.CELLS)
		var along := randf_range(-170.0, 170.0)
		var lane := randf_range(-3.5, 3.5)
		if randf() < 0.5:
			c.global_position = Vector3(-CITY.HALF + road_i * CITY.CELL + lane, 0, along)
			c.yaw = 0.0 if randf() < 0.5 else PI
		else:
			c.global_position = Vector3(along, 0, -CITY.HALF + road_i * CITY.CELL + lane)
			c.yaw = PI / 2.0 if randf() < 0.5 else -PI / 2.0
		c.cruise = 7.0 + randf() * 4.0
		traffic.append(c)

func _update_traffic() -> void:
	for c in traffic:
		if not is_instance_valid(c):
			continue
		var p: Vector3 = c.global_position
		if absf(p.x) > 186.0:
			p.x = -signf(p.x) * 184.0
			c.global_position = p
		if absf(p.z) > 186.0:
			p.z = -signf(p.z) * 184.0
			c.global_position = p

func _update_city_fx(delta: float) -> void:
	if traffic_bulbs.size() > 0:
		var ph := int(Time.get_ticks_msec() / 1500) % 3
		for trio in traffic_bulbs:
			trio[0].albedo_color = Color(1, 0.12, 0.12) if ph == 0 else Color(0.25, 0.03, 0.03)
			trio[1].albedo_color = Color(1, 0.8, 0.1) if ph == 1 else Color(0.3, 0.22, 0.03)
			trio[2].albedo_color = Color(0.15, 1, 0.25) if ph == 2 else Color(0.03, 0.25, 0.06)
	flicker_timer -= delta
	if flicker_timer <= 0.0 and neon_mats.size() > 0:
		flicker_timer = 0.08 + randf() * 0.12
		var m: StandardMaterial3D = neon_mats[randi() % neon_mats.size()]
		if m.get_meta("on", true):
			m.set_meta("base", m.albedo_color)
			m.albedo_color = m.get_meta("base") * 0.2
			m.set_meta("on", false)
		else:
			m.albedo_color = m.get_meta("base")
			m.set_meta("on", true)

func _target_pos() -> Vector3:
	return car.global_position if in_vehicle else player.global_position

func _wanted_add(n: int) -> void:
	wanted = clampi(wanted + n, 0, 5)
	decay_timer = 0.0
	police_timer = 0.5

func _die() -> void:
	health = 100.0
	wanted = 0
	for c in police_cars:
		if is_instance_valid(c):
			c.queue_free()
	police_cars.clear()
	in_vehicle = false
	car.driven = false
	car.speed = 0.0
	car.global_position = Vector3(3, 0.3, 9)
	player.global_position = Vector3(4, 0.3, 4)
	player.visible = true
	_toast("💀 Tu es tombé... réveil à l'hôpital")

func _make_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	var vp := Vector2(1280, 720)
	lbl_money = _label(hud, 26, Color(0.3, 1, 0.4), Vector2(20, 14))
	lbl_stars = _label(hud, 22, Color(1, 0.85, 0.2), Vector2(20, 50))
	lbl_state = _label(hud, 17, Color(1, 1, 1), Vector2(20, 84))
	lbl_help = _label(hud, 13, Color(0.8, 0.8, 0.9), Vector2(20, 650))
	lbl_help.text = "ZQSD bouger · Maj sprint · F voiture · clic tirer · Échap souris"
	lbl_toast = _label(hud, 20, Color(1, 1, 1), Vector2(vp.x / 2.0 - 260.0, 90.0))
	lbl_toast.custom_minimum_size = Vector2(520, 0)
	lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_toast.visible = false
	cross = _label(hud, 30, Color(1, 1, 1), Vector2(vp.x / 2.0 - 8.0, vp.y / 2.0 - 22.0))
	cross.text = "+"
	var back := ColorRect.new()
	back.color = Color(0, 0, 0, 0.5)
	back.position = Vector2(20, 112)
	back.size = Vector2(182, 12)
	hud.add_child(back)
	bar_fill = ColorRect.new()
	bar_fill.color = Color(0.2, 1, 0.3)
	bar_fill.position = Vector2(21, 113)
	bar_fill.size = Vector2(180, 10)
	hud.add_child(bar_fill)

func _label(parent: CanvasLayer, size: int, col: Color, pos: Vector2) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	l.position = pos
	parent.add_child(l)
	return l

func _update_hud() -> void:
	lbl_money.text = "$%d" % money
	var s := ""
	for i in range(5):
		s += "★" if i < wanted else "☆"
	lbl_stars.text = s
	if in_vehicle:
		lbl_state.text = "%d km/h · [F] sortir" % int(absf(car.speed) * 3.6)
	elif player.global_position.distance_to(car.global_position) < 4.5:
		lbl_state.text = "[F] entrer dans le véhicule"
	else:
		lbl_state.text = "À pied"
	bar_fill.size = Vector2(180.0 * health / 100.0, 10)
	cross.visible = not in_vehicle

func _toast(t: String) -> void:
	lbl_toast.text = t
	lbl_toast.visible = true
	toast_time = 2.5
