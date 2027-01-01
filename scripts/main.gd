extends Node3D

var city := 0
var stage := 0
var car_id := 0
var state := "menu" # menu, loading, race, done
var clock := 0.0
var countdown := 3.0
var nitro := 1.0
var world: Node3D
var garage: Garage
var cam: Camera3D
var ui: CanvasLayer
var hud: RaceHud
var gauge: Gauge
var player: Racer
var racers: Array[Racer] = []
var touches := {}
var pads := {}
var turn := 0.0
var cam_yaw := 0.0
var orbit := 0.6
var paused := false
var pause_box: Control
var fps: Label
var frame := 0
var mirror: Reflection
var blur := MotionBlur.new()
var sign_lights: SignLights
var sfx := Sfx.new()
var category := 0 # 0 الكل، 1 صغيرة، 2 وسط، 3 عالية
var reward := 0
var shake := 0.0
var count_shown := 0
var slow_time := 0.0
var fast_time := 0.0
var lowered := false
var top_layer: CanvasLayer
var screen: LoadingScreen
var view_yaw := 0.6
var view_pitch := 0.24
var view_full := false
var idle := 10.0
var exit_box: Control
var last_gear := 0

func _ready() -> void:
	GameData.load_game()
	car_id = GameData.owned.back()
	get_tree().quit_on_go_back = false
	get_tree().auto_accept_quit = false
	Engine.max_fps = 60
	top_layer = CanvasLayer.new()
	top_layer.layer = 5
	add_child(top_layer)
	fps = Label.new()
	fps.add_theme_font_size_override("font_size", 14)
	fps.add_theme_color_override("font_color", Color(0.5, 1.0, 0.6, 0.85))
	top_layer.add_child(fps)
	_loading("جاهزون؟", "نجهز المحركات والأصوات")
	_progress(0.4)
	await get_tree().process_frame
	await get_tree().process_frame
	_environment()
	add_child(sfx)
	cam = Camera3D.new()
	add_child(cam)
	add_child(blur)
	mirror = Reflection.new()
	add_child(mirror)
	Mats.reflection = mirror.get_texture()
	ui = CanvasLayer.new()
	add_child(ui)
	_apply_quality()
	for body in CarFactory.BODIES: # تحميل الهياكل مرة واحدة: لا تقطيع عند تبديل السيارة
		CarFactory.scene(body, true)
		CarFactory.scene(body, false)
		_progress(0.4 + 0.1 * body)
		await get_tree().process_frame
	_menu()
	_progress(1.0)
	for f in 8:
		await get_tree().process_frame
	_loading_done()

# ---------- شاشات ----------
func _wide() -> float:
	return get_viewport().get_visible_rect().size.x

func _loading(title: String, note: String) -> void:
	_loading_done()
	screen = LoadingScreen.new()
	screen.title = title
	screen.note = note
	top_layer.add_child(screen)

func _loading_done() -> void:
	if screen:
		screen.queue_free()
		screen = null

func _progress(value: float) -> void:
	if screen:
		screen.goal = value

func _level() -> int:
	return city * 3 + stage

# ---------- الجودة: تلقائية ----------
func _apply_quality() -> void:
	var q := GameData.quality
	var view := get_viewport()
	view.scaling_3d_scale = [0.65, 0.82, 1.0][q]
	view.msaa_3d = Viewport.MSAA_2X if q == 2 else Viewport.MSAA_DISABLED
	env.glow_enabled = q > 0
	mirror.divisor = 2 if q == 2 else 4
	mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS if q > 0 and world else SubViewport.UPDATE_DISABLED
	if sign_lights and is_instance_valid(sign_lights):
		sign_lights.visible = q > 0

func _auto_quality(delta: float) -> void:
	if state != "race" or countdown > 0.0:
		return
	var rate := Engine.get_frames_per_second()
	slow_time = slow_time + delta if rate < 40 else 0.0
	fast_time = fast_time + delta if rate > 57 else 0.0
	if slow_time > 3.0 and GameData.quality > 0:
		GameData.quality -= 1
		lowered = true
		slow_time = 0.0
		_apply_quality()
		GameData.save_game()
	elif fast_time > 15.0 and GameData.quality < 2 and not lowered:
		GameData.quality += 1
		fast_time = 0.0
		_apply_quality()
		GameData.save_game()

var env: Environment
var sky_mat: PanoramaSkyMaterial

func _environment() -> void:
	# ليل: كل الإضاءة المحيطة والانعكاسات من صورة البيئة، بلا أي مصباح حقيقي
	sky_mat = PanoramaSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 6.5
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.tonemap_exposure = 1.15
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.5 # لا يتوهج إلا الأقوى: المصابيح واللمبات والنيون واللهب
	env.fog_enabled = true
	env.fog_density = 0.0042
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _free_world() -> void:
	if world:
		remove_child(world)
		world.queue_free()
		world = null
	racers.clear()
	player = null

func _load_world() -> void:
	_free_world()
	for body in CarFactory.BODIES:
		CarFactory.scene(body, false)
	await get_tree().process_frame
	if garage:
		remove_child(garage)
		garage.queue_free()
		garage = null
	sky_mat.panorama = NightSky.texture(city)
	env.fog_enabled = true
	env.fog_light_color = NightSky.horizon(city)
	env.ambient_light_energy = 6.5
	var linear: Environment = env.duplicate()
	linear.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	linear.tonemap_exposure = 1.0
	linear.glow_enabled = false
	mirror.mirror.environment = linear
	world = Node3D.new()
	add_child(world)
	var t := Track.new()
	world.add_child(t)
	t.progressed.connect(_progress)
	await t.build(city, stage)
	_progress(0.8)
	await get_tree().process_frame
	cam.far = [420.0, 800.0, 1500.0][GameData.quality]
	var level := _level()
	for i in 6:
		var r := Racer.new()
		world.add_child(r)
		var is_p := i == 5
		r.is_player = is_p
		r.setup(t, car_id if is_p else (car_id + 7 * (i + 1) + level) % CarFactory.CARS.size(), i)
		if not is_p:
			r.spec = {"top": 71.3 + level * 0.5, "acc": 23.75 + level * 0.15, "grip": 2.5}
		r.level = level
		r.skill = minf(0.955 + level * 0.0025, 1.08) + i * 0.008
		racers.append(r)
		if is_p:
			Effects.underglow(r, Track.NEON[(car_id + 1) % Track.NEON.size()])
	player = racers.back()
	for r in racers:
		r.others = racers
	blur.has_previous = false
	sign_lights = SignLights.new(t.signs)
	world.add_child(sign_lights)
	var rain := Rain.drops()
	rain.multimesh.visible_instance_count = [500, 1400, 2600][GameData.quality]
	world.add_child(rain)
	sign_lights.update(player.position, 0.0, true)
	_apply_quality()
	_camera(1.0)

func _enter_garage() -> void:
	if garage:
		return
	_free_world()
	blur.update(cam, [], 1.0, false)
	garage = Garage.new()
	add_child(garage)
	# الكاميرا تبدأ في مكانها، لا من داخل السيارة
	cam.position = Vector3(sin(view_yaw) * cos(view_pitch), sin(view_pitch), cos(view_yaw) * cos(view_pitch)) * 9.8 + Vector3.UP * 0.6
	cam.fov = 40
	cam.h_offset = 1.7
	cam.look_at(Vector3(0, 0.6, 0))
	sky_mat.panorama = NightSky.texture(0)
	env.fog_enabled = false
	env.ambient_light_energy = 3.0
	cam.far = 200.0
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _clear_ui() -> void:
	for c in ui.get_children():
		c.queue_free()
	pads.clear()
	touches.clear()

func _label(text: String, pos: Vector2, size: int, parent: Node = null) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 3)
	(parent if parent else (ui if ui else top_layer)).add_child(l)
	return l

# نص موسّط داخل مستطيل
func _text(text: String, rect: Rect2, size: int, color := Color.WHITE) -> Label:
	var l := _label(text, rect.position, size)
	l.size = rect.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", color)
	return l

func _panel(rect: Rect2) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.add_theme_stylebox_override("panel", UIKit.box(UIKit.DARK, Color(1, 1, 1, 0.12), 24))
	ui.add_child(p)
	return p

func _button(text: String, rect: Rect2, action: Callable, on := false, primary := false) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size", 34 if primary else 23)
	UIKit.style(b, on, primary)
	b.pressed.connect(sfx.play.bind("click", -6.0))
	b.pressed.connect(action)
	ui.add_child(b)
	return b

func _menu() -> void:
	state = "menu"
	paused = false
	_loading_done()
	sfx.stop_drive()
	sfx.set_loop("music", 0.22)
	city = clampi(city, 0, Track.CITIES.size() - 1)
	_enter_garage()
	_clear_ui()
	var n := CarFactory.CARS.size()
	var c := GameData.stats(car_id)
	var mine: bool = car_id in GameData.owned
	garage.show_car(car_id)
	_view_buttons()
	_text("الإصدار 3.4", Rect2(_wide() - 130, 696, 120, 22), 15, Color(1, 1, 1, 0.55))
	if view_full:
		_text(c.name, Rect2(0, 30, _wide(), 70), 52, UIKit.GOLD)
		_text("اسحب بإصبعك لتدوير السيارة", Rect2(0, 660, _wide(), 36), 24)
		return
	var title := _text("سباق المدن", Rect2(850, 6, 400, 76), 58, UIKit.GOLD)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color(0.22, 0.12, 0.02))
	_panel(Rect2(30, 24, 240, 64))
	_text("الرصيد %d $" % GameData.money, Rect2(30, 32, 240, 48), 30, UIKit.GOLD)
	_button("الصوت: %s" % ("نعم" if GameData.sound else "لا"), Rect2(286, 32, 170, 48), func(): GameData.sound = not GameData.sound; GameData.save_game(); _menu())
	_button("مغادرة", Rect2(470, 32, 120, 48), _confirm_exit)
	_panel(Rect2(850, 85, 400, 150))
	var cities := Track.CITIES.size()
	_button("›", Rect2(866, 98, 70, 56), func(): city = posmod(city - 1, cities); stage = 0; _menu())
	_button("‹", Rect2(1164, 98, 70, 56), func(): city = posmod(city + 1, cities); stage = 0; _menu())
	var open_city: bool = city * 3 + 1 <= GameData.unlocked
	_text("%s  %d/%d" % [Track.CITIES[city].name, city + 1, cities], Rect2(940, 102, 220, 44), 30, UIKit.GOLD if open_city else Color(0.6, 0.6, 0.65))
	for i in 3:
		var b := _button("المرحلة %d" % (i + 1), Rect2(1112 - i * 125, 166, 122, 56), func(): stage = i; _menu(), stage == i)
		b.disabled = city * 3 + i + 1 > GameData.unlocked
	if not open_city:
		_text("مقفلة: أكمل مراحل %s أولاً" % Track.CITIES[city - 1].name, Rect2(170, 160, 520, 40), 24, Color(1, 0.6, 0.5))
	for i in GameData.PAINTS.size():
		var sw := _button("", Rect2(30 + i * 48, 100, 42, 42), func(): GameData.set_color(car_id, i); _menu())
		var ring := UIKit.GOLD if GameData.colors.get(car_id, -1) == i else Color(1, 1, 1, 0.3)
		for k in ["normal", "hover", "pressed", "disabled"]:
			sw.add_theme_stylebox_override(k, UIKit.box(GameData.PAINTS[i][1], ring, 21, 3))
		sw.tooltip_text = GameData.PAINTS[i][0]
		sw.disabled = not mine
	# التطوير
	_panel(Rect2(850, 248, 400, 300))
	_text("السرعة %d كم/س" % int(c.top * 3.6), Rect2(850, 256, 400, 34), 24)
	for u in 4:
		var lv := GameData.level(car_id, u)
		var y := 298 + u * 60
		_label(GameData.UPGRADES[u], Vector2(1150, y + 8), 23)
		for k in GameData.MAX_LEVEL:
			var dot := ColorRect.new()
			dot.position = Vector2(1112 - k * 24, y + 20)
			dot.size = Vector2(18, 12)
			dot.color = UIKit.GOLD if k < lv else Color(1, 1, 1, 0.15)
			ui.add_child(dot)
		var up := _button("الأقصى" if lv >= GameData.MAX_LEVEL else "طوّر %d $" % GameData.cost(car_id, u), Rect2(866, y, 134, 48), func(): sfx.play("upgrade" if GameData.upgrade(car_id, u) else "deny"); _menu())
		up.disabled = not mine or lv >= GameData.MAX_LEVEL or GameData.money < GameData.cost(car_id, u)
	# اختيار السيارة
	var names := ["الكل", "اقتصادية", "متوسطة", "فاخرة"]
	for i in 4:
		_button(names[i], Rect2(435 - i * 131, 478, 123, 50), func(): _set_category(i), category == i)
	var list := _cars_in(category)
	var here := maxi(list.find(car_id), 0)
	_panel(Rect2(40, 540, 520, 164))
	var arrows := ui.get_child_count()
	_button("‹", Rect2(470, 556, 74, 74), func(): car_id = list[posmod(here - 1, list.size())]; sfx.play("select"); _menu())
	_button("›", Rect2(56, 556, 74, 74), func(): car_id = list[posmod(here + 1, list.size())]; sfx.play("select"); _menu())
	for i in 2:
		ui.get_child(arrows + i).add_theme_font_size_override("font_size", 52)
	_text(c.name, Rect2(140, 544, 320, 50), 34, UIKit.GOLD)
	var size_name: String = names[CarFactory.tier(car_id)]
	_text("%d من %d  ·  %s  ·  %s" % [here + 1, list.size(), size_name, "مملوكة" if mine else "%d $" % c.price], Rect2(140, 596, 320, 34), 20)
	_text(GameData.perk_text(car_id), Rect2(48, 646, 504, 40), 21, Color(0.55, 0.9, 1.0))
	_button("تقليل الحركة: %s" % ("نعم" if GameData.reduce_motion else "لا"), Rect2(850, 560, 400, 46), func(): GameData.reduce_motion = not GameData.reduce_motion; GameData.save_game(); _menu())
	if mine:
		var go := _button("ابدأ السباق", Rect2(850, 616, 400, 86), _start, false, true)
		go.disabled = city * 3 + stage + 1 > GameData.unlocked
	else:
		var buy := _button("اشترِ بـ %d $" % c.price, Rect2(850, 616, 400, 86), func(): sfx.play("buy" if GameData.buy(car_id) else "deny"); _menu(), false, true)
		buy.disabled = GameData.money < c.price

func _cars_in(kind: int) -> Array:
	var out := []
	for i in CarFactory.CARS.size():
		if kind == 0 or CarFactory.tier(i) == kind:
			out.append(i)
	return out

func _set_category(kind: int) -> void:
	category = kind
	var list := _cars_in(kind)
	if not car_id in list:
		car_id = list[0]
	_menu()

func _pad(kind: String, center_at: Vector2, d: float, accent: Color) -> void:
	var p := TouchPad.new()
	p.kind = kind
	p.accent = accent
	p.size = Vector2(d, d)
	p.position = center_at - p.size / 2
	ui.add_child(p)
	pads[kind] = p

func _start() -> void:
	if state == "loading":
		return
	state = "loading"
	sfx.stop_drive()
	_loading(Track.CITIES[city].name, "المرحلة %d  ·  تحتاج المركز الأول أو الثاني" % (stage + 1))
	await get_tree().process_frame
	await get_tree().process_frame
	await _load_world()
	_clear_ui()
	# نرسم عدة إطارات خلف شاشة التحميل لتُجهز الشيدرات قبل الانطلاق
	_progress(1.0)
	_camera(1.0)
	for f in 14:
		if GameData.quality > 0:
			mirror.follow(cam)
		await get_tree().process_frame
	_loading_done()
	state = "race"
	sfx.set_loop("music", 0.07)
	clock = 0.0
	countdown = 3.0
	count_shown = 0
	nitro = 0.35
	turn = 0.0
	cam_yaw = player.yaw
	slow_time = 0.0
	fast_time = 0.0
	hud = RaceHud.new()
	ui.add_child(hud)
	hud.setup(player.track)
	hud.racers = racers
	hud.player = player
	hud.laps = laps()
	hud.city = "%s · المرحلة %d" % [Track.CITIES[city].name, stage + 1]
	var w := _wide()
	gauge = Gauge.new()
	gauge.size = Vector2(170, 170)
	gauge.position = Vector2(w / 2 - 85, 535)
	ui.add_child(gauge)
	_pad("left", Vector2(105, 615), 150, Color.WHITE)
	_pad("right", Vector2(275, 615), 150, Color.WHITE)
	_pad("gas", Vector2(w - 105, 605), 170, Color(0.35, 1, 0.55))
	_pad("brake", Vector2(w - 280, 645), 120, Color(1, 0.35, 0.3))
	_pad("nitro", Vector2(w - 105, 420), 130, Color(0.3, 0.8, 1))
	var stop := _button("", Rect2(w - 88, 14, 72, 70), func(): _set_pause(true))
	for x in [22.0, 40.0]:
		var bar := ColorRect.new()
		bar.position = Vector2(x, 18)
		bar.size = Vector2(10, 34)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stop.add_child(bar)

func _set_pause(on: bool) -> void:
	if state != "race" or paused == on:
		return
	paused = on
	touches.clear()
	if on:
		sfx.stop_drive()
		pause_box = ColorRect.new()
		pause_box.color = Color(0, 0, 0, 0.7)
		pause_box.set_anchors_preset(Control.PRESET_FULL_RECT)
		ui.add_child(pause_box)
		var w := _wide()
		var t := _text("إيقاف مؤقت", Rect2(0, 110, w, 80), 56, UIKit.GOLD)
		t.reparent(pause_box)
		var rows := [["متابعة", func(): _set_pause(false)], ["إعادة السباق", func(): paused = false; _start()], ["القائمة الرئيسية", _menu]]
		for i in 3:
			var b := _button(rows[i][0], Rect2(w / 2 - 170, 220 + i * 110, 340, 90), rows[i][1], false, i == 0)
			b.reparent(pause_box)
	else:
		pause_box.queue_free()

func _confirm_exit() -> void:
	if exit_box and is_instance_valid(exit_box):
		_close_exit()
		return
	sfx.play("open")
	exit_box = ColorRect.new()
	exit_box.color = Color(0, 0, 0, 0.72)
	exit_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_layer.add_child(exit_box)
	var w := _wide()
	var card := _panel(Rect2(w / 2 - 300, 200, 600, 320))
	card.add_theme_stylebox_override("panel", UIKit.box(Color(0.04, 0.05, 0.11, 0.97), UIKit.GOLD, 30, 3))
	var title := _text("هل أنت متأكد من المغادرة؟", Rect2(w / 2 - 300, 240, 600, 70), 40, UIKit.GOLD)
	var note := _text("تقدمك محفوظ", Rect2(w / 2 - 300, 318, 600, 40), 24, Color(0.85, 0.9, 1.0))
	var stay := _button("البقاء", Rect2(w / 2 + 20, 400, 240, 86), _close_exit, false, true)
	var leave := _button("مغادرة", Rect2(w / 2 - 260, 400, 240, 86), func(): get_tree().quit())
	for n in [card, title, note, stay, leave]:
		n.reparent(exit_box)

func _close_exit() -> void:
	if exit_box and is_instance_valid(exit_box):
		exit_box.queue_free()
		exit_box = null
		sfx.play("back")

func _back() -> void:
	if state == "race":
		_set_pause(not paused)
	elif state == "done":
		_menu()
	elif state == "menu":
		if view_full:
			_toggle_full()
		else:
			_confirm_exit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
	if what == NOTIFICATION_WM_CLOSE_REQUEST and cam:
		_confirm_exit()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		touches.clear()
		_set_pause(true)

func _view(yaw: float, pitch: float) -> void:
	view_yaw = yaw
	view_pitch = pitch
	idle = -20.0

func _toggle_full() -> void:
	view_full = not view_full
	_menu()

func _view_buttons() -> void:
	var rows := [["أمام", 0.0, 0.14], ["خلف", PI, 0.2], ["جانب", PI / 2, 0.1], ["فوق", 0.7, 1.1]]
	for i in 4:
		_button(rows[i][0], Rect2(16, 160 + i * 62, 100, 54), func(): _view(rows[i][1], rows[i][2]))
	_button("رجوع" if view_full else "استعراض", Rect2(16, 408, 100, 54), _toggle_full, view_full)

func _input(e: InputEvent) -> void:
	# تدوير السيارة بالإصبع داخل منطقة العرض
	if state == "menu" and e is InputEventScreenDrag:
		var area := Rect2(125, 150, _wide() if view_full else 700.0, 560 if view_full else 320)
		if area.has_point(e.position):
			view_yaw -= e.relative.x * 0.008
			view_pitch = clampf(view_pitch + e.relative.y * 0.005, 0.03, 1.2)
			idle = 0.0
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE, KEY_P]:
		_back()
	if e is InputEventScreenTouch:
		if e.pressed:
			touches[e.index] = e.position
		else:
			touches.erase(e.index)
	elif e is InputEventScreenDrag:
		touches[e.index] = e.position

func _held(action: String, keys: Array) -> bool:
	for k in keys:
		if Input.is_physical_key_pressed(k):
			return true
	if pads.has(action):
		for p in touches.values():
			if pads[action].get_global_rect().has_point(p):
				return true
	return false

func _step(delta: float) -> void:
	if state != "race" and state != "done":
		return
	if countdown > -1.0:
		countdown -= delta
		hud.banner = str(ceili(countdown)) if countdown > 0 else "انطلق!"
		var tick := ceili(countdown) if countdown > 0 else -1
		if tick != count_shown:
			count_shown = tick
			sfx.play("go" if tick < 0 else "beep")
		if countdown <= -1.0:
			hud.banner = ""
		if countdown > 0:
			hud.queue_redraw()
			return
	clock += delta
	var boost := _held("nitro", [KEY_SPACE, KEY_SHIFT]) and nitro > 0.0 and state == "race"
	nitro = clampf(nitro + (-0.35 * player.spec.get("nitro", 1.0) / (1.0 + GameData.bonus(car_id, "tank")) if boost else 0.014 * (1.0 + GameData.bonus(car_id, "regen"))) * delta, 0.0, 1.0)
	turn = float(_held("left", [KEY_A, KEY_LEFT])) - float(_held("right", [KEY_D, KEY_RIGHT]))
	var braking := _held("brake", [KEY_S, KEY_DOWN])
	if boost and player.flame.power < 0.05:
		sfx.play("ignite")
	# السيارة لا تتحرك إلا بضغطك على البنزين
	var gas := _held("gas", [KEY_W, KEY_UP])
	for k in pads:
		pads[k].down = _held(k, [])
		pads[k].fill = nitro
		pads[k].queue_redraw()
	var total := track_len() * laps()
	_apply_perk()
	for r in racers:
		r.gap = float(player.progress - r.progress)
		r.drive(delta, float(gas), float(braking), turn, boost and r.is_player)
		if r.finish_time < 0 and r.progress >= total:
			r.finish_time = clock
		if r == player and r.wall_hit > 0.0:
			_impact(r.wall_hit)
		r.wall_hit = 0.0
	var heavy := 1.0 + GameData.bonus(car_id, "heavy")
	for i in racers.size():
		for j in range(i + 1, racers.size()):
			var hit := Racer.collide(racers[i], racers[j], heavy if racers[i] == player else 1.0, heavy if racers[j] == player else 1.0)
			if hit > 3.0 and (racers[i] == player or racers[j] == player):
				_impact(hit)
	_engine_sound(gas, boost)
	gauge.kmh = player.speed * 3.6
	gauge.queue_redraw()
	hud.place = place()
	hud.lap = clampi(player.progress / track_len() + 1, 1, laps())
	if state == "race":
		hud.clock = clock
		if player.finish_time >= 0:
			_finish()
	hud.queue_redraw()

func _impact(force: float) -> void:
	if shake > 0.15:
		return
	shake = clampf(force / 25.0, 0.15, 0.7)
	sfx.play("crash", linear_to_db(clampf(force / 25.0, 0.2, 1.0)))
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(int(shake * 180))

func _engine_sound(gas: bool, boost: bool) -> void:
	var gear_span: float = player.spec.top / 5.0
	var rpm := fposmod(player.speed, gear_span) / gear_span
	var gear := int(player.speed / gear_span)
	# طبقتان: هدير منخفض، وصراخ يعلو مع ارتفاع دورات المحرك
	var load_level := 1.0 if gas else 0.5
	if gear != last_gear:
		sfx.play("shift" if gear > last_gear else "pop", -7.0)
		last_gear = gear
	sfx.set_loop("engine", load_level * lerpf(0.36, 0.18, rpm), 0.7 + rpm * 0.8 + gear * 0.12)
	sfx.set_loop("high", load_level * rpm * rpm * 0.26, 0.6 + rpm * 0.9 + gear * 0.1)
	var near := 1000.0
	var near_speed := 0.0
	for r in racers:
		if r != player and r.position.distance_to(player.position) < near:
			near = r.position.distance_to(player.position)
			near_speed = r.speed
	sfx.set_loop("rivals", clampf(1.0 - near / 30.0, 0.0, 1.0) * 0.25, 0.8 + near_speed / 60.0)
	sfx.set_loop("rain", 0.16)
	sfx.set_loop("nitro", 0.5 if boost else 0.0, 1.2)
	sfx.set_loop("skid", 0.2 if absf(turn) > 0.5 and player.speed > 40.0 else 0.0)
	sfx.set_loop("brake", 0.16 if _held("brake", [KEY_S, KEY_DOWN]) and player.speed > 18.0 else 0.0)

func _apply_perk() -> void:
	player.acc_mul = 1.0 + (GameData.bonus(car_id, "start") if clock < 6.0 else 0.0)
	player.brake_mul = 1.0 + GameData.bonus(car_id, "brakes")
	player.wall_loss = 1.0 - GameData.bonus(car_id, "bumper")
	var top := 1.0
	if player.progress >= track_len() * (laps() - 1):
		top += GameData.bonus(car_id, "finisher")
	if place() >= 4:
		top += GameData.bonus(car_id, "comeback")
	var forward := Vector3(sin(player.yaw), 0, cos(player.yaw))
	for r in racers:
		var to := r.position - player.position
		if r != player and to.length() < 18.0 and to.normalized().dot(forward) > 0.9:
			top += GameData.bonus(car_id, "draft")
			break
	player.top_mul = top

func track_len() -> int: return 420
func laps() -> int: return 2 + int(stage == 2)

func place() -> int:
	var p := 1
	for r in racers:
		if r != player and (r.progress > player.progress if player.finish_time < 0 else (r.finish_time >= 0 and r.finish_time < player.finish_time)):
			p += 1
	return p

func _finish() -> void:
	state = "done"
	player.is_player = false
	var pos := place()
	reward = [900, 600, 350, 200, 120, 80][pos - 1] + city * 100 + stage * 150
	reward = int(reward * (1.0 + GameData.bonus(car_id, "money")))
	GameData.money += reward
	if pos <= 2:
		GameData.unlocked = maxi(GameData.unlocked, city * 3 + stage + 2)
	GameData.save_game()
	sfx.stop_drive()
	sfx.play("win" if pos <= 2 else "lose")
	_show_results(pos)

func _show_results(pos: int) -> void:
	for p in pads.values():
		p.visible = false
	var w := _wide()
	var panel := _panel(Rect2(w / 2 - 310, 40, 620, 640))
	panel.add_theme_stylebox_override("panel", UIKit.box(Color(0.03, 0.04, 0.09, 0.93), UIKit.GOLD, 30, 3))
	_text("فوز رائع!" if pos == 1 else ("تأهلت!" if pos == 2 else "حاول مرة أخرى"), Rect2(w / 2 - 310, 60, 620, 90), 62, UIKit.GOLD)
	var order := racers.duplicate()
	order.sort_custom(func(a, b):
		if (a.finish_time >= 0) != (b.finish_time >= 0):
			return a.finish_time >= 0
		return a.finish_time < b.finish_time if a.finish_time >= 0 else a.progress > b.progress)
	for i in order.size():
		var r: Racer = order[i]
		var me := r == player
		var color := UIKit.GOLD if me else Color.WHITE
		var y := 170 + i * 52
		_text(str(i + 1), Rect2(w / 2 + 200, y, 60, 44), 30, color)
		_text("أنت" if me else "منافس %d" % (racers.find(r) + 1), Rect2(w / 2 - 60, y, 240, 44), 28, color)
		_text("%02d:%05.2f" % [int(r.finish_time) / 60, fmod(r.finish_time, 60.0)] if r.finish_time >= 0 else "لم ينهِ", Rect2(w / 2 - 270, y, 200, 44), 26, color)
	_text("الجائزة %d $" % reward, Rect2(w / 2 - 310, 494, 620, 50), 36, Color(0.5, 1.0, 0.6))
	_text("فُتحت المرحلة التالية" if pos <= 2 else "تحتاج المركز الأول أو الثاني", Rect2(w / 2 - 310, 544, 620, 36), 24)
	_button("القائمة", Rect2(w / 2 + 20, 590, 260, 72), _menu, false, true)
	_button("إعادة", Rect2(w / 2 - 280, 590, 260, 72), _start)

# الفيزياء والكاميرا في نفس الإطار: لا تقطيع على أي معدل تحديث
func _process(delta: float) -> void:
	if not cam:
		return
	frame += 1
	fps.position = Vector2(6, get_viewport().get_visible_rect().size.y - 20)
	if frame % 15 == 0:
		fps.text = "%d FPS" % Engine.get_frames_per_second()
	if paused:
		return
	if state == "loading":
		return
	delta = minf(delta, 1.0 / 30.0)
	orbit += delta * 0.12
	shake = maxf(shake - delta * 1.8, 0.0)
	if state == "menu" and garage:
		idle += delta
		if idle > 5.0:
			view_yaw += delta * 0.25
		var distance := 7.2 if view_full else 9.8
		var k := 1.0 - exp(-9.0 * delta)
		cam.fov = 40
		cam.h_offset = lerpf(cam.h_offset, 0.0 if view_full else 1.7, k)
		var want := Vector3(sin(view_yaw) * cos(view_pitch), sin(view_pitch), cos(view_yaw) * cos(view_pitch)) * distance
		cam.position = cam.position.lerp(want + Vector3.UP * 0.6, k)
		cam.look_at(Vector3(0, 0.6, 0))
		return
	_auto_quality(delta)
	_step(delta)
	if player:
		if sign_lights.visible:
			sign_lights.update(player.position, delta)
		_camera(delta)
		if GameData.quality > 0:
			mirror.follow(cam)
		blur.update(cam, racers, delta, not GameData.reduce_motion and GameData.quality == 2)
		if frame % 3 == 0:
			var near := sign_lights.near.map(func(i): return player.track.signs[i])
			Gloss.update(player.track, player.position, near)

func _camera(delta: float) -> void:
	env.sky_rotation.y = lerp_angle(env.sky_rotation.y, player.yaw, 1.0 if delta >= 0.5 else 1.0 - exp(-3.0 * delta))
	cam.h_offset = 0.0
	cam_yaw = player.yaw if delta >= 0.5 else lerp_angle(cam_yaw, player.yaw, 1.0 - exp(-6.0 * delta))
	var back := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	cam.position = player.position - back * 7.2 + Vector3.UP * 2.5
	if not GameData.reduce_motion:
		cam.position += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake * 0.5
	cam.look_at(player.position + back * 5.0 + Vector3.UP * 0.8)
	cam.fov = lerpf(cam.fov, 62.0 + player.speed * 0.22 + player.flame.power * (0.0 if GameData.reduce_motion else 11.0), 1.0 - exp(-4.0 * delta))
