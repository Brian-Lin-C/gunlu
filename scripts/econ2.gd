extends RefCounted

# 《滚炉 V0.2》纯数据赌博内核 —— 规则极简、阶段式解锁、无外部税簿
# 玩家只需理解一句话：砸锤能让胚子更值钱，也可能砸碎；收手落袋才真正归你。
# 进阶随里程碑逐步点亮：调注额(收手1次) → 狂暴(达+5级) → 赌具箱(收手3次) → 珍宝阁(累计收入3000) → 自动锤(买下金算盘)

const STAKE_STEPS: Array = [50, 100, 250, 500, 1000, 2500, 5000, 15000]
const MIN_STAKE := 50
const SWING_TIME := 0.13
const SWING_TIME_FRENZY := 0.065
const BREAK_SALVAGE_BASE := 0.20
const RELIC_POOL := ["lucky", "guard", "great", "salvage", "frenzy", "hold"]

const RELIC_INFO := {
	"lucky": {"name": "金手指", "desc": "碎率 -4%，转为升价率", "icon": "star_badge"},
	"guard": {"name": "软垫铁砧", "desc": "每炉免碎 1 次，只掉 1 级", "icon": "shield"},
	"great": {"name": "鸿运高照", "desc": "大暴击概率 +4%", "icon": "clover"},
	"salvage": {"name": "碎铜回炉", "desc": "爆裂多捡回 12% 碎钱", "icon": "coin"},
	"frenzy": {"name": "长明旺火", "desc": "狂暴时间 +1.2 秒", "icon": "flame"},
	"hold":  {"name": "稳中求进", "desc": "「维持」也涨 8%", "icon": "copper"},
}

const TREASURES := [
	{"name": "金算盘", "price": 1200, "perk": "收手额外多给 8% 赏钱", "art": "res://art/treasure_1.png"},
	{"name": "金貔貅", "price": 6000, "perk": "碎裂回收从 20% 提高到 40%", "art": "res://art/treasure_2.png"},
	{"name": "珊瑚树", "price": 24000, "perk": "大暴击概率 +5%，自动收手更划算", "art": "res://art/treasure_3.png"},
	{"name": "传国金玺", "price": 68000, "perk": "买下金玺即盘下金铺 · 通关", "art": "res://art/treasure_4.png"},
]

var rng := RandomNumberGenerator.new()

var bank := 1200
var stake_idx := 1  # 对应 100
var on_table := false
var stake := 0
var level := 0
var value := 0

var swing_t := 0.0
var swing_total := SWING_TIME
var pending_outcome := ""

var charge := 0
var frenzy_t := 0.0
var restart_cd := 0.0

# 解锁与进度
var cashout_count := 0
var lifetime_earned := 0
var max_level_reached := 0
var best_level := 0
var stake_unlocked := false
var frenzy_unlocked := false
var tickets_unlocked := false
var treasure_unlocked := false
var relic_tickets := 0
var offer_open := false
var offer_choices: Array = []

var relics: Dictionary = {}
var guard_used := false
var owned_treasures: Array = [false, false, false, false]
var treasures_bought := 0
var game_won := false

# 自动锻打（买下金算盘解锁）
var auto_unlocked := false
var auto_on := false
var auto_target := 6
var auto_cd := 0.0
const AUTO_INTERVAL := 0.46

# 统计与测试钩子
var strikes := 0
var breaks := 0
var guard_saves := 0
var best_value := 0
var bailouts := 0
var events: Array = []
var force_queue: Array = []

# 等级基础概率表：[break, down, hold, up, great]
const LEVEL_PROBS := [
	[0.0, 5.0, 22.0, 61.0, 12.0],
	[0.0, 6.0, 21.0, 61.0, 12.0],
	[2.0, 7.0, 20.0, 59.0, 12.0],
	[4.0, 8.0, 18.0, 58.0, 12.0],
	[6.0, 9.0, 17.0, 56.0, 12.0],
	[8.0, 10.0, 16.0, 54.0, 12.0],
	[10.0, 10.0, 15.0, 53.0, 12.0],
	[13.0, 10.0, 14.0, 51.0, 12.0],
	[16.0, 10.0, 13.0, 49.0, 12.0],
	[19.0, 10.0, 12.0, 47.0, 12.0],
	[23.0, 10.0, 11.0, 44.0, 12.0],
	[26.0, 10.0, 10.0, 42.0, 12.0],
	[29.0, 10.0, 10.0, 39.0, 12.0],
	[32.0, 10.0, 9.0, 37.0, 12.0],
	[35.0, 10.0, 9.0, 34.0, 12.0],
	[38.0, 10.0, 8.0, 32.0, 12.0],
	[41.0, 10.0, 8.0, 29.0, 12.0],
	[44.0, 10.0, 7.0, 27.0, 12.0],
	[47.0, 10.0, 7.0, 24.0, 12.0],
]

func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	start_pot()

func relic(n: String) -> int:
	return int(relics.get(n, 0))

func in_frenzy() -> bool:
	return frenzy_t > 0.0

func tier_index(lv: int = -1) -> int:
	var l: int = level if lv < 0 else lv
	if l <= 1:
		return 0
	if l <= 4:
		return 1
	if l <= 9:
		return 2
	if l <= 14:
		return 3
	return 4

func tier_name() -> String:
	return String(["粗铜坯", "精银锭", "大金元宝", "红宝玉玺", "翡翠神印"][tier_index()])

func stake_amount() -> int:
	return int(STAKE_STEPS[clampi(stake_idx, 0, STAKE_STEPS.size() - 1)])

func profit() -> int:
	if not on_table:
		return 0
	return maxi(0, value - stake)

func can_strike() -> bool:
	return on_table and swing_t <= 0.0 and not offer_open and restart_cd <= 0.0

func can_cash_out() -> bool:
	return on_table and swing_t <= 0.0 and not offer_open

func salvage_ratio() -> float:
	var r := BREAK_SALVAGE_BASE + float(relic("salvage")) * 0.12
	if bool(owned_treasures[1]):
		r += 0.20
	return minf(0.85, r)

func frenzy_duration() -> float:
	return 3.6 + float(relic("frenzy")) * 1.2

# 归一化后的概率字典
func weights() -> Dictionary:
	if in_frenzy():
		return {"break": 0.0, "down": 0.0, "hold": 0.0, "up": 75.0, "great": 25.0}
	var w: Array = LEVEL_PROBS[mini(level, LEVEL_PROBS.size() - 1)].duplicate()
	var br: float = float(w[0])
	var dn: float = float(w[1])
	var ho: float = float(w[2])
	var up: float = float(w[3])
	var gr: float = float(w[4])
	if level >= LEVEL_PROBS.size():
		br = minf(52.0, 47.0 + (level - LEVEL_PROBS.size()) * 0.6)
	if relic("lucky") > 0:
		var cut := minf(br, 4.0 * relic("lucky"))
		br -= cut
		up += cut
	if relic("great") > 0:
		gr += 4.0 * relic("great")
	if bool(owned_treasures[2]):
		gr += 5.0
	var d := {"break": br, "down": dn, "hold": ho, "up": up, "great": gr}
	return _norm100(d)

func _norm100(d: Dictionary) -> Dictionary:
	var s := 0.0
	for k in d:
		s += maxf(0.0, float(d[k]))
	var out := {}
	for k in d:
		out[k] = maxf(0.0, float(d[k])) * 100.0 / maxf(0.0001, s)
	return out

func prob_percents() -> Array:
	# 按 break, down, hold, up, great 顺序输出整数且总和恰为 100
	var w := weights()
	var order := ["break", "down", "hold", "up", "great"]
	var ints := []
	var rem_list := []
	var tot := 0
	for k in order:
		var v := float(w[k])
		var f := int(floor(v))
		ints.append(f)
		rem_list.append({"i": ints.size() - 1, "r": v - f})
		tot += f
	rem_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["r"]) > float(b["r"]))
	var idx := 0
	while tot < 100 and idx < rem_list.size():
		ints[int(rem_list[idx]["i"])] += 1
		tot += 1
		idx += 1
	return ints

# 模拟预览下一锤“期望值”用于按钮上写“最高能到多少”：大暴击(+2级)价值
func preview_great_value() -> int:
	if not on_table:
		return stake
	return roundi(float(value) * great_step())

func preview_up_value() -> int:
	if not on_table:
		return stake
	return roundi(float(value) * up_step())

func up_step() -> float:
	# 随等级略递减（1.62 降到高阶 1.42），既有爆炸感又方便计算概率曲线
	return maxf(1.42, 1.62 - float(level) * 0.008)

func great_step() -> float:
	return up_step() * up_step() * 1.06

func _bailout_if_broke() -> void:
	if bank < MIN_STAKE:
		bank += 500
		bailouts += 1
		events.append({"type": "bailout", "amount": 500})

func start_pot() -> bool:
	if on_table or offer_open:
		return false
	_bailout_if_broke()
	var s: int = mini(stake_amount(), bank)
	bank -= s
	stake = s
	level = 0
	value = s
	guard_used = false
	swing_t = 0.0
	pending_outcome = ""
	on_table = true
	if not in_frenzy():
		charge = 0
	events.append({"type": "new_pot", "stake": s})
	return true

func adjust_stake(dir: int) -> void:
	if not stake_unlocked:
		return
	stake_idx = clampi(stake_idx + dir, 0, STAKE_STEPS.size() - 1)
	events.append({"type": "stake_changed", "stake": stake_amount()})

func request_strike() -> bool:
	if not can_strike():
		return false
	pending_outcome = _roll()
	swing_total = SWING_TIME_FRENZY if in_frenzy() else SWING_TIME
	swing_t = swing_total
	events.append({"type": "swing", "frenzy": in_frenzy(), "duration": swing_t})
	return true

func _roll() -> String:
	if not force_queue.is_empty():
		return String(force_queue.pop_front())
	var w := weights()
	var r := rng.randf() * 100.0
	var acc := 0.0
	for k in ["break", "down", "hold", "up", "great"]:
		acc += float(w[k])
		if r <= acc:
			return k
	return "up"

func cash_out(auto := false) -> bool:
	if not can_cash_out():
		return false
	var v := value
	var bonus := 0
	if bool(owned_treasures[0]):
		bonus += roundi(float(v) * 0.08)
	var total_pay := v + bonus
	bank += total_pay
	lifetime_earned += total_pay
	cashout_count += 1
	best_value = maxi(best_value, v)
	on_table = false
	charge = 0
	stake = 0
	value = 0
	level = 0
	swing_t = 0.0
	events.append({"type": "cash_out", "amount": total_pay, "value": v, "bonus": bonus, "bank": bank, "auto": auto})
	# 收手送券（解锁赌具箱后每 3 次收手一张）
	if tickets_unlocked and cashout_count % 3 == 0:
		relic_tickets += 1
		events.append({"type": "ticket", "count": relic_tickets})
	_check_unlocks()
	# 开下一炉：若有未解锁弹窗则不开（珍宝阁购买不阻塞）
	if not on_table and not offer_open:
		start_pot()
	return true

func open_relic_shop() -> bool:
	if offer_open or relic_tickets <= 0:
		return false
	relic_tickets -= 1
	offer_open = true
	offer_choices = _pick_relic_choices(3)
	events.append({"type": "offer_open", "choices": offer_choices.duplicate()})
	return true

func close_relic_shop(skip := false) -> void:
	if not offer_open:
		return
	offer_open = false
	offer_choices.clear()
	if skip:
		relic_tickets += 1  # 取消选牌退回券
		events.append({"type": "offer_cancel"})
	if not on_table:
		start_pot()

func choose_relic(idx: int) -> bool:
	if not offer_open or idx < 0 or idx >= offer_choices.size():
		return false
	var id := String(offer_choices[idx])
	relics[id] = relic(id) + 1
	offer_open = false
	offer_choices.clear()
	events.append({"type": "relic_added", "id": id, "name": RELIC_INFO[id]["name"]})
	if not on_table:
		start_pot()
	return true

func _pick_relic_choices(n: int) -> Array:
	var pool: Array = RELIC_POOL.duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = pool[i]; pool[i] = pool[j]; pool[j] = t
	return pool.slice(0, mini(n, pool.size()))

func buy_treasure(idx: int) -> bool:
	if idx < 0 or idx >= TREASURES.size() or bool(owned_treasures[idx]):
		return false
	var price := int(TREASURES[idx]["price"])
	if bank < price:
		return false
	bank -= price
	owned_treasures[idx] = true
	treasures_bought += 1
	events.append({"type": "treasure_bought", "idx": idx, "name": TREASURES[idx]["name"]})
	if idx == 0 and not auto_unlocked:
		auto_unlocked = true
		events.append({"type": "unlock", "key": "auto", "text": "金算盘附赠【自动锻打】！点右侧开关，让小锤自动帮你干活！"})
	_check_unlocks()
	if treasures_bought >= TREASURES.size() and not game_won:
		game_won = true
		events.append({"type": "game_won"})
	return true

func toggle_auto() -> void:
	if not auto_unlocked:
		return
	auto_on = not auto_on
	auto_cd = 0.2

func cycle_auto_target() -> void:
	var opts := [3, 5, 8, 12]
	for i in opts.size():
		if int(opts[i]) == auto_target:
			auto_target = int(opts[(i + 1) % opts.size()])
			return
	auto_target = 6

func tick(dt: float) -> void:
	restart_cd = maxf(0.0, restart_cd - dt)
	if not on_table and not offer_open and restart_cd <= 0.0 and not (auto_on and auto_unlocked):
		# 爆裂或空台后自动补一炉新胚，不让玩家停下来找“开炉”按钮
		start_pot()
	if swing_t > 0.0:
		swing_t = maxf(0.0, swing_t - dt)
		if swing_t <= 0.0:
			var outc := pending_outcome
			pending_outcome = ""
			_resolve(outc)

	if frenzy_t > 0.0:
		frenzy_t = maxf(0.0, frenzy_t - dt)
		if frenzy_t <= 0.0:
			frenzy_t = 0.0
			events.append({"type": "frenzy_end"})

	if auto_on and auto_unlocked and not offer_open:
		auto_cd = maxf(0.0, auto_cd - dt)
		if auto_cd <= 0.0:
			if on_table:
				if swing_t <= 0.0:
					if level >= auto_target and can_cash_out():
						cash_out(true)
						auto_cd = 0.28
					else:
						request_strike()
						auto_cd = AUTO_INTERVAL * (0.55 if in_frenzy() else 1.0)
			elif restart_cd <= 0.0:
				start_pot()
				auto_cd = 0.2

func _resolve(outc: String) -> void:
	strikes += 1
	if in_frenzy() and (outc == "break" or outc == "down" or outc == "hold"):
		outc = "great" if outc == "break" else "up"

	# 软垫铁砧每炉抵挡一次碎裂
	if outc == "break" and relic("guard") > 0 and not guard_used and not in_frenzy():
		guard_used = true
		guard_saves += 1
		outc = "down"
		events.append({"type": "guard_save"})

	match outc:
		"up":
			level += 1
			value = roundi(float(value) * up_step())
			events.append({"type": "result", "outcome": "up", "level": level, "value": value, "delta": value - stake})
		"great":
			level += 2
			value = roundi(float(value) * great_step())
			events.append({"type": "result", "outcome": "great", "level": level, "value": value, "delta": value - stake})
		"hold":
			if relic("hold") > 0 and not in_frenzy():
				var old_v := value
				value = roundi(float(value) * 1.08)
				events.append({"type": "result", "outcome": "hold_up", "level": level, "value": value, "delta": value - old_v})
			else:
				events.append({"type": "result", "outcome": "hold", "level": level, "value": value})
		"down":
			level = maxi(0, level - 1)
			value = maxi(roundi(float(stake) * 0.5), roundi(float(value) * 0.72))
			events.append({"type": "result", "outcome": "down", "level": level, "value": value, "delta": value - stake})
		"break":
			_handle_break()
			return

	max_level_reached = maxi(max_level_reached, level)
	_check_level_bounty()
	_check_unlocks()

	if in_frenzy():
		pass  # 狂暴期间不积累格数
	elif outc != "break" and frenzy_unlocked:
		charge += 1
		if charge >= 10:
			charge = 0
			frenzy_t = frenzy_duration()
			events.append({"type": "frenzy_start", "duration": frenzy_t})

func _handle_break() -> void:
	var lost_value := value
	var back := roundi(float(value) * salvage_ratio())
	bank += back
	on_table = false
	stake = 0
	level = 0
	value = 0
	charge = 0
	swing_t = 0.0
	restart_cd = 0.75
	breaks += 1
	events.append({"type": "break", "lost": lost_value, "back": back})

func _check_level_bounty() -> void:
	if level <= best_level:
		return
	best_level = level
	# 每破一次生涯等级新纪录发一笔即时悬赏进钱袋（不进 lifetime_earned）
	var bounty := maxi(15, roundi(float(stake) * (0.22 * level + (1.0 * level if level % 5 == 0 else 0.0))))
	bank += bounty
	events.append({"type": "bounty", "level": level, "amount": bounty})

func _check_unlocks() -> void:
	if not stake_unlocked and cashout_count >= 1:
		stake_unlocked = true
		events.append({"type": "unlock", "key": "stake", "text": "解锁【调注额】！钱够的话加大利注滚更快，求稳就切小注。"})
	if not frenzy_unlocked and max_level_reached >= 5:
		frenzy_unlocked = true
		charge = maxi(charge, 4)
		events.append({"type": "unlock", "key": "frenzy", "text": "解锁【狂暴槽】！同一炉砸满 10 格，立即开启免碎狂暴！"})
	if not tickets_unlocked and cashout_count >= 3:
		tickets_unlocked = true
		relic_tickets += 1
		events.append({"type": "unlock", "key": "tickets", "text": "解锁左侧【赌具箱】！金光箱子里有 1 次三选一机会，随时点开！"})
	if not treasure_unlocked and lifetime_earned >= 3000:
		treasure_unlocked = true
		events.append({"type": "unlock", "key": "treasure", "text": "右侧【珍宝阁】开张了！买下四件镇店之宝即可盘下金铺！"})

# 给底部/顶部新人引导气泡的一句话文案（空串表示不显示引导，仅显示临时通知）
func guide_line() -> String:
	if cashout_count == 0:
		if not on_table:
			return "炉子喘口气，新铜坯马上上桌……"
		if max_level_reached <= 1 and value <= stake + 10:
			return "点橙色【再锻一次】或按空格，把铜坯砸得更值钱！"
		return "涨啦！现在点绿色【收手拿钱】把钱揣进兜里——落袋才归你。"
	return ""

func drain_events() -> Array:
	var out := events.duplicate()
	events.clear()
	return out
