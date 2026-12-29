extends RefCounted

# 《滚炉 V0.3》胚料分档 × 五档概率 × 锤势博弈内核（配套蒙特卡洛模拟标定）
# 结构防指数爆炸：每炉胚价固定（按胚料档），收手不按钱袋比例自动加注；玩家靠主动解锁更高档胚料上台阶
# 单炉博弈：五档结果（碎/伤/稳/升/暴）+ 锤势切换（搏锤/稳锤）+ 保底回收 + 每炉最多一次狂暴

const STAKE_STEPS: Array = [25, 50, 100]  # 兼容旧引用，不用于胚价
const MIN_STAKE := 25

const TIER_COST := [50, 300, 1500, 7500, 36000]
const TIER_NAMES := ["粗铜坯", "精银锭", "大金坯", "赤金玺胚", "帝王玉胚"]
const TIER_UNLOCK_FEE := [0, 2000, 18000, 135000, 850000]

const TREASURES := [
	{"name": "金算盘", "price": 10000, "perk": "收手额外 +8% 赏钱，附赠自动锻打", "art": "res://art/treasure_1.png"},
	{"name": "金貔貅", "price": 80000, "perk": "碎裂铜渣回收比例 +12%", "art": "res://art/treasure_2.png"},
	{"name": "珊瑚树", "price": 600000, "perk": "大暴击概率 +5%", "art": "res://art/treasure_3.png"},
	{"name": "传国金玺", "price": 5500000, "perk": "买下即盘下金铺 · 通关", "art": "res://art/treasure_4.png"},
]

const SWING_TIME := 0.30
const SWING_TIME_FRENZY := 0.13
const RESTART_TIME := 0.60
const MAX_LEVEL := 24
const MAX_VALUE := 50000000.0  # 单炉封顶 5,000 万文，物理杜绝溢出
const BAILOUT_AMOUNT := 300
const FRENZY_NEED := 12  # 狂暴需 12 格充能
const MAX_RELIC_LV := 3  # 每种符牌最多 3 级，杜绝无限叠乘免疫碎裂

const DEF_M := [
	1.00, 1.20, 1.48, 1.85, 2.32, 2.95, 3.78, 4.88, 6.35, 8.30,
	10.9, 14.4, 19.0, 25.2, 33.4, 44.5, 59.2, 79.0, 105.0, 140.0,
	187.0, 250.0, 334.0, 446.0, 595.0,
]

# [碎, 伤, 稳, 升, 暴] 覆盖 0..24 级全表（防磨结构：伤率防无限重试，净推进适中）
const DEF_PROBS := [
	[0.0,  6.0, 20.0, 63.0, 11.0],
	[2.5, 12.0, 19.0, 56.0, 10.5],
	[6.5, 18.0, 18.0, 48.0,  9.5],
	[10.5,20.0, 17.0, 43.0,  9.5],
	[15.0,21.0, 16.0, 39.0,  9.0],
	[20.0,21.0, 15.0, 35.5,  8.5],
	[25.5,20.5, 14.0, 33.0,  7.0],
	[31.0,19.5, 13.5, 30.5,  5.5],
	[36.0,18.5, 13.0, 28.0,  4.5],
	[41.0,17.0, 12.5, 26.0,  3.5],
	[45.5,15.5, 12.0, 24.5,  2.5],
	[50.0,14.0, 11.0, 23.0,  2.0],
	[54.0,12.5, 10.5, 21.5,  1.5],
	[57.0,11.0, 10.0, 20.5,  1.5],
	[60.0, 9.5,  9.5, 19.5,  1.5],
	[62.5, 8.5,  9.0, 18.5,  1.5],
	[65.0, 7.5,  8.5, 17.5,  1.5],
	[67.0, 6.5,  8.0, 17.0,  1.5],
	[69.0, 6.0,  7.5, 16.5,  1.0],
	[71.0, 5.0,  7.0, 16.0,  1.0],
	[73.0, 4.0,  6.5, 15.5,  1.0],
	[75.0, 3.0,  6.0, 15.0,  1.0],
	[76.5, 2.5,  5.5, 14.5,  1.0],
	[78.0, 2.0,  5.0, 14.0,  1.0],
	[79.0, 2.0,  4.5, 13.5,  1.0],
]

const RELIC_POOL := ["lucky", "guard", "great", "simmer", "salvage", "rage", "frenzy", "interest"]
const RELIC_INFO := {
	"lucky": {"name": "金手指", "desc": "碎裂率 -3%，转为升率", "icon": "star_badge"},
	"guard": {"name": "软垫铁砧", "desc": "2.5% 的碎裂被垫成维持", "icon": "shield"},
	"great": {"name": "四叶草", "desc": "大暴击概率 +3.5%", "icon": "clover"},
	"simmer": {"name": "文火慢炖", "desc": "维持时估值微涨 4%，充能+1", "icon": "copper"},
	"salvage": {"name": "碎铜回炉", "desc": "爆炉铜渣多回收 5% 胚价", "icon": "coin"},
	"rage": {"name": "愈挫愈勇", "desc": "碎后下炉更多锤碎率减半", "icon": "flame"},
	"frenzy": {"name": "长明引线", "desc": "狂暴免碎时间 +0.6 秒", "icon": "flame"},
	"interest": {"name": "复利金盆", "desc": "收手时给钱袋 1.2% 利息", "icon": "coin"},
}

var m_table: Array = []
var probs_table: Array = []
var cfg_r_break := 0.15      # 碎裂按胚价固定回收铜渣比例（绝不含浮盈）
var cfg_frz_dur := 2.2
var cfg_frz_up := 0.065      # 狂暴每普通锤加算估值比例（不滚雪球）
var cfg_frz_gr := 0.14       # 狂暴每暴锤加算估值比例
var cfg_fatigue := 1.0       # 本炉每锤叠加的疲劳碎率（百分点）
var cfg_fatigue_cap := 28.0  # 疲劳最多叠加 28 个百分点
var cfg_tier_quality := 1.0  # 每高一档胚料：基础碎率 -1% 转为升率（好料耐打）

var tier_cost_arr: Array = []
var tier_fee_arr: Array = []
var treasure_price_arr: Array = []

var rng := RandomNumberGenerator.new()

var bank := 500
var next_tier := 0
var sel_tier := 0
var tier_unlocked: Array = [true, false, false, false, false]

var on_table := false
var stake := 0
var level := 0
var extra_mult := 1.0
var value := 0

var stance := 0  # 0 搏锤 1 稳锤
var strikes_in_pot := 0  # 本炉已结算的非狂暴锤数（驱动连锤疲劳）
var swing_t := 0.0
var swing_total := SWING_TIME
var pending_outcome := ""

var charge := 0
var frenzy_t := 0.0
var frenzy_used := false
var restart_cd := 0.0

var rage_hits := 0
var rage_pending := 0

var relics: Dictionary = {}
var tickets := 0
var ticket_alias: Array = []

var cashout_count := 0
var lifetime_earned := 0
var max_level_reached := 0
var best_level := 0
var best_value := 0

var stake_unlocked := false  # 胚料选择栏在第 2 次收手后解锁显示
var stance_unlocked := false  # 锤势胶囊在第 1 次收手后解锁显示
var frenzy_unlocked := false
var tickets_unlocked := false
var treasure_unlocked := false
var relic_tickets := 0
var offer_open := false
var offer_choices: Array = []

var owned_treasures: Array = [false, false, false, false]
var treasures_bought := 0
var game_won := false

var auto_unlocked := false
var auto_on := false
var auto_target := 6
var auto_cd := 0.0
const AUTO_INTERVAL := 0.62  # 自动比手动慢，保证手动有参与价值

var strikes := 0
var breaks := 0
var guard_saves := 0
var frenzy_count := 0
var bailouts := 0
var events: Array = []
var force_queue: Array = []

func _init(seed_value: int = 0, overrides: Dictionary = {}) -> void:
	m_table = DEF_M.duplicate()
	probs_table = DEF_PROBS.duplicate()
	if overrides.has("M"):
		m_table = overrides["M"].duplicate()
	if overrides.has("probs"):
		probs_table = overrides["probs"].duplicate()
	cfg_r_break = float(overrides.get("r_break", cfg_r_break))
	cfg_frz_dur = float(overrides.get("frz_dur", cfg_frz_dur))
	cfg_frz_up = float(overrides.get("frz_up", cfg_frz_up))
	cfg_frz_gr = float(overrides.get("frz_gr", cfg_frz_gr))
	cfg_fatigue = float(overrides.get("fatigue", cfg_fatigue))
	cfg_fatigue_cap = float(overrides.get("fatigue_cap", cfg_fatigue_cap))
	cfg_tier_quality = float(overrides.get("tier_quality", cfg_tier_quality))

	tier_cost_arr = overrides.get("tier_cost", TIER_COST).duplicate()
	tier_fee_arr = overrides.get("tier_fee", TIER_UNLOCK_FEE).duplicate()
	if overrides.has("treasure_price"):
		treasure_price_arr = overrides["treasure_price"].duplicate()
	else:
		for tr in TREASURES:
			treasure_price_arr.append(int(tr["price"]))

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
	# 桌面上胚子的美术造型由胚料档决定（买下金坯它就是金元宝，不会中途变形）
	if lv == -2:
		return sel_tier
	return sel_tier

func tier_name() -> String:
	return String(TIER_NAMES[clampi(sel_tier, 0, TIER_NAMES.size() - 1)])

func cost_of(t: int) -> int:
	return int(tier_cost_arr[clampi(t, 0, tier_cost_arr.size() - 1)])

func fee_of(t: int) -> int:
	return int(tier_fee_arr[clampi(t, 0, tier_fee_arr.size() - 1)])

func price_of_treasure(i: int) -> int:
	return int(treasure_price_arr[clampi(i, 0, treasure_price_arr.size() - 1)])

func fatigue_pct() -> float:
	if in_frenzy():
		return 0.0
	return minf(cfg_fatigue_cap, cfg_fatigue * float(strikes_in_pot))

func stake_amount() -> int:
	return cost_of(next_tier)

func break_ratio() -> float:
	return minf(0.60, cfg_r_break + 0.05 * float(relic("salvage")) + (0.12 if bool(owned_treasures[1]) else 0.0))

func salvage_ratio() -> float:
	return break_ratio()

func frenzy_duration() -> float:
	return cfg_frz_dur + 0.6 * float(relic("frenzy"))

func floor_value() -> int:
	if not on_table:
		return 0
	return maxi(1, roundi(float(stake) * break_ratio()))

func profit() -> int:
	if not on_table:
		return 0
	return maxi(0, value - stake)

func can_strike() -> bool:
	return on_table and level < m_table.size() - 1 and swing_t <= 0.0 and not offer_open and restart_cd <= 0.0

func can_cash_out() -> bool:
	return on_table and swing_t <= 0.0 and not offer_open

func _level_mult(lv: int) -> float:
	return float(m_table[clampi(lv, 0, m_table.size() - 1)])

func _sync_value() -> void:
	value = clampi(roundi(float(stake) * _level_mult(level) * extra_mult), 1, int(MAX_VALUE))

func weights_dict() -> Dictionary:
	if in_frenzy():
		var gs := 22.0 + 8.0 * float(relic("frenzy"))
		return {"break": 0.0, "down": 0.0, "hold": 0.0, "up": 100.0 - gs, "great": gs}
	var base: Array
	if level < probs_table.size():
		base = probs_table[level].duplicate()
	else:
		base = probs_table[probs_table.size() - 1].duplicate()
		var over := float(level - probs_table.size() + 1)
		base[0] = minf(72.0, float(base[0]) + over * 1.6)
		base[3] = maxf(12.0, float(base[3]) - over * 1.2)
	# 注意：level 超过 probs_table 时用最后一行继续外推碎率，保证 m_table 全程可达

	var br: float = base[0]
	var dn: float = base[1]
	var ho: float = base[2]
	var up: float = base[3]
	var gr: float = base[4]
	var base_raw_br: float = br  # 原始等级碎率基准（未扣好料品质前的值），用于减碎总保底

	# 好料耐打：高档胚料基础碎率略低、升率略高
	var q_cut := minf(br * 0.6, cfg_tier_quality * float(sel_tier))
	if q_cut > 0.0:
		br -= q_cut
		up += q_cut

	if stance == 1:
		# 稳锤：碎率约四折、伤略减、大暴略减；让渡出的风险大部分变成「维持」
		var br_n := br * 0.40
		var dn_n := dn * 0.75
		var gr_n := gr * 0.72
		var removed := (br - br_n) + (dn - dn_n) + (gr - gr_n)
		br = br_n; dn = dn_n; gr = gr_n
		ho += removed * 0.80
		up += removed * 0.20
	else:
		# 搏锤：维持略少、大暴略多（进攻节奏）
		var shift := minf(ho, 3.0)
		ho -= shift
		gr += shift

	if relic("guard") > 0:
		# 软垫铁砧：每级把 2.5% 碎率垫成维持（最多 3 级）
		var g_cut := minf(br, 2.5 * float(relic("guard")))
		br -= g_cut
		ho += g_cut
	if relic("lucky") > 0:
		var cut := minf(br, 3.0 * float(relic("lucky")))
		br -= cut
		up += cut
	if relic("great") > 0 or bool(owned_treasures[2]):
		var g_add := 3.5 * float(relic("great")) + (5.0 if bool(owned_treasures[2]) else 0.0)
		gr += g_add
		ho = maxf(0.0, ho - g_add)
	if rage_hits > 0:
		br *= 0.5

	# 减碎硬总保底：好料品质+符牌减免一起计算，碎率不得低于原始碎率的底线（搏锤 48%、稳锤 28%）
	var min_br := maxf(0.5, base_raw_br * (0.28 if stance == 1 else 0.48))
	if br < min_br:
		var lift := min_br - br
		br = min_br
		var cut_u := minf(up, lift * 0.5)
		up -= cut_u
		ho = maxf(0.0, ho - (lift - cut_u))

	# 连锤疲劳：物理炉温叠加，不吃稳锤折扣（逼玩家收手清零，而不是切稳锤无限磨）
	var f_add := fatigue_pct()
	if f_add > 0.0:
		br += f_add
		var cut_h := minf(ho, f_add)
		ho -= cut_h
		var rem := f_add - cut_h
		up = maxf(0.0, up - rem)

	var d := {"break": br, "down": dn, "hold": ho, "up": up, "great": gr}
	var s := 0.0
	for k in d:
		d[k] = maxf(0.0, float(d[k]))
		s += float(d[k])
	var out := {}
	for k in d:
		out[k] = float(d[k]) * 100.0 / maxf(0.0001, s)
	return out

func prob_percents() -> Array:
	var w := weights_dict()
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

func preview_up_value() -> int:
	if not on_table or level >= m_table.size() - 1:
		return value
	return clampi(roundi(float(stake) * _level_mult(level + 1) * extra_mult), value, int(MAX_VALUE))

func preview_great_value() -> int:
	if not on_table or level >= m_table.size() - 1:
		return value
	var nl := mini(m_table.size() - 1, level + 2)
	return clampi(roundi(float(stake) * _level_mult(nl) * extra_mult), value, int(MAX_VALUE))

func set_stance(s: int) -> void:
	if swing_t > 0.0 or offer_open:
		return
	stance = clampi(s, 0, 1)
	events.append({"type": "stance", "stance": stance})

func toggle_stance() -> void:
	set_stance(1 if stance == 0 else 0)

func select_tier(t: int) -> Dictionary:
	if offer_open or t < 0 or t >= tier_cost_arr.size():
		return {"ok": false}
	if bool(tier_unlocked[t]):
		next_tier = t
		if not on_table:
			sel_tier = t
		events.append({"type": "tier_selected", "tier": t})
		return {"ok": true, "unlocked": true}
	# 解锁新胚料档：必须按顺序解锁
	if t > 0 and not bool(tier_unlocked[t - 1]):
		events.append({"type": "notice", "text": "请先解锁上一档胚料，再解锁更高档！"})
		return {"ok": false, "reason": "order"}
	var fee := fee_of(t)
	if bank < fee:
		events.append({"type": "notice", "text": "解锁【%s】需要 %s 文（还差 %s）" % [TIER_NAMES[t], fmt_money(fee), fmt_money(maxi(0, fee - bank))]})
		return {"ok": false, "reason": "fee"}
	bank -= fee
	tier_unlocked[t] = true
	next_tier = t
	events.append({"type": "tier_unlocked", "tier": t, "fee": fee, "name": TIER_NAMES[t]})
	return {"ok": true, "unlocked": true}

static func fmt_money(n: int) -> String:
	var neg := n < 0
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	out = s + out
	return ("-" if neg else "") + out

func _bailout_if_broke() -> void:
	if bank < cost_of(0):
		bank += BAILOUT_AMOUNT
		bailouts += 1
		events.append({"type": "bailout", "amount": BAILOUT_AMOUNT})

func start_pot() -> bool:
	if on_table or offer_open:
		return false
	_bailout_if_broke()
	# 若 next_tier 未解锁或买不起胚价，自动退到已解锁买得起的最高档
	var t := clampi(next_tier, 0, tier_cost_arr.size() - 1)
	while t > 0 and (not bool(tier_unlocked[t]) or bank < cost_of(t)):
		t -= 1
	next_tier = t
	var s := cost_of(t)
	bank -= s
	sel_tier = t
	stake = s
	level = 0
	strikes_in_pot = 0
	extra_mult = 1.0
	_sync_value()
	rage_hits = rage_pending
	rage_pending = 0
	swing_t = 0.0
	pending_outcome = ""
	on_table = true
	if not in_frenzy():
		charge = mini(charge, 4)  # 火候余温：新炉继承最多 4 格充能（收手不清火候，只清疲劳！）
		frenzy_used = false
	_check_unlocks()
	events.append({"type": "new_pot", "stake": s, "tier": t, "rage_hits": rage_hits})
	return true

func adjust_stake(dir: int) -> void:
	# 兼容键盘 ↑↓：切换下一炉胚料档（锁定未解锁档时不越过）
	var nt := clampi(next_tier + dir, 0, tier_cost_arr.size() - 1)
	if bool(tier_unlocked[nt]):
		next_tier = nt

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
	var w := weights_dict()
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
	var lv_out := level
	var bonus := roundi(float(v) * 0.08) if bool(owned_treasures[0]) else 0
	var interest := 0
	if relic("interest") > 0:
		interest = mini(roundi(float(v) * 0.25), roundi(float(bank) * (0.012 * float(relic("interest")))))
	var total_pay := v + bonus + interest
	bank += total_pay
	lifetime_earned += total_pay
	cashout_count += 1
	best_value = maxi(best_value, v)
	on_table = false
	extra_mult = 1.0
	frenzy_t = 0.0
	strikes_in_pot = 0
	stake = 0
	value = 0
	level = 0
	swing_t = 0.0
	events.append({"type": "cash_out", "amount": total_pay, "value": v, "level": lv_out, "bonus": bonus, "interest": interest, "bank": bank, "auto": auto})
	if tickets_unlocked and cashout_count % 5 == 0 and relic_tickets < 4 and _pick_relic_choices(1).size() > 0:
		relic_tickets += 1
		events.append({"type": "ticket", "count": relic_tickets})
	_check_unlocks()
	if not on_table and not offer_open:
		start_pot()
	return true

func open_relic_shop() -> bool:
	if offer_open or relic_tickets <= 0:
		return false
	if _pick_relic_choices(1).is_empty():
		# 符牌全满级：剩余兑换券自动折算成贺礼红包，不卡玩家也不浪费券
		var bonus := maxi(50, cost_of(max_tier_unlocked()) * 12) * relic_tickets
		bank += bonus
		relic_tickets = 0
		events.append({"type": "notice", "text": "符牌已全部满级！剩余兑换券已折算成贺礼红包 +%s 文入账！" % fmt_money(bonus)})
		events.append({"type": "ticket_redeemed", "amount": bonus})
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
		relic_tickets += 1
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
	var pool: Array = []
	for id in RELIC_POOL:
		if relic(String(id)) < MAX_RELIC_LV:
			pool.append(id)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = pool[i]; pool[i] = pool[j]; pool[j] = t
	return pool.slice(0, mini(n, pool.size()))

func buy_treasure(idx: int) -> bool:
	if idx < 0 or idx >= TREASURES.size() or bool(owned_treasures[idx]) or offer_open:
		return false
	if idx > 0 and not bool(owned_treasures[idx - 1]):
		events.append({"type": "notice", "text": "珍宝阁按顺序请宝：请先请回前一件镇店之宝！"})
		return false
	var price := price_of_treasure(idx)
	if bank < price:
		events.append({"type": "notice", "text": "请回【%s】还差 %s 文，再锻造几炉吧！" % [TREASURES[idx]["name"], fmt_money(price - bank)]})
		return false
	bank -= price
	owned_treasures[idx] = true
	treasures_bought += 1
	events.append({"type": "treasure_bought", "idx": idx, "name": TREASURES[idx]["name"]})
	if idx == 0 and not auto_unlocked:
		auto_unlocked = true
		events.append({"type": "unlock", "key": "auto", "text": "金算盘附赠【自动锻打】！点右侧开关自动锻造（速度比手动慢）！"})
	if not treasure_unlocked:
		treasure_unlocked = true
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
	var opts := [2, 4, 6, 9]
	for i in opts.size():
		if int(opts[i]) == auto_target:
			auto_target = int(opts[(i + 1) % opts.size()])
			return
	auto_target = 6

func tick(dt: float) -> void:
	restart_cd = maxf(0.0, restart_cd - dt)
	if not on_table and not offer_open and restart_cd <= 0.0 and not (auto_on and auto_unlocked):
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
						stance = 1 if level >= maxi(1, auto_target - 1) else 0
						request_strike()
						auto_cd = AUTO_INTERVAL * (0.45 if in_frenzy() else 1.0)
			elif restart_cd <= 0.0:
				start_pot()
				auto_cd = 0.25

func _resolve(outc: String) -> void:
	strikes += 1
	# 狂暴中：加算放大估值（不滚雪球、不改 level、不加疲劳）
	if in_frenzy():
		var w := weights_dict()
		var is_gr := (outc == "great") or (outc != "up" and rng.randf() * 100.0 < float(w["great"]))
		extra_mult += (cfg_frz_gr if is_gr else cfg_frz_up)
		_sync_value()
		events.append({"type": "result", "outcome": "frenzy_great" if is_gr else "frenzy_up", "level": level, "value": value})
		return

	strikes_in_pot += 1

	match outc:
		"up":
			if level < m_table.size() - 1:
				level += 1
			_sync_value()
			events.append({"type": "result", "outcome": "up", "level": level, "value": value})
		"great":
			level = mini(m_table.size() - 1, level + 2)
			_sync_value()
			events.append({"type": "result", "outcome": "great", "level": level, "value": value})
		"hold":
			if relic("simmer") > 0:
				extra_mult *= (1.0 + 0.04 * float(relic("simmer")))
				_sync_value()
				events.append({"type": "result", "outcome": "hold_up", "level": level, "value": value})
			else:
				events.append({"type": "result", "outcome": "hold", "level": level, "value": value})
		"down":
			level = maxi(0, level - 1)
			_sync_value()
			events.append({"type": "result", "outcome": "down", "level": level, "value": value})
		"break":
			_handle_break()
			return

	if rage_hits > 0:
		rage_hits -= 1

	max_level_reached = maxi(max_level_reached, level)
	_check_level_bounty()
	_check_unlocks()

	# 狂暴充能（每炉最多一次：升+1、暴+3、维持0（文火+1）、伤-1，攒满 12 格）
	if frenzy_unlocked and not frenzy_used:
		var dc := 0
		match outc:
			"up": dc = 1
			"great": dc = 3
			"hold", "hold_up": dc = (1 if relic("simmer") > 0 else 0)
			"down": dc = -1
		charge = clampi(charge + dc, 0, FRENZY_NEED)
		if charge >= FRENZY_NEED:
			charge = 0
			frenzy_used = true
			frenzy_t = frenzy_duration()
			frenzy_count += 1
			events.append({"type": "frenzy_start", "duration": frenzy_t})

func _handle_break() -> void:
	var lv := level
	_sync_value()
	var val_before := value
	# 碎裂只按胚价回收固定比例铜渣，浮盈全部归零（绝不按当前估值返钱）
	var back := maxi(1, roundi(float(stake) * break_ratio()))
	bank += back
	on_table = false
	stake = 0
	level = 0
	extra_mult = 1.0
	value = 0
	strikes_in_pot = 0
	charge = 0
	rage_hits = 0
	swing_t = 0.0
	frenzy_t = 0.0
	restart_cd = RESTART_TIME
	breaks += 1
	if relic("rage") > 0:
		rage_pending = 4 * relic("rage")
	events.append({"type": "break", "level": lv, "lost": val_before, "back": back})

func _check_level_bounty() -> void:
	if level <= best_level:
		return
	best_level = level
	var bounty := maxi(3, roundi(float(cost_of(0)) * float(level) * 0.18))
	bank += bounty
	events.append({"type": "bounty", "level": level, "amount": bounty})

func _check_unlocks() -> void:
	if not stance_unlocked and cashout_count >= 1:
		stance_unlocked = true
		events.append({"type": "unlock", "key": "stance", "text": "解锁【锤势切换】！点左下胶囊或右键/Tab：搏锤冲级快，稳锤更抗碎！"})
	if not stake_unlocked and cashout_count >= 2:
		stake_unlocked = true
		events.append({"type": "unlock", "key": "stake", "text": "解锁【胚料档】！下方可解锁银锭、金坯等好料，本钱更大好料更耐打。"})
	if not treasure_unlocked and cashout_count >= 10:
		treasure_unlocked = true
		events.append({"type": "unlock", "key": "treasure", "text": "右侧【珍宝阁】开张！按顺序买齐四件镇店之宝即可盘下金铺！"})
	if not frenzy_unlocked and max_level_reached >= 5:
		frenzy_unlocked = true
		charge = maxi(charge, 4)
		events.append({"type": "unlock", "key": "frenzy", "text": "解锁【狂暴槽】！升+1、暴+3，攒满 12 格限时免碎狂涨（收手留 4 格火候）！"})
	if not tickets_unlocked and cashout_count >= 20:
		tickets_unlocked = true
		relic_tickets += 2
		events.append({"type": "unlock", "key": "tickets", "text": "解锁左侧【赌具箱】！送您 2 张兑换券，点金光箱三选一挑符牌（每种最多 3 级）！"})

func max_tier_unlocked() -> int:
	var m := 0
	for i in tier_unlocked.size():
		if bool(tier_unlocked[i]):
			m = i
	return m

func next_locked_tier() -> int:
	for t in tier_unlocked.size():
		if not bool(tier_unlocked[t]):
			return t
	return -1

func guide_line() -> String:
	if cashout_count == 0:
		if not on_table:
			return "炉子歇一口气，新铜坯马上上桌……"
		if strikes_in_pot >= 3:
			return "本炉已锤 %d 次，炉温升高容易裂！收手开新炉就清零。" % strikes_in_pot
		if value <= stake:
			return "按【空格】锤它！涨了就按【回车 / S】或点绿色按钮收钱落袋。"
		return "涨啦！点绿色【收手拿钱】把钱揣进兜里——落袋才归你。"
	return ""

func drain_events() -> Array:
	var out := events.duplicate()
	events.clear()
	return out
