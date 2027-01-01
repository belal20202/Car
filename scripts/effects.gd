class_name Effects
# مخاريط المصابيح، هالات النيون، أسماء المحلات، وضوء أسفل السيارة
static func _material(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	return m

static func _multi(mesh: Mesh, shader: String, transforms: Array, custom := []) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = not custom.is_empty()
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
		if mm.use_custom_data:
			mm.set_instance_custom_data(i, custom[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _material(shader)
	return mi

static func build(track: Track, names: Array) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.3
	cone.bottom_radius = 3.4
	cone.height = 6.6
	cone.cap_top = false
	cone.cap_bottom = false
	var cones := []
	for l in track.lamps:
		cones.append(Transform3D(Basis(), Vector3(l[0].x, 3.45, l[0].z)))
	if GameData.quality > 0:
		track.add_child(_multi(cone, "res://shaders/cone.gdshader", cones))
	var halos := []
	var data := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for s in track.signs:
		if halos.size() % 90 == 89 and track.is_inside_tree():
			await track.get_tree().process_frame
		var n: Vector3 = s[2]
		var yaw := atan2(n.x, n.z)
		var wall: Vector3 = s[0] - n * 1.2
		halos.append(Transform3D(Basis(Vector3.UP, yaw), wall + n * 0.04))
		var c: Color = s[1]
		data.append(Color(s[3], c.r, c.g, c.b))
		# اسم المحل: لا يُرسم إلا للقريب
		if GameData.quality == 0 and data.size() % 3 != 0:
			continue
		var label := Label3D.new()
		label.text = names[rng.randi() % names.size()]
		label.font_size = 64
		label.outline_size = 18
		label.outline_modulate = Color(0.02, 0.02, 0.04)
		label.pixel_size = minf(0.0085, s[3] * 1.8 / 420.0)
		label.position = wall + n * 0.08
		label.rotation.y = yaw
		label.double_sided = false
		label.visibility_range_end = 40.0 if GameData.quality == 0 else 75.0
		label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		track.add_child(label)
	var quad := QuadMesh.new()
	track.add_child(_multi(quad, "res://shaders/halo.gdshader", halos, data))

static func underglow(car: Node3D, tint: Color) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(5.0, 8.0)
	var mat := _material("res://shaders/underglow.gdshader")
	mat.set_shader_parameter("tint", tint)
	CarFactory._part(car, plane, mat, Vector3(0, 0.08, 0)).layers = 2
	var light := OmniLight3D.new()
	light.light_color = tint
	light.light_energy = 3.0
	light.omni_range = 4.5
	light.position.y = 0.35
	car.add_child(light)
