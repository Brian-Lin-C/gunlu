extends Node

# 程序化音效合成（无外部音频文件依赖）：铜钱、锤击、崩钱、银磬、鼓风、红闪警报、急收、落袋
const MIX_RATE := 22050

const SFX_BUS := "SFX"

var streams: Dictionary = {}
var pools: Dictionary = {}
var _cursor: Dictionary = {}
var muted := false
var frz_loop_p: AudioStreamPlayer = null

var _coin_budget := 3.0
var _last_coin_at := -10.0
var _pitch_streak := 0
var _last_warn_at := -10.0
var _last_hiss_at := -10.0

func _ready() -> void:
	# 独立 SFX 总线 + 软限幅器：整体音量推高 +3dB 的同时兜底防削波破音
	var bus_idx := AudioServer.get_bus_index(SFX_BUS)
	if bus_idx < 0:
		AudioServer.add_bus(AudioServer.bus_count)
		bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_idx, SFX_BUS)
	AudioServer.set_bus_volume_db(bus_idx, 0.0)
	var has_lim := false
	for i in AudioServer.get_bus_effect_count(bus_idx):
		if AudioServer.get_bus_effect(bus_idx, i) is AudioEffectLimiter:
			has_lim = true
	if not has_lim:
		var lim := AudioEffectLimiter.new()
		lim.ceiling_db = -0.5
		lim.threshold_db = -3.0
		lim.soft_clip_db = 2.0
		AudioServer.add_bus_effect(bus_idx, lim)

	streams["coin"] = _make_wav(_gen_coin())
	streams["thud"] = _make_wav(_gen_thud())
	streams["boom"] = _make_wav(_gen_boom())
	streams["stamp"] = _make_wav(_gen_stamp())
	streams["fanfare"] = _make_wav(_gen_fanfare())
	streams["hiss"] = _make_wav(_gen_hiss())
	streams["warn"] = _make_wav(_gen_warn())
	streams["brake"] = _make_wav(_gen_brake())
	streams["cash"] = _make_wav(_gen_cash())
	streams["chime_great"] = _make_wav(_gen_chime_great())
	streams["crack_light"] = _make_wav(_gen_crack_light())
	streams["frz_tick"] = _make_wav(_gen_frz_tick())
	streams["frz_end"] = _make_wav(_gen_frz_end())
	streams["frz_burst"] = _make_wav(_gen_frz_burst())
	streams["frz_loop"] = _make_wav(_gen_frz_loop(), true)
	for t in range(5):
		streams["tier_%d" % t] = _make_wav(_gen_tier_hit(t))
		streams["frz_hit_%d" % t] = _make_wav(_gen_frz_hit(t))
	_build_pool("coin", 18)
	_build_pool("thud", 10)
	_build_pool("boom", 5)
	_build_pool("stamp", 4)
	_build_pool("fanfare", 3)
	_build_pool("hiss", 4)
	_build_pool("warn", 3)
	_build_pool("brake", 4)
	_build_pool("cash", 3)
	_build_pool("chime_great", 4)
	_build_pool("crack_light", 5)
	_build_pool("frz_tick", 10)
	_build_pool("frz_end", 3)
	_build_pool("frz_burst", 3)
	for t in range(5):
		_build_pool("tier_%d" % t, 8)
		_build_pool("frz_hit_%d" % t, 8)

	frz_loop_p = AudioStreamPlayer.new()
	frz_loop_p.stream = streams["frz_loop"]
	frz_loop_p.bus = SFX_BUS
	frz_loop_p.volume_db = -3.0
	frz_loop_p.pitch_scale = 1.0
	add_child(frz_loop_p)

func _build_pool(key: String, count: int) -> void:
	pools[key] = []
	_cursor[key] = 0
	for i in count:
		var p := AudioStreamPlayer.new()
		p.stream = streams[key]
		p.bus = SFX_BUS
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

func play_card_flip() -> void:
	# 牌背翻起的清脆纸牌/金箔摩擦声（短促高音金属泛音）
	if muted:
		return
	_play("coin", randf_range(1.32, 1.48), -12.5)


func play_card_reveal(is_new: bool, slot_i: int = 0) -> void:
	# 揭晓钟声：新符牌给饱满五声音阶上行和鸣，升级符牌给清亮一声磬音
	if muted:
		return
	if is_new:
		var p: float = [1.0, 1.12, 1.25][clampi(slot_i, 0, 2)]
		_play("chime_great", p, -4.0)
		_play("chime_great", p * 1.5, -8.5)
		_play("coin", 1.18 + 0.08 * float(slot_i), -8.0)
	else:
		var p2: float = [1.0, 1.06, 1.12][clampi(slot_i, 0, 2)]
		_play("chime_great", p2 * 1.25, -8.0)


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

# 5 档专属锻造锤击：0 粗铜闷响 / 1 精银清脆 / 2 大金醇厚 / 3 赤玉玺金石铿锵 / 4 帝王玉清越玉磬
# kind: "up" | "great" | "hold" | "down" | "frenzy"
var _last_tier_sfx_ms := 0

func play_tier_strike(tier: int, kind: String = "up") -> void:
	if muted:
		return
	var t := clampi(tier, 0, 4)
	var now_ms := Time.get_ticks_msec()
	# 连点/狂暴防叠音爆节流
	var min_gap := 42 if kind == "frenzy" else 26
	if now_ms - _last_tier_sfx_ms < min_gap:
		return
	_last_tier_sfx_ms = now_ms

	var key := "tier_%d" % t
	match kind:
		"up":
			_play(key, randf_range(0.97, 1.03), -6.5)
		"great":
			_play(key, randf_range(0.90, 0.95), -5.5)
			# 五声音阶递进的宝石和鸣和弦，档位越高越清亮
			var g_pitch: float = float([1.0, 1.12, 1.25, 1.33, 1.5][t])
			_play("chime_great", float(g_pitch), -7.5)
		"hold":
			_play(key, 0.92, -11.0)
		"down":
			_play(key, 0.80, -8.0)
			_play("crack_light", 0.9 + 0.05 * float(t), -8.5)
		"frenzy":
			# 狂暴专属暴烈重锤：底鼓冲击 + 炽热金属泛音（响度较旧版提升十余 dB）+ 金币脆响火花
			_play("frz_hit_%d" % t, randf_range(0.96, 1.10), -1.2)
			_play("coin", randf_range(1.30, 1.48), -8.5)
			if randf() < 0.35:
				_play("chime_great", 1.30 + 0.08 * float(t), -9.5)

func play_frz_burst() -> void:
	# 狂暴开启：震天爆鼓 + 炉火轰燃 + 金属大钟 + 激昂上行号角和弦
	if muted:
		return
	_play("frz_burst", 1.0, -0.5)
	_play("thud", 0.70, -2.5)
	_play("hiss", 0.95, -1.5)

func play_frz_tick(step_idx: int = 0) -> void:
	# 狂暴尾声急促警报：高音哨音随步数逐级抬高，穿透激烈重锤声
	if muted:
		return
	var pitch := clampf(1.0 + float(step_idx) * 0.09, 0.8, 2.2)
	_play("frz_tick", pitch, -1.0)

func play_frz_end() -> void:
	if muted:
		return
	_play("frz_end", 1.0, -1.0)
	_play("stamp", 1.06, -1.5)

func set_frz_loop(active: bool, danger: bool, level_gain: float = 1.0) -> void:
	# 狂暴期间炉火轰鸣 + 战鼓循环底噪：最后 1.5 秒节拍自动加速 22% 制造紧迫感
	if frz_loop_p == null:
		return
	if muted or not active:
		if frz_loop_p.playing:
			frz_loop_p.stop()
		return
	if not frz_loop_p.playing:
		frz_loop_p.play()
	frz_loop_p.pitch_scale = lerpf(1.0, 1.22, clampf(1.0 if danger else 0.0, 0.0, 1.0)) * clampf(level_gain, 0.8, 1.2)
	frz_loop_p.volume_db = (-6.0 if not danger else -3.0) + 3.0

func toggle_mute() -> void:
	muted = not muted
	if muted and frz_loop_p != null and frz_loop_p.playing:
		frz_loop_p.stop()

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
	# 全局整体音量加大 +3dB（由 SFX 总线 AudioEffectLimiter 防削波保护）
	pl.volume_db = minf(vol_db + 3.0, 5.5)
	pl.play()

func _make_wav(samples: PackedFloat32Array, loop_all := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -0.96, 0.96) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MIX_RATE
	w.stereo = false
	w.data = bytes
	if loop_all and samples.size() > 0:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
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

# 物理模态合成：每档给定基频、非谐泛音比、泛音权重、衰减速率、冲击噪声时长与低频托底
func _gen_tier_hit(tier: int) -> PackedFloat32Array:
	var dur := 0.25
	var f0 := 196.0
	var ratios: Array = [1.0, 2.42, 3.86]
	var weights: Array = [0.7, 0.35, 0.18]
	var decays: Array = [28.0, 55.0, 80.0]
	var noise_ms := 8.0
	var noise_amt := 0.32
	var thump_f := 95.0
	var thump_amt := 0.65
	var lp_alpha := 0.45

	match tier:
		0:
			# 粗铜坯：低闷铜皮，泛音衰减快、带砂砾起音
			dur = 0.24; f0 = 196.0
			ratios = [1.0, 2.38, 3.72]; weights = [0.75, 0.28, 0.12]; decays = [30.0, 62.0, 95.0]
			noise_ms = 10.0; noise_amt = 0.40; thump_f = 88.0; thump_amt = 0.85; lp_alpha = 0.30
		1:
			# 精银锭：明亮银条金属泛音（弯曲棒模态约 1 : 2.76 : 5.40），清脆微凉
			dur = 0.29; f0 = 587.33
			ratios = [1.0, 2.76, 5.40, 8.9]; weights = [0.62, 0.34, 0.16, 0.07]; decays = [18.0, 36.0, 70.0, 110.0]
			noise_ms = 5.0; noise_amt = 0.24; thump_f = 130.0; thump_amt = 0.45; lp_alpha = 0.65
		2:
			# 大金坯：金质醇厚圆润（暖 F4 基音、近谐音列不刺耳）+ 后段金铃尾音
			dur = 0.38; f0 = 349.23
			ratios = [1.0, 2.0, 3.0, 4.0]; weights = [0.82, 0.26, 0.15, 0.05]; decays = [10.0, 16.0, 26.0, 42.0]
			noise_ms = 4.0; noise_amt = 0.16; thump_f = 112.0; thump_amt = 0.60; lp_alpha = 0.45
		3:
			# 赤金玺胚：重印冲击托底 + 刚玉/金石铿锵泛音（B4 亮金声），刚劲威严
			dur = 0.40; f0 = 493.88
			ratios = [1.0, 2.35, 4.12, 6.12]; weights = [0.62, 0.38, 0.24, 0.10]; decays = [12.0, 22.0, 40.0, 70.0]
			noise_ms = 10.0; noise_amt = 0.32; thump_f = 138.0; thump_amt = 0.72; lp_alpha = 0.50
		4:
			# 帝王玉胚：玉磬模态 1 : 2.756 : 5.404，温润起音、基音悠长清越绕梁
			dur = 0.72; f0 = 659.25
			ratios = [1.0, 2.756, 5.404]; weights = [0.72, 0.24, 0.10]; decays = [5.6, 14.0, 34.0]
			noise_ms = 6.0; noise_amt = 0.12; thump_f = 105.0; thump_amt = 0.34; lp_alpha = 0.22

	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phases: Array = []
	for r in ratios:
		phases.append(0.0)
	var thump_ph := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var s := 0.0
		for k in ratios.size():
			phases[k] = float(phases[k]) + TAU * f0 * float(ratios[k]) / MIX_RATE
			s += sin(float(phases[k])) * float(weights[k]) * exp(-t * float(decays[k]))
		# 低频锤击托底冲击（指数下滑音高）
		thump_ph += TAU * lerpf(thump_f, thump_f * 0.45, minf(1.0, t / 0.09)) / MIX_RATE
		var thump := sin(thump_ph) * exp(-t * 48.0) * thump_amt
		# 短促起音噪声（低通柔化，玉的噪声极柔）
		var nz := 0.0
		if t < noise_ms / 1000.0:
			lp = lp + lp_alpha * (randf_range(-1.0, 1.0) - lp)
			nz = lp * noise_amt * (1.0 - t / (noise_ms / 1000.0))
		# 软起音包络 1.5ms 防爆音咔哒
		var atk := clampf(t / 0.0015, 0.0, 1.0)
		out[i] = (s + thump + nz) * atk * 0.72

	# 大金坯额外加一声细微金币泛音尾音（稍滞后，保持前段醇厚基音）
	if tier == 2:
		for i in range(int(0.045 * MIX_RATE), n):
			var t2 := float(i) / MIX_RATE - 0.045
			out[i] += sin(TAU * 2489.0 * t2) * exp(-t2 * 42.0) * 0.07
	# 统一响度与防削波：软归一化到目标 RMS、峰值不超过 0.86（零硬切顶失真）
	var sum_sq := 0.0
	var pk := 0.001
	for i in n:
		var v := absf(out[i])
		sum_sq += out[i] * out[i]
		pk = maxf(pk, v)
	var rms := sqrt(sum_sq / maxf(1.0, float(n)))
	var gain := minf(0.86 / pk, 0.12 / maxf(0.001, rms))
	for i in n:
		out[i] = clampf(out[i] * gain, -0.9, 0.9)
	return out

func _gen_chime_great() -> PackedFloat32Array:
	# 大暴击宝石和鸣：纯五度+八度清亮和弦（D5-A5-D6 宫系和声）
	var n := int(MIX_RATE * 0.55)
	var out := PackedFloat32Array()
	out.resize(n)
	var freqs := [587.33, 880.0, 1174.66, 1760.0]
	for i in n:
		var t := float(i) / MIX_RATE
		var atk := clampf(t / 0.004, 0.0, 1.0)
		var s := 0.0
		for k in freqs.size():
			s += sin(TAU * float(freqs[k]) * t) * (0.42 / float(k + 1)) * exp(-t * (8.0 + float(k) * 4.0))
		out[i] = s * atk * 0.85
	return out

func _gen_crack_light() -> PackedFloat32Array:
	# “伤掉级”轻裂声：短促脆裂刮擦，不与爆炉爆炸声混淆
	var n := int(MIX_RATE * 0.16)
	var out := PackedFloat32Array()
	out.resize(n)
	var hp := 0.0
	var prev := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var w := randf_range(-1.0, 1.0)
		hp = 0.72 * (hp + w - prev)
		prev = w
		var env := exp(-t * 32.0) * (1.0 if t < 0.04 else 0.35)
		out[i] = (hp * 0.6 + sin(TAU * 740.0 * t) * 0.22) * env * 0.65
	return out

func _gen_frz_tick() -> PackedFloat32Array:
	# 70ms 尖锐金属警报哨音：2350Hz + 3525Hz 高次泛音 + 频率微上扫 + 起音瞬态，激烈锤击声中依然刺耳清晰
	var n := int(MIX_RATE * 0.072)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph1 := 0.0
	var ph2 := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var f := lerpf(2180.0, 2680.0, minf(1.0, t / 0.04))
		ph1 += TAU * f / MIX_RATE
		ph2 += TAU * (f * 1.5) / MIX_RATE
		var atk := clampf(t / 0.0012, 0.0, 1.0)
		var body := (sin(ph1) * 0.78 + sin(ph2) * 0.42 + sin(ph1 * 2.0) * 0.16) * exp(-t * 42.0)
		var click := (randf_range(-0.4, 0.4) if t < 0.003 else 0.0) * (1.0 - t / 0.003)
		out[i] = (body + click) * atk
	return _normalize_pcm(out, 0.26, 0.93)

func _gen_frz_hit(tier: int) -> PackedFloat32Array:
	# 狂暴专属暴烈锤击：超重低频底鼓冲击（170->46Hz）+ 高亮金属模态泛音簇 + 火焰噼啪高频瞬态
	var t := clampi(tier, 0, 4)
	var f0: float = float([294.0, 740.0, 440.0, 622.0, 880.0][t])
	var dur := 0.26
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph_th := 0.0
	var p1 := 0.0
	var p2 := 0.0
	var p3 := 0.0
	var lp := 0.0
	for i in n:
		var ti := float(i) / MIX_RATE
		ph_th += TAU * lerpf(175.0, 46.0, pow(minf(1.0, ti / 0.085), 0.65)) / MIX_RATE
		var thump := (sin(ph_th) + 0.35 * sin(ph_th * 2.0)) * exp(-ti * 26.0) * 1.05
		p1 += TAU * f0 / MIX_RATE
		p2 += TAU * (f0 * 2.76) / MIX_RATE
		p3 += TAU * (f0 * 5.40) / MIX_RATE
		var metal := sin(p1) * exp(-ti * 22.0) * 0.50 + sin(p2) * exp(-ti * 48.0) * 0.34 + sin(p3) * exp(-ti * 80.0) * 0.20
		# 高频噼啪瞬态（高通差分白噪 + 低通燃烧感）
		lp = lp + 0.5 * (randf_range(-1.0, 1.0) - lp)
		var crackle := (randf_range(-1.0, 1.0) - lp) * exp(-ti * 95.0) * 0.55
		var atk := clampf(ti / 0.001, 0.0, 1.0)
		# 轻微 tanh 软饱和增加锤击的「狠劲」与厚度
		var raw := (thump + metal + crackle) * atk
		out[i] = tanh(raw * 1.35)
	return _normalize_pcm(out, 0.24, 0.92)

func _gen_frz_burst() -> PackedFloat32Array:
	# 狂暴开启 0.95 秒：爆鼓冲击 + 炉火轰燃 + 大钟轰鸣 + 上行号角大和弦（D3-A3-D4-F#4-A4-D5）
	var n := int(MIX_RATE * 0.96)
	var out := PackedFloat32Array()
	out.resize(n)
	var chord_notes := [146.83, 220.0, 293.66, 369.99, 440.0, 587.33]
	var chord_starts := [0.06, 0.13, 0.20, 0.27, 0.34, 0.42]
	var lp := 0.0
	var lp2 := 0.0
	var bell_ph := 0.0
	var bell2_ph := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		# 1) 初始低频爆鼓冲击（110->34Hz）
		var kick := 0.0
		if t < 0.40:
			var kf := lerpf(115.0, 34.0, minf(1.0, t / 0.22))
			kick = sin(TAU * kf * t) * exp(-t * 10.0) * 0.95
		# 2) 火焰轰燃噪声（带通感：两级一阶低通之差，前 0.35 秒喷射后缓慢余烬）
		var w := randf_range(-1.0, 1.0)
		lp += 0.18 * (w - lp)
		lp2 += 0.035 * (lp - lp2)
		var fire_env := (0.65 * exp(-t * 3.2) + 0.35 * sin(PI * clampf(t / 0.96, 0.0, 1.0)))
		var fire := (lp - lp2 * 0.6) * 2.6 * fire_env * 0.55
		# 3) 金属巨钟轰鸣（E2 82.4Hz + E3 164.8Hz 非谐泛音）
		bell_ph += TAU * 164.81 / MIX_RATE
		bell2_ph += TAU * (164.81 * 2.76) / MIX_RATE
		var bell := (sin(bell_ph) * 0.5 + sin(bell2_ph) * 0.28 + sin(bell_ph * 2.0) * 0.2) * exp(-t * 3.8) * 0.38
		# 4) 激昂上行号角和弦（铜管感锯齿泛音叠合）
		var brass := 0.0
		for k in chord_notes.size():
			var st := float(chord_starts[k])
			if t >= st:
				var tt := t - st
				var f := float(chord_notes[k])
				var env := clampf(tt / 0.018, 0.0, 1.0) * exp(-tt * 4.5)
				brass += (sin(TAU * f * tt) * 0.62 + sin(TAU * f * 2.0 * tt) * 0.26 + sin(TAU * f * 3.0 * tt) * 0.12) * env * 0.24
		out[i] = tanh((kick + fire + bell + brass) * 1.25)
	return _normalize_pcm(out, 0.27, 0.93)

func _gen_frz_loop() -> PackedFloat32Array:
	# 1.2 秒无缝循环（160 BPM：每拍 0.375 秒，共 3.2 拍；取 0.75 秒整两拍 x 2 不整齐，改用 1.5 秒整四拍 160BPM 完美对齐！）
	# 这里直接重算长度：1.5 秒 = 4 拍（0.375s/拍 = 160 BPM），整数拍循环严丝合缝
	var dur := 1.5
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		# 持续炉火低鸣（低通棕噪）
		lp = lp + 0.08 * (randf_range(-1.0, 1.0) - lp)
		var s := lp * 1.15
		# 四拍战鼓心跳（每 0.375s 一记重鼓 64Hz，按拍内偏移精确计算相位保证循环无缝）
		var beat_pos := fmod(t, 0.375)
		var ph_beat := TAU * (96.0 * beat_pos - 38.0 * beat_pos * beat_pos / 0.12)
		s += sin(ph_beat) * exp(-beat_pos * 18.0) * 0.72
		# 半拍碎火镲（每 0.1875s 一记短促高通噪声）
		var half_pos := fmod(t, 0.1875)
		if half_pos < 0.035:
			s += randf_range(-1.0, 1.0) * exp(-half_pos * 110.0) * 0.13
		# 首尾 25ms 等功率交叉淡化，保证循环无咔哒
		var fade := 1.0
		if t < 0.025:
			fade = t / 0.025
		elif t > dur - 0.025:
			fade = (dur - t) / 0.025
		out[i] = s * clampf(fade, 0.0, 1.0)
	# 将末尾 25ms 与开头混合平滑衔接
	var tail_n := int(0.025 * MIX_RATE)
	for k in tail_n:
		var w := float(k) / float(tail_n)
		out[n - tail_n + k] = out[n - tail_n + k] * (1.0 - w) + out[k] * w
	return _normalize_pcm(out, 0.20, 0.90)

func _normalize_pcm(samples: PackedFloat32Array, target_rms: float, peak_cap: float) -> PackedFloat32Array:
	var sum_sq := 0.0
	var pk := 0.0001
	for i in samples.size():
		sum_sq += samples[i] * samples[i]
		pk = maxf(pk, absf(samples[i]))
	var rms := sqrt(sum_sq / maxf(1.0, float(samples.size())))
	var g := minf(peak_cap / pk, target_rms / maxf(0.001, rms))
	for i in samples.size():
		samples[i] = clampf(samples[i] * g, -peak_cap, peak_cap)
	return samples

func _gen_frz_end() -> PackedFloat32Array:
	# 320ms 狂暴结束提示：B5 -> D5 下行动机双音（一听就是“时间到”而非碎裂爆炸）
	var n := int(MIX_RATE * 0.34)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / MIX_RATE
		var s := 0.0
		if t < 0.13:
			var a1 := clampf(t / 0.004, 0.0, 1.0)
			s += (sin(TAU * 987.77 * t) + 0.35 * sin(TAU * 1975.5 * t)) * exp(-t * 12.0) * 0.5 * a1
		else:
			var t2 := t - 0.13
			var a2 := clampf(t2 / 0.004, 0.0, 1.0)
			s += (sin(TAU * 587.33 * t2) + 0.32 * sin(TAU * 1174.66 * t2)) * exp(-t2 * 9.0) * 0.62 * a2
		out[i] = clampf(s * 0.85, -0.88, 0.88)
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
