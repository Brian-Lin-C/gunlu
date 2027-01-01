extends RefCounted

# 《千锤一注 V0.6》30 级器型 + 单一炉品本钱线 + 5 大器图谱 + 3 秘技 + 上下卷八珍内核
# 核心数学原则：
# 1) 胚价 = 50 x 2^炉品（5 个器图谱共用同一条本钱线，不随钱袋等比自乘，斩断利滚利双指数爆炸）
# 2) 估值 value = stake x M[level] x extra_mult（extra_mult 硬顶 1.35，收手/爆炉归零）
# 3) 严格概率守恒：所有加成都从明确来源扣多少加多少，绝不稀释碎率、绝不偷吃升率
# 4) 金额统一 float（double），硬上限防 NaN/溢出

const TIER_COST := [50.0, 50.0, 50.0, 50.0, 50.0]
const TIER_NAMES := ["神兵谱", "金玉谱", "法宝谱", "瑞兽谱", "重器谱"]
const TIER_FULL_NAMES := ["百炼神兵谱", "皇家金玉谱", "仙家法宝谱", "瑞兽灵宠谱", "上古重器谱"]
const LINE_INFO := [
	{"name": "百炼神兵谱", "short": "神兵", "tag": "刀剑神兵", "sub": "刀剑枪戟百炼成钢\n粗铁一路到神剑", "show_lv": 29, "tab": "神兵卷"},
	{"name": "皇家金玉谱", "short": "金玉", "tag": "金铸重宝", "sub": "纯金铸就雍容华贵\n金锭化镇国金玺", "show_lv": 20, "tab": "金玉卷"},
	{"name": "仙家法宝谱", "short": "法宝", "tag": "奇门仙器", "sub": "葫芦宝灯玲珑塔\n件件仙气藏玄机", "show_lv": 24, "tab": "法宝卷"},
	{"name": "瑞兽灵宠谱", "short": "瑞兽", "tag": "祥瑞灵兽", "sub": "金蟾貔貅与灵狐\n瑞兽成群贺吉祥", "show_lv": 19, "tab": "瑞兽卷"},
	{"name": "上古重器谱", "short": "重器", "tag": "青铜礼器", "sub": "青铜古锈金银错\n礼器厚重镇山河", "show_lv": 22, "tab": "重器卷"},
]
const TIER_UNLOCK_FEE := [0.0, 0.0, 0.0, 0.0, 0.0]
const TIER_BR_CUT := 1.0

const RANK_FEE_BASE := [400.0, 400.0, 400.0, 400.0, 400.0]
const MAX_RANK := 30
const RANK_FEE_GROW_C := 2.22    # 唯一炉品线升品费基数与增速（模拟标定）
const RANK_STAKE_GROW := 2.0     # 每品胚价 x2（15 品满阶 = x32768）
const RANK_QUALITY_PER_LV := 0.5 # 每品基础碎率 -0.5%（满 15 品 -7.5%，从 br 扣给 up，受总保底约束）
const RANK_GREAT_PER_LV := 0.3   # 每品大暴率 +0.3%（满 15 品 +4.5%，只从 hold 扣）

# 已移除「注额杠杆」：每炉本钱只由材料底价 × 2^品阶 决定（保留旧接口常量兼容，三档均固定为标准 1.0）
const BET_MULTS := [1.0, 1.0, 1.0]
const BET_NAMES := ["标准本钱", "标准本钱", "标准本钱"]
const BET_RATIOS := BET_MULTS       # 兼容旧引用

const RANK_TITLES := ["凡品", "良品", "精品", "极品", "灵品", "玄品", "妙品", "宝品", "法品", "名器", "王品", "皇品", "帝品", "尊品", "圣品", "神品", "仙品", "道品", "灵宝", "玄宝", "天宝", "神器", "仙器", "道器", "至尊", "无双", "混沌", "鸿蒙", "太初", "无极", "混元"]

const TREASURES := [
	{"name": "金算盘", "price": 8000, "perk": "收手额外 +6% 赏钱，附赠自动锻打", "art": "res://art/treasure_1.png"},
	{"name": "金貔貅", "price": 400000, "perk": "碎裂铜渣回收比例 +6%", "art": "res://art/treasure_2.png"},
	{"name": "珊瑚树", "price": 20000000, "perk": "大暴率 +2.5%（优先转化掉级）", "art": "res://art/treasure_3.png"},
	{"name": "传国金玺", "price": 1000000000, "perk": "金铺小成开下卷，收手赏钱 +8%", "art": "res://art/treasure_4.png"},
	{"name": "九龙金鼎", "price": 50000000000, "perk": "基础碎率再降 8%（相对削减）", "art": "res://art/treasure_5.png"},
	{"name": "聚宝神盆", "price": 3000000000000, "perk": "收手额外赏钱再 +20%", "art": "res://art/treasure_6.png"},
	{"name": "乾坤金匣", "price": 200000000000000, "perk": "狂暴只需 9 格充能，连锤升温增速降低", "art": "res://art/treasure_7.png"},
	{"name": "混元紫金阙", "price": 5000000000000000, "perk": "登临御用金铺通关！大暴率 +3%、收手赏钱 +10%", "art": "res://art/treasure_8.png"},
]

const CRAFT_INFO := {
	"value": {"name": "千锤精锻", "desc": "锤法更精：碎率每级相对降低 4.5%（乘算减碎）", "max": 12, "base_fee": 3500.0, "grow": 2.35},
	"fatigue": {"name": "恒温炉膛", "desc": "连锤升温更慢：同炉连锤的碎率涨幅每级减缓 8%", "max": 10, "base_fee": 6000.0, "grow": 2.75},
	"frz_ext": {"name": "狂暴延烧", "desc": "狂暴免碎时间每级延长 +0.4 秒（进阶狂暴时长）", "max": 6, "base_fee": 12000.0, "grow": 2.9},
}

const SWING_TIME := 0.30
const SWING_TIME_FRENZY := 0.28
const RESTART_TIME := 0.60
const MAX_LEVEL := 30
const MAX_CAP := 1.0e30          # 金额全局硬上限（double 安全区，远超正常通关体量）
const MAX_VALUE := 1.0e27        # 单炉估值硬上限
const EXTRA_MULT_CAP := 1.80     # 估值附加倍率硬顶（狂暴 + 文火合计上限 1.8 倍，正常狂暴窗约涨到 1.4~1.6）
const BAILOUT_FLOOR := 300.0     # 破产救济：钱袋低于 50 时补足到 300 文东山再起
const FRENZY_NEED := 12
const MAX_RELIC_LV := 3
const SALVAGE_CAP := 0.60        # 铜渣回收硬顶 60%（理论满值 58.5%，爆炉仍至少亏 40%）

# 基础 M 表（31 项，level 0..30）：单级倍率比从 1.28~1.35 平缓递减至 1.20，杜绝高层正期望彩票区
# 大数字膨胀主要靠胚价（材料档 x 品阶 2^rank x 注额档）与狂暴 extra_mult 实现，而非失控赔率
const DEF_M := [
	1.00, 1.20, 1.48, 1.85, 2.32, 2.95, 3.78, 4.88, 6.35, 8.30,
	10.9, 14.4, 19.0, 25.2, 33.4, 44.5, 59.2, 79.0, 105.0, 140.0,
	187.0, 250.0, 334.0, 446.0, 595.0, 785.0, 1040.0, 1370.0, 1810.0, 2390.0,
	3160.0,
]

# [碎, 伤(down), 稳(hold), 升(up), 暴(great)] 0..30 级全表（V0.4 防磨表延伸，高层保留 1% 搏命大暴火种）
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
	[80.0, 1.5,  4.5, 13.0,  1.0],
	[81.0, 1.5,  4.0, 12.5,  1.0],
	[82.0, 1.0,  4.0, 12.0,  1.0],
	[82.5, 1.0,  3.5, 12.0,  1.0],
	[83.0, 1.0,  3.0, 12.0,  1.0],
	[83.5, 1.0,  3.0, 11.5,  1.0],
]

const RELIC_POOL := ["cap_sh", "cap_heat", "great", "frenzy", "rage", "forge_cold", "steel_core", "stack_edge"]
const RELIC_INFO := {
	"cap_sh": {"name": "金刚护炉", "tag": "碎变升与稳", "desc": "碎率再降 18%\n省下的补给「升」「稳」", "icon": "shield"},
	"cap_heat": {"name": "断剑传火", "tag": "爆炉送保护", "desc": "下炉前 4 锤不会掉级\n「伤」全变「稳」，送 5 格充能", "icon": "flame"},
	"great": {"name": "四叶草", "tag": "暴率提升", "desc": "「暴」（升2级）+1.8%\n先扣「伤」，不够扣「稳」", "icon": "clover"},
	"frenzy": {"name": "狂暴沙漏", "tag": "狂暴更久", "desc": "狂暴免碎时间 +0.5 秒\n狂暴里不碎，放心连锤", "icon": "bolt"},
	"rage": {"name": "愈挫愈勇", "tag": "爆炉后减碎", "desc": "爆炉后，下炉前 4 锤\n碎率减 40%，多转成「升」", "icon": "rage_shield"},
	"forge_cold": {"name": "寒铁淬火", "tag": "连锤减碎", "desc": "每多锤1次，碎率降 1.2%\n本炉最多降 16%，收手清零", "icon": "frost_star"},
	"steel_core": {"name": "百炼钢骨", "tag": "强力减碎", "desc": "碎率压到原来的 68%\n省下的概率多变成「升」", "icon": "lock"},
	"stack_edge": {"name": "百炼叠锋", "tag": "连升加升率", "desc": "每层连升「升」率 +1%\n稳留层；升+1暴+2层，伤清零", "icon": "star_badge"},
}

static func relic_tag(id: String, lv: int = 1) -> String:
	match id:
		"cap_sh":
			return "碎变升与稳"
		"cap_heat":
			return "爆炉送保护"
		"great":
			return "暴率提升"
		"frenzy":
			return "狂暴更久"
		"rage":
			return "爆炉后减碎"
		"forge_cold":
			return "连锤减碎"
		"steel_core":
			return "强力减碎"
		"stack_edge":
			return "连升加升率"
	return "符牌强化"


# 按指定等级给出两行短人话说明：直接写出该等级具体数字（所有字面 % 一律写成 %%，杜绝格式化报错）
static func relic_desc(id: String, lv: int) -> String:
	var l := clampi(lv, 1, 3)
	match id:
		"cap_sh":
			var p_sh := int([0, 18, 30, 42][l])
			return "碎率再降 %d%%\n省下的补给「升」「稳」" % p_sh
		"cap_heat":
			var cg := int([0, 5, 8, 11][l])
			var chg := int([0, 4, 6, 8][l])
			return "下炉前 %d 锤不会掉级\n「伤」全变「稳」，送 %d 格充能" % [chg, cg]
		"great":
			return "「暴」（升2级）+%.1f%%\n先扣「伤」，不够扣「稳」" % (1.8 * float(l))
		"frenzy":
			return "狂暴免碎时间 +%.1f 秒\n狂暴里不碎，放心连锤" % (0.5 * float(l))
		"rage":
			return "爆炉后，下炉前 %d 锤\n碎率减 40%%，多转成「升」" % (4 * l)
		"forge_cold":
			var rt: String = ["", "1.2", "2.4", "3.6"][l]
			var cp := int([0, 16, 28, 40][l])
			return "每多锤1次，碎率降 %s%%\n本炉最多降 %d%%，收手清零" % [rt, cp]
		"steel_core":
			var kp := int([0, 68, 50, 38][l])
			return "碎率压到原来的 %d%%\n省下的概率多变成「升」" % kp
		"stack_edge":
			return "每层连升「升」率 +%d%%\n稳留层；升+1暴+2层，伤清零" % l
	return String(RELIC_INFO.get(id, {}).get("desc", ""))


static func fmt_money(v: float) -> String:
	if v != v or v <= 0.0:
		return "0"
	v = minf(v, MAX_CAP)
	if v < 10000.0:
		var n := roundi(v)
		var s := str(absi(n))
		var out := ""
		while s.length() > 3:
			out = "," + s.right(3) + out
			s = s.left(s.length() - 3)
		return s + out
	var unit := ""
	var scaled := v
	if v < 100000000.0:
		scaled = v / 10000.0
		unit = "万"
	elif v < 1000000000000.0:
		scaled = v / 100000000.0
		unit = "亿"
	elif v < 10000000000000000.0:
		scaled = v / 1000000000000.0
		unit = "万亿"
	elif v < 100000000000000000000.0:
		scaled = v / 10000000000000000.0
		unit = "亿亿"
	elif v < 100000000000000000000000.0:
		scaled = v / 100000000000000000000.0
		unit = "万亿亿"
	else:
		scaled = v / 1.0e24
		unit = "亿亿亿"
	var str_v := ("%.2f" % scaled) if scaled < 100.0 else ("%.1f" % scaled if scaled < 1000.0 else str(roundi(scaled)))
	while str_v.ends_with("0") and str_v.contains("."):
		str_v = str_v.left(str_v.length() - 1)
	if str_v.ends_with("."):
		str_v = str_v.left(str_v.length() - 1)
	return str_v + " " + unit

static func rank_title(r: int) -> String:
	if r < 0:
		return RANK_TITLES[0]
	return String(RANK_TITLES[clampi(r, 0, RANK_TITLES.size() - 1)])

var m_table: Array = []
var probs_table: Array = []
var cfg_frz_dur := 2.4
var cfg_frz_up := 0.06
var cfg_frz_gr := 0.13
var cfg_fatigue := 1.0          # 每锤基础疲劳 +1.0% 碎率（V0.4 验证手感）
var cfg_fatigue_cap := 28.0
var cfg_tier_quality := 1.0
var cfg_br_floor := 0.50
var cfg_br_floor_st := 0.36
var cfg_rank_fee_grow := RANK_FEE_GROW_C
var bet_mode := 1

var tier_cost_base: Array = []
var tier_fee_arr: Array = []
var rank_fee_base: Array = []
var treasure_price_arr: Array = []

var rng := RandomNumberGenerator.new()

var bank: float = 500.0
var next_tier := 0
var sel_tier := 0
var tier_unlocked: Array = [true, true, true, true, true]
var tier_rank: Array = [0, 0, 0, 0, 0]

var on_table := false
var stake: float = 0.0
var level := 0
var extra_mult := 1.0
var value: float = 0.0

var stance := 0
var strikes_in_pot := 0
var swing_t := 0.0
var swing_total := SWING_TIME
var pending_outcome := ""

var charge := 0
var frenzy_t := 0.0
var frenzy_warmup_t := 0.0
var frenzy_used := false
var restart_cd := 0.0

var rage_hits := 0
var rage_pending := 0

var craft := {"value": 0, "fatigue": 0, "frz_ext": 0}
var heat_charge_pending := 0
var heat_guard_hits_pending := 0
var heat_guard_hits := 0
var combo_streak := 0

var relics: Dictionary = {}
var tickets := 0
var ticket_alias: Array = []

var cashout_count := 0
var lifetime_earned: float = 0.0
var max_level_reached := 0
var best_level := 0
var best_value: float = 0.0

var stance_unlocked := false
var stake_unlocked := false
var frenzy_unlocked := false
var tickets_unlocked := false
var craft_unlocked := false
var refine_unlocked := false
var treasure_unlocked := false
var relic_tickets := 0
var offer_open := false
var offer_choices: Array = []

var owned_treasures: Array = [false, false, false, false, false, false, false, false]
var treasures_bought := 0
var phase_one_done := false
var game_won := false

var auto_unlocked := false
var auto_on := false
var auto_target := 6
var auto_cd := 0.0
const AUTO_INTERVAL := 0.62

var strikes := 0
var breaks := 0
var guard_saves := 0
var frenzy_count := 0
var bailouts := 0
var events: Array = []
var force_queue: Array = []
var _bounty_best := 0

func _init(seed_value: int = 0, overrides: Dictionary = {}) -> void:
	m_table = DEF_M.duplicate()
	probs_table = DEF_PROBS.duplicate(true)
	if overrides.has("M"):
		m_table = overrides["M"].duplicate()
	if overrides.has("probs"):
		probs_table = overrides["probs"].duplicate(true)
	cfg_frz_dur = float(overrides.get("frz_dur", cfg_frz_dur))
	cfg_frz_up = float(overrides.get("frz_up", cfg_frz_up))
	cfg_frz_gr = float(overrides.get("frz_gr", cfg_frz_gr))
	cfg_fatigue = float(overrides.get("fatigue", cfg_fatigue))
	cfg_fatigue_cap = float(overrides.get("fatigue_cap", cfg_fatigue_cap))
	cfg_tier_quality = float(overrides.get("tier_quality", cfg_tier_quality))
	cfg_br_floor = float(overrides.get("br_floor", cfg_br_floor))
	cfg_br_floor_st = float(overrides.get("br_floor_st", cfg_br_floor_st))
	cfg_rank_fee_grow = float(overrides.get("rank_fee_grow", cfg_rank_fee_grow))

	tier_cost_base = overrides.get("tier_cost", TIER_COST).duplicate()
	tier_fee_arr = overrides.get("tier_fee", TIER_UNLOCK_FEE).duplicate()
	rank_fee_base = overrides.get("rank_fee_base", RANK_FEE_BASE).duplicate()
	if overrides.has("rank_fee0"):
		for ri in range(rank_fee_base.size()):
			rank_fee_base[ri] = float(overrides["rank_fee0"])
	if overrides.has("treasure_price"):
		treasure_price_arr = overrides["treasure_price"].duplicate()
	else:
		for tr in TREASURES:
			treasure_price_arr.append(float(tr["price"]))

	if seed_value == 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	start_pot()

func cost_of(t: int) -> float:
	return float(tier_cost_base[clampi(t, 0, tier_cost_base.size() - 1)])

func set_bet_mode(m: int) -> void:
	bet_mode = clampi(m, 0, BET_MULTS.size() - 1)

func cycle_bet_mode() -> void:
	bet_mode = (bet_mode + 1) % BET_MULTS.size()

func bet_ratio() -> float:
	# 兼容旧接口：返回当前注额倍率
	return bet_mult()

func bet_mult() -> float:
	return float(BET_MULTS[clampi(bet_mode, 0, BET_MULTS.size() - 1)])

func raw_stake_for(t: int, m: int = -1) -> float:
	var mm := bet_mode if m < 0 else clampi(m, 0, BET_MULTS.size() - 1)
	var r := int(tier_rank[0])
	return minf(50.0 * pow(RANK_STAKE_GROW, r) * float(BET_MULTS[mm]), MAX_CAP)

func next_pot_stake(t: int) -> float:
	# 本炉完整胚价：由材料档、品阶、注额档唯一确定（不随钱袋比例自乘）
	return raw_stake_for(t)

func max_affordable_tier(m: int = -1) -> int:
	return 0

func fee_of(t: int) -> float:
	return float(tier_fee_arr[clampi(t, 0, tier_fee_arr.size() - 1)])

func price_of_treasure(i: int) -> float:
	return float(treasure_price_arr[clampi(i, 0, treasure_price_arr.size() - 1)])

func craft_fee(key: String) -> float:
	if not CRAFT_INFO.has(key):
		return MAX_CAP
	var lv := int(craft.get(key, 0))
	var info: Dictionary = CRAFT_INFO[key]
	return minf(float(info["base_fee"]) * pow(float(info["grow"]), float(lv)), MAX_CAP)

func craft_rank_mult(t: int) -> float:
	return 1.0

func craft_value_mult() -> float:
	return 1.0

func treasure_value_mult() -> float:
	return 1.0

func total_value_mult() -> float:
	return 1.0

func fatigue_need() -> int:
	return 9 if bool(owned_treasures[6]) else FRENZY_NEED

func effective_fatigue() -> float:
	var mult := maxf(0.30, 1.0 - 0.08 * float(craft.get("fatigue", 0))) - (0.10 if bool(owned_treasures[6]) else 0.0)
	return maxf(0.25, cfg_fatigue * mult)

func start_level() -> int:
	return 0

func fmt_rank_title(t: int) -> String:
	return rank_title(int(tier_rank[clampi(t, 0, 4)]))

func refine_fee(t: int = 0) -> float:
	var r := float(tier_rank[0])
	return minf(float(rank_fee_base[0]) * pow(cfg_rank_fee_grow, r), MAX_CAP)

func can_refine(t: int = 0) -> bool:
	return t >= 0 and t < 5 and bool(refine_unlocked) and int(tier_rank[0]) < MAX_RANK

func refine_tier(t: int = 0) -> bool:
	if not refine_unlocked:
		events.append({"type": "notice", "text": "收手满 5 次解锁【炉品精炼】后再来升品！"})
		return false
	if int(tier_rank[0]) >= MAX_RANK or offer_open:
		events.append({"type": "notice", "text": "炉品已达混元满阶（30 品）！"})
		return false
	var fee := refine_fee(0)
	if bank < fee:
		events.append({"type": "notice", "text": "炉品升品还差 %s 本钱！" % fmt_money(fee - bank)})
		return false
	bank -= fee
	for i in 5:
		tier_rank[i] = int(tier_rank[i]) + 1
	events.append({"type": "tier_refined", "tier": t, "rank": int(tier_rank[0]), "title": fmt_rank_title(0), "name": "炉品"})
	return true

func buy_craft(key: String) -> bool:
	if not CRAFT_INFO.has(key) or offer_open:
		return false
	var lv := int(craft.get(key, 0))
	var info: Dictionary = CRAFT_INFO[key]
	if lv >= int(info["max"]):
		events.append({"type": "notice", "text": "【%s】已臻化境（满级）！" % String(info["name"])})
		return false
	var fee := craft_fee(key)
	if bank < fee:
		events.append({"type": "notice", "text": "升级【%s】还差 %s 本钱！" % [String(info["name"]), fmt_money(fee - bank)]})
		return false
	bank -= fee
	craft[key] = lv + 1
	events.append({"type": "craft_upgraded", "key": key, "level": lv + 1, "name": String(info["name"])})
	return true

func relic(n: String) -> int:
	return int(relics.get(n, 0))

const FRENZY_WARMUP := 1.0


func in_frenzy() -> bool:
	return frenzy_t > 0.0

func tier_index(lv: int = -1) -> int:
	return sel_tier

func tier_name() -> String:
	return String(TIER_NAMES[clampi(sel_tier, 0, TIER_NAMES.size() - 1)])

func stake_amount() -> float:
	return raw_stake_for(next_tier)

func break_ratio() -> float:
	# 铜渣回收比例：基础 25% + 貔貅 6%（封顶 60% 仅作保险），回收符牌已移出池子
	return minf(SALVAGE_CAP, 0.25 + (0.06 if bool(owned_treasures[1]) else 0.0))

func salvage_ratio() -> float:
	return break_ratio()

func line_value_mult() -> float:
	return 1.0

func frenzy_duration() -> float:
	# 狂暴时长进阶：基础 2.4 秒 + 狂暴沙漏符牌(+0.5秒/级) + 工坊秘技「狂暴延烧」(+0.4秒/级，上限 6 级)
	return cfg_frz_dur + 0.5 * float(relic("frenzy")) + 0.4 * float(craft.get("frz_ext", 0))

func floor_value() -> float:
	if not on_table:
		return 0.0
	return maxf(1.0, stake * break_ratio())

func profit() -> float:
	if not on_table:
		return 0.0
	return maxf(0.0, value - stake)

func can_strike() -> bool:
	return on_table and level < m_table.size() - 1 and swing_t <= 0.0 and not offer_open and restart_cd <= 0.0 and frenzy_warmup_t <= 0.0

func can_cash_out() -> bool:
	return on_table and swing_t <= 0.0 and not offer_open and frenzy_warmup_t <= 0.0

func _level_mult(lv: int) -> float:
	return float(m_table[clampi(lv, 0, m_table.size() - 1)])

func value_at_level(lv: int, st: float = -1.0) -> float:
	var use_s := stake if st < 0.0 else st
	var v := use_s * _level_mult(lv) * (extra_mult * line_value_mult() if st < 0.0 else 1.0)
	return clampf(maxf(1.0, v), 1.0, MAX_VALUE)

func _sync_value() -> void:
	var v := stake * _level_mult(level) * extra_mult * line_value_mult()
	if v != v or v < 1.0:
		v = maxf(1.0, stake)
	value = clampf(v, 1.0, MAX_VALUE)

func fatigue_pct() -> float:
	if in_frenzy():
		return 0.0
	return minf(cfg_fatigue_cap, effective_fatigue() * float(strikes_in_pot))

func weights_dict(ignore_frenzy: bool = false) -> Dictionary:
	# 严格概率守恒 + 共享碎率地板截断：所有减碎统一结算后不低于 min_br，实际削减量严格按去向补给，显示即实际
	if in_frenzy() and not ignore_frenzy:
		var wn: Dictionary = weights_dict(true)
		var dn_f: float = maxf(0.0, float(wn.get("down", 0.0)))
		var ho_f: float = maxf(0.0, float(wn.get("hold", 0.0)))
		var up_f: float = maxf(0.0, float(wn.get("up", 0.0)))
		var gr_f: float = maxf(0.0, float(wn.get("great", 0.0)))
		var sum_rest: float = dn_f + ho_f + up_f + gr_f
		if sum_rest <= 0.0001:
			return {"break": 0.0, "down": 0.0, "hold": 0.0, "up": 100.0, "great": 0.0}
		var scale: float = 100.0 / sum_rest
		return {"break": 0.0, "down": dn_f * scale, "hold": ho_f * scale, "up": up_f * scale, "great": gr_f * scale}

	var base: Array = probs_table[clampi(level, 0, probs_table.size() - 1)].duplicate()
	var br0 := float(base[0])
	var br := br0
	var dn := float(base[1])
	var ho := float(base[2])
	var up := float(base[3])
	var gr := float(base[4])
	var q_rank := mini(int(tier_rank[0]), 15)

	# 1. 连锤升温并入减碎前碎率：f_add 按实际从 ho/up 扣出的点数加到 br，原始四项之和保持严格 100
	var f_add := fatigue_pct()
	var ch_f := minf(ho, f_add)
	ho -= ch_f
	var cu_f := minf(up, f_add - ch_f)
	up -= cu_f
	var br_with_heat := br + (ch_f + cu_f)  # = br0 + 实际挤出的升温点数；此刻五项和严格 = 100

	# 2. 乘性减碎预算（秘技 + 品质 + 金鼎 + 锤势 + 愈挫 + 寒铁 + 钢骨），所有减碎统一作用在「含温碎率」上
	var rel_cut := minf(0.65, 0.045 * float(craft.get("value", 0)) + 0.01 * float(q_rank))
	var m_cut := (1.0 - rel_cut) * (0.92 if bool(owned_treasures[4]) else 1.0)
	if stance == 1:
		m_cut *= 0.58
	if rage_hits > 0:
		m_cut *= 0.60

	var fc_lv := clampi(relic("forge_cold"), 0, 3)
	var cold_cap := float([0.0, 0.16, 0.28, 0.40][fc_lv])
	var cold_rel := minf(cold_cap, 0.012 * float(fc_lv) * float(strikes_in_pot))
	m_cut *= (1.0 - cold_rel)

	var st_lv := clampi(relic("steel_core"), 0, 3)
	m_cut *= float([1.0, 0.68, 0.50, 0.38][st_lv])

	# 3. 统一碎率地板（无构筑时与原 50%/36% 相对原基础碎率 br0 一致；构筑最低搏锤 16%、稳锤 10%）
	var br_base0 := float(base[0])
	var base_floor_rel := cfg_br_floor_st if stance == 1 else cfg_br_floor
	var min_floor_rel := 0.10 if stance == 1 else 0.16
	var floor_rel := maxf(min_floor_rel, base_floor_rel - 0.12 * float(st_lv) - 0.01 * float(fc_lv) * minf(20.0, float(strikes_in_pot)))
	var min_br := maxf(2.0, br_base0 * floor_rel)
	var br_after_cut := maxf(min_br, br_with_heat * m_cut)

	# 4. 金刚护炉（同不破 min_br）
	var sh_lv := clampi(relic("cap_sh"), 0, 3)
	var cap_cut := float([0.0, 0.18, 0.30, 0.42][sh_lv])
	var br_target := maxf(min_br, br_after_cut * (1.0 - cap_cut))

	# 5. 减碎释放出的非碎点数池精确补给：从 br_with_heat 降到 br_target 的差值加上护炉转稳偏好，全部补回非碎项
	# 此刻当前总和 = br_target + (ho + dn + up + gr)，因 br_with_heat 之前的扣减已守恒，非碎四项当前和 = 100 - br_with_heat
	# 需要补回的非碎总点数 = (100 - br_target) - (100 - br_with_heat) = br_with_heat - br_target
	var non_br_now := ho + dn + up + gr
	var non_br_need := maxf(1.0, 100.0 - br_target)
	var fill_pool := maxf(0.0, non_br_need - non_br_now)
	# fill_pool 应严格等于 br_with_heat - br_target（因 non_br_now = 100 - br_with_heat）
	# 补给去向：基础 60% 升 / 40% 稳；护炉等级越高越偏稳；若稳/升原值被 floor 抬高也无碍，最终统一归一兜底
	var ho_share_cut := 0.25 if sh_lv == 0 else minf(0.70, 0.25 + 0.15 * float(sh_lv))
	ho += fill_pool * ho_share_cut
	up += fill_pool * (1.0 - ho_share_cut)
	br = br_target

	# 7. 锤势对掉级与大暴的修正（稳锤抗伤减暴转稳，搏锤稳转暴）
	if stance == 1:
		var dn_n := dn * 0.80
		var gr_n := gr * 0.65
		var rem2 := (dn - dn_n) + (gr - gr_n)
		dn = dn_n
		gr = gr_n
		ho += rem2 * 0.85
		up += rem2 * 0.15
	else:
		var sh := minf(ho, 3.0)
		ho -= sh
		gr += sh

	# 8. 品质大暴（品阶 + 四叶草 + 珊瑚树 + 混元紫金阙）：优先转化掉级 down，其次最多转化 40% 稳
	var want_g := RANK_GREAT_PER_LV * float(q_rank) + 1.8 * float(relic("great")) + (2.5 if bool(owned_treasures[2]) else 0.0) + (3.0 if bool(owned_treasures[7]) else 0.0)
	if want_g > 0.0:
		var dc_g := minf(dn, want_g)
		dn -= dc_g
		gr += dc_g
		var rem_g := minf(ho * 0.4, want_g - dc_g)
		ho -= rem_g
		gr += rem_g

	# （连锤升温已在最前段并入减碎预算统一结算，最后归一保证严格总和 100）

	# 10. 百炼叠锋：按当前连升层数把「稳/伤」转成「升」（每层每级 +1 个百分点，上限 25 个百分点，不动碎率）
	var se_lv := clampi(relic("stack_edge"), 0, 3)
	if se_lv > 0 and combo_streak > 0:
		var want_u := minf(25.0, 1.0 * float(se_lv) * float(combo_streak))
		var u_h := minf(ho, want_u)
		ho -= u_h
		var u_d := minf(dn, want_u - u_h)
		dn -= u_d
		up += u_h + u_d

	# 11. 断剑传火护胚：前 N 锤「伤」全部变「稳」（在所有转换后执行，保证「伤」确实为 0）
	if heat_guard_hits > 0 and dn > 0.0:
		ho += dn
		dn = 0.0

	var d := {"break": br, "down": dn, "hold": ho, "up": up, "great": gr}
	var sm := 0.0
	for k in d:
		d[k] = maxf(0.0, float(d[k]))
		sm += float(d[k])
	var out := {}
	for k in d:
		out[k] = float(d[k]) * 100.0 / maxf(0.0001, sm)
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

func preview_up_value() -> float:
	if not on_table or level >= m_table.size() - 1:
		return value
	return clampf(stake * _level_mult(level + 1) * extra_mult * line_value_mult(), value, MAX_VALUE)

func preview_great_value() -> float:
	if not on_table or level >= m_table.size() - 1:
		return value
	var nl := mini(m_table.size() - 1, level + 2)
	return clampf(stake * _level_mult(nl) * extra_mult * line_value_mult(), value, MAX_VALUE)

func set_stance(s: int) -> void:
	if swing_t > 0.0 or offer_open:
		return
	stance = clampi(s, 0, 1)
	events.append({"type": "stance", "stance": stance})

func toggle_stance() -> void:
	set_stance(1 if stance == 0 else 0)

func select_tier(t: int) -> Dictionary:
	# t 现在是器图谱编号：5 个图谱永久免费开放、换图谱不花钱，仅决定下一炉打哪类宝贝
	if offer_open or t < 0 or t >= 5:
		return {"ok": false}
	tier_unlocked[t] = true
	next_tier = t
	if not on_table:
		sel_tier = t
		events.append({"type": "tier_selected", "tier": t})
		start_pot()
	else:
		events.append({"type": "tier_selected", "tier": t})
	return {"ok": true, "unlocked": true}

func tier_cost_arr_len() -> int:
	return tier_cost_base.size()

static func fmt_int_safe(n: int) -> String:
	return fmt_money(float(n))

func bailout_floor() -> float:
	# 东山再起救济金：随当前炉品本钱适度提升，保证破产也能东山再起
	return maxf(BAILOUT_FLOOR, raw_stake_for(0, 0) * 2.5)

func _bailout_if_broke() -> void:
	# 当钱袋连粗铜中注底胚（50 文）都付不起时，按当前最高材料档的救济线补足（maxf 只补不叠，绝不刷钱）
	if bank < 50.0:
		var fl := bailout_floor()
		bank = maxf(bank, fl)
		bailouts += 1
		events.append({"type": "bailout", "amount": fl})

func start_pot() -> bool:
	if on_table or offer_open:
		return false
	_bailout_if_broke()
	for i in 5:
		tier_unlocked[i] = true
	var t := clampi(next_tier, 0, 4)
	# 钱袋不足时自动回落「炉品品阶」（绝不偷偷换掉玩家选好的器图谱），并明确提示
	var r_before := int(tier_rank[0])
	var r_now := r_before
	while r_now > 0 and raw_stake_for(t) > maxf(50.0, bank * 0.85):
		r_now -= 1
		for i in 5:
			tier_rank[i] = r_now
	if r_now != r_before:
		events.append({"type": "notice", "text": "钱袋偏紧，炉品自动回落到【%s】（每炉本钱 %s 文）；器图谱不变" % [rank_title(r_now), fmt_money(raw_stake_for(t))]})
	var s := minf(raw_stake_for(t), maxf(25.0, bank * 0.95))
	bank -= s
	bank = clampf(bank, 0.0, MAX_CAP)
	sel_tier = t
	stake = s
	level = 0
	strikes_in_pot = 0
	combo_streak = 0
	extra_mult = 1.0
	rage_hits = rage_pending
	rage_pending = 0
	if not in_frenzy():
		charge = mini(charge, 7)  # 收手保充能：新炉最多继承 7 格充能（爆炉清 0）
		frenzy_used = false
	var hc_add := heat_charge_pending
	heat_charge_pending = 0
	if hc_add > 0:
		charge = clampi(charge + hc_add, 0, maxi(0, fatigue_need() - 1))
	heat_guard_hits = heat_guard_hits_pending
	heat_guard_hits_pending = 0
	_sync_value()
	swing_t = 0.0
	pending_outcome = ""
	on_table = true
	max_level_reached = maxi(max_level_reached, level)
	best_level = maxi(best_level, level)
	_check_unlocks()
	events.append({"type": "new_pot", "stake": s, "tier": t, "level": level, "rank": int(tier_rank[0]), "rage_hits": rage_hits, "heat_guard": heat_guard_hits, "heat_charge": hc_add})
	return true

func adjust_stake(dir: int) -> void:
	var nt := clampi(next_tier + dir, 0, tier_cost_arr_len() - 1)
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
	var st_snap := stake
	var lv_out := level
	var bonus_rate := (0.06 if bool(owned_treasures[0]) else 0.0) + (0.08 if bool(owned_treasures[3]) else 0.0) + (0.20 if bool(owned_treasures[5]) else 0.0) + (0.10 if bool(owned_treasures[7]) else 0.0)
	var bonus := roundf(v * bonus_rate) if bonus_rate > 0.0 else 0.0
	var interest := 0.0
	var total_pay := minf(v + bonus + interest, MAX_CAP)
	bank = minf(bank + total_pay, MAX_CAP)
	lifetime_earned = minf(lifetime_earned + total_pay, MAX_CAP)
	cashout_count += 1
	best_value = maxf(best_value, v)
	on_table = false
	extra_mult = 1.0
	frenzy_t = 0.0
	frenzy_warmup_t = 0.0
	strikes_in_pot = 0
	stake = 0.0
	value = 0.0
	level = 0
	heat_guard_hits = 0
	combo_streak = 0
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
		var bonus := maxf(50.0, raw_stake_for(0, 1) * 10.0) * float(relic_tickets)
		bank = minf(bank + bonus, MAX_CAP)
		relic_tickets = 0
		events.append({"type": "notice", "text": "符牌已全部满级！剩余兑换券已折算成贺礼红包入账！"})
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
	relics[id] = mini(MAX_RELIC_LV, relic(id) + 1)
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
	if idx < 0 or idx >= 8 or bool(owned_treasures[idx]) or offer_open:
		return false
	if idx > 0 and not bool(owned_treasures[idx - 1]):
		events.append({"type": "notice", "text": "珍宝阁按顺序请宝：请先请回前一件镇店之宝！"})
		return false
	var price := price_of_treasure(idx)
	if bank < price:
		events.append({"type": "notice", "text": "请回【%s】还差 %s，再锻造几炉吧！" % [TREASURES[idx]["name"], fmt_money(price - bank)]})
		return false
	bank -= price
	bank = maxf(0.0, bank)
	owned_treasures[idx] = true
	treasures_bought += 1
	events.append({"type": "treasure_bought", "idx": idx, "name": TREASURES[idx]["name"]})
	if idx == 0 and not auto_unlocked:
		auto_unlocked = true
		events.append({"type": "unlock", "key": "auto", "text": "金算盘附赠【自动锻打】！点右侧开关自动锻造（速度比手动慢）。"})
	if not treasure_unlocked:
		treasure_unlocked = true
	if idx == 3 and not phase_one_done:
		phase_one_done = true
		events.append({"type": "phase_one", "text": "恭贺金铺小成！珍宝阁下卷【传世四神器】开启，买齐混元紫金阙方为大圆满！"})
	_check_unlocks()
	if treasures_bought >= 8 and not game_won:
		game_won = true
		events.append({"type": "game_won"})
	return true

func toggle_auto() -> void:
	if not auto_unlocked:
		return
	auto_on = not auto_on
	auto_cd = 0.2

func cycle_auto_target() -> void:
	var opts := [4, 5, 6, 8, 10, 12]
	for i in opts.size():
		if int(opts[i]) == auto_target:
			auto_target = int(opts[(i + 1) % opts.size()])
			return
	auto_target = 6

func tick(dt: float) -> void:
	restart_cd = maxf(0.0, restart_cd - dt)
	var just_started_frz := false
	# 狂暴前 1 秒「炉火蓄势」：先走预热计时（放在挥锤结算前，杜绝触发当帧被 dt 多扣），结束才开启完整免碎时长
	if frenzy_warmup_t > 0.0:
		frenzy_warmup_t = maxf(0.0, frenzy_warmup_t - dt)
		if frenzy_warmup_t <= 0.0:
			frenzy_warmup_t = 0.0
			frenzy_t = frenzy_duration()
			frenzy_count += 1
			just_started_frz = true
			auto_cd = maxf(auto_cd, 0.12)
			events.append({"type": "frenzy_start", "duration": frenzy_t})
	if not on_table and not offer_open and restart_cd <= 0.0 and frenzy_warmup_t <= 0.0 and not (auto_on and auto_unlocked):
		start_pot()

	if swing_t > 0.0:
		swing_t = maxf(0.0, swing_t - dt)
		if swing_t <= 0.0:
			var outc := pending_outcome
			pending_outcome = ""
			_resolve(outc)

	if frenzy_t > 0.0 and not just_started_frz:
		frenzy_t = maxf(0.0, frenzy_t - dt)
		if frenzy_t <= 0.0:
			frenzy_t = 0.0
			events.append({"type": "frenzy_end"})

	if auto_on and auto_unlocked and not offer_open and frenzy_warmup_t <= 0.0 and not just_started_frz:
		auto_cd = maxf(0.0, auto_cd - dt)
		if auto_cd <= 0.0:
			if on_table:
				if swing_t <= 0.0:
					var br_now := float(prob_percents()[0])
					var should_cash: bool = (level >= auto_target or (br_now >= 24.0 and level >= 3) or fatigue_pct() >= 15.0 or not can_strike())
					if should_cash:
						if can_cash_out():
							cash_out(true)
							auto_cd = 0.32
					else:
						stance = 1 if (level >= auto_target - 1 and br_now >= 18.0) else 0
						request_strike()
						auto_cd = AUTO_INTERVAL * (0.45 if in_frenzy() else 1.0)
			elif restart_cd <= 0.0:
				start_pot()
				auto_cd = 0.28

func _resolve(outc: String) -> void:
	strikes += 1
	# 狂暴只免「碎」：weights_dict 已把碎率置 0，其余权重等比放大；force_queue 强塞 break 也兜底免疫
	if in_frenzy() and outc == "break":
		outc = "hold"
	if heat_guard_hits > 0:
		heat_guard_hits -= 1

	strikes_in_pot += 1

	match outc:
		"up":
			if level < m_table.size() - 1:
				level += 1
			combo_streak += 1
			_sync_value()
			events.append({"type": "result", "outcome": "up", "level": level, "value": value, "combo": combo_streak})
		"great":
			level = mini(m_table.size() - 1, level + 2)
			combo_streak += 2
			_sync_value()
			events.append({"type": "result", "outcome": "great", "level": level, "value": value, "combo": combo_streak})
		"hold":
			# 「稳」不断连锋、不叠层，估值不变（无暗乘区）
			_sync_value()
			events.append({"type": "result", "outcome": "hold", "level": level, "value": value, "combo": combo_streak})
		"down":
			level = maxi(0, level - 1)
			combo_streak = 0
			_sync_value()
			events.append({"type": "result", "outcome": "down", "level": level, "value": value, "combo": 0})
		"break":
			_handle_break()
			return

	if rage_hits > 0:
		rage_hits -= 1

	max_level_reached = maxi(max_level_reached, level)
	best_level = maxi(best_level, level)
	_check_level_bounty()
	_check_unlocks()

	if frenzy_unlocked and not frenzy_used:
		var dc := 0
		match outc:
			"up": dc = 1
			"great": dc = 3
			"hold", "hold_up": dc = 0
			"down": dc = -1
		charge = clampi(charge + dc, 0, fatigue_need())
		if charge >= fatigue_need():
			charge = 0
			frenzy_used = true
			frenzy_warmup_t = FRENZY_WARMUP
			events.append({"type": "frenzy_warmup", "duration": FRENZY_WARMUP})

func _handle_break() -> void:
	var lv := level
	_sync_value()
	var val_before := value
	var back := maxf(1.0, roundf(stake * break_ratio()))
	bank = minf(bank + back, MAX_CAP)
	var h_lv := clampi(relic("cap_heat"), 0, 3)
	if h_lv > 0:
		heat_charge_pending = int([0, 5, 8, 11][h_lv])
		heat_guard_hits_pending = int([0, 4, 6, 8][h_lv])
	else:
		heat_charge_pending = 0
		heat_guard_hits_pending = 0
	on_table = false
	stake = 0.0
	level = 0
	extra_mult = 1.0
	value = 0.0
	strikes_in_pot = 0
	combo_streak = 0
	charge = 0
	rage_hits = 0
	heat_guard_hits = 0
	swing_t = 0.0
	frenzy_t = 0.0
	frenzy_warmup_t = 0.0
	restart_cd = RESTART_TIME
	breaks += 1
	if relic("rage") > 0:
		rage_pending = 4 * relic("rage")
	events.append({"type": "break", "level": lv, "lost": val_before, "back": back, "heat_c": heat_charge_pending, "heat_g": heat_guard_hits_pending})

func _check_level_bounty() -> void:
	if level <= _bounty_best:
		return
	_bounty_best = level
	# 冲级小彩头：按胚价给，封顶底粗铜胚价 2 倍/级，纯添头不滚雪球
	var bounty := minf(stake * 0.02, 100.0) * float(level)
	bank = minf(bank + bounty, MAX_CAP)
	events.append({"type": "bounty", "level": level, "amount": bounty})

func _check_unlocks() -> void:
	for i in 5:
		tier_unlocked[i] = true
	if not stance_unlocked and cashout_count >= 1:
		stance_unlocked = true
		events.append({"type": "unlock", "key": "stance", "text": "解锁【锤势切换】！点底部胶囊、右键或 Tab：搏锤冲级快，稳锤更抗碎。"})
	if not stake_unlocked and cashout_count >= 2:
		stake_unlocked = true
		events.append({"type": "unlock", "key": "stake", "text": "解锁【器图谱】！点底部胶囊或按 M：神兵/金玉/法宝/瑞兽/重器 5 类宝贝免费换着打！"})
	if not refine_unlocked and cashout_count >= 5:
		refine_unlocked = true
		events.append({"type": "unlock", "key": "refine", "text": "解锁【炉品升品】！按 M 打开器图谱，点上方「升品」让每炉本钱翻倍！"})
	if not craft_unlocked and cashout_count >= 8:
		craft_unlocked = true
		events.append({"type": "unlock", "key": "craft", "text": "解锁【秘技强化】！按 F 打开「符牌与强化」面板，花文钱永久升级千锤精锻、恒温炉膛与狂暴延烧。"})
	if not treasure_unlocked and cashout_count >= 10:
		treasure_unlocked = true
		events.append({"type": "unlock", "key": "treasure", "text": "右侧【珍宝阁】开张！请回镇店之宝提升金铺实力。"})
	if not frenzy_unlocked and max_level_reached >= 5:
		frenzy_unlocked = true
		charge = maxi(charge, 4)
		events.append({"type": "unlock", "key": "frenzy", "text": "解锁【狂暴充能槽】！升+1、暴+3 攒满进入免碎狂暴；收手最多留 7 格充能、爆炉清 0。"})
	if not tickets_unlocked and cashout_count >= 20:
		tickets_unlocked = true
		relic_tickets += 2
		events.append({"type": "unlock", "key": "tickets", "text": "解锁【符牌三选一】！赠 2 张兑换券，按 F 或点左上「符牌与强化」抽符牌（每种最多 3 级）。"})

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
			return "炉子歇一口气，新胚马上上桌……"
		if strikes_in_pot >= 3:
			return "本炉已锤 %d 次，炉温升高容易裂！收手开新炉就清零。" % strikes_in_pot
		if value <= stake:
			return "按【空格】锤它！涨了就按【回车 / S】或点绿色按钮收钱落袋。"
		return "涨啦！点绿色【收手拿钱】或按【回车 / S】——落袋才归你。"
	return ""

func drain_events() -> Array:
	var out := events.duplicate()
	events.clear()
	return out

# ---------------- 本局整局存档序列化（双端通用 user://gunlu_run.cfg） ----------------
const SAVE_INT_FIELDS := ["next_tier", "sel_tier", "level", "stance", "strikes_in_pot", "charge", "rage_hits", "rage_pending", "tickets", "cashout_count", "max_level_reached", "best_level", "relic_tickets", "treasures_bought", "auto_target", "strikes", "breaks", "guard_saves", "frenzy_count", "bailouts", "_bounty_best", "heat_charge_pending", "heat_guard_hits_pending", "heat_guard_hits", "combo_streak"]
const SAVE_FLOAT_FIELDS := ["bank", "stake", "extra_mult", "value", "frenzy_t", "frenzy_warmup_t", "lifetime_earned", "best_value"]
const SAVE_BOOL_FIELDS := ["on_table", "frenzy_used", "stance_unlocked", "stake_unlocked", "frenzy_unlocked", "tickets_unlocked", "craft_unlocked", "refine_unlocked", "treasure_unlocked", "offer_open", "phase_one_done", "game_won", "auto_unlocked", "auto_on"]

func to_save_dict() -> Dictionary:
	var d := {"ver": 2, "bet_mode": int(bet_mode)}
	for k in SAVE_INT_FIELDS:
		d[k] = int(get(k))
	for k in SAVE_FLOAT_FIELDS:
		d[k] = float(get(k))
	for k in SAVE_BOOL_FIELDS:
		d[k] = bool(get(k))
	d["tier_unlocked"] = [true, true, true, true, true]
	d["tier_rank"] = [int(tier_rank[0]), int(tier_rank[0]), int(tier_rank[0]), int(tier_rank[0]), int(tier_rank[0])]
	d["offer_choices"] = offer_choices.duplicate()
	d["owned_treasures"] = owned_treasures.duplicate()
	d["craft"] = craft.duplicate(true)
	d["relics"] = relics.duplicate(true)
	return d


func apply_save_dict(d: Dictionary) -> bool:
	var ver_in := int(d.get("ver", 0))
	if ver_in != 1 and ver_in != 2:
		return false
	var b_v = d.get("bank", -1)
	if not (b_v is float or b_v is int):
		return false
	var bank_chk := float(b_v)
	if bank_chk != bank_chk or bank_chk < 0.0:
		return false
	for k in SAVE_INT_FIELDS:
		set(k, int(d.get(k, get(k))))
	for k in SAVE_FLOAT_FIELDS:
		set(k, float(d.get(k, get(k))))
	for k in SAVE_BOOL_FIELDS:
		set(k, bool(d.get(k, get(k))))
	bet_mode = 1
	for i in 5:
		tier_unlocked[i] = true
	var tr_v = d.get("tier_rank", null)
	if tr_v is Array and (tr_v as Array).size() == 5:
		var rk_max := 0
		for i in 5:
			rk_max = maxi(rk_max, int((tr_v as Array)[i]))
		if ver_in == 2:
			rk_max = clampi(int((tr_v as Array)[0]), 0, MAX_RANK)
		else:
			rk_max = clampi(rk_max, 0, MAX_RANK)
		for i in 5:
			tier_rank[i] = rk_max
	var ot_v = d.get("owned_treasures", null)
	if ot_v is Array and (ot_v as Array).size() == 8:
		for i in 8:
			owned_treasures[i] = bool((ot_v as Array)[i])
	var oc_v = d.get("offer_choices", null)
	if oc_v is Array:
		offer_choices = []
		for oc in (oc_v as Array):
			var ocs := String(oc)
			if ver_in == 1 and ocs == "lucky":
				ocs = "cap_sh"
			elif ver_in == 1 and ocs == "guard":
				ocs = "cap_heat"
			if RELIC_POOL.has(ocs) and not offer_choices.has(ocs):
				offer_choices.append(ocs)
	craft = {"value": 0, "fatigue": 0, "frz_ext": 0}
	var cr_v = d.get("craft", null)
	if cr_v is Dictionary:
		for ck in (cr_v as Dictionary).keys():
			var cks := String(ck)
			if CRAFT_INFO.has(cks):
				craft[cks] = clampi(int((cr_v as Dictionary)[ck]), 0, int(CRAFT_INFO[cks]["max"]))
	var rl_v = d.get("relics", null)
	if rl_v is Dictionary:
		relics = {}
		var rd: Dictionary = rl_v
		for rid in rd.keys():
			var rids := String(rid)
			if ver_in == 1 and rids == "lucky":
				rids = "cap_sh"
			elif ver_in == 1 and rids == "guard":
				rids = "cap_heat"
			if RELIC_POOL.has(rids):
				relics[rids] = mini(MAX_RELIC_LV, maxi(int(relics.get(rids, 0)), int(rd[rid])))
	next_tier = clampi(next_tier, 0, 4)
	sel_tier = clampi(sel_tier, 0, 4)
	auto_target = clampi(auto_target, 1, 30)
	# 清理运行时临时状态，防读档卡挥锤或重复结算
	swing_t = 0.0
	swing_total = SWING_TIME
	pending_outcome = ""
	restart_cd = 0.0
	auto_cd = 0.2
	events.clear()
	force_queue.clear()
	if offer_open and offer_choices.is_empty():
		offer_open = false
	if on_table and stake <= 0.0:
		stake = maxf(1.0, raw_stake_for(sel_tier, 1))
	_sync_value()
	if not on_table and not offer_open:
		start_pot()
	events.clear()
	return true
