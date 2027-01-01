class_name Garage
extends Node3D
# مرآب العرض: لا تُبنى المدينة في القائمة، فتبديل السيارة والمدينة فوري
var turntable := Node3D.new()
var car: Node3D
var car_key := ""

func _init() -> void:
	CarFactory._part(self, CarFactory._cyl(14.0, 0.2, 64), Mats.make(Color(0.02, 0.022, 0.03), 0.18, 0.6), Vector3(0, -0.12, 0))
	for r in [3.6, 6.5]:
		var ring := TorusMesh.new()
		ring.inner_radius = r
		ring.outer_radius = r + 0.06
		CarFactory._part(self, ring, Mats.make(Color(1.0, 0.65, 0.1), 0.3, 0.0, 2.0), Vector3(0, 0.0, 0))
	add_child(turntable)
	for d in [[Vector3(5, 5, 6), Color(1.0, 0.95, 0.85), 5.0], [Vector3(-6, 4, 2), Color(0.3, 0.6, 1.0), 5.0], [Vector3(0, 5, -6), Color(1.0, 0.3, 0.55), 4.0]]:
		var l := OmniLight3D.new()
		l.position = d[0]
		l.light_color = d[1]
		l.light_energy = d[2]
		l.omni_range = 18.0
		add_child(l)

func show_car(id: int) -> void:
	var key := "%d/%s" % [id, GameData.color(id)]
	if key == car_key:
		return
	car_key = key
	if car:
		car.queue_free()
	car = CarFactory.build(id, true)
	turntable.add_child(car)
	var lights := CarLights.new()
	car.add_child(lights)
	lights.setup(car, id, false)
