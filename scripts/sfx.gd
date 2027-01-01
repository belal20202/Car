class_name Sfx
extends Node
# كل الأصوات تُولَّد بالكود: لا ملفات ولا تراخيص
const RATE := 22050
var loops := {}
var shots := {}
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 3
	_loop("engine", _engine(62.0), -80.0)
	_loop("high", _engine(131.0), -80.0)
	_loop("rivals", _engine(48.0), -80.0)
	_loop("rain", _noise(2.0, 0.35, 0.35), -80.0)
	_loop("nitro", _roar(), -80.0)
	_loop("skid", _skid(), -80.0)
	_loop("music", _music(), -13.0)
	_shot("crash", _crash())
	_shot("ignite", _sweep(90.0, 520.0, 0.55, 0.8, 5.0))
	_shot("select", _rev())
	_shot("upgrade", _upgrade())
	_shot("buy", _bells([1318.0, 1568.0, 2093.0]))
	_shot("deny", _tone([180.0, 140.0], 0.12))
	_shot("beep", _tone([660.0], 0.18))
	_shot("go", _tone([990.0], 0.45))
	_shot("click", _tap(1900.0, 150.0))
	_shot("open", _sweep(200.0, 900.0, 0.22, 0.25, 2.0))
	_shot("back", _sweep(800.0, 220.0, 0.2, 0.2, 2.0))
	_shot("shift", _tap(420.0, 70.0))
	_shot("pop", _pop())
	_loop("brake", _squeal(), -80.0)
	_shot("win", _fanfare())
	_shot("lose", _tone([392.0, 330.0, 262.0], 0.22))

func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = samples.size()
	return w

func _player(samples: PackedFloat32Array, loop: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _wav(samples, loop)
	add_child(p)
	return p

func _loop(n: String, samples: PackedFloat32Array, db: float) -> void:
	loops[n] = _player(samples, true)
	loops[n].volume_db = db
	loops[n].play()

func _shot(n: String, samples: PackedFloat32Array) -> void:
	shots[n] = _player(samples, false)

# محرك: نبضة احتراق لكل أسطوانة (8 أسطوانات غير متساوية) تمر برنين العادم
func _engine(base: float) -> PackedFloat32Array:
	var period := RATE / base
	var cycles := int(base * 0.5)
	var n := int(period * cycles)
	var raw := PackedFloat32Array()
	raw.resize(n)
	var strength := [1.0, 0.72, 0.9, 0.65, 0.95, 0.7, 0.85, 0.6]
	for c in cycles * 2:
		var at := int(c * period * 0.5)
		var s: float = strength[c % 8] * rng.randf_range(0.9, 1.08)
		for i in int(period):
			var t := float(i) / RATE
			raw[(at + i) % n] += s * exp(-t * base * 5.0) * (sin(TAU * base * 2.2 * t) + rng.randf_range(-0.35, 0.35))
	var out := PackedFloat32Array()
	out.resize(n)
	var low := 0.0
	for pass_index in 2: # دورتان حتى يتصل آخر الحلقة بأولها
		for i in n:
			low = lerpf(low, raw[i], 0.32)
			out[i] = tanh((low * 1.9 + raw[i] * 0.25)) * 0.5 + sin(TAU * cycles * i / n) * 0.16
	return out

func _noise(seconds: float, low: float, gain: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(RATE * seconds))
	var y := 0.0
	for i in out.size():
		y = lerpf(y, rng.randf_range(-1.0, 1.0), low)
		out[i] = y * gain
	return out

func _skid() -> PackedFloat32Array:
	var out := _noise(0.6, 0.5, 0.25)
	for i in out.size():
		out[i] *= 0.6 + 0.4 * sin(TAU * 900.0 * i / RATE)
	return out

# اصطدام معدني: دفعة ضجيج، طَرقة عميقة، ورنين صفيح غير متناغم
func _crash() -> PackedFloat32Array:
	var out := _noise(0.9, 0.6, 1.0)
	for i in out.size():
		var t := float(i) / RATE
		var metal := 0.0
		for f in [317.0, 523.0, 811.0, 1297.0]:
			metal += sin(TAU * f * t + f)
		out[i] = out[i] * exp(-t * 11.0) + sin(TAU * 58.0 * t) * exp(-t * 9.0) * 0.9 + metal * exp(-t * 7.0) * 0.14
		if t > 0.12:
			out[i] += rng.randf_range(-0.5, 0.5) * exp(-(t - 0.12) * 14.0) # تطاير الزجاج
	return out

# هدير النيترو: ضغط غاز مع اهتزاز منخفض
func _roar() -> PackedFloat32Array:
	var out := _noise(1.0, 0.28, 0.75)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = out[i] * (0.8 + 0.2 * sin(TAU * 34.0 * t)) + sin(TAU * 90.0 * t) * 0.18 + rng.randf_range(-0.12, 0.12)
	return out

func _sweep(from: float, to: float, seconds: float, noise: float, fall: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var phase := 0.0
	var y := 0.0
	for i in int(RATE * seconds):
		var k := i / (RATE * seconds)
		phase += TAU * lerpf(from, to, k) / RATE
		y = lerpf(y, rng.randf_range(-1.0, 1.0), 0.15 + k * 0.6)
		out.append((sin(phase) * 0.3 + y * noise) * minf(k * 30.0, 1.0) * exp(-k * fall * 0.4) * minf((1.0 - k) * 8.0, 1.0))
	return out

# دعسة بنزين قصيرة عند اختيار السيارة
func _rev() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var phase := 0.0
	for i in int(RATE * 0.55):
		var k := i / (RATE * 0.55)
		phase += TAU * (55.0 + 110.0 * sin(PI * minf(k * 1.3, 1.0))) / RATE
		var v := 0.0
		for h in range(1, 7):
			v += sin(phase * h + h * h) / h
		out.append(tanh(v * 1.5) * 0.4 * minf(k * 20.0, 1.0) * minf((1.0 - k) * 4.0, 1.0))
	return out

# تطوير: طقطقة مفتاح ربط ثم نغمة صاعدة
func _upgrade() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for click in 5:
		for i in int(RATE * 0.07):
			var t := float(i) / RATE
			out.append((rng.randf_range(-0.6, 0.6) + sin(TAU * 2100.0 * t) * 0.4) * exp(-t * 90.0))
	out.append_array(_sweep(300.0, 1200.0, 0.35, 0.05, 1.0))
	return out

func _bells(notes: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f: float in notes:
		for i in int(RATE * 0.16):
			var t := float(i) / RATE
			out.append((sin(TAU * f * t) + 0.4 * sin(TAU * f * 2.76 * t)) * 0.35 * exp(-t * 14.0))
	return out

# نقرة زر: طقة عالية قصيرة فوق دقة عميقة
func _tap(high: float, low: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in int(RATE * 0.09):
		var t := float(i) / RATE
		out.append(sin(TAU * high * t) * exp(-t * 140.0) * 0.35 + sin(TAU * low * t) * exp(-t * 55.0) * 0.55)
	return out

func _pop() -> PackedFloat32Array: # فرقعة العادم
	var out := PackedFloat32Array()
	for i in int(RATE * 0.22):
		var t := float(i) / RATE
		var burst := exp(-t * 60.0) + (exp(-(t - 0.09) * 70.0) if t > 0.09 else 0.0)
		out.append((rng.randf_range(-0.8, 0.8) + sin(TAU * 95.0 * t)) * burst * 0.6)
	return out

func _squeal() -> PackedFloat32Array:
	var out := _noise(0.5, 0.6, 0.12)
	for i in out.size():
		var t := float(i) / RATE
		out[i] += sin(TAU * 1760.0 * t + sin(TAU * 24.0 * t) * 2.0) * 0.18 + sin(TAU * 2340.0 * t) * 0.07
	return out

# فوز: نغمات أجراس مع هتاف جمهور يتصاعد
func _fanfare() -> PackedFloat32Array:
	var out := _bells([523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0, 1318.0])
	var crowd := _noise(1.8, 0.22, 0.5)
	out.resize(crowd.size())
	for i in crowd.size():
		var k := float(i) / crowd.size()
		out[i] += crowd[i] * sin(PI * k) * (0.8 + 0.2 * sin(k * 90.0))
	return out

func _tone(notes: Array, length: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f: float in notes:
		for i in int(RATE * length):
			var t := float(i) / RATE
			out.append(sin(TAU * f * t) * 0.4 * minf(t * 200.0, 1.0) * minf((length - t) * 30.0, 1.0))
	return out

# موسيقى: وتر منتقر بمقام الحجاز مع إيقاع
func _music() -> PackedFloat32Array:
	var beat := int(RATE * 0.25)
	var scale := [146.8, 155.6, 185.0, 196.0, 220.0, 233.1, 261.6, 293.7]
	var tune := [0, 2, 3, 4, 3, 2, 1, 0, 4, 5, 4, 3, 2, 3, 1, 0, 7, 6, 5, 4, 5, 4, 3, 2, 3, 4, 2, 1, 0, 1, 0, 0]
	var out := PackedFloat32Array()
	out.resize(beat * tune.size())
	for k in tune.size():
		var period := int(RATE / scale[tune[k]])
		var string := PackedFloat32Array()
		string.resize(period)
		for i in period:
			string[i] = rng.randf_range(-0.6, 0.6)
		for i in mini(beat * 3, out.size() - k * beat):
			var j := i % period
			out[k * beat + i] += string[j] * 0.5
			string[j] = (string[j] + string[(j + 1) % period]) * 0.497
		if k % 2 == 0:
			for i in int(beat * 0.6):
				var t := float(i) / RATE
				var low := k % 8 == 0 or k % 8 == 6
				out[k * beat + i] += (sin(TAU * 75.0 * t) * 0.5 if low else rng.randf_range(-0.2, 0.2)) * exp(-t * 28.0)
	return out

func play(n: String, db := 0.0) -> void:
	if GameData.sound:
		shots[n].volume_db = db
		shots[n].play()

# level بين 0 و1
func set_loop(n: String, level: float, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = loops[n]
	p.volume_db = linear_to_db(maxf(level, 0.0001)) if GameData.sound else -80.0
	p.pitch_scale = clampf(pitch, 0.1, 4.0)

func stop_drive() -> void:
	for n in ["engine", "high", "brake", "rivals", "rain", "nitro", "skid"]:
		set_loop(n, 0.0)
