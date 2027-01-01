class_name CarLights
extends Node3D
# إضاءة السيارة: هالات للعدسات، بقعة على الطريق، وكشاف حقيقي لسيارة اللاعب
var tails: Array[ShaderMaterial] = []

func _glow(pos: Vector3, color: Color, size: float, facing: float, power: float) -> ShaderMaterial:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/lamp_glow.gdshader")
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("facing", facing)
	m.set_shader_parameter("power", power)
	CarFactory._part(self, quad, m, pos)
	return m

func setup(model: Node3D, car_id: int, is_player: bool) -> void:
	var tint: Color = [Color(1.0, 0.95, 0.85), Color(1.0, 0.72, 0.25), Color(0.6, 0.8, 1.0)][CarFactory.CARS[car_id].lights]
	var head := Vector3(0.62, 0.62, 2.2)
	var lamps := model.find_child("*Headlight*", true, false)
	if lamps is MeshInstance3D:
		var box: AABB = CarFactory._relative(model, lamps) * lamps.mesh.get_aabb()
		head = Vector3(box.size.x * 0.5 - 0.17, box.get_center().y, box.end.z + 0.03)
	var tail: Vector3 = model.get_meta("tail")
	for side in [-1.0, 1.0]:
		_glow(Vector3(side * head.x, head.y, head.z), tint, 1.1, 1.0, 0.85)
		tails.append(_glow(Vector3(side * tail.x, tail.y, tail.z), Color(1.0, 0.04, 0.02), 0.9, -1.0, 0.6))
	var plane := PlaneMesh.new()
	plane.size = Vector2(7.0, 15.0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/beam.gdshader")
	var pool := CarFactory._part(self, plane, mat, Vector3(0, 0.08, head.z + 7.5))
	pool.layers = 2
	if is_player and GameData.quality > 0:
		var spot := SpotLight3D.new()
		spot.position = Vector3(0, head.y + 0.25, head.z + 0.1)
		spot.rotation = Vector3(-0.09, PI, 0)
		spot.spot_range = 38.0
		spot.spot_angle = 30.0
		spot.spot_angle_attenuation = 0.7
		spot.light_color = tint
		spot.light_energy = 7.0
		add_child(spot)

func brake(on: bool) -> void:
	for m in tails:
		m.set_shader_parameter("power", 1.8 if on else 0.6)
