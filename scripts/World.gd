extends Node3D
const B = preload("res://scripts/Build.gd")
const HALF = 100.0 # карта 200 x 200 м
var bales = []

func _ready():
	seed(7)
	var grass = B.mat(Color(0.30, 0.45, 0.17), 0.35)
	var dirt = B.mat(Color(0.48, 0.36, 0.23), 0.3, 0.4)
	var soil = B.mat(Color(0.27, 0.17, 0.10), 0.4, 0.5)
	B.box(self, Vector3(200, 1, 200), Vector3(0, -0.5, 0), grass)
	B.solid(self, Vector3(200, 1, 200), Vector3(0, -0.5, 0))
	for s in [-1, 1]:
		B.solid(self, Vector3(1, 6, 200), Vector3(s * HALF, 3, 0))
		B.solid(self, Vector3(200, 6, 1), Vector3(0, 3, s * HALF))
	# дороги
	B.box(self, Vector3(200, 0.04, 6), Vector3(0, 0.02, 12), dirt)
	B.box(self, Vector3(6, 0.04, 100), Vector3(30, 0.03, -38), dirt)
	B.box(self, Vector3(24, 0.04, 22), Vector3(-6, 0.025, -2), dirt)
	house(Vector3(-16, 0, -10))
	barn(Vector3(5, 0, -16))
	field(Vector3(-25, 0, 40), soil)
	field(Vector3(55, 0, -35), soil)
	var hay = B.mat(Color(0.80, 0.66, 0.28), 0.4, 1.5, false) # малюнок тюка рухається разом із ним
	for i in 8:
		var b = B.solid(self, Vector3(1.4, 1.2, 1.2), Vector3(12 + (i % 4) * 1.8, 0.6, -5 + int(i / 4) * 1.6))
		B.cyl(b, 0.65, 1.4, Vector3.ZERO, hay, Vector3(0, 0, 90))
		bales.append(b)
	fence()
	trees()

func house(p):
	var wall = B.mat(Color(0.85, 0.80, 0.68), 0.12, 0.6)
	var roof = B.mat(Color(0.55, 0.20, 0.14), 0.3, 1.0)
	var wood = B.mat(Color(0.32, 0.20, 0.11), 0.3, 1.0)
	var glass = B.mat(Color(0.30, 0.48, 0.60))
	glass.metallic = 0.6
	glass.roughness = 0.2
	B.box(self, Vector3(8, 3.6, 6), p + Vector3(0, 1.8, 0), wall)
	B.solid(self, Vector3(8, 6, 6), p + Vector3(0, 3, 0))
	var r = PrismMesh.new()
	r.size = Vector3(6.8, 2.4, 8.6)
	B.mesh(self, r, roof, p + Vector3(0, 4.8, 0), Vector3(0, 90, 0))
	B.box(self, Vector3(1.2, 2.3, 0.1), p + Vector3(0, 1.15, 3.03), wood)
	for x in [-2.5, 2.5]:
		B.box(self, Vector3(1.5, 1.3, 0.08), p + Vector3(x, 2, 3.02), wood)
		B.box(self, Vector3(1.3, 1.1, 0.08), p + Vector3(x, 2, 3.06), glass)
		B.box(self, Vector3(0.08, 1.1, 0.04), p + Vector3(x, 2, 3.11), wood)
	B.box(self, Vector3(0.08, 1.3, 1.5), p + Vector3(4.02, 2, 0), glass)
	B.box(self, Vector3(0.7, 2, 0.7), p + Vector3(2.5, 5, -1), roof)

func barn(p):
	var red = B.mat(Color(0.50, 0.17, 0.12), 0.25, 1.2)
	var metal = B.mat(Color(0.45, 0.48, 0.50), 0.15, 0.8)
	var dark = B.mat(Color(0.10, 0.08, 0.06))
	B.box(self, Vector3(10, 4.5, 8), p + Vector3(0, 2.25, 0), red)
	B.solid(self, Vector3(10, 7, 8), p + Vector3(0, 3.5, 0))
	var r = PrismMesh.new()
	r.size = Vector3(10.8, 2.5, 8.8)
	B.mesh(self, r, metal, p + Vector3(0, 5.75, 0))
	B.box(self, Vector3(4, 3.6, 0.1), p + Vector3(0, 1.8, 4.03), dark)
	for x in [-2.6, 2.6]:
		B.box(self, Vector3(1.1, 3.6, 0.15), p + Vector3(x, 1.8, 4.08), metal)

func field(p, soil):
	B.box(self, Vector3(36, 0.06, 30), p + Vector3(0, 0.03, 0), soil)
	var leaf = CylinderMesh.new()
	leaf.bottom_radius = 0.22
	leaf.top_radius = 0.0
	leaf.height = 0.5
	leaf.radial_segments = 5
	leaf.rings = 1
	var list = []
	for x in range(-16, 17, 2):
		for z in range(-13, 14):
			list.append(Transform(Basis(), p + Vector3(x, 0.3, z)))
	multi(leaf, B.mat(Color(0.35, 0.58, 0.18)), list)

func multi(m, material, list):
	# ділянки 25 x 25 м, щоб невидимі частини не малювалися
	var cells = {}
	for t in list:
		var key = Vector2i((Vector2(t.origin.x, t.origin.z) / 25.0).floor())
		if not cells.has(key):
			cells[key] = []
		cells[key].append(t)
	for part in cells.values():
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = m
		mm.instance_count = part.size()
		for i in part.size():
			mm.set_instance_transform(i, part[i])
		var n = MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = material
		add_child(n)

func fence():
	var wood = B.mat(Color(0.42, 0.29, 0.17), 0.3, 1.0)
	for i in range(-22, 19, 3):
		B.cyl(self, 0.1, 1.2, Vector3(i, 0.6, -23), wood)
		if i < 18:
			for h in [0.55, 0.95]:
				B.box(self, Vector3(3, 0.1, 0.08), Vector3(i + 1.5, h, -23), wood)
	B.solid(self, Vector3(39, 1.2, 0.2), Vector3(-2.5, 0.6, -23))

func trees():
	var trunk = CylinderMesh.new()
	trunk.bottom_radius = 0.35
	trunk.top_radius = 0.2
	trunk.height = 3.0
	trunk.radial_segments = 8
	var crown = SphereMesh.new()
	crown.radius = 1.6
	crown.height = 2.8
	crown.radial_segments = 10
	crown.rings = 6
	var trunks = []
	var crowns = []
	while trunks.size() < 130:
		var p = Vector3(randf_range(-95, 95), 0, randf_range(-95, 95))
		var yard = abs(p.x) < 38 and p.z > -30 and p.z < 60
		var road = abs(p.z - 12) < 6 or abs(p.x - 30) < 6
		var fld = p.x > 34 and p.x < 76 and p.z > -53 and p.z < -17
		if yard or road or fld:
			continue
		var s = randf_range(0.8, 1.4)
		trunks.append(Transform(Basis().scaled(Vector3.ONE * s), p + Vector3(0, 1.5 * s, 0)))
		for o in [Vector3(0, 3.8, 0), Vector3(0.8, 3.0, 0.4), Vector3(-0.7, 3.2, -0.5)]:
			crowns.append(Transform(Basis().scaled(Vector3.ONE * s * (1.0 if o.x == 0 else 0.75)), p + o * s))
		B.solid(self, Vector3(0.7, 3, 0.7), p + Vector3(0, 1.5, 0))
	multi(trunk, B.mat(Color(0.33, 0.22, 0.13), 0.4, 1.0), trunks)
	multi(crown, B.mat(Color(0.20, 0.38, 0.13), 0.5, 0.8), crowns)
