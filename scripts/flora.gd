class_name Flora
# أشجار مفصلة، تُرسم كلها بـ MultiMesh حتى تبقى سريعة
static var _cache := {}

static func _leaf_tex(pinnate: bool) -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var blobs := []
	if pinnate:
		# سعفة: ضلع وسطي ووريقات مائلة
		for y in range(128):
			for x in range(62, 67):
				img.set_pixel(x, y, Color(0.8, 0.75, 0.5))
		for k in 17:
			for s in [-1.0, 1.0]:
				blobs.append([Vector2(64 + s * 29, 124 - k * 7.2), Vector2(34, 2.8), -s * 0.5])
	else:
		for k in 75:
			var a := r.randf() * TAU
			blobs.append([Vector2(64, 64) + Vector2(cos(a), sin(a)) * sqrt(r.randf()) * 52.0, Vector2(10, 5), r.randf() * PI])
	for b in blobs:
		var shade := r.randf_range(0.65, 1.0)
		for y in range(128):
			for x in range(128):
				var q: Vector2 = (Vector2(x, y) - b[0]).rotated(-b[2]) / b[1]
				if q.length_squared() < 1.0:
					img.set_pixel(x, y, Color(shade, shade, shade))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func _leaf_mat(c: Color, pinnate: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.albedo_texture = _leaf_tex(pinnate)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.75
	m.backlight_enabled = true
	m.backlight = c * 0.6
	return m

static func _quad(st: SurfaceTool, v: Array, uv: Array, n: Vector3) -> void:
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(uv[k])
		st.add_vertex(v[k])

# جذع من حلقات متدرجة
static func _limb(st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float) -> void:
	var axis := (b - a).normalized()
	var x := axis.cross(Vector3.FORWARD).normalized()
	var z := axis.cross(x)
	for i in 8:
		var d0 := x * cos(TAU * i / 8) + z * sin(TAU * i / 8)
		var d1 := x * cos(TAU * (i + 1) / 8) + z * sin(TAU * (i + 1) / 8)
		_quad(st, [a + d0 * r0, b + d0 * r1, b + d1 * r1, a + d1 * r0], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], (d0 + d1).normalized())

# يعيد [الجذع، الأوراق]
static func meshes(kind: String) -> Array:
	if _cache.has(kind):
		return _cache[kind]
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var wood := SurfaceTool.new()
	var leaves := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	var color := Color(0.16, 0.32, 0.08)
	if kind == "palm":
		var prev := Vector3.ZERO
		for k in 12:
			var next := Vector3(pow((k + 1) / 12.0, 2) * 0.7, (k + 1) * 0.55, 0)
			_limb(wood, prev, next, 0.33 - k * 0.012, 0.25 - k * 0.01)
			prev = next
		for f in 16:
			var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * f / 16 + r.randf() * 0.3)
			var side := out.cross(Vector3.UP)
			var lift := r.randf_range(0.3, 2.0)
			var last := prev
			for k in 6:
				var t := (k + 1) / 6.0
				var p := prev + out * t * 3.6 + Vector3.UP * (lift * t - 2.4 * t * t)
				var w0 := 0.75 * sin(PI * clampf(k / 6.0, 0.12, 0.9))
				var w1 := 0.75 * sin(PI * clampf(t, 0.12, 0.93))
				var v0 := 1.0 - k / 6.0
				_quad(leaves, [last - side * w0, p - side * w1, p + side * w1, last + side * w0],
					[Vector2(0, v0), Vector2(0, 1.0 - t), Vector2(1, 1.0 - t), Vector2(1, v0)], Vector3.UP)
				last = p
	else:
		if kind == "cherry":
			color = Color(0.95, 0.55, 0.68)
		_limb(wood, Vector3.ZERO, Vector3(0, 2.4, 0), 0.28, 0.18)
		var mid := Vector3(0, 4.0, 0)
		for k in 6:
			var tip := mid + Vector3(cos(k * 1.05), r.randf_range(-0.3, 1.0), sin(k * 1.05)) * 1.4
			_limb(wood, Vector3(0, 1.8 + k * 0.1, 0), tip, 0.13, 0.04)
		for k in 190:
			var dir := Vector3(r.randfn(), r.randfn(), r.randfn()).normalized()
			var p := mid + dir * Vector3(2.3, 1.8, 2.3) * pow(r.randf(), 0.35)
			var x := Vector3(r.randfn(), r.randfn(), r.randfn()).normalized() * 0.55
			var y := x.cross(dir).normalized() * 0.55
			_quad(leaves, [p - x - y, p + x - y, p + x + y, p - x + y], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)], (dir + Vector3.UP * 0.6).normalized())
	_cache[kind] = [[wood.commit(), Mats.make(Color(0.23, 0.16, 0.1), 0.95)], [leaves.commit(), _leaf_mat(color, kind == "palm")]]
	return _cache[kind]

static func scatter(parent: Node3D, mesh: Mesh, mat: Material, list: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	parent.add_child(mi)
