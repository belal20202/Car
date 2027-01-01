class_name Reflection
extends SubViewport
# كاميرا معكوسة تحت الشارع، بنصف دقة الشاشة. الطبقة 2 (الأرض والطريق) لا تُرسم فيها
const PLANE := 0.02
var mirror := Camera3D.new()
var divisor := 2

func _ready() -> void:
	world_3d = get_parent().get_viewport().find_world_3d()
	use_hdr_2d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	mirror.cull_mask = 0xFFFFF & ~2
	mirror.far = 700.0
	add_child(mirror)
	mirror.make_current()

func follow(cam: Camera3D) -> void:
	size = Vector2i(get_parent().get_window().size) / divisor
	var t := cam.global_transform
	var flip := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
	var origin := Vector3(t.origin.x, 2.0 * PLANE - t.origin.y, t.origin.z)
	# أساس سليم (غير مقلوب)، فتأتي الصورة مقلوبة رأسياً ويصححها الشيدر
	mirror.global_transform = Transform3D(Basis(flip.call(t.basis.x), -flip.call(t.basis.y), flip.call(t.basis.z)), origin)
	mirror.fov = cam.fov
	if mirror.environment and world_3d.environment:
		mirror.environment.sky_rotation = world_3d.environment.sky_rotation
	mirror.h_offset = cam.h_offset
