class_name BodyKit
# تشكيل الهياكل: استُعمل لخبز models/shapes مرة واحدة

static func g(s: Dictionary, k: String, d := 0.0) -> float:
	return s.get(k, d)

static func warp(p: Vector3, s: Dictionary) -> Vector3:
	var q := Vector3(p.x * g(s, "sx", 1.0), p.y, p.z * g(s, "sz", 1.0))
	if p.y > 0.8:
		q.y = 0.8 + (p.y - 0.8) * g(s, "roof", 1.0)
	q.y += g(s, "hatch") * smoothstep(-0.2, -1.3, p.z) * smoothstep(0.95, 1.2, p.y)
	q.y += g(s, "ride")
	q.z += g(s, "nose") * maxf(p.z - 0.9, 0.0)
	return q

# rear: أقصى نقطة خلفية عند ارتفاع الضوء، deck: أعلى نقطة فوق المؤخرة
static func apply(car: Node3D, s: Dictionary) -> Dictionary:
	var info := {"rear": 0.0, "deck": 0.0, "rear_edge": [0.0, 0.0], "front_edge": [0.0, 0.0]}
	var lamp_y := 0.82 + g(s, "ride") + g(s, "hatch") * 0.4
	info["lamp_y"] = lamp_y
	for n: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
		if not n.mesh:
			continue
		var xf := CarFactory._relative(car, n)
		var inv := xf.affine_inverse()
		var body := n.name.begins_with("Body")
		var im := ArrayMesh.new()
		for i in n.mesh.get_surface_count():
			var a: Array = n.mesh.surface_get_arrays(i)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var uv2 := PackedVector2Array()
			uv2.resize(v.size())
			for k in v.size():
				var p := warp(xf * v[k], s)
				v[k] = inv * p
				uv2[k] = Vector2(p.x, p.z)
				# سطح المقدمة والمؤخرة عند حافتي اللوحة العليا والسفلى
				if body and absf(p.x) < 0.4:
					for e in 2:
						var up := 0.06 if e == 1 else -0.06
						if p.z < -1.4 and absf(p.y - 0.62 - g(s, "ride") - up) < 0.1:
							info.rear_edge[e] = minf(info.rear_edge[e], p.z)
						if p.z > 1.4 and absf(p.y - 0.45 - g(s, "ride") - up) < 0.1:
							info.front_edge[e] = maxf(info.front_edge[e], p.z)
				if body and p.z < -1.6:
					if absf(p.y - lamp_y) < 0.08 and absf(absf(p.x) - 0.62) < 0.15:
						info.rear = minf(info.rear, p.z)
					if p.z < -1.9 and absf(p.x) < 0.7:
						info.deck = maxf(info.deck, p.y)
			a[Mesh.ARRAY_VERTEX] = v
			a[Mesh.ARRAY_TEX_UV2] = uv2
			var mat: Material = n.get_surface_override_material(i)
			if not mat:
				mat = n.mesh.surface_get_material(i)
			im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			im.surface_set_material(im.get_surface_count() - 1, mat)
			n.set_surface_override_material(i, null)
		n.mesh = im
	return info

