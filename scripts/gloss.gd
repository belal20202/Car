class_name Gloss
# يرسل أقرب اللوحات والمصابيح إلى طلاء السيارات. الوزن يتلاشى إلى الصفر عند الحافة فلا قفزات
static func _nearest(list: Array, at: Vector3, count: int) -> Array:
	var all := []
	for e in list:
		var d := Vector2(e[0].x - at.x, e[0].z - at.z).length_squared()
		if all.size() <= count or d < all[-1][0]:
			all.insert(all.bsearch_custom([d], func(a, b): return a[0] < b[0]), [d, e])
			if all.size() > count + 1:
				all.pop_back()
	var out := []
	var limit: float = sqrt(all[-1][0]) if all.size() > count else INF
	for i in mini(count, all.size()):
		out.append([all[i][1], clampf((limit - sqrt(all[i][0])) / 6.0, 0.0, 1.0)])
	return out

static func update(track: Track, at: Vector3, signs: Array) -> void:
	var pos := PackedVector4Array()
	var normal := PackedVector3Array()
	var color := PackedVector3Array()
	var lamps := PackedVector4Array()
	pos.resize(8); normal.resize(8); color.resize(8); lamps.resize(6)
	var near := _nearest(signs, at, 8)
	for i in near.size():
		var s: Array = near[i][0]
		var wall: Vector3 = s[0] - s[2] * 1.2
		pos[i] = Vector4(wall.x, wall.y, wall.z, s[3])
		normal[i] = s[2]
		color[i] = Vector3(s[1].r, s[1].g, s[1].b) * near[i][1]
	near = _nearest(track.lamps, at, 6)
	for i in near.size():
		var p: Vector3 = near[i][0][0]
		lamps[i] = Vector4(p.x, p.y, p.z, near[i][1])
	for m: ShaderMaterial in Mats.paints.values():
		m.set_shader_parameter("sign_pos", pos)
		m.set_shader_parameter("sign_normal", normal)
		m.set_shader_parameter("sign_color", color)
		m.set_shader_parameter("lamp_pos", lamps)
