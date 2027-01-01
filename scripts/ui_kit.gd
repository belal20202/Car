class_name UIKit
# أزرار ولوحات بتصميم موحّد
const GOLD := Color(1.0, 0.76, 0.22)
const DARK := Color(0.05, 0.07, 0.12, 0.82)

static func box(bg: Color, border: Color, radius := 18, width := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 4)
	s.anti_aliasing = true
	return s

static func style(b: Button, on := false, primary := false) -> void:
	var bg := GOLD if on or primary else DARK
	var edge := Color(1, 0.9, 0.6) if on or primary else Color(1, 1, 1, 0.16)
	b.add_theme_stylebox_override("normal", box(bg, edge))
	b.add_theme_stylebox_override("hover", box(bg.lightened(0.12), GOLD))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.2), GOLD))
	b.add_theme_stylebox_override("disabled", box(Color(0.05, 0.06, 0.09, 0.55), Color(1, 1, 1, 0.06)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var fg := Color(0.1, 0.07, 0.02) if on or primary else Color.WHITE
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, fg)
