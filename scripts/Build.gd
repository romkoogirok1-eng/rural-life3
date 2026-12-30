extends RefCounted
# Спільні функції для створення моделей

static func mat(color, noise = 0.0, scale = 0.25, world = true):
	var m = Node3DMaterial.new()
	m.roughness = 0.9
	if noise <= 0.0:
		m.albedo_color = color
		return m
	# безшовні колір і карта нормалей з одного шуму
	var n = FastNoiseLite.new()
	n.seed = randi()
	n.frequency = 0.04
	n.fractal_octaves = 4
	var h = n.get_seamless_image(128, 128)
	var img = Image.create(128, 128, false, Image.FORMAT_RGB8)
	for x in 128:
		for y in 128:
			img.set_pixel(x, y, color.darkened((h.get_pixel(x, y).r * 0.8 + randf() * 0.2) * noise))
	img.generate_mipmaps()
	m.albedo_texture = ImageTexture.create_from_image(img)
	h.bump_map_to_normal_map(4.0)
	h.generate_mipmaps()
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(h)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = world
	m.uv1_scale = Vector3.ONE * scale
	return m

static func mesh(parent, m, material, pos, rot = Vector3.ZERO):
	var mi = MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = material
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

static func box(parent, size, pos, material, rot = Vector3.ZERO):
	var m = BoxMesh.new()
	m.size = size
	return mesh(parent, m, material, pos, rot)

static func cyl(parent, r, h, pos, material, rot = Vector3.ZERO, top = -1.0, seg = 12):
	var m = CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if top < 0 else top
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return mesh(parent, m, material, pos, rot)

static func collider(body, size, pos):
	var c = CollisionShape3D.new()
	var s = BoxShape3D.new()
	s.size = size
	c.shape = s
	c.position = pos
	body.add_child(c)
	return c

static func solid(parent, size, pos):
	var b = StaticBody3D.new()
	b.position = pos
	parent.add_child(b)
	collider(b, size, Vector3.ZERO)
	return b
