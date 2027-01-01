class_name Plate
# لوحة "١ عراق". facing = +1 للأمامية و -1 للخلفية، tilt ميلها ليطابق سطح السيارة
static func add(car: Node3D, pos: Vector3, facing: float, tilt := 0.0) -> void:
	var plate := Node3D.new()
	plate.position = pos
	plate.rotation = Vector3(tilt, 0.0 if facing > 0.0 else PI, 0.0)
	car.add_child(plate)
	CarFactory._part(plate, CarFactory._box(Vector3(0.5, 0.13, 0.008)), Mats.make(Color(0.02, 0.02, 0.02), 0.5), Vector3.ZERO)
	CarFactory._part(plate, CarFactory._box(Vector3(0.475, 0.108, 0.004)), Mats.make(Color(0.8, 0.8, 0.76), 0.4), Vector3(0, 0, 0.004))
	var label := Label3D.new()
	label.text = "١ عراق"
	label.font = load("res://fonts/Tajawal-ExtraBold.ttf")
	label.font_size = 64
	label.pixel_size = 0.0016
	label.outline_size = 0
	label.modulate = Color(0.02, 0.02, 0.02)
	label.double_sided = false
	label.position = Vector3(0, 0, 0.0075)
	plate.add_child(label)
