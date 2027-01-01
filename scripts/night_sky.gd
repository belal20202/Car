class_name NightSky
# صورة بيئة HDR تولّد بالكود: سماء، وهج دافئ أمام الشارع، أشرطة ضوء، وظلال مدينة بعيدة
# u = 0.5 هو اتجاه آخر الشارع (اللعبة تدير السماء مع الكاميرا)
const SKY := [Color(0.030, 0.022, 0.060), Color(0.008, 0.026, 0.065), Color(0.042, 0.010, 0.070), Color(0.012, 0.032, 0.058)]
const NEON := [Color(1.0, 0.55, 0.12), Color(0.05, 0.8, 1.0), Color(1.0, 0.08, 0.55), Color(0.25, 1.0, 0.45)]
const W := 256
const H := 128
static var _cache := {}

static func horizon(city: int) -> Color:
	return SKY[city % 4] * 1.9

static func texture(city: int) -> ImageTexture:
	if _cache.has(city):
		return _cache[city]
	var r := RandomNumberGenerator.new()
	r.seed = 100 + city
	var img := Image.create(W, H, false, Image.FORMAT_RGBF)
	var roof := PackedFloat32Array()
	roof.resize(W)
	var x := 0
	while x < W:
		var width := r.randi_range(6, 20)
		var h := r.randf_range(3.0, 17.0)
		for i in range(x, mini(x + width, W)):
			roof[i] = h
		x += width
	# أشرطة على الجانبين: [u, ارتفاع، طول، لون]
	var strips := []
	for side in [0.25, 0.75]:
		for k in 9:
			strips.append([side + r.randf_range(-0.11, 0.11), r.randf_range(14.0, 48.0), r.randf_range(0.025, 0.07), NEON[(k + city) % 4]])
	for py in H:
		var el := 90.0 - 180.0 * (py + 0.5) / H
		for px in W:
			var u := (px + 0.5) / W
			var sky: Color = SKY[city % 4]
			var c := sky.lerp(sky * 2.6, exp(-maxf(el, 0.0) / 18.0))
			if el > 0.0 and el < roof[px]:
				c = sky * 4.2  # الظل البعيد أفتح قليلاً من السماء
			var du := (u - 0.5) * 360.0
			var glow := exp(-(du * du) / 420.0 - pow(el - 1.0, 2.0) / 45.0)
			c += Color(1.0, 0.46, 0.14) * glow * 1.1
			for s in strips:
				var a: float = absf(u - s[0]) / s[2]
				var b: float = absf(el - s[1]) / 0.9
				if a < 1.6 and b < 3.0:
					c += s[3] * 6.5 * exp(-pow(a, 6.0) - b * b)
			# إضاءة علوية ناعمة حتى تظهر السيارات والطريق
			c += Color(0.22, 0.27, 0.42) * smoothstep(35.0, 80.0, el)
			# ألواح ضوء بيضاء تعكس خطوط هيكل السيارة
			for su in [0.08, 0.38, 0.66, 0.92]:
				c += Color(0.9, 0.95, 1.0) * 1.2 * exp(-pow((u - su) / 0.035, 4.0) - pow((el - 52.0) / 7.0, 2.0))
			if el < 0.0:
				c = Color(0.018, 0.017, 0.02) + c * exp(el / 6.0) * 0.4
			img.set_pixel(px, py, c)
	_cache[city] = ImageTexture.create_from_image(img)
	return _cache[city]
