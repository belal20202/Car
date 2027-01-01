class_name SignLights
extends Node3D
# أربعة أضواء حقيقية لأقرب أربع لوحات. وزن كل لوحة يصل إلى الصفر
# قبل أن تخرج من الأربع، فلا تحدث أي قفزة عند التبديل.
const COUNT := 4
const ENERGY := 8.0
const FADE := 7.0

var signs: Array # [موضع، لون]
var lights: Array[OmniLight3D] = []
var held := [-1, -1, -1, -1]
var near: Array = []
var near_at := Vector3.INF

func _init(list: Array) -> void:
	signs = list
	for i in COUNT:
		var l := OmniLight3D.new()
		l.omni_range = 48.0
		l.omni_attenuation = 0.8
		l.light_energy = 0.0
		l.light_specular = 0.8
		l.shadow_enabled = false
		add_child(l)
		lights.append(l)

func update(car: Vector3, delta: float, snap := false) -> void:
	if car.distance_to(near_at) > 15.0:
		near_at = car
		near = []
		for i in signs.size():
			if signs[i][0].distance_to(car) < 80.0:
				near.append(i)
	var best := [] # أقرب 5: [مسافة، رقم]
	for i: int in near:
		var p: Vector3 = signs[i][0]
		var d := Vector2(p.x - car.x, p.z - car.z).length()
		if best.size() < COUNT + 1 or d < best[-1][0]:
			best.append([d, i])
			best.sort_custom(func(a, b): return a[0] < b[0])
			if best.size() > COUNT + 1:
				best.pop_back()
	if best.size() <= COUNT:
		return
	var limit: float = best[COUNT][0]
	var want := {}
	for k in COUNT:
		want[best[k][1]] = smoothstep(0.0, 1.0, (limit - best[k][0]) / FADE)
	var step := INF if snap else ENERGY * 3.0 * delta
	# إطفاء ما خرج من الأربع
	for s in COUNT:
		if held[s] != -1 and not want.has(held[s]):
			lights[s].light_energy = move_toward(lights[s].light_energy, 0.0, step)
			if lights[s].light_energy < 0.01:
				held[s] = -1
	for id in want:
		var s: int = held.find(id)
		if s == -1:
			s = held.find(-1)
			if s == -1:
				continue
			held[s] = id
			lights[s].position = signs[id][0]
			lights[s].light_color = signs[id][1]
		lights[s].light_energy = move_toward(lights[s].light_energy, ENERGY * want[id], step)
