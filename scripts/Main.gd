extends Node3D
var world = preload("res://scripts/World.gd").new()
var player = preload("res://scripts/Player.gd").new()
var tractor = preload("res://scripts/Tractor.gd").new()
var hud = preload("res://scripts/Hud.gd").new()
var cam = preload("res://scripts/CamRig.gd").new()
var menu = preload("res://scripts/Settings.gd").new()
var driving = false
var carried = null

func _ready():
	var env = Environment.new()
	var sky = Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.68, 0.76, 0.86)
	env.fog_density = 0.0025
	env.fog_sky_affect = 0.0
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.shadow_enabled = false
	add_child(sun)
	add_child(world)
	player.position = Vector3(0, 0.1, 2)
	add_child(player)
	tractor.position = Vector3(-5, 0.1, 3)
	add_child(tractor)
	cam.fov = 45
	cam.cfg = menu
	cam.target = player
	cam.exclude.append(player.get_rid())
	cam.exclude.append(tractor.get_rid())
	cam.position = Vector3(9, 15, 14)
	menu.sun = sun
	menu.cam = cam
	add_child(menu)
	add_child(cam)
	cam.current = true
	var layer = CanvasLayer.new()
	add_child(layer)
	hud.menu = menu
	hud.cam = cam
	layer.add_child(hud)
	hud.pressed_button.connect(on_button)

func on_button(id):
	if id == "use":
		toggle_vehicle()
	elif id == "act" and not driving:
		toggle_bale()

func toggle_vehicle():
	if not driving:
		if carried or player.position.distance_to(tractor.position) > 3.5:
			return
		driving = true
		player.visible = false
		player.shape.disabled = true
	else:
		if abs(tractor.speed) > 1.0:
			return
		var skip : Array[RID] = [tractor.get_rid(), player.get_rid()]
		var from = tractor.position + Vector3.UP
		for side in [-1, 1]:
			var to = from + tractor.global_transform.basis.x * side * 2.0
			if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to + (to - from) * 0.25, 0xFFFFFFFF, skip)).is_empty():
				player.position = Vector3(to.x, tractor.position.y + 0.1, to.z)
				player.shape.disabled = false
				player.visible = true
				driving = false
				tractor.speed = 0.0
				break
	hud.driving = driving
	hud.held.clear()

func toggle_bale():
	var fwd = -player.model.global_transform.basis.z
	if carried:
		var p = player.position + fwd * 1.4
		carried.position = Vector3(p.x, 0.6, p.z)
		carried.get_child(0).disabled = false
		carried = null
		return
	for b in world.bales:
		if b.position.distance_to(player.position) < 2.2:
			carried = b
			b.get_child(0).disabled = true
			return

func _unhandled_key_input(e):
	if e.pressed and not e.echo:
		if e.keycode == KEY_E:
			on_button("use")
		elif e.keycode == KEY_F:
			on_button("act")

func key(a, b):
	return Input.is_key_pressed(a) or Input.is_key_pressed(b)

func _physics_process(delta):
	var k = Vector2(int(key(KEY_D, KEY_RIGHT)) - int(key(KEY_A, KEY_LEFT)), int(key(KEY_S, KEY_DOWN)) - int(key(KEY_W, KEY_UP)))
	var v = (k + hud.stick).limit_length(1.0)
	if driving:
		tractor.drive(key(KEY_W, KEY_UP) or hud.is_held("gas"), key(KEY_S, KEY_DOWN) or hud.is_held("brake"), v.x, delta)
		player.position = tractor.position
	else:
		var right = cam.global_transform.basis.x
		var back = Vector3(right.x, 0, right.z).normalized().cross(Vector3.UP)
		player.move(right * v.x + back * v.y, delta)
		tractor.drive(false, false, 0.0, delta)
		if carried:
			carried.position = player.position - player.model.global_transform.basis.z * 0.9 + Vector3(0, 1.2, 0)
