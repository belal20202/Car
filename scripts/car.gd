class_name Racer
extends Node3D
# فيزياء قيادة خفيفة وسلسة + ذكاء اصطناعي للمنافسين

var track: Track
var spec: Dictionary
var model: Node3D
var idx := 0
var progress := 0
var speed := 0.0
var yaw := 0.0
var steer := 0.0
var is_player := false
var skill := 0.9
var lane := 0.0
var finish_time := -1.0
var level := 0
var gap := 0.0 # موقع اللاعب ناقص موقعي (للذكاء)
var others: Array = []
var ai_nitro := 0.0
var push := Vector3.ZERO # سرعة جانبية بعد الاصطدام
var spin := 0.0
var wall_hit := 0.0
var sparks: CPUParticles3D
var base_lane := 0.0
var top_mul := 1.0
var acc_mul := 1.0
var brake_mul := 1.0
var wall_loss := 1.0
var flame: NitroFlame
var lights: CarLights
var spray: MultiMeshInstance3D

func setup(t: Track, car_id: int, slot: int) -> void:
	track = t
	spec = GameData.stats(car_id) if is_player else CarFactory.CARS[car_id]
	model = CarFactory.build(car_id, is_player)
	add_child(model)
	if not is_player:
		# لكل منافس رقمه؛ رقم ١ للاعب وحده
		var number := "%d" % (2 + (slot * 17 + car_id * 3) % 19 + slot * 20)
		var arabic := ""
		for ch in number:
			arabic += "٠١٢٣٤٥٦٧٨٩"[int(ch)]
		for label in model.find_children("*", "Label3D", true, false):
			label.text = arabic + " عراق"
	lights = CarLights.new()
	model.add_child(lights)
	lights.setup(model, car_id, is_player)
	_make_sparks()
	var ex: Vector2 = model.get_meta("exhaust")
	flame = NitroFlame.new(ex.x * CarFactory.CARS[car_id].size, ex.y * CarFactory.CARS[car_id].size)
	add_child(flame)
	spray = Rain.spray()
	add_child(spray)
	var plane := PlaneMesh.new()
	plane.size = Vector2(3.4, 6.0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/contact_shadow.gdshader")
	var shape: Dictionary = model.get_meta("shape")
	var spec_car: Dictionary = CarFactory.CARS[car_id]
	var shadow := CarFactory._part(self, plane, mat, Vector3(0, 0.065, 0))
	shadow.layers = 2
	shadow.scale = Vector3(BodyKit.g(shape, "sx", 1.0) * spec_car.wide * spec_car.size, 1.0, BodyKit.g(shape, "sz", 1.0) * spec_car.len * spec_car.size)
	var n := t.points.size()
	lane = -4.0 if slot % 2 == 0 else 4.0
	base_lane = lane
	var start := -4 - (slot / 2) * 3
	idx = posmod(start, n)
	progress = start
	position = t.at(idx, lane)
	yaw = t.heading(idx)
	rotation.y = yaw

func drive(delta: float, gas: float, brake: float, turn: float, nitro: bool) -> void:
	if not is_player:
		# ذكاء السائق: خط سباق، تجاوز، فرملة قبل المنعطف، نيترو على المستقيم
		var bend := angle_difference(track.heading(idx + 4), track.heading(idx + 22))
		var smart := clampf(level / 12.0, 0.0, 1.0)
		var want_lane := lerpf(base_lane, clampf(bend * 14.0, -6.0, 6.0), smart)
		var forward := Vector3(sin(yaw), 0, cos(yaw))
		if level > 0:
			for o in others:
				var to: Vector3 = o.position - position
				if o != self and to.length() < 14.0 and to.normalized().dot(forward) > 0.92:
					var right := Vector3(forward.z, 0, -forward.x)
					want_lane += -5.0 if to.dot(right) > 0.0 else 5.0
					break
		lane = move_toward(lane, clampf(want_lane, -7.0, 7.0), 5.0 * delta)
		var ahead := track.at(idx + 5 + int(speed * 0.12), lane)
		var want := atan2(ahead.x - position.x, ahead.z - position.z)
		turn = clampf(angle_difference(yaw, want) * 2.8, -1, 1)
		var rubber := clampf(gap * 0.002, -0.028, 0.085 + 0.045 * smart)
		top_mul = 1.0 + rubber
		acc_mul = 1.0 + rubber * 2.0
		var limit: float = spec.top * skill * top_mul * (1.0 - minf(absf(bend) * (0.28 - 0.14 * smart), 0.3))
		gas = 1.0 if speed < limit else 0.0
		brake = 0.0 if speed < limit * 1.08 else 0.35
		ai_nitro -= delta
		if absf(bend) < 0.08 and ai_nitro <= -7.0 + smart * 4.0:
			ai_nitro = 0.8 + smart * 1.4
		nitro = ai_nitro > 0.0 and absf(bend) < 0.2
		if nitro:
			gas = 1.0
			brake = 0.0
	model.get_meta("brake_mat").emission_energy_multiplier = 1.4 if brake > 0.5 else 0.8
	flame.update(nitro and speed > 1.0, delta)
	lights.brake(brake > 0.5)
	var top: float = spec.top * top_mul * (1.25 if nitro else 1.0)
	speed += (gas * spec.acc * acc_mul * (1.8 if nitro else 1.0) * maxf(0.0, 1.0 - speed / top) - brake * 45.0 * brake_mul - 2.0 - speed * 0.03) * delta
	speed = maxf(speed, 0.0)
	# المقود يلين عند الضغط ويعود أسرع عند الترك، ويهدأ مع السرعة العالية
	var rate := 7.0 if absf(turn) > absf(steer) and turn * steer >= 0.0 else 14.0
	steer = move_toward(steer, turn, rate * 0.55 * delta) if is_player else lerpf(steer, turn, 1.0 - exp(-10.0 * delta))
	var grip: float = spec.grip * clampf(speed / 12.0, 0.0, 1.0) / (1.0 + speed / 110.0)
	yaw += steer * grip * delta
	position += Vector3(sin(yaw), 0, cos(yaw)) * speed * delta
	position += push * delta
	push *= exp(-3.0 * delta)
	yaw += spin * delta
	spin *= exp(-4.0 * delta)
	_follow(delta)
	spray.material_override.set_shader_parameter("amount", clampf((speed - 5.0) / 40.0, 0.0, 1.0))
	rotation.y = yaw
	model.rotation.z = lerpf(model.rotation.z, steer * clampf(speed / 60.0, 0, 1) * 0.045, 8.0 * delta)
	var wheels: Array = model.get_meta("wheels")
	for i in wheels.size():
		wheels[i].rotate_x(minf(speed * delta / 0.38, 0.3))
		if i < 2:
			wheels[i].get_parent().rotation.y = steer * 0.35

func hit_sparks(at: Vector3) -> void:
	sparks.global_position = at
	sparks.restart()

func _make_sparks() -> void:
	if not sparks:
		sparks = CPUParticles3D.new()
		var bit := BoxMesh.new()
		bit.size = Vector3(0.05, 0.05, 0.16)
		bit.material = Mats.make(Color(1.0, 0.6, 0.15), 0.4, 0.0, 4.0)
		sparks.mesh = bit
		sparks.amount = 24
		sparks.lifetime = 0.45
		sparks.one_shot = true
		sparks.explosiveness = 0.95
		sparks.spread = 70.0
		sparks.initial_velocity_min = 4.0
		sparks.initial_velocity_max = 11.0
		sparks.gravity = Vector3(0, -16, 0)
		sparks.top_level = true
		sparks.emitting = false
		add_child(sparks)

# تصادم واقعي: دائرتان لكل سيارة، دفع حسب السرعة النسبية، ودوران حسب موضع الضربة
static func collide(a: Racer, b: Racer, mass_a: float, mass_b: float) -> float:
	var fa := Vector3(sin(a.yaw), 0, cos(a.yaw))
	var fb := Vector3(sin(b.yaw), 0, cos(b.yaw))
	var best := 0.0
	var n := Vector3.ZERO
	var contact := Vector3.ZERO
	for i in [-1.15, 1.15]:
		for j in [-1.15, 1.15]:
			var d: Vector3 = (a.position + fa * i) - (b.position + fb * j)
			var overlap := 2.15 - d.length()
			if overlap > best and d.length() > 0.01:
				best = overlap
				n = d.normalized()
				contact = b.position + fb * j + n * 1.05
	if best <= 0.0:
		return 0.0
	var total := mass_a + mass_b
	a.position += n * best * mass_b / total
	b.position -= n * best * mass_a / total
	var closing := -((fa * a.speed + a.push) - (fb * b.speed + b.push)).dot(n)
	if closing <= 0.0:
		return 0.0
	var impulse := 1.35 * closing / (1.0 / mass_a + 1.0 / mass_b)
	for pair in [[a, fa, n * impulse / mass_a], [b, fb, -n * impulse / mass_b]]:
		var car: Racer = pair[0]
		var forward: Vector3 = pair[1]
		var dv: Vector3 = pair[2]
		var along := dv.dot(forward)
		car.speed = maxf(car.speed + along, 0.0)
		car.push += dv - forward * along
		car.spin += clampf((contact - car.position).cross(dv).y * 0.09, -1.6, 1.6)
	if closing > 3.0:
		a.hit_sparks(contact + Vector3.UP * 0.6)
	return closing

func _follow(delta: float) -> void:
	var n := track.points.size()
	var best := idx
	var bd := INF
	for k in range(-4, 9):
		var d := position.distance_squared_to(track.points[posmod(idx + k, n)])
		if d < bd:
			bd = d
			best = posmod(idx + k, n)
	var step := posmod(best - idx + n / 2, n) - n / 2
	progress += step
	idx = best
	var dv := track.dir(idx)
	var right := Vector3(dv.z, 0, -dv.x)
	var off := (position - track.points[idx]).dot(right)
	if absf(off) > 9.3:
		var into := speed * absf(Vector3(sin(yaw), 0, cos(yaw)).dot(right))
		if into > 6.0:
			wall_hit = into
			speed *= 0.8
			hit_sparks(position + right * signf(off) * 1.1 + Vector3.UP * 0.5)
		position -= right * (off - clampf(off, -9.3, 9.3))
		speed *= 1.0 - 0.9 * wall_loss * delta
		yaw = lerp_angle(yaw, track.heading(idx), 4.0 * delta)
