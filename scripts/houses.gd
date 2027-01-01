class_name Houses
# طراز معماري لكل مدينة. الزخارف تُجمع وتُرسم بـ MultiMesh حتى تبقى سريعة
var track: Node3D
var city: int
var rng: RandomNumberGenerator
var walls: Array
var parts := {}
var at := Transform3D()
var w := 10.0
var h := 10.0

func _init(t: Node3D, c: int, r: RandomNumberGenerator, wall_mats: Array) -> void:
	track = t
	city = c
	rng = r
	walls = wall_mats

# قطعة بإحداثيات المبنى: x على طول الواجهة، y للأعلى، z نحو الطريق
func _put(shape: String, pos: Vector3, size: Vector3, color: Color, turn := Basis(), glow := 0.0, rough := 0.8) -> void:
	var key := "%s|%s|%s|%s" % [shape, color, glow, rough]
	if not parts.has(key):
		parts[key] = [shape, Mats.make(color, rough, 0.0, glow), []]
	parts[key][2].append(at * Transform3D(turn * Basis.from_scale(size), pos))

func _body(width: float, height: float, lift := 0.0, shift := Vector3.ZERO) -> void:
	var mesh := CarFactory._box(Vector3(width, height, width))
	var mi: MeshInstance3D = track._add(mesh, walls[rng.randi() % walls.size()], at * (shift + Vector3.UP * (lift + height / 2)))
	mi.basis = at.basis

func _floors(top: float) -> Array:
	var out := []
	var y := 4.4
	while y + 3.0 < top:
		out.append(y)
		y += 3.2
	return out

func _columns(cell: float) -> Array:
	var n := maxi(1, int(w / cell))
	var out := []
	for k in n:
		out.append((k + 0.5) * w / n - w / 2)
	return out

func _parapet(color: Color, step: float, shape: String, size: Vector3, top: float) -> void:
	_put("box", Vector3(0, top + 0.15, w / 2), Vector3(w + 0.3, 0.4, 0.3), color)
	var x := -w / 2 + step / 2
	while x < w / 2:
		_put(shape, Vector3(x, top + 0.35 + size.y / 2, w / 2), size, color)
		x += step

func _balcony(x: float, y: float, width: float, slab: Color, rail: Color) -> void:
	_put("box", Vector3(x, y, w / 2 + 0.45), Vector3(width, 0.14, 0.9), slab)
	_put("box", Vector3(x, y + 0.95, w / 2 + 0.87), Vector3(width, 0.07, 0.07), rail)
	var bar := -width / 2 + 0.1
	while bar < width / 2:
		_put("box", Vector3(x + bar, y + 0.5, w / 2 + 0.87), Vector3(0.05, 0.9, 0.05), rail)
		bar += 0.45

func _bay(x: float, y: float, frame: Color) -> void: # نافذة بارزة (شناشيل)
	_put("box", Vector3(x, y + 1.3, w / 2 + 0.45), Vector3(2.2, 2.6, 0.9), frame)
	_put("box", Vector3(x, y - 0.15, w / 2 + 0.4), Vector3(2.4, 0.3, 0.9), frame.darkened(0.3))
	_put("prism", Vector3(x, y + 2.9, w / 2 + 0.45), Vector3(2.6, 0.6, 1.1), frame.darkened(0.4))
	for k in 3:
		_put("box", Vector3(x - 0.65 + k * 0.65, y + 1.4, w / 2 + 0.91), Vector3(0.45, 1.7, 0.04), Color(1.0, 0.72, 0.35), Basis(), 0.7)
		_put("box", Vector3(x - 0.65 + k * 0.65, y + 1.4, w / 2 + 0.94), Vector3(0.05, 1.7, 0.03), frame.darkened(0.5))

func _gable(color: Color, rise: float) -> void:
	_put("prism", Vector3(0, h + rise / 2, 0), Vector3(w + 0.8, rise, w + 0.8), color)

func _chimneys(color: Color, rise: float) -> void:
	for x in [-w * 0.3, w * 0.3]:
		_put("box", Vector3(x, h + rise * 0.7, 0), Vector3(0.9, rise, 0.9), color)
		_put("box", Vector3(x, h + rise * 1.25, 0), Vector3(1.1, 0.25, 1.1), color.darkened(0.4))

func _cap(color: Color) -> void:
	_put("box", Vector3(0, h + 0.2, 0), Vector3(w + 0.6, 0.4, w + 0.6), color)

func build(ground: Vector3, width: float, height: float, road: Vector3, yaw: float) -> void:
	w = width
	h = height
	# نجعل z المحلي هو الواجهة المطلة على الطريق
	var to := road - ground
	var best := 0.0
	var found := -INF
	for k in 4:
		var a := yaw + k * PI / 2
		var d := Vector3(sin(a), 0, cos(a)).dot(to)
		if d > found:
			found = d
			best = a
	at = Transform3D(Basis(Vector3.UP, best), Vector3(ground.x, 0, ground.z))
	var wood := Color(0.24, 0.12, 0.05)
	var iron := Color(0.05, 0.05, 0.06)
	match city:
		0: # بغداد: طابوق أصفر وشناشيل خشبية وشرفات مسننة
			_body(w, h)
			for x in _columns(4.2):
				if rng.randf() < 0.75:
					_bay(x, 4.6, wood)
			_parapet(Color(0.62, 0.48, 0.28), 1.3, "box", Vector3(0.7, 0.8, 0.3), h)
			if rng.randf() < 0.3:
				_put("dome", Vector3(0, h, 0), Vector3(w * 0.6, w * 0.55, w * 0.6), Color(0.03, 0.35, 0.5), Basis(), 0.15, 0.3)
		1: # دبي: أبراج زجاجية متدرجة أو أسطوانية
			var glass := Color(0.12, 0.3, 0.45)
			if rng.randf() < 0.45:
				_body(w, 9.0)
				_put("cyl", Vector3(0, 9 + h / 2, 0), Vector3(w * 0.85, h, w * 0.85), glass, Basis(), 0.12, 0.1)
				for y in range(12, int(h + 9), 4):
					_put("cyl", Vector3(0, y, 0), Vector3(w * 0.87, 0.18, w * 0.87), Color(0.6, 0.85, 1.0), Basis(), 1.1)
				_put("cone", Vector3(0, 9 + h + 5, 0), Vector3(w * 0.5, 10, w * 0.5), Color(0.75, 0.8, 0.85), Basis(), 0.3, 0.2)
			else:
				_body(w, h * 0.6)
				_body(w * 0.75, h * 0.3, h * 0.6)
				_body(w * 0.5, h * 0.2, h * 0.9)
				_put("box", Vector3(0, h * 1.1 + 5, 0), Vector3(0.3, 10, 0.3), Color(0.9, 0.9, 1.0), Basis(), 1.0)
				for s in [-1.0, 1.0]:
					_put("box", Vector3(s * w * 0.5, h * 0.3, w / 2 + 0.05), Vector3(0.18, h * 0.6, 0.1), Color(0.2, 0.9, 1.0), Basis(), 1.6)
		2: # طوكيو: عمارات ضيقة بلافتات رأسية وطوابق متراكبة
			_body(w, h * 0.75)
			_body(w * 0.7, h * 0.25, h * 0.75, Vector3(rng.randf_range(-1.5, 1.5), 0, -1))
			var neon := [Color(1, 0.1, 0.35), Color(0.1, 0.8, 1), Color(1, 0.8, 0.1), Color(0.6, 0.2, 1)]
			for k in 2:
				var x := -w / 2 + 0.7 + k * (w - 1.4)
				var tall := rng.randf_range(6, h * 0.55)
				_put("box", Vector3(x, 5 + tall / 2, w / 2 + 0.6), Vector3(0.9, tall, 0.25), neon[rng.randi() % 4], Basis(), 1.6)
				for j in int(tall / 1.4):
					_put("box", Vector3(x, 6 + j * 1.4, w / 2 + 0.75), Vector3(0.5, 0.7, 0.04), Color(0.03, 0.03, 0.05))
			for y in _floors(h * 0.75):
				_put("box", Vector3(0, y - 0.35, w / 2 + 0.2), Vector3(w, 0.15, 0.4), Color(0.3, 0.3, 0.33))
		3: # باريس: حجر كريمي وشرفات حديدية طويلة وسقف مانسارد
			h = 17.6
			_body(w, h)
			for y in [_floors(h)[0], _floors(h)[-1]]:
				_balcony(0, y - 0.1, w - 0.4, Color(0.72, 0.66, 0.54), iron)
			_put("mansard", Vector3(0, h + 1.8, 0), Vector3(w + 0.4, 3.6, w + 0.4), Color(0.14, 0.17, 0.23))
			for x in _columns(3.2):
				_put("box", Vector3(x, h + 1.5, w / 2 - 0.3), Vector3(1.1, 1.5, 0.9), Color(0.75, 0.7, 0.6))
				_put("box", Vector3(x, h + 1.4, w / 2 + 0.17), Vector3(0.7, 1.0, 0.04), Color(1, 0.8, 0.45), Basis(), 0.7)
			_chimneys(Color(0.55, 0.3, 0.2), 4.6)
		4: # القاهرة: شرفات لكل شباك وأطباق فضائية وأعمدة حديد على السطح
			_body(w, h)
			for y in _floors(h):
				for x in _columns(3.0):
					if rng.randf() < 0.65:
						_balcony(x, y + 0.7, 2.2, Color(0.66, 0.52, 0.32), iron)
					if rng.randf() < 0.2:
						_put("box", Vector3(x + 0.9, y + 0.4, w / 2 + 0.2), Vector3(0.8, 0.5, 0.4), Color(0.7, 0.7, 0.68))
			_cap(Color(0.45, 0.35, 0.22))
			for k in 4:
				var p := Vector3(rng.randf_range(-0.4, 0.4) * w, h + 1.0, rng.randf_range(-0.4, 0.4) * w)
				_put("cyl", p, Vector3(1.6, 0.1, 1.6), Color(0.75, 0.75, 0.72), Basis(Vector3.RIGHT, 1.0))
				_put("box", p + Vector3(0.9, 0.3, 0), Vector3(0.08, 2.4, 0.08), iron)
		5: # الرياض: طين نجدي بشرفات مثلثة ومزاريب خشب
			_body(w, h)
			var mud := Color(0.55, 0.34, 0.18)
			_parapet(mud, 1.2, "prism", Vector3(1.0, 1.1, 0.3), h)
			_put("box", Vector3(0, 4.25, w / 2 + 0.05), Vector3(w, 0.5, 0.1), Color(0.9, 0.86, 0.76))
			for y in _floors(h):
				for x in _columns(3.2):
					_put("prism", Vector3(x, y + 2.3, w / 2 + 0.08), Vector3(1.4, 0.7, 0.1), Color(0.92, 0.88, 0.78))
			for x in _columns(3.0):
				_put("box", Vector3(x, h - 0.7, w / 2 + 0.5), Vector3(0.18, 0.18, 1.0), wood)
		6: # دمشق: أبلق (حجر أسود وأبيض) وطابق خشبي بارز
			_body(w, h)
			var y := 4.2
			while y < h:
				_put("box", Vector3(0, y, w / 2 + 0.04), Vector3(w, 0.35, 0.08), Color(0.06, 0.055, 0.05))
				_put("box", Vector3(0, y + 0.35, w / 2 + 0.04), Vector3(w, 0.35, 0.08), Color(0.8, 0.76, 0.66))
				y += 1.6
			_put("box", Vector3(0, 6.3, w / 2 + 0.55), Vector3(w * 0.6, 3.4, 1.1), Color(0.3, 0.17, 0.08))
			for x in [-0.2, 0.0, 0.2]:
				_put("box", Vector3(x * w, 6.4, w / 2 + 1.12), Vector3(1.0, 2.0, 0.05), Color(1, 0.75, 0.4), Basis(), 0.8)
			_cap(wood)
		7: # عمّان: مكعبات حجر أبيض متدرجة كبيوت الجبل
			var lower := maxf(h * 0.55, 8.0)
			_body(w, lower)
			_body(w * 0.7, h * 0.4, lower, Vector3(-w * 0.15, 0, -w * 0.15))
			_body(w * 0.42, h * 0.3, lower + h * 0.4, Vector3(-w * 0.26, 0, -w * 0.22))
			_put("box", Vector3(0, lower + 0.2, 0), Vector3(w + 0.3, 0.4, w + 0.3), Color(0.88, 0.85, 0.76))
			for k in 3:
				_put("cyl", Vector3(w * 0.35 - k * 1.3, lower + 1.2, w * 0.3), Vector3(1.0, 1.6, 1.0), Color(0.08, 0.08, 0.09) if k == 1 else Color(0.85, 0.85, 0.82))
		8: # الرباط: جدران بيضاء بقاعدة طينية وقرميد أخضر وأبواب زرقاء
			_body(w, h)
			_put("box", Vector3(0, 4.3, w / 2 + 0.55), Vector3(w + 0.3, 0.25, 1.3), Color(0.04, 0.32, 0.18), Basis(Vector3.RIGHT, 0.4))
			_parapet(Color(0.04, 0.32, 0.18), 0.9, "box", Vector3(0.5, 0.5, 0.4), h)
			for y in _floors(h):
				for x in _columns(2.6):
					_put("box", Vector3(x, y + 0.5, w / 2 + 0.2), Vector3(1.4, 0.2, 0.4), Color(0.03, 0.2, 0.55))
			_put("box", Vector3(0, 1.6, w / 2 + 0.07), Vector3(1.8, 3.0, 0.1), Color(0.02, 0.22, 0.6))
			_put("dome", Vector3(0, 3.1, w / 2 + 0.07), Vector3(1.8, 1.8, 0.2), Color(0.02, 0.22, 0.6))
		9: # لندن: طابوق أحمر ونوافذ بارزة وسقف حاد ومداخن
			_body(w, h)
			for x in _columns(5.0):
				for y in _floors(minf(h, 14.0)):
					_put("box", Vector3(x, y + 1.3, w / 2 + 0.3), Vector3(2.4, 2.5, 0.6), Color(0.82, 0.8, 0.74))
					_put("box", Vector3(x, y + 1.4, w / 2 + 0.62), Vector3(1.9, 1.8, 0.04), Color(1, 0.78, 0.4), Basis(), 0.55)
					_put("box", Vector3(x, y + 1.4, w / 2 + 0.66), Vector3(0.07, 1.8, 0.03), Color(0.9, 0.9, 0.85))
			_gable(Color(0.1, 0.12, 0.15), 4.5)
			_chimneys(Color(0.42, 0.16, 0.1), 5.0)
		10: # روما: جدران مغراء ومصاريع خضراء وقرميد
			_body(w, h)
			for y in _floors(h):
				for x in _columns(3.0):
					for s in [-1.0, 1.0]:
						_put("box", Vector3(x + s * 0.9, y + 1.3, w / 2 + 0.1), Vector3(0.45, 1.9, 0.12), Color(0.06, 0.24, 0.14))
					_put("box", Vector3(x, y + 2.45, w / 2 + 0.15), Vector3(1.7, 0.2, 0.3), Color(0.85, 0.78, 0.62))
			_gable(Color(0.55, 0.2, 0.08), 2.6)
			_put("box", Vector3(0, h - 0.2, w / 2 + 0.3), Vector3(w + 0.6, 0.4, 0.6), Color(0.85, 0.78, 0.62))
		11: # مدريد: شرفة حديدية لكل شباك وأبراج ركنية
			_body(w, h)
			for y in _floors(h):
				for x in _columns(2.8):
					_balcony(x, y + 0.5, 1.7, Color(0.9, 0.86, 0.76), iron)
			_cap(Color(0.9, 0.86, 0.76))
			for x in [-w * 0.35, w * 0.35]:
				_put("box", Vector3(x, h + 1.6, w * 0.3), Vector3(2.4, 2.8, 2.4), Color(0.8, 0.55, 0.3))
				_put("mansard", Vector3(x, h + 3.9, w * 0.3), Vector3(2.8, 1.8, 2.8), Color(0.55, 0.18, 0.08))
		12: # برلين: سقف أحمر حاد بنوافذ علوية وأفاريز
			_body(w, h)
			_gable(Color(0.42, 0.1, 0.06), w * 0.45)
			for x in _columns(3.6):
				_put("box", Vector3(x, h + 1.4, w * 0.36), Vector3(1.3, 1.4, 1.4), Color(0.75, 0.72, 0.66))
				_put("prism", Vector3(x, h + 2.45, w * 0.36), Vector3(1.6, 0.7, 1.6), Color(0.3, 0.07, 0.05))
				_put("box", Vector3(x, h + 1.4, w * 0.36 + 0.72), Vector3(0.8, 0.9, 0.04), Color(1, 0.8, 0.45), Basis(), 0.7)
			for y in _floors(h):
				_put("box", Vector3(0, y - 0.3, w / 2 + 0.15), Vector3(w + 0.2, 0.25, 0.3), Color(0.85, 0.83, 0.78))
		_: # أثينا: أبيض بشرفات ممتدة ومظلات وعرائش زرقاء
			_body(w, h)
			for y in _floors(h):
				_balcony(0, y - 0.1, w - 0.2, Color(0.92, 0.92, 0.9), Color(0.05, 0.22, 0.6))
				if rng.randf() < 0.5:
					_put("box", Vector3(rng.randf_range(-0.2, 0.2) * w, y + 2.6, w / 2 + 0.6), Vector3(w * 0.4, 0.08, 1.2), Color(0.05, 0.3, 0.65), Basis(Vector3.RIGHT, 0.4))
			_cap(Color(0.92, 0.92, 0.9))
			for k in 5:
				_put("box", Vector3(-w * 0.4 + k * w * 0.2, h + 2.5, w * 0.2), Vector3(0.18, 0.18, w * 0.6), Color(0.05, 0.22, 0.6))
			for x in [-w * 0.4, w * 0.4]:
				_put("box", Vector3(x, h + 1.3, w * 0.45), Vector3(0.2, 2.4, 0.2), Color(0.92, 0.92, 0.9))

func _mesh(shape: String) -> Mesh:
	match shape:
		"prism": return PrismMesh.new()
		"box": return BoxMesh.new()
		"dome":
			var s := SphereMesh.new()
			s.radius = 0.5
			s.height = 0.5
			s.is_hemisphere = true
			return s
	var c := CylinderMesh.new()
	c.height = 1.0
	c.bottom_radius = 0.5
	c.top_radius = 0.0 if shape == "cone" else (0.36 if shape == "mansard" else 0.5)
	c.radial_segments = 4 if shape == "mansard" else 16
	c.rings = 0
	if shape == "mansard": # مربع بمحاذاة الجدران
		c.bottom_radius = 0.707
		c.top_radius = 0.48
		var st := SurfaceTool.new()
		st.append_from(c, 0, Transform3D(Basis(Vector3.UP, PI / 4), Vector3.ZERO))
		return st.commit()
	return c

func flush() -> void:
	for p in parts.values():
		Flora.scatter(track, _mesh(p[0]), p[1], p[2])
