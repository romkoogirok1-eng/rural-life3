extends CharacterBody3D
const B = preload("res://scripts/Build.gd")
var model = Node3D.new()
var limbs = []
var phase = 0.0
var shape

func _ready():
	var c = CollisionShape3D.new()
	var s = CapsuleShape3D.new()
	s.radius = 0.35
	s.height = 1.7
	c.shape = s
	c.position.y = 0.85
	add_child(c)
	shape = c
	add_child(model)
	var skin = B.mat(Color(0.82, 0.62, 0.48))
	var shirt = B.mat(Color(0.20, 0.35, 0.55))
	var jeans = B.mat(Color(0.16, 0.20, 0.28))
	var hat = B.mat(Color(0.70, 0.55, 0.28))
	B.cyl(model, 0.22, 0.65, Vector3(0, 1.15, 0), shirt, Vector3.ZERO, 0.28)
	var h = SphereMesh.new()
	h.radius = 0.17
	h.height = 0.36
	B.mesh(model, h, skin, Vector3(0, 1.66, 0))
	B.cyl(model, 0.3, 0.04, Vector3(0, 1.79, 0), hat)
	B.cyl(model, 0.17, 0.14, Vector3(0, 1.87, 0), hat, Vector3.ZERO, 0.13)
	for d in [[-0.13, 0.82, jeans, 0.11], [0.13, 0.82, jeans, 0.11], [-0.34, 1.42, shirt, 0.07], [0.34, 1.42, shirt, 0.07]]:
		var pivot = Node3D.new()
		pivot.position = Vector3(d[0], d[1], 0)
		model.add_child(pivot)
		B.cyl(pivot, d[3], 0.75, Vector3(0, -0.38, 0), d[2])
		limbs.append(pivot)

func move(dir, delta):
	velocity.x = dir.x * 5.0
	velocity.z = dir.z * 5.0
	velocity.y -= 20.0 * delta
	move_and_slide()
	var walking = dir.length() > 0.1
	if walking:
		model.rotation.y = atan2(-dir.x, -dir.z)
		phase += delta * 9.0
	var a = sin(phase) * 0.6 if walking else 0.0
	for i in 4:
		limbs[i].rotation.x = a if i == 0 or i == 3 else -a
