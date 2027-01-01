class_name Landmarks
# معالم تُبنى بمحاذاة الطريق وتُنار من أسفلها حتى تظهر ليلاً ومن بعيد
static var _mats := {}

static func _m(c: Color, glow := 0.22) -> StandardMaterial3D:
	var key := "%s%s" % [c, glow]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.8
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
		m.disable_fog = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[key] = m
	return _mats[key]

static func box(n: Node3D, pos: Vector3, size: Vector3, c: Color, glow := 0.22) -> MeshInstance3D:
	return CarFactory._part(n, CarFactory._box(size), _m(c, glow), pos)

static func cyl(n: Node3D, pos: Vector3, r0: float, r1: float, h: float, c: Color, sides := 16, glow := 0.22) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = r0
	mesh.top_radius = r1
	mesh.height = h
	mesh.radial_segments = sides
	mesh.rings = 1
	return CarFactory._part(n, mesh, _m(c, glow), pos)

static func dome(n: Node3D, pos: Vector3, r: float, c: Color) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r
	s.is_hemisphere = true
	CarFactory._part(n, s, _m(c, 0.3), pos)

static func beam(n: Node3D, a: Vector3, b: Vector3, t: float, c: Color, glow := 0.6) -> void:
	var m := box(n, (a + b) * 0.5, Vector3(t, t, 1), c, glow)
	var d := (b - a).normalized()
	m.basis = Basis.looking_at(d, Vector3.RIGHT if absf(d.y) > 0.98 else Vector3.UP) * Basis.from_scale(Vector3(1, 1, a.distance_to(b)))

static func arch(n: Node3D, x: float, y: float, r: float, c: Color, thick := 1.6) -> void:
	for k in 10:
		var a := PI * k / 10.0
		var b := PI * (k + 1) / 10.0
		beam(n, Vector3(x + cos(a) * r, y + sin(a) * r, 0), Vector3(x + cos(b) * r, y + sin(b) * r, 0), thick, c, 0.3)

static func lattice(n: Node3D, height: float, c: Color, c2: Color) -> void:
	var levels := 12
	var previous := []
	for k in levels + 1:
		var t := float(k) / levels
		var half := 17.0 * pow(1.0 - t, 2.2) + 1.2
		var y := t * height
		var ring := [Vector3(-half, y, -half), Vector3(half, y, -half), Vector3(half, y, half), Vector3(-half, y, half)]
		for i in 4:
			var col := c if (k / 2) % 2 == 0 else c2
			beam(n, ring[i], ring[(i + 1) % 4], 0.5, col)
			if k > 0:
				beam(n, previous[i], ring[i], 1.3, col)
				beam(n, previous[i], ring[(i + 1) % 4], 0.35, col)
		if k in [3, 6]:
			box(n, Vector3(0, y, 0), Vector3(half * 2.4, 1.4, half * 2.4), c, 0.5)
		previous = ring
	beam(n, Vector3(0, height, 0), Vector3(0, height + 12, 0), 0.6, c2, 1.5)

static func tower(n: Node3D, height: float, c: Color) -> void:
	var y := 0.0
	for k in 6:
		var h := height * (0.3 - k * 0.04)
		var r := 9.0 * (1.0 - k * 0.15)
		cyl(n, Vector3(0, y + h / 2, 0), r, r * 0.9, h, c, 6, 0.3)
		for f in int(h / 4.0):
			cyl(n, Vector3(0, y + 2 + f * 4, 0), r * 1.01, r * 1.01, 0.35, Color(1, 0.85, 0.5), 6, 1.4)
		y += h
	beam(n, Vector3(0, y, 0), Vector3(0, y + height * 0.18, 0), 0.8, c)

static func build(n: Node3D, city: int) -> void:
	var sand := Color(0.62, 0.48, 0.28)
	var stone := Color(0.62, 0.58, 0.5)
	var gold := Color(0.85, 0.62, 0.15)
	var blue := Color(0.03, 0.18, 0.6)
	var dark := Color(0.04, 0.035, 0.03)
	match city:
		0: # بوابة عشتار
			for x in [-15.0, 15.0]:
				box(n, Vector3(x, 17, 0), Vector3(12, 34, 12), blue, 0.35)
				for k in 4:
					box(n, Vector3(x - 4.5 + k * 3, 35.5, 5), Vector3(1.8, 3, 1.8), blue, 0.35)
				for row in 4:
					for dx in [-2.5, 2.5]:
						box(n, Vector3(x + dx, 6 + row * 7.5, 6.1), Vector3(3.2, 1.8, 0.2), gold, 0.7)
						box(n, Vector3(x + dx + 1.4, 7.4 + row * 7.5, 6.1), Vector3(0.9, 1.4, 0.2), gold, 0.7)
			box(n, Vector3(0, 24, 0), Vector3(18, 10, 10), blue, 0.35)
			arch(n, 0, 12, 7.5, gold)
			for k in 6:
				box(n, Vector3(-7.5 + k * 3, 30.5, 4), Vector3(1.8, 3, 1.8), blue, 0.35)
		1: # برج دبي الشاهق
			tower(n, 110.0, Color(0.35, 0.5, 0.65))
		2: # برج طوكيو
			lattice(n, 75.0, Color(0.9, 0.18, 0.04), Color(0.9, 0.9, 0.85))
		3: # برج إيفل
			lattice(n, 80.0, Color(0.85, 0.55, 0.18), Color(0.85, 0.55, 0.18))
		4: # الأهرامات
			cyl(n, Vector3(0, 16, -6), 27, 0, 32, sand, 4)
			cyl(n, Vector3(-28, 11, 6), 18, 0, 22, sand, 4)
			cyl(n, Vector3(24, 8, 10), 13, 0, 16, sand, 4)
		5: # قصر المصمك وبرج خلفه
			box(n, Vector3(0, 7, 0), Vector3(30, 14, 8), sand)
			for x in [-17.0, 17.0]:
				cyl(n, Vector3(x, 11, 0), 5.5, 4.5, 22, sand, 14)
				for k in 8:
					box(n, Vector3(x + cos(k * TAU / 8) * 4, 23, sin(k * TAU / 8) * 4), Vector3(1.2, 2.4, 1.2), sand)
			for k in 9:
				box(n, Vector3(-12 + k * 3, 15, 3.5), Vector3(1.4, 2.2, 1), sand)
			box(n, Vector3(0, 4, 4.1), Vector3(5, 8, 0.3), dark, 0.0)
			var back := Node3D.new()
			back.position = Vector3(8, 0, -22)
			n.add_child(back)
			tower(back, 85.0, Color(0.55, 0.6, 0.65))
		6: # مئذنة وقبة على الطراز الأموي
			box(n, Vector3(8, 8, 0), Vector3(24, 16, 14), stone)
			dome(n, Vector3(8, 16, 0), 9.0, Color(0.1, 0.35, 0.3))
			box(n, Vector3(-12, 18, 0), Vector3(7, 36, 7), stone)
			for level in [36.0, 46.0]:
				cyl(n, Vector3(-12, level, 0), 5.0, 5.0, 1.4, stone, 8)
			cyl(n, Vector3(-12, 41, 0), 3.0, 3.0, 10, stone, 8)
			cyl(n, Vector3(-12, 52, 0), 3.2, 0.1, 11, Color(0.1, 0.35, 0.3), 8)
			for k in 5:
				box(n, Vector3(-1 + k * 4.5, 5, 7.1), Vector3(2.4, 6, 0.2), Color(1, 0.75, 0.4), 1.0)
		7: # أعمدة جبل القلعة
			box(n, Vector3(0, 4, 0), Vector3(34, 8, 16), Color(0.4, 0.32, 0.2))
			for k in 6:
				var h := 30.0 if k < 4 else 18.0
				cyl(n, Vector3(-13 + k * 5.2, 8 + h / 2, 0), 1.9, 1.6, h, sand, 14, 0.35)
				box(n, Vector3(-13 + k * 5.2, 8.6 + h, 0), Vector3(4.4, 1.6, 4.4), sand, 0.35)
			box(n, Vector3(-5.2, 41, 0), Vector3(20, 3, 4.6), sand, 0.35)
		8: # صومعة حسان
			box(n, Vector3(0, 24, 0), Vector3(16, 48, 16), Color(0.72, 0.4, 0.24))
			for row in 4:
				for k in 3:
					box(n, Vector3(-4.5 + k * 4.5, 10 + row * 9, 8.1), Vector3(2.6, 5, 0.2), dark, 0.0)
				box(n, Vector3(0, 15 + row * 9, 0), Vector3(17, 0.8, 17), stone, 0.35)
			for x in range(-3, 4):
				box(n, Vector3(x * 2.4, 49.5, 8), Vector3(1.4, 3, 1), Color(0.72, 0.4, 0.24))
			for k in 8:
				cyl(n, Vector3(-28 + k * 8, 4, 16), 1.6, 1.6, 8, stone, 10)
		9: # برج الساعة
			box(n, Vector3(0, 25, 0), Vector3(11, 50, 11), sand)
			for k in 5:
				box(n, Vector3(-4 + k * 2, 25, 5.6), Vector3(0.5, 48, 0.3), gold, 0.5)
			box(n, Vector3(0, 55, 0), Vector3(14, 12, 14), sand, 0.35)
			for a in 4:
				var side := Node3D.new()
				side.rotation.y = a * PI / 2
				n.add_child(side)
				var face := cyl(side, Vector3(0, 55, 7.2), 4.8, 4.8, 0.4, Color(1, 0.92, 0.7), 32, 1.3)
				face.rotation.x = PI / 2
				beam(side, Vector3(0, 55, 7.6), Vector3(0, 58.6, 7.6), 0.45, dark, 0.0)
				beam(side, Vector3(0, 55, 7.6), Vector3(2.4, 55, 7.6), 0.55, dark, 0.0)
			box(n, Vector3(0, 64, 0), Vector3(11, 6, 11), sand, 0.35)
			cyl(n, Vector3(0, 76, 0), 8.0, 0.2, 18, Color(0.12, 0.2, 0.22), 4)
		10: # الكولوسيوم
			for level in 3:
				for k in 30:
					var a := TAU * k / 30
					if level == 2 and k > 4 and k < 16:
						continue
					var p := Vector3(cos(a) * 24, level * 9, sin(a) * 18)
					box(n, p + Vector3(0, 4, 0), Vector3(2.2, 8, 2.6), sand, 0.35).rotation.y = -a
					box(n, p + Vector3(0, 8.6, 0), Vector3(2.8, 1.4, 5.4), sand, 0.35).rotation.y = -a
					box(n, p * Vector3(0.9, 1, 0.9) + Vector3(0, 4, 0), Vector3(0.3, 7, 4.6), Color(1, 0.55, 0.2), 0.55).rotation.y = -a
		11: # بوابة القلعة
			for x in [-20.0, -10.0, 0.0, 10.0, 20.0]:
				box(n, Vector3(x - 5, 12, 0), Vector3(3, 24, 7), stone)
				arch(n, x, 16.0 if x == 0.0 else 13.0, 3.6, stone, 2.2)
			box(n, Vector3(25, 12, 0), Vector3(3, 24, 7), stone)
			box(n, Vector3(0, 24, 0), Vector3(54, 5, 8), stone)
			box(n, Vector3(0, 29, 0), Vector3(20, 5, 7), stone, 0.3)
		12: # بوابة براندنبورغ
			for k in 6:
				for z in [-4.0, 4.0]:
					cyl(n, Vector3(-22.5 + k * 9, 13, z), 1.7, 1.5, 26, sand, 14, 0.4)
			box(n, Vector3(0, 28, 0), Vector3(52, 5, 13), sand, 0.4)
			box(n, Vector3(0, 33, 0), Vector3(30, 5, 10), sand, 0.4)
			for x in [-4.5, -1.5, 1.5, 4.5]:
				box(n, Vector3(x, 38, 2), Vector3(1.4, 4, 4), Color(0.15, 0.5, 0.4), 0.6)
				box(n, Vector3(x, 40.5, 3.5), Vector3(1, 2.4, 1.6), Color(0.15, 0.5, 0.4), 0.6)
		_: # البارثينون
			for k in 3:
				box(n, Vector3(0, 1 + k * 2, 0), Vector3(50 - k * 2, 2, 26 - k * 2), stone)
			for k in 9:
				for z in [-10.0, 10.0]:
					cyl(n, Vector3(-20 + k * 5, 16, z), 1.6, 1.3, 20, stone, 12, 0.45)
			box(n, Vector3(0, 28, 0), Vector3(46, 4, 24), stone, 0.4)
			var roof := PrismMesh.new()
			roof.size = Vector3(46, 8, 24)
			CarFactory._part(n, roof, _m(stone, 0.35), Vector3(0, 34, 0))
