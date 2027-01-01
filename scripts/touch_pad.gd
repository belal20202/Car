class_name TouchPad
extends Control
# زر لمس دائري بأيقونة مرسومة
var kind := ""
var accent := Color.WHITE
var down := false
var fill := 1.0

func _draw() -> void:
	var c := size / 2
	var r := size.x / 2 * (0.94 if down else 1.0)
	draw_circle(c, r, Color(accent, 0.45) if down else Color(0.04, 0.06, 0.1, 0.55), true, -1, true)
	draw_arc(c, r - 3, 0, TAU, 64, Color(accent, 0.95 if down else 0.6), 4.0, true)
	var u := r * 0.42
	match kind:
		"left", "right":
			var s := -1.0 if kind == "left" else 1.0
			draw_polyline(PackedVector2Array([c + Vector2(-s * u * 0.45, -u), c + Vector2(s * u * 0.55, 0), c + Vector2(-s * u * 0.45, u)]), Color.WHITE, 12.0, true)
		"gas", "brake":
			var font := get_theme_default_font()
			draw_string(font, Vector2(0, c.y + 11), "بنزين" if kind == "gas" else "فرامل", HORIZONTAL_ALIGNMENT_CENTER, size.x, 32)
		"nitro":
			draw_colored_polygon(PackedVector2Array([c + Vector2(u * 0.2, -u * 1.1), c + Vector2(-u * 0.7, u * 0.15), c + Vector2(-u * 0.05, u * 0.15),
				c + Vector2(-u * 0.25, u * 1.1), c + Vector2(u * 0.7, -u * 0.2), c + Vector2(u * 0.05, -u * 0.2)]), Color.WHITE)
			draw_arc(c, r - 10, -PI / 2, -PI / 2 + TAU * fill, 64, accent, 7.0, true)
