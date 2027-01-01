class_name Track
extends Node3D
# حلبة مغلقة + مدينة حولها

const HALF := 9.0
const CITIES := [
	{"name": "بغداد", "ground": Color(0.42, 0.36, 0.25), "walls": [Color(0.66, 0.52, 0.34), Color(0.72, 0.62, 0.45), Color(0.55, 0.36, 0.24)], "h": [8.0, 24.0], "tree": "palm", "mark": "domes"},
	{"name": "دبي", "ground": Color(0.6, 0.5, 0.33), "walls": [Color(0.46, 0.56, 0.64), Color(0.72, 0.73, 0.74), Color(0.3, 0.4, 0.5)], "h": [30.0, 90.0], "tree": "palm", "mark": "needle"},
	{"name": "طوكيو", "ground": Color(0.24, 0.25, 0.26), "walls": [Color(0.5, 0.5, 0.52), Color(0.34, 0.36, 0.42), Color(0.68, 0.62, 0.6)], "h": [16.0, 55.0], "tree": "cherry", "mark": "lattice"},
	{"name": "باريس", "ground": Color(0.22, 0.32, 0.16), "walls": [Color(0.76, 0.68, 0.54), Color(0.7, 0.62, 0.5), Color(0.8, 0.74, 0.62)], "h": [12.0, 20.0], "tree": "round", "mark": "iron"},
	{"name": "القاهرة", "ground": Color(0.55, 0.44, 0.26), "walls": [Color(0.72, 0.6, 0.4), Color(0.62, 0.5, 0.34), Color(0.78, 0.68, 0.5)], "h": [8.0, 26.0], "tree": "palm", "mark": "pyramids"},
	{"name": "الرياض", "ground": Color(0.56, 0.42, 0.24), "walls": [Color(0.46, 0.56, 0.64), Color(0.72, 0.66, 0.52), Color(0.3, 0.4, 0.5)], "h": [20.0, 70.0], "tree": "palm", "mark": "tower"},
	{"name": "دمشق", "ground": Color(0.4, 0.34, 0.24), "walls": [Color(0.6, 0.55, 0.45), Color(0.45, 0.4, 0.33), Color(0.7, 0.62, 0.48)], "h": [8.0, 20.0], "tree": "round", "mark": "domes"},
	{"name": "عمّان", "ground": Color(0.5, 0.42, 0.3), "walls": [Color(0.82, 0.8, 0.74), Color(0.74, 0.68, 0.56), Color(0.86, 0.84, 0.8)], "h": [8.0, 22.0], "tree": "round", "mark": "columns"},
	{"name": "الرباط", "ground": Color(0.45, 0.36, 0.24), "walls": [Color(0.68, 0.34, 0.22), Color(0.82, 0.78, 0.7), Color(0.62, 0.42, 0.28)], "h": [8.0, 18.0], "tree": "palm", "mark": "minaret"},
	{"name": "لندن", "ground": Color(0.2, 0.27, 0.18), "walls": [Color(0.48, 0.2, 0.14), Color(0.6, 0.56, 0.5), Color(0.34, 0.3, 0.28)], "h": [12.0, 32.0], "tree": "round", "mark": "clock"},
	{"name": "روما", "ground": Color(0.3, 0.3, 0.18), "walls": [Color(0.78, 0.52, 0.3), Color(0.72, 0.4, 0.26), Color(0.82, 0.7, 0.5)], "h": [10.0, 22.0], "tree": "round", "mark": "colosseum"},
	{"name": "مدريد", "ground": Color(0.42, 0.34, 0.22), "walls": [Color(0.78, 0.52, 0.3), Color(0.72, 0.4, 0.26), Color(0.82, 0.7, 0.5)], "h": [12.0, 30.0], "tree": "round", "mark": "arch"},
	{"name": "برلين", "ground": Color(0.24, 0.28, 0.22), "walls": [Color(0.56, 0.56, 0.54), Color(0.4, 0.42, 0.45), Color(0.7, 0.68, 0.62)], "h": [12.0, 34.0], "tree": "round", "mark": "sphere"},
	{"name": "أثينا", "ground": Color(0.48, 0.42, 0.3), "walls": [Color(0.82, 0.8, 0.74), Color(0.74, 0.68, 0.56), Color(0.86, 0.84, 0.8)], "h": [8.0, 18.0], "tree": "round", "mark": "columns"},
]
var points := PackedVector3Array()
var rng := RandomNumberGenerator.new()
var trees := []
var signs := []
var lamps := []
var bulbs := [[], [], [], []]
var wires := []
const NEON := [Color(1.0, 0.05, 0.35), Color(0.0, 0.65, 1.0), Color(1.0, 0.5, 0.02), Color(0.1, 1.0, 0.3), Color(0.55, 0.1, 1.0), Color(1.0, 0.08, 0.04)]
var tanks := []
var units := []

signal progressed(value: float)

func build(city: int, stage: int) -> void:
	var c: Dictionary = CITIES[city]
	rng.seed = city * 10 + stage + 1
	var n := 420
	for i in n:
		var a := TAU * i / n
		var r := 190.0 + stage * 25.0 + (22.0 + stage * 9.0) * sin((2 + city % 3) * a + city) + (6.0 + stage * 5.0) * sin((4 + stage) * a)
		points.append(Vector3(cos(a) * r, 0, sin(a) * r))
	var ground := PlaneMesh.new()
	ground.size = Vector2(1600, 1600)
	_add(ground, Mats.make(c.ground, 0.95), Vector3(0, -0.05, 0)).layers = 2
	_ribbon(-HALF, HALF, 0.02, Mats.asphalt())
	var white := Mats.make(Color(0.82, 0.82, 0.8), 0.6)
	for s in [-1.0, 1.0]:
		_ribbon(s * 8.5 - 0.12, s * 8.5 + 0.12, 0.03, white)
		_ribbon(s * 3.0 - 0.08, s * 3.0 + 0.08, 0.03, white, 3)
		_ribbon(s * 9.6 - 0.6, s * 9.6 + 0.6, 0.04, white)
		_ribbon(s * 9.6 - 0.6, s * 9.6 + 0.6, 0.05, Mats.make(Color(0.6, 0.03, 0.03), 0.6), 2)
		_wall(s * 10.6, Mats.wall(Color(0.5, 0.5, 0.49), Color.BLACK, false))
	for k in 16:
		_add(CarFactory._box(Vector3(1.1, 0.02, 1.0)), white if k % 2 == 0 else Mats.carbon(), at(0, -8.25 + k * 1.1, 0.04), heading(0)).layers = 2
	var style := CityStyle.data(city)
	var marks := [at(34, 50.0), at(245, 50.0)]
	var walls := []
	for col in c.walls:
		walls.append(Mats.wall(col, Color(0.12, 0.17, 0.22)))
		var m: ShaderMaterial = walls.back()
		var keys := ["interiors", "win_cell", "win_side", "win_low", "win_high", "win_arch", "brick_amount"]
		var values := [true, style[1], style[2], style[3], style[4], style[5], style[6]]
		for k in keys.size():
			m.set_shader_parameter(keys[k], values[k])
	var houses := Houses.new(self, city, rng, walls)
	for i in range(0, n, 7):
		if i % 28 == 0 and is_inside_tree():
			progressed.emit(0.1 + 0.6 * i / n)
			await get_tree().process_frame
		for s in [-1.0, 1.0]:
			for row in 2:
				var w := rng.randf_range(9, 16)
				var h := rng.randf_range(c.h[0], c.h[1])
				var p := at(i, s * (24.0 + row * 24.0 + rng.randf() * 5.0), h / 2)
				if _clear(p, HALF + 4.0 + w * 0.75) and marks.all(func(mk): return Vector2(p.x - mk.x, p.z - mk.z).length() > 34.0 + w * 0.5):
					houses.build(p, w, h, points[i], heading(i))
					_signs(p, w, heading(i), points[i])
	houses.flush()
	for i in range(3, n, 9):
		for s in [-1.0, 1.0]:
			_tree(at(i, s * 13.5, 0))
	for i in range(0, n, 21):
		_lamp(i)
	for part in Flora.meshes(c.tree):
		Flora.scatter(self, part[0], part[1], trees)
	Flora.scatter(self, CarFactory._cyl(0.8, 1.6, 12), Mats.make(Color(0.5, 0.52, 0.54), 0.5, 0.6), tanks)
	Flora.scatter(self, CarFactory._box(Vector3(1.6, 0.9, 1.1)), Mats.make(Color(0.66, 0.65, 0.62), 0.7), units)
	_strings()
	await Effects.build(self, style[0])
	# المعلم يواجه الطريق في موضعين من الحلبة
	for k in 2:
		var node := Node3D.new()
		node.position = marks[k]
		var road: Vector3 = points[34 if k == 0 else 245]
		node.rotation.y = atan2(road.x - node.position.x, road.z - node.position.z)
		add_child(node)
		Landmarks.build(node, city)
	_awnings(style[8])
	_gantry()

func dir(i: int) -> Vector3:
	var n := points.size()
	return (points[posmod(i + 1, n)] - points[posmod(i - 1, n)]).normalized()

func heading(i: int) -> float:
	var d := dir(i)
	return atan2(d.x, d.z)

func at(i: int, offset: float, y := 0.0) -> Vector3:
	var d := dir(i)
	return points[posmod(i, points.size())] + Vector3(d.z, 0, -d.x) * offset + Vector3.UP * y

func _clear(p: Vector3, dist: float) -> bool:
	for i in range(0, points.size(), 3):
		if Vector2(p.x - points[i].x, p.z - points[i].z).length() < dist:
			return false
	return true

func _add(mesh: Mesh, mat: Material, pos: Vector3, yaw := 0.0) -> MeshInstance3D:
	var mi := CarFactory._part(self, mesh, mat, pos, Vector3(0, yaw, 0))
	return mi

func _sphere(p: Vector3, r: float, mat: Material) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2
	_add(s, mat, p)

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, u0: float, u1: float) -> void:
	var v := [a, b, c, a, c, d]
	var uv := [Vector2(0, u0), Vector2(3, u0), Vector2(3, u1), Vector2(0, u0), Vector2(3, u1), Vector2(0, u1)]
	for k in 6:
		st.set_uv(uv[k])
		st.add_vertex(v[k])

func _ribbon(a: float, b: float, y: float, mat: Material, skip := 1) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	st.set_tangent(Plane(1, 0, 0, 1))
	for i in points.size():
		if skip == 1 or i % skip == 0:
			_quad(st, at(i, a, y), at(i, b, y), at(i + 1, b, y), at(i + 1, a, y), i * 0.6, (i + 1) * 0.6)
	_add(st.commit(), mat, Vector3.ZERO).layers = 2

func _wall(off: float, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size():
		_quad(st, at(i, off, 0), at(i, off, 1.1), at(i + 1, off, 1.1), at(i + 1, off, 0), 0, 1)
	st.generate_normals()
	_add(st.commit(), mat, Vector3.ZERO)

# مواضع لوحات المحلات المواجهة للطريق (مطابقة لحساب الشيدر)
func _signs(p: Vector3, w: float, yaw: float, road: Vector3) -> void:
	var b := Basis(Vector3.UP, yaw)
	var faces := [[b.x, 2], [-b.x, -2], [b.z, 1], [-b.z, -1]]
	var cols := maxi(1, int(floor(w / 4.8)))
	var cw := w / cols
	for f in faces:
		var n: Vector3 = f[0]
		var origin := Vector3(p.x, 0, p.z)
		if (road - origin - n * w * 0.5).dot(n) <= -w * 0.8:
			continue
		var t := Vector3.UP.cross(n).normalized()
		for k in cols:
			var id: float = k + roundf(p.x) * 3.0 + roundf(p.z) * 5.0 + f[1] * 7.0
			var pos: Vector3 = origin + n * (w * 0.5 + 1.2) + t * ((k + 0.5) * cw - w * 0.5) + Vector3.UP * 3.5
			signs.append([pos, NEON[int(fposmod(id, 6.0))], n, cw * 0.5 - 0.2])

# حبال لمبات مرتخية فوق الشارع
func _strings() -> void:
	for i in range(8, points.size(), 14):
		var prev := at(i, -11.4, 7.6)
		for k in range(1, 25):
			var f := k / 24.0
			var next := at(i, lerpf(-11.4, 11.4, f), 7.6 - sin(PI * f) * 1.3)
			var d := next - prev
			var basis := Basis.looking_at(d.normalized()) * Basis.from_scale(Vector3(1, 1, d.length()))
			wires.append(Transform3D(basis, (prev + next) * 0.5))
			if k < 24:
				bulbs[k % 4].append(Transform3D(Basis(), next + Vector3.DOWN * 0.18))
			prev = next
	Flora.scatter(self, CarFactory._box(Vector3(0.03, 0.03, 1.0)), Mats.carbon(), wires)
	var bulb := SphereMesh.new()
	bulb.radius = 0.14
	bulb.height = 0.34
	bulb.radial_segments = 8
	bulb.rings = 4
	var colors := [Color(1.0, 0.7, 0.3), Color(1.0, 0.2, 0.15), Color(0.2, 0.7, 1.0), Color(0.4, 1.0, 0.4)]
	for k in 4:
		Flora.scatter(self, bulb, Mats.make(colors[k], 0.3, 0.0, 1.7), bulbs[k])

func _tree(p: Vector3) -> void:
	var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.15))
	trees.append(Transform3D(basis, p))

# خزانات ماء ومكيفات فوق السطوح
func _roof(p: Vector3, w: float) -> void:
	for k in rng.randi_range(1, 3):
		var q := p + Vector3(rng.randf_range(-0.3, 0.3) * w, 0, rng.randf_range(-0.3, 0.3) * w)
		if rng.randf() < 0.45:
			tanks.append(Transform3D(Basis(), q + Vector3.UP * 1.4))
		else:
			units.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), q + Vector3.UP * 0.8))

func _lamp(i: int) -> void:
	lamps.append([at(i, 9.5, 6.8)])
	var metal := Mats.make(Color(0.18, 0.19, 0.2), 0.4, 0.8)
	_add(CarFactory._cyl(0.14, 7.0, 8), metal, at(i, 11.4, 3.5))
	_add(CarFactory._box(Vector3(2.2, 0.15, 0.25)), metal, at(i, 10.4, 7.0), heading(i))
	_add(CarFactory._box(Vector3(0.7, 0.18, 0.4)), Mats.make(Color(1, 0.8, 0.45), 0.2, 0, 4.0), at(i, 9.5, 6.9), heading(i))

# مظلات المحلات بلون يميز المدينة
func _awnings(color) -> void:
	if color == null:
		return
	var list := []
	for i in range(0, signs.size(), 2):
		var n: Vector3 = signs[i][2]
		var basis := Basis(Vector3.UP, atan2(n.x, n.z)) * Basis(Vector3.RIGHT, 0.35)
		list.append(Transform3D(basis, signs[i][0] - n * 0.55 + Vector3.DOWN * 0.55))
	Flora.scatter(self, CarFactory._box(Vector3(3.2, 0.08, 1.3)), Mats.make(color, 0.7, 0.0, 0.15), list)

func _gantry() -> void:
	var y := heading(0)
	for s in [-1.0, 1.0]:
		_add(CarFactory._box(Vector3(0.6, 7, 0.6)), Mats.carbon(), at(0, s * 11.0, 3.5), y)
	_add(CarFactory._box(Vector3(22.6, 1.6, 0.6)), Mats.make(Color(0.8, 0.05, 0.05), 0.4, 0.3), at(0, 0, 7.0), y)
