class_name RaceHud
extends Control
# واجهة السباق: المركز واللفة والوقت والخريطة والعد التنازلي
var place := 1
var total := 6
var lap := 1
var laps := 2
var clock := 0.0
var banner := ""
var city := ""
var racers: Array = []
var player: Node3D
var track_line := PackedVector2Array()
var bounds := Rect2()
const MAP := 200.0

func setup(track: Track) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bounds = Rect2(track.points[0].x, track.points[0].z, 0, 0)
	for p in track.points:
		bounds = bounds.expand(Vector2(p.x, p.z))
	for i in range(0, track.points.size(), 4):
		track_line.append(Vector2(track.points[i].x, track.points[i].z))
	track_line.append(track_line[0])

func _map(p: Vector2, origin: Vector2) -> Vector2:
	var k := (MAP - 30.0) / maxf(bounds.size.x, bounds.size.y)
	return origin + Vector2(MAP, MAP) * 0.5 + (p - bounds.get_center()) * k

func _write(text: String, pos: Vector2, width: float, font_size: int, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, pos, text, align, width, font_size, maxi(4, font_size / 7), Color(0, 0, 0, 0.75))
	draw_string(font, pos, text, align, width, font_size, color)

func _plate(rect: Rect2, accent: Color) -> void:
	var s := 16.0
	var shape := PackedVector2Array([rect.position + Vector2(s, 0), rect.position + Vector2(rect.size.x, 0), rect.end - Vector2(s, 0), rect.position + Vector2(0, rect.size.y)])
	draw_colored_polygon(shape, Color(0.03, 0.04, 0.08, 0.72))
	draw_line(shape[3], shape[2], accent, 4.0, true)

func _draw() -> void:
	var w := size.x
	_plate(Rect2(16, 14, 210, 96), UIKit.GOLD)
	_write(str(place), Vector2(30, 92), 90, 78, UIKit.GOLD)
	_write("/ %d" % total, Vector2(108, 92), 70, 32)
	_write("المركز", Vector2(108, 46), 90, 24, Color(1, 1, 1, 0.75))
	_plate(Rect2(16, 118, 180, 46), Color(0.3, 0.8, 1.0))
	_write("الجولة %d من %d" % [lap, laps], Vector2(16, 150), 180, 25)
	_plate(Rect2(w / 2 - 110, 12, 220, 54), Color(1, 0.35, 0.3))
	_write("%02d:%05.2f" % [int(clock) / 60, fmod(clock, 60.0)], Vector2(w / 2 - 110, 51), 220, 36)
	_write(city, Vector2(w / 2 - 150, 92), 300, 22, Color(1, 1, 1, 0.8))
	# الخريطة: أنت سهم ذهبي، والمنافسون نقاط (الأحمر خلفك قريب)
	var origin := Vector2(w - MAP - 16, 96)
	draw_style_box(UIKit.box(Color(0.03, 0.04, 0.08, 0.66), Color(1, 1, 1, 0.2), 22), Rect2(origin, Vector2(MAP, MAP)))
	var line := PackedVector2Array()
	for p in track_line:
		line.append(_map(p, origin))
	draw_polyline(line, Color(1, 1, 1, 0.28), 10.0, true)
	draw_polyline(line, Color(1, 1, 1, 0.85), 2.0, true)
	draw_circle(line[0], 5.0, Color.WHITE)
	for r in racers:
		if r != player:
			var behind: bool = r.progress < player.progress and player.progress - r.progress < 25
			draw_circle(_map(Vector2(r.position.x, r.position.z), origin), 7.0, Color(1, 0.25, 0.2) if behind else Color(0.3, 0.75, 1.0), true, -1, true)
	if player:
		var at := _map(Vector2(player.position.x, player.position.z), origin)
		var f := Vector2(sin(player.yaw), cos(player.yaw))
		var side := Vector2(-f.y, f.x)
		draw_colored_polygon(PackedVector2Array([at + f * 12, at - f * 7 + side * 8, at - f * 7 - side * 8]), UIKit.GOLD)
	if banner != "":
		_write(banner, Vector2(0, 280), w, 130, UIKit.GOLD)
