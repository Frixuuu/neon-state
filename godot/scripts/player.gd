extends CharacterBody3D
## Joueur à pied (ZQSD/WASD physique, sprint Maj).

var move_vec := Vector3.ZERO
var speed_walk := 6.0
var speed_run := 10.5

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	shape.shape = cap
	shape.position = Vector3(0, 0.9, 0)
	add_child(shape)
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.35
	cm.height = 1.5
	body.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.25, 0.3)
	body.material_override = mat
	body.position.y = 1.05
	add_child(body)
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.22
	hm.height = 0.44
	head.mesh = hm
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.9, 0.75, 0.6)
	head.material_override = hmat
	head.position.y = 1.85
	add_child(head)

func _physics_process(delta: float) -> void:
	var v := move_vec
	var sp := speed_run if Input.is_physical_key_pressed(KEY_SHIFT) else speed_walk
	if v.length() > 0.1:
		v = v.normalized() * sp
		rotation.y = atan2(v.x, v.z)
	velocity.x = v.x
	velocity.z = v.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 22.0 * delta
	move_and_slide()
