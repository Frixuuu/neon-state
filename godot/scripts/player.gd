extends CharacterBody3D
## Joueur v0.3 : humanoïde animé (torse, tête, bras, jambes qui balancent).

const CITY := preload("res://scripts/city.gd")

var move_vec := Vector3.ZERO
var speed_walk := 6.0
var speed_run := 10.5
var cam_rig: Node3D = null
var yaw := 0.0
var dead := false

var _walk_phase := 0.0
var _ll: MeshInstance3D = null
var _rl: MeshInstance3D = null
var _la: MeshInstance3D = null
var _ra: MeshInstance3D = null

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 1.0
	add_child(cs)

	var torso := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.52, 0.7, 0.3)
	torso.mesh = tb
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(0.85, 0.22, 0.28)
	tm.roughness = 0.75
	torso.material_override = tm
	torso.position.y = 1.2
	add_child(torso)

	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.2
	hs.height = 0.4
	head.mesh = hs
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(0.9, 0.72, 0.55)
	hm.roughness = 0.8
	head.material_override = hm
	head.position.y = 1.75
	add_child(head)

	for side in [-1.0, 1.0]:
		var leg := MeshInstance3D.new()
		var lb := BoxMesh.new()
		lb.size = Vector3(0.17, 0.65, 0.2)
		leg.mesh = lb
		var lm := StandardMaterial3D.new()
		lm.albedo_color = Color(0.15, 0.17, 0.22)
		lm.roughness = 0.8
		leg.material_override = lm
		leg.position = Vector3(0.13 * side, 0.42, 0)
		add_child(leg)
		if side < 0:
			_ll = leg
		else:
			_rl = leg

		var arm := MeshInstance3D.new()
		var ab := BoxMesh.new()
		ab.size = Vector3(0.13, 0.6, 0.16)
		arm.mesh = ab
		var am := StandardMaterial3D.new()
		am.albedo_color = Color(0.62, 0.16, 0.2)
		am.roughness = 0.8
		arm.material_override = am
		arm.position = Vector3(0.36 * side, 1.2, 0)
		add_child(arm)
		if side < 0:
			_la = arm
		else:
			_ra = arm

func set_move(v: Vector3) -> void:
	move_vec = v

func face_yaw(y: float) -> void:
	yaw = y
	rotation.y = y

func _physics_process(delta: float) -> void:
	if dead:
		return
	var dir := transform.basis * move_vec
	var sp := speed_run if Input.is_key_pressed(KEY_SHIFT) else speed_walk
	velocity.x = dir.x * sp
	velocity.z = dir.z * sp
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if move_vec.length() > 0.1:
		_walk_phase += delta * sp * 1.6
		var swing := sin(_walk_phase) * 0.55
		if _ll:
			_ll.rotation.x = swing
		if _rl:
			_rl.rotation.x = -swing
		if _la:
			_la.rotation.x = -swing * 0.8
		if _ra:
			_ra.rotation.x = swing * 0.8
	else:
		_walk_phase = 0.0
		for limb in [_ll, _rl, _la, _ra]:
			if limb:
				limb.rotation.x = lerpf(limb.rotation.x, 0.0, 12.0 * delta)
