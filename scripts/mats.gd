class_name Mats
# كل خامة PBR في مكان واحد
static var _cache := {}

static func make(c: Color, rough: float, metal := 0.0, emit := 0.0) -> StandardMaterial3D:
	var key := "%s|%s|%s|%s" % [c, rough, metal, emit]
	if not _cache.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		m.metallic = metal
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if emit > 0.0:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = emit
		_cache[key] = m
	return _cache[key]

static var paints := {}

static func paint(c: Color, stripe := 0, stripe_color := Color.BLACK) -> ShaderMaterial:
	var key := "%s%d%s" % [c, stripe, stripe_color]
	if not paints.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/car_paint.gdshader")
		m.set_shader_parameter("paint", c)
		m.set_shader_parameter("stripe", stripe)
		m.set_shader_parameter("stripe_color", stripe_color)
		paints[key] = m
	return paints[key]

static func glass() -> StandardMaterial3D: return make(Color(0.05, 0.08, 0.11), 0.04, 0.6)
static func rubber() -> StandardMaterial3D: return make(Color(0.025, 0.025, 0.028), 0.9)
static func chrome() -> StandardMaterial3D: return make(Color(0.75, 0.76, 0.78), 0.2, 1.0)
static func carbon() -> StandardMaterial3D: return make(Color(0.05, 0.05, 0.06), 0.45, 0.3)

static func _noise(freq: float, normal := false) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.frequency = freq
	var t := NoiseTexture2D.new()
	t.noise = n
	t.seamless = true
	t.as_normal_map = normal
	t.bump_strength = 2.0
	return t

# ضجيج متكرر يُولّد بالكود: صورة رمادية وخريطة normal منها
static var _noise_tex: ImageTexture
static var _normal_tex: ImageTexture

static func _make_maps() -> void:
	if _noise_tex:
		return
	var n := FastNoiseLite.new()
	n.seed = 7
	n.frequency = 0.04
	n.fractal_octaves = 5
	n.fractal_gain = 0.65
	var img := n.get_seamless_image(512, 512)
	var bump: Image = img.duplicate()
	bump.convert(Image.FORMAT_RGBA8)
	bump.bump_map_to_normal_map(6.0)
	bump.generate_mipmaps(true)
	img.generate_mipmaps()
	_noise_tex = ImageTexture.create_from_image(img)
	_normal_tex = ImageTexture.create_from_image(bump)

static func _shader(path: String) -> ShaderMaterial:
	_make_maps()
	var m := ShaderMaterial.new()
	m.shader = load(path)
	m.set_shader_parameter("noise_tex", _noise_tex)
	m.set_shader_parameter("normal_tex", _normal_tex)
	return m

static var reflection: Texture2D

static func asphalt() -> ShaderMaterial:
	var m := _shader("res://shaders/road.gdshader")
	m.set_shader_parameter("reflection_tex", reflection)
	return m

static func wall(base: Color, win: Color, windows := true) -> ShaderMaterial:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	img.fill(base)
	if windows:
		img.fill_rect(Rect2i(14, 12, 36, 40), base.darkened(0.35))
		img.fill_rect(Rect2i(17, 15, 30, 34), win)
		img.fill_rect(Rect2i(31, 15, 2, 34), base.darkened(0.3))
	img.generate_mipmaps()
	var m := _shader("res://shaders/wall.gdshader")
	m.set_shader_parameter("albedo_tex", ImageTexture.create_from_image(img))
	return m
