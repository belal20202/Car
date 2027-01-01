class_name GameData
# المال والملكية والتطوير والحفظ
const SAVE := "user://save_v3.cfg"
const UPGRADES := ["المحرك", "التسارع", "الثبات", "النيترو"]
const MAX_LEVEL := 5
static var money := 0
static var sound := true
static var quality := -1 # 0 منخفضة، 1 متوسطة، 2 عالية
static var unlocked := 1
static var owned := [0]
static var levels := {}
static var reduce_motion := false
static var colors := {}
const PAINTS := [["أسود لامع", Color(0.015, 0.015, 0.018)], ["أبيض لؤلؤي", Color(0.88, 0.87, 0.82)], ["فضي معدني", Color(0.55, 0.57, 0.6)],
	["رمادي غامق", Color(0.09, 0.1, 0.11)], ["أحمر رياضي", Color(0.72, 0.01, 0.02)], ["أزرق معدني", Color(0.02, 0.22, 0.65)],
	["أزرق داكن", Color(0.01, 0.03, 0.14)], ["أخضر مميز", Color(0.01, 0.28, 0.12)], ["ذهبي", Color(0.75, 0.52, 0.15)]]

static func color(car: int) -> Color:
	return PAINTS[colors[car]][1] if colors.has(car) else CarFactory.CARS[car].color

static func set_color(car: int, i: int) -> void:
	if car in owned:
		colors[car] = i
		save_game()

static func load_game() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE) == OK:
		money = c.get_value("game", "money", money)
		unlocked = c.get_value("game", "unlocked", unlocked)
		owned = c.get_value("game", "owned", owned)
		levels = c.get_value("game", "levels", levels)
		reduce_motion = c.get_value("game", "reduce_motion", false)
		colors = c.get_value("game", "colors", {})
		quality = c.get_value("game", "quality", -1)
		sound = c.get_value("game", "sound", true)
	if quality < 0:
		quality = (1 if OS.get_processor_count() >= 8 else 0) if OS.has_feature("mobile") else 2 # ثم تتعدل تلقائياً حسب الإطارات

static func save_game() -> void:
	var c := ConfigFile.new()
	for k in [["money", money], ["unlocked", unlocked], ["owned", owned], ["levels", levels], ["reduce_motion", reduce_motion], ["colors", colors], ["quality", quality], ["sound", sound]]:
		c.set_value("game", k[0], k[1])
	c.save(SAVE)

static func level(car: int, u: int) -> int:
	return levels.get(car, [0, 0, 0, 0])[u]

static func cost(car: int, u: int) -> int:
	return 500 * (level(car, u) + 1)

static func upgrade(car: int, u: int) -> bool:
	if car in owned and level(car, u) < MAX_LEVEL and money >= cost(car, u):
		money -= cost(car, u)
		var l: Array = levels.get(car, [0, 0, 0, 0]).duplicate()
		l[u] += 1
		levels[car] = l
		save_game()
		return true
	return false

static func buy(car: int) -> bool:
	var price: int = CarFactory.CARS[car].price
	if not car in owned and money >= price:
		money -= price
		owned.append(car)
		save_game()
		return true
	return false

const PERKS := {
	"start": ["انطلاقة صاروخية", "تسارع +%d٪ في أول 6 ثوانٍ", 25],
	"tank": ["خزان نيترو كبير", "النيترو يدوم أكثر بـ %d٪", 15],
	"regen": ["شحن سريع", "النيترو يمتلئ أسرع بـ %d٪", 40],
	"brakes": ["فرامل رياضية", "قوة الفرامل +%d٪", 25],
	"bumper": ["درع الجدران", "خسارة السرعة عند الاصطدام أقل بـ %d٪", 30],
	"heavy": ["وزن ثقيل", "دفع المنافسين أقوى بـ %d٪", 30],
	"money": ["جالبة الأرباح", "جائزة السباق +%d٪", 10],
	"grip": ["إطارات المطر", "الثبات +%d٪", 6],
	"draft": ["تيار الهواء", "سرعة +%d٪ خلف منافس", 5],
	"finisher": ["ملك الجولة الأخيرة", "سرعة +%d٪ في الجولة الأخيرة", 3],
	"comeback": ["روح المطاردة", "سرعة +%d٪ من المركز الرابع فما دون", 3],
	"turbo": ["محرك توربو", "السرعة القصوى +%d٪", 2],
}

static func perk_value(car: int) -> int:
	var d: Dictionary = CarFactory.CARS[car]
	return PERKS[d.perk][2] * int(d.power)

static func perk_text(car: int) -> String:
	var p: Array = PERKS[CarFactory.CARS[car].perk]
	return "%s: %s" % [p[0], p[1] % perk_value(car)]

# نسبة الميزة (0 إن لم تكن للسيارة)
static func bonus(car: int, perk: String) -> float:
	return perk_value(car) / 100.0 if CarFactory.CARS[car].perk == perk else 0.0

static func stats(car: int) -> Dictionary:
	var d: Dictionary = CarFactory.CARS[car].duplicate()
	d.top *= 1.0 + level(car, 0) * 0.04
	d.acc *= 1.0 + level(car, 1) * 0.07
	d.grip *= 1.0 + level(car, 2) * 0.05 + bonus(car, "grip")
	d.top *= 1.0 + bonus(car, "turbo")
	d["nitro"] = 1.0 - level(car, 3) * 0.11
	return d
