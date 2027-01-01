class_name NitroFlame
extends Node3D
# لهب عادمين: أبيض في الوسط وملوّن الأطراف، مع ضوء حقيقي خفيف
var mats: Array[ShaderMaterial] = []
var light := OmniLight3D.new()
var power := 0.0

func _init(rear: float, y: float) -> void:
	var cone := CylinderMesh.new()
	cone.bottom_radius = 0.12
	cone.top_radius = 0.01
	cone.height = 1.0
	cone.cap_top = false
	cone.cap_bottom = false
	var quad := QuadMesh.new()
	quad.size = Vector2(0.42, 0.42)
	for x in [-0.5, 0.5]:
		var flame := _part(cone, "res://shaders/flame.gdshader", Vector3(x, y, rear - 0.6))
		flame.rotation.x = -PI / 2
		flame.scale.y = 1.2
		_part(quad, "res://shaders/flare.gdshader", Vector3(x, y, rear - 0.08))
	light.light_color = Color(0.3, 0.5, 1.0)
	light.omni_range = 5.0
	light.light_energy = 0.0
	light.position = Vector3(0, y + 0.1, rear - 0.6)
	add_child(light)
	visible = false

func _part(mesh: Mesh, shader: String, pos: Vector3) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load(shader)
	mats.append(m)
	return CarFactory._part(self, mesh, m, pos)

func update(on: bool, delta: float) -> void:
	power = move_toward(power, 1.0 if on else 0.0, delta * 7.0)
	visible = power > 0.01
	light.light_energy = 3.0 * power
	for m in mats:
		m.set_shader_parameter("power", power)
