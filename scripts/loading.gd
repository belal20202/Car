class_name LoadingScreen
extends Control
# شاشة تحميل متحركة: طريق بمنظور، خطوط سرعة، جنط دوار، وشريط تقدم
var title := ""
var note := ""
var goal := 0.1
var shown := 0.0
var t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	t += delta
	shown = move_toward(shown, goal, delta * 0.9)
	queue_redraw()

func _write(text: String, y: float, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, 10, Color(0, 0, 0, 0.85))
	draw_string(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, color)

func _draw() -> void:
	var w := size.x
	var h := size.y
	var horizon := h * 0.56
	for i in 24: # سماء متدرجة
		var k := i / 23.0
		draw_rect(Rect2(0, horizon * i / 24.0, w, horizon / 24.0 + 1), Color(0.015, 0.02, 0.07).lerp(Color(0.32, 0.08, 0.3), k * k))
	draw_rect(Rect2(0, horizon, w, h - horizon), Color(0.02, 0.022, 0.035))
	var sun := Vector2(w / 2, horizon)
	for r in range(5, 0, -1):
		draw_circle(sun, r * 34.0 + sin(t * 2.0) * 4.0, Color(1.0, 0.5, 0.15, 0.07))
	# الطريق وخطوطه المتحركة
	draw_colored_polygon(PackedVector2Array([sun + Vector2(-24, 0), sun + Vector2(24, 0), Vector2(w * 0.92, h), Vector2(w * 0.08, h)]), Color(0.07, 0.075, 0.1))
	for side in [-1.0, 1.0]:
		draw_line(sun + Vector2(side * 24, 0), Vector2(w / 2 + side * w * 0.42, h), Color(1, 0.76, 0.22, 0.9), 5.0, true)
	for i in 8:
		var d := fposmod(i / 8.0 + t * 0.9, 1.0)
		var y := horizon + d * d * (h - horizon)
		var half := 1.0 + d * d * 7.0
		draw_rect(Rect2(w / 2 - half, y, half * 2, 4 + d * d * 60), Color(1, 1, 1, 0.25 + d * 0.7))
	for i in 36: # خطوط السرعة
		var a := i * 2.399
		var d := fposmod(i * 0.137 + t * (0.8 + (i % 5) * 0.12), 1.0)
		var dir := Vector2(cos(a), sin(a) * 0.55)
		var color := Color(0.3, 0.8, 1.0, d * 0.55) if i % 2 == 0 else Color(1.0, 0.35, 0.6, d * 0.55)
		draw_line(sun + dir * (80 + d * d * w * 0.6), sun + dir * (80 + d * d * w * 0.6 + d * 90), color, 1.0 + d * 3.0, true)
	_write("سباق المدن", h * 0.17, 40, Color(1, 1, 1, 0.8))
	_write(title, h * 0.31, 92 + int(sin(t * 3.0) * 2.0), UIKit.GOLD)
	_write(note, h * 0.41, 30, Color(0.85, 0.92, 1.0))
	# جنط دوار
	var c := Vector2(w / 2, h * 0.73)
	draw_circle(c, 70, Color(0.02, 0.02, 0.025), true, -1, true)
	draw_arc(c, 70, 0, TAU, 64, Color(0.1, 0.1, 0.12), 14, true)
	draw_arc(c, 54, 0, TAU, 64, Color(0.8, 0.83, 0.88), 6, true)
	for k in 6:
		var a := t * 9.0 + TAU * k / 6
		draw_line(c, c + Vector2(cos(a), sin(a)) * 52, Color(0.75, 0.78, 0.84), 9, true)
	draw_circle(c, 13, UIKit.GOLD, true, -1, true)
	draw_arc(c, 88, t * 4.0, t * 4.0 + 2.2, 40, Color(1, 0.45, 0.1), 7, true)
	draw_arc(c, 88, t * 4.0 + PI, t * 4.0 + PI + 2.2, 40, Color(0.2, 0.75, 1.0), 7, true)
	var bar := Rect2(w / 2 - 260, h * 0.9, 520, 16)
	draw_style_box(UIKit.box(Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.2), 8, 1), bar)
	draw_style_box(UIKit.box(UIKit.GOLD, Color.TRANSPARENT, 8, 0), Rect2(bar.position, Vector2(maxf(18, bar.size.x * shown), bar.size.y)))
	_write("%d%%" % int(shown * 100), h * 0.975, 24, Color.WHITE)
