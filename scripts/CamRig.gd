extends Camera3D
# Камера зверху під кутом: обертання, зум, переміщення
const HALF = 98.0
var cfg # Settings.gd
var target : Node3D
var exclude : Array[RID] = []
var yaw = 32.0
var pitch = 42.0
var dist = 20.0
var pan = Vector3.ZERO
var last = Vector3.ZERO
var focus = Vector3.ZERO
var cur = Vector3(32, 42, 20) # згладжені yaw, pitch, dist
var fingers = {}

func home():
	yaw = 32.0
	pitch = 42.0
	dist = 20.0
	pan = Vector3.ZERO

func rotate_view(d):
	var s = cfg.v.rot_sens * (-1.0 if cfg.v.invert else 1.0)
	yaw = wrapf(yaw - d.x * 0.3 * s, -180, 180)
	pitch = clamp(pitch + d.y * 0.2 * s, 30, 70)

func zoom(f):
	dist = clamp(dist * f, cfg.v.min_dist, cfg.v.max_dist)

func move_view(d):
	pan -= Basis(Vector3.UP, deg_to_rad(yaw)).xform(Vector3(d.x, 0, d.y)) * dist * 0.0015 * cfg.v.pan_speed

func _unhandled_input(e):
	if cfg.is_open():
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom(1.0 - 0.1 * cfg.v.zoom_speed)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom(1.0 + 0.1 * cfg.v.zoom_speed)
	elif e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			rotate_view(e.relative)
		elif e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			move_view(e.relative)
	elif e is InputEventKey and e.pressed and e.keycode == KEY_R:
		home()
	elif OS.has_feature("mobile"):
		touch(e)

func touch(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			fingers[e.index] = e.position
		else:
			fingers.erase(e.index)
	elif e is InputEventScreenDrag and fingers.has(e.index):
		var old = fingers[e.index]
		fingers[e.index] = e.position
		if fingers.size() == 1:
			rotate_view(e.relative)
			return
		for i in fingers:
			if i != e.index:
				var a = old.distance_to(fingers[i])
				var b = e.position.distance_to(fingers[i])
				if a > 10 and b > 10:
					zoom(pow(a / b, cfg.v.zoom_speed))
				move_view(e.relative * 0.5)
				return

func release(index):
	fingers.erase(index)

func _physics_process(delta):
	if cfg.is_open():
		fingers.clear()
	var k = Vector2(int(Input.is_key_pressed(KEY_L)) - int(Input.is_key_pressed(KEY_J)), int(Input.is_key_pressed(KEY_K)) - int(Input.is_key_pressed(KEY_I)))
	move_view(-k * delta * 600.0)
	var t = target.position
	if t.distance_to(last) > 0.02:
		pan = pan.lerp(Vector3.ZERO, min(1.0, 3.0 * delta))
	last = t
	var f = t + pan
	f.x = clamp(f.x, -HALF, HALF)
	f.z = clamp(f.z, -HALF, HALF)
	pan = f - t
	var w = min(1.0, 10.0 * delta)
	focus = focus.lerp(f + Vector3.UP, w)
	cur.x = rad_to_deg(lerp_angle(deg_to_rad(cur.x), deg_to_rad(yaw), w))
	cur.y = lerp(cur.y, pitch, w)
	cur.z = lerp(cur.z, clamp(dist, cfg.v.min_dist, cfg.v.max_dist), w)
	# якщо щось затуляє огляд, спершу піднімаємо камеру, потім наближаємо
	var space = get_world_3d().direct_space_state
	var pos
	var hit = {}
	for up in [0, 12, 24, 36]:
		var p = deg_to_rad(min(cur.y + up, 80))
		var y = deg_to_rad(cur.x)
		pos = focus + Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p)) * cur.z
		pos.x = clamp(pos.x, -HALF, HALF)
		pos.z = clamp(pos.z, -HALF, HALF)
		hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(focus, pos, 0xFFFFFFFF, exclude))
		if hit.is_empty():
			break
	if not hit.is_empty():
		pos = hit.position.lerp(focus, 0.1)
	pos.y = max(pos.y, 2.0)
	position = position.lerp(pos, min(1.0, 14.0 * delta))
	if position.distance_to(focus) > 0.5:
		look_at(focus, Vector3.UP)
