extends CharacterBody3D
## Voiture arcade (joueur ou police — gyro rouge/bleu pour la police).

var speed := 0.0
var yaw := 0.0
var driven := false
var is_police := false
var hp := 60.0
var max_speed := 26.0
var accel := 14.0
var chase_point := Vector3.ZERO
var body_color := Color(0.55, 0.1, 0.6)
var cruise := 0.0
var head_light: SpotLight3D = null
var lm1: StandardMaterial3D = null
var lm2: StandardMaterial3D = null

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 1.3, 4.2)
	shape.shape = box
	shape.position = Vector3(0, 0.65, 0)
	add_child(shape)
	_build_mesh()

func _build_mesh() -> void:
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.9, 0.55, 4.0)
	body.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.92, 0.92, 0.95) if is_police else body_color
	mat.metallic = 0.7
	mat.roughness = 0.3
	body.material_override = mat
	body.position.y = 0.72
	add_child(body)
	var cabin := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(1.6, 0.5, 1.9)
	cabin.mesh = cm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.1, 0.15, 0.25, 0.9)
	cabin.material_override = gm
	cabin.position = Vector3(0, 1.2, -0.1)
	add_child(cabin)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.18, 0.3, 0.85)
	glass.metallic = 0.5
	glass.roughness = 0.1
	for wsd in [[Vector3(0, 1.18, 0.95), -0.45], [Vector3(0, 1.18, -1.15), 0.45]]:
		var ws := MeshInstance3D.new()
		var wb := BoxMesh.new()
		wb.size = Vector3(1.5, 0.55, 0.08)
		ws.mesh = wb
		ws.material_override = glass
		ws.position = wsd[0]
		ws.rotation.x = wsd[1]
		add_child(ws)
	for i in range(4):
		var w := MeshInstance3D.new()
		var wm := CylinderMesh.new()
		wm.top_radius = 0.34
		wm.bottom_radius = 0.34
		wm.height = 0.24
		w.mesh = wm
		var tm := StandardMaterial3D.new()
		tm.albedo_color = Color(0.06, 0.06, 0.07)
		w.material_override = tm
		w.rotation = Vector3(0, 0, PI / 2.0)
		w.position = Vector3(-0.95 if i % 2 == 0 else 0.95, 0.34, 1.35 if i < 2 else -1.35)
		add_child(w)
		var hub := MeshInstance3D.new()
		var hm2 := CylinderMesh.new()
		hm2.top_radius = 0.16
		hm2.bottom_radius = 0.16
		hm2.height = 0.26
		hub.mesh = hm2
		var hbmat := StandardMaterial3D.new()
		hbmat.albedo_color = Color(0.55, 0.55, 0.6)
		hbmat.metallic = 0.8
		hub.material_override = hbmat
		hub.rotation = Vector3(0, 0, PI / 2.0)
		hub.position = w.position
		add_child(hub)
	var hl_mat := StandardMaterial3D.new()
	hl_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hl_mat.albedo_color = Color(1.0, 0.95, 0.8)
	var tl_mat := StandardMaterial3D.new()
	tl_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tl_mat.albedo_color = Color(0.9, 0.1, 0.1)
	for sx in [-0.6, 0.6]:
		var hl := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.11
		hm.height = 0.22
		hl.mesh = hm
		hl.material_override = hl_mat
		hl.position = Vector3(sx, 0.75, 2.02)
		add_child(hl)
		var tl := MeshInstance3D.new()
		var tbox := BoxMesh.new()
		tbox.size = Vector3(0.3, 0.12, 0.06)
		tl.mesh = tbox
		tl.material_override = tl_mat
		tl.position = Vector3(sx, 0.75, -2.02)
		add_child(tl)
	head_light = SpotLight3D.new()
	head_light.spot_range = 28.0
	head_light.spot_angle = 38.0
	head_light.light_energy = 4.0
	head_light.light_color = Color(1.0, 0.9, 0.75)
	head_light.position = Vector3(0, 0.9, 1.8)
	head_light.rotation.y = PI
	head_light.visible = false
	add_child(head_light)
	if is_police:
		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(1.94, 0.2, 2.6)
		stripe.mesh = sm
		var stm := StandardMaterial3D.new()
		stm.albedo_color = Color(0.1, 0.2, 0.7)
		stripe.material_override = stm
		stripe.position.y = 0.78
		add_child(stripe)
		lm1 = StandardMaterial3D.new()
		lm1.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lm1.albedo_color = Color(1, 0.1, 0.1)
		lm2 = StandardMaterial3D.new()
		lm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lm2.albedo_color = Color(0.1, 0.2, 1)
		for k in range(2):
			var lb := MeshInstance3D.new()
			var lbm := BoxMesh.new()
			lbm.size = Vector3(0.45, 0.16, 0.3)
			lb.mesh = lbm
			lb.material_override = lm1 if k == 0 else lm2
			lb.position = Vector3(-0.3 if k == 0 else 0.3, 1.52, -0.1)
			add_child(lb)

func _physics_process(delta: float) -> void:
	var accel_in := false
	var steering := 0.0
	if driven:
		accel_in = Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			if speed > 0.5:
				speed = maxf(0.0, speed - 22.0 * delta)
			else:
				speed = maxf(speed - 8.0 * delta, -10.0)
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			steering += 1.0
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			steering -= 1.0
	elif is_police:
		var to_t := chase_point - global_position
		to_t.y = 0.0
		if to_t.length() > 7.0:
			var want := atan2(to_t.x, to_t.z)
			var diff := wrapf(want - yaw, -PI, PI)
			steering = clampf(diff * 1.5, -1.0, 1.0)
			accel_in = absf(diff) < 1.1
	elif cruise > 0.0:
		speed = cruise
	if accel_in:
		speed += accel * delta * maxf(0.25, 1.0 - maxf(0.0, speed) / max_speed)
	elif not (driven and Input.is_physical_key_pressed(KEY_S)) and cruise <= 0.0:
		speed -= signf(speed) * minf(absf(speed), 4.0 * delta)
	speed = clampf(speed, -10.0, max_speed)
	var sf := minf(1.0, absf(speed) / 6.0)
	yaw -= steering * 1.9 * sf * delta * (1.0 if speed >= 0.0 else -1.0)
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	velocity = fwd * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y = -4.0
	move_and_slide()
	rotation.y = yaw
	if head_light != null:
		head_light.visible = driven
	if lm1 != null:
		var on := int(Time.get_ticks_msec() / 250) % 2 == 0
		lm1.albedo_color = Color(1.0, 0.15, 0.15) if on else Color(0.25, 0.0, 0.0)
		lm2.albedo_color = Color(0.2, 0.3, 1.0) if not on else Color(0.0, 0.0, 0.25)
