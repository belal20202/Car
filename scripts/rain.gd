class_name Rain
# مطر ورذاذ بـ MultiMesh: المعالج يرسل البذور مرة واحدة، والحركة في الشيدر

static func _quads(count: int, shader: String, seed_value: int) -> MultiMeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in count:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = load(shader)
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3(-2000, -100, -2000), Vector3(4000, 200, 4000))
	mi.layers = 2 # لا تُرسم في كاميرا الانعكاس
	return mi

static func drops() -> MultiMeshInstance3D:
	return _quads(2600, "res://shaders/rain.gdshader", 1)

static func spray() -> MultiMeshInstance3D:
	var mi := _quads(90, "res://shaders/spray.gdshader", 2)
	mi.custom_aabb = AABB(Vector3(-3, -1, -8), Vector3(6, 4, 8))
	return mi
