class_name MotionBlur
extends MeshInstance3D
# الطول = سرعة الشاشة × زمن غالق ثابت، فلا يتغير بتغير عدد الإطارات
const SHUTTER := 1.0 / 90.0
var previous := Projection()
var has_previous := false
var mat := ShaderMaterial.new()

func _init() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	mesh = quad
	mat.shader = load("res://shaders/motion_blur.gdshader")
	mat.render_priority = -100 # قبل المطر والزجاج والهالات فتبقى فوقه
	material_override = mat
	extra_cull_margin = 16384.0
	layers = 2 # لا يدخل في كاميرا الانعكاس
	visible = false

static func view_projection(cam: Camera3D) -> Projection:
	return cam.get_camera_projection() * Projection(cam.get_camera_transform().affine_inverse())

func update(cam: Camera3D, cars: Array, delta: float, active: bool) -> void:
	visible = active
	if not active:
		has_previous = false
		return
	var now := view_projection(cam)
	var inverses: Array[Projection] = []
	for c in cars:
		inverses.append(Projection(c.global_transform.affine_inverse()))
	mat.set_shader_parameter("car_count", inverses.size())
	while inverses.size() < 6:
		inverses.append(Projection())
	mat.set_shader_parameter("car_inv", inverses)
	mat.set_shader_parameter("current_vp", now)
	mat.set_shader_parameter("previous_vp", previous if has_previous else now)
	mat.set_shader_parameter("scale", SHUTTER / maxf(delta, 0.001))
	previous = now
	has_previous = true
