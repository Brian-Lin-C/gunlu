extends Node

# 程序化音效合成（无外部音频文件依赖）：铜钱、锤击、崩钱、银磬、鼓风、红闪警报、急收、落袋
const MIX_RATE := 22050

var streams: Dictionary = {}
var pools: Dictionary = {}
var _cursor: Dictionary = {}
var muted := false

var _coin_budget := 3.0
var _last_coin_at := -10.0
var _pitch_streak := 0
var _last_warn_at := -10.0
var _last_hiss_at := -10.0

func _ready() -> void:
	streams["coin"] = _make_wav(_gen_coin())
	streams["thud"] = _make_wav(_gen_thud())
	streams["boom"] = _make_wav(_gen_boom())
	streams["stamp"] = _make_wav(_gen_stamp())
	streams["fanfare"] = _make_wav(_gen_fanfare())
	streams["hiss"] = _make_wav(_gen_hiss())
	streams["warn"] = _make_wav(_gen_warn())
	streams["brake"] = _make_wav(_gen_brake())
	streams["cash"] = _make_wav(_gen_cash())
	_build_pool("coin", 18)
	_build_pool("thud", 10)
	_build_pool("boom", 5)
	_build_pool("stamp", 4)
	_build_pool("fanfare", 3)
	_build_pool("hiss", 4)
	_build_pool("warn", 3)
	_build_pool("brake", 4)
	_build_pool("cash", 3)

func _build_pool(key: String, count: int) -> void:
	pools[key] = []
	_cursor[key] = 0
	for i in count:
		var p := AudioStreamPlayer.new()
		p.stream = streams[key]
		add_child(p)
		pools[key].append(p)

func _process(delta: float) -> void:
	_coin_budget = minf(3.5, _coin_budget + 26.0 * delta)

func play_coin(high := false) -> void:
	if muted or _coin_budget < 1.0:
		return
	_coin_budget -= 1.0
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_coin_at > 0.7:
		_pitch_streak = 0
	_last_coin_at = now
	_pitch_streak = mini(_pitch_streak + 1, 40)
	var semi := minf(float(_pitch_streak) * 0.55, 24.0) + (4.0 if high else 0.0)
	var pitch := pow(2.0, semi / 12.0)
	_play("coin", clampf(pitch, 0.7, 3.2), -12.0 if not high else -14.0)

func play_hammer(hot := false) -> void:
	_play("thud", 1.45 if not hot else 1.2, -9.5)
	_play("coin", 0.85 if hot else 0.72, -11.0)

func play_crack() -> void:
	_play("boom", 0.95, -6.0)
	_play("thud", 0.85, -7.0)

func play_boom() -> void:
	_play("boom", 1.0, -3.5)
	_play("thud", 0.65, -4.5)

func play_stamp() -> void:
	_play("stamp", 1.0, -4.0)

func play_fanfare() -> void:
	_play("fanfare", 1.0, -4.0)

func play_bellows() -> void:
	if muted:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_hiss_at < 0.25:
		return
	_last_hiss_at = now
	_play("hiss", randf_range(0.92, 1.12), -6.0)

func play_warn() -> void:
	if muted:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_warn_at < 0.15:
		return
	_last_warn_at = now
	_play("warn", 1.0, -5.5)

func play_brake() -> void:
	_play("brake", 1.0, -5.0)

func play_cash() -> void:
	_play("cash", 1.0, -4.0)
	_play("stamp", 1.15, -6.0)

func play_clutch() -> void:
	_play("boom", 1.3, -4.0)
	_play("stamp", 0.85, -2.0)
	_play("fanfare", 1.2, -4.0)

func toggle_mute() -> void:
	muted = not muted

func _play(key: String, pitch: float, vol_db: float) -> void:
	if muted or not pools.has(key):
		return
	var arr: Array = pools[key]
	var idx: int = int(_cursor[key])
	for offset in arr.size():
		var i := (idx + offset) % arr.size()
		var p: AudioStreamPlayer = arr[i]
		if not p.playing:
			idx = i
			break
	_cursor[key] = (idx + 1) % arr.size()
	var pl: AudioStreamPlayer = arr[idx]
	pl.pitch_scale = pitch
	pl.volume_db = vol_db
	pl.play()

func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MIX_RATE
	w.stereo = false
	w.data = bytes
	return w

func _gen_coin() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.11)
	var out := PackedFloat32Array()
	out.resize(n)
	var p1 := 0.0
	var p2 := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		p1 += TAU * 2380.0 / MIX_RATE
		p2 += TAU * (2380.0 * 1.51) / MIX_RATE
		var s := sin(p1) * exp(-t * 44.0) * 0.7 + sin(p2) * exp(-t * 72.0) * 0.42
		if t < 0.004:
			s += randf_range(-0.25, 0.25)
		out[i] = s * 0.8
	return out

func _gen_thud() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.14)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var f := lerpf(280.0, 72.0, t / 0.14)
		ph += TAU * f / MIX_RATE
		out[i] = (sin(ph) * 0.7 + sin(ph * 5.7) * exp(-t * 80.0) * 0.45) * exp(-t * 24.0) * 0.75
	return out

func _gen_boom() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.55)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	var ph := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		lp = lp + 0.26 * (randf_range(-1.0, 1.0) - lp)
		ph += TAU * lerpf(105.0, 32.0, minf(1.0, t / 0.42)) / MIX_RATE
		out[i] = (lp * exp(-t * 7.5) * 1.6 + sin(ph) * exp(-t * 8.0) * 1.0) * 0.68
	return out

func _gen_stamp() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.55)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph1 := 0.0
	var ph2 := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		ph1 += TAU * 1760.0 / MIX_RATE
		ph2 += TAU * 2637.0 / MIX_RATE
		var bell := (sin(ph1) + 0.4 * sin(ph2)) * exp(-t * 7.0) * 0.45
		var thud := sin(TAU * 110.0 * t) * exp(-t * 60.0) * 0.7 if t < 0.08 else 0.0
		out[i] = (bell + thud) * 0.85
	return out

func _gen_fanfare() -> PackedFloat32Array:
	var n := int(MIX_RATE * 1.1)
	var out := PackedFloat32Array()
	out.resize(n)
	var notes := [523.25, 659.25, 783.99, 1046.5, 1318.5, 1567.98]
	var starts := [0.0, 0.09, 0.18, 0.28, 0.40, 0.54]
	for k in notes.size():
		var si := int(starts[k] * MIX_RATE)
		var f: float = notes[k]
		for i in range(si, n):
			var t := float(i - si) / MIX_RATE
			out[i] += (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * exp(-t * 5.0) * 0.2
	return out

func _gen_hiss() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.36)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		lp = lp + 0.45 * (randf_range(-1.0, 1.0) - lp)
		var env := sin(PI * clampf(t / 0.36, 0.0, 1.0))
		out[i] = (lp * 1.6 + randf_range(-0.3, 0.3)) * env * 0.55
	return out

func _gen_warn() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.17)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		ph += TAU * lerpf(2650.0, 2100.0, t / 0.17) / MIX_RATE
		out[i] = (sin(ph) * 0.6 + sin(ph * 1.21) * 0.35) * exp(-t * 14.0) * 0.65
	return out

func _gen_brake() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.22)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		ph += TAU * lerpf(1900.0, 420.0, pow(t / 0.22, 0.6)) / MIX_RATE
		var scrape := sin(ph + sin(ph * 0.31) * 2.0) * exp(-t * 9.0) * 0.5
		var clunk := sin(TAU * 95.0 * t) * exp(-t * 28.0) * 0.7 if t > 0.11 else 0.0
		out[i] = (scrape + clunk) * 0.8
	return out

func _gen_cash() -> PackedFloat32Array:
	var n := int(MIX_RATE * 0.85)
	var out := PackedFloat32Array()
	out.resize(n)
	var freqs := [1318.5, 1568.0, 1975.5, 2637.0, 3136.0]
	for k in freqs.size():
		var st := float(k) * 0.055
		var f: float = freqs[k]
		var si := int(st * MIX_RATE)
		for i in range(si, n):
			var t := float(i - si) / MIX_RATE
			out[i] += (sin(TAU * f * t) * 0.4 + sin(TAU * f * 1.49 * t) * 0.2) * exp(-t * 16.0) * 0.28
	return out
