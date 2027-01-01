class_name Gauge
extends Control
var kmh := 0.0

func _draw() -> void:
	var c := size / 2
	var r := size.x / 2
	draw_circle(c, r, UIKit.DARK, true, -1, true)
	draw_arc(c, r - 10, PI * 0.75, PI * 2.25, 64, Color(1, 1, 1, 0.12), 10, true)
	var t := clampf(kmh / 360.0, 0.001, 1.0)
	draw_arc(c, r - 10, PI * 0.75, PI * (0.75 + 1.5 * t), 64, UIKit.GOLD.lerp(Color(1, 0.2, 0.1), t * t), 10, true)
	var font := get_theme_default_font()
	draw_string(font, Vector2(0, c.y + 12), str(int(kmh)), HORIZONTAL_ALIGNMENT_CENTER, size.x, 46)
	draw_string(font, Vector2(0, c.y + 40), "كم/س", HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color(1, 1, 1, 0.65))
