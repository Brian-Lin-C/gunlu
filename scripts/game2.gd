extends Control

# 《滚炉 V0.3》明亮干净 2D 主界面 —— 固定胚价分档 + 连锤疲劳 + 锤势博弈 + 慢速有力挥锤
# 设计参考：ForgeTax 的铁砧概率板 + CloverPit 的局内主动微决策，画面克制不堆要素

const Econ2 = preload("res://scripts/econ2.gd")
const SfxScript = preload("res://scripts/sfx.gd")

# 5 档材质 x 5 阶器型 = 25 张精修统一画风立绘（WebP 小体积）
const INGOT_ART: Array = [
	["res://art/ingot_m0_s0.webp", "res://art/ingot_m0_s1.webp", "res://art/ingot_m0_s2.webp", "res://art/ingot_m0_s3.webp", "res://art/ingot_m0_s4.webp"],
	["res://art/ingot_m1_s0.webp", "res://art/ingot_m1_s1.webp", "res://art/ingot_m1_s2.webp", "res://art/ingot_m1_s3.webp", "res://art/ingot_m1_s4.webp"],
	["res://art/ingot_m2_s0.webp", "res://art/ingot_m2_s1.webp", "res://art/ingot_m2_s2.webp", "res://art/ingot_m2_s3.webp", "res://art/ingot_m2_s4.webp"],
	["res://art/ingot_m3_s0.webp", "res://art/ingot_m3_s1.webp", "res://art/ingot_m3_s2.webp", "res://art/ingot_m3_s3.webp", "res://art/ingot_m3_s4.webp"],
	["res://art/ingot_m4_s0.webp", "res://art/ingot_m4_s1.webp", "res://art/ingot_m4_s2.webp", "res://art/ingot_m4_s3.webp", "res://art/ingot_m4_s4.webp"],
]
const STAGE_MIN_LV := [0, 3, 6, 10, 15]
const STAGE_NAMES := ["粗锻坯料", "精锻方锭", "百炼宝锭", "华饰重宝", "传世神品"]
const INGOT_STAGE_LABELS: Array = [
	["粗铜料", "精铜锭", "铜元宝", "鎏金铜宝", "赤铜龙玺"],
	["粗银料", "精银锭", "银元宝", "鎏金银宝", "白银龙玺"],
	["粗金料", "精金锭", "金元宝", "鎏金重宝", "盘龙金玺"],
	["赤金料", "赤金方锭", "赤金宝盆", "红宝金尊", "赤金帝玺"],
	["翡翠料", "翡翠方章", "翡翠宝盆", "金镶翠宝", "帝王龙玺"],
]
const TIER_SHORT := ["铜坯", "银锭", "金坯", "赤玺", "玉玺"]

static func _stage_for_level(lv: int) -> int:
	if lv >= 15:
		return 4
	if lv >= 10:
		return 3
	if lv >= 6:
		return 2
	if lv >= 3:
		return 1
	return 0

# INGOT_LAYOUT_BEGIN（离线生成：每项 [box_w, box_h, pv_x, pv_y]，使可见底落在 y=452、可见中心 x 落在 640）
const INGOT_LAYOUT := [
	Vector4(196, 150, 97.28, 142.0), Vector4(210, 164, 104.26, 158.0), Vector4(226, 176, 112.64, 140.0), Vector4(240, 186, 121.27, 172.0), Vector4(254, 198, 139.39, 195.0),
	Vector4(196, 150, 97.68, 140.0), Vector4(210, 164, 104.26, 159.0), Vector4(226, 176, 112.4, 142.0), Vector4(240, 186, 119.27, 156.0), Vector4(254, 198, 137.41, 197.0),
	Vector4(196, 150, 97.49, 145.0), Vector4(210, 164, 104.42, 161.0), Vector4(226, 176, 113.06, 143.0), Vector4(240, 186, 119.58, 154.0), Vector4(254, 198, 133.28, 197.0),
	Vector4(196, 150, 97.4, 146.0), Vector4(210, 164, 104.35, 157.0), Vector4(226, 176, 112.56, 140.0), Vector4(240, 186, 119.62, 175.0), Vector4(254, 198, 136.63, 197.0),
	Vector4(196, 150, 99.38, 137.0), Vector4(210, 164, 104.7, 162.0), Vector4(226, 176, 112.73, 147.0), Vector4(240, 186, 119.69, 173.0), Vector4(254, 198, 136.63, 197.0),
]
# INGOT_LAYOUT_END

const INGOT_SHADER_CODE := """shader_type canvas_item;

// 胚子锤炼质感反馈 shader（轻量、Web 兼容）：
// - 外描边金晕：等级越高越亮越宽，不遮住立绘材质细节
// - 抛光金光扫掠：每次真正 +1/+2 级时一道柔金高光斜带扫过表面
// - 暖金微升 + 落锤亮闪

uniform float u_glow_strength : hint_range(0.0, 1.5) = 0.0;
uniform vec4 u_glow_color : source_color = vec4(1.0, 0.78, 0.22, 1.0);
uniform float u_glow_radius : hint_range(0.5, 8.0) = 2.5;
uniform vec2 u_texel_size = vec2(0.003, 0.003);
uniform float u_sweep_pos : hint_range(-1.0, 2.5) = -1.0;
uniform float u_sweep_alpha : hint_range(0.0, 1.0) = 0.0;
uniform float u_flash : hint_range(0.0, 1.0) = 0.0;
uniform float u_warmth : hint_range(0.0, 1.0) = 0.0;
uniform float u_time = 0.0;
uniform float u_royal_flow : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);

	// 外描边光晕（仅在本体透明外侧计算，避免污染材质本身）
	vec4 glow_col = vec4(u_glow_color.rgb, 0.0);
	if (u_glow_strength > 0.001 && c.a < 0.995) {
		float n_a = 0.0;
		for (int i = 0; i < 8; i++) {
			float ang = float(i) * 0.785398163;
			vec2 dir = vec2(cos(ang), sin(ang)) * u_texel_size * u_glow_radius;
			float a1 = texture(TEXTURE, UV + dir).a;
			float a2 = texture(TEXTURE, UV + dir * 0.5).a * 0.85;
			n_a = max(n_a, max(a1, a2));
		}
		glow_col.a = clamp(n_a * (1.0 - c.a) * u_glow_strength * 0.9, 0.0, 0.82);
	}

	// 主体材质提亮与命中微闪
	vec3 body = c.rgb * (1.0 + u_warmth * 0.13) + vec3(1.0, 0.94, 0.75) * u_flash * 0.28;

	// 最高形态专属：双层缓慢流动的鎏金光纹 + 温润呼吸 + 宝珠星芒
	if (u_royal_flow > 0.001) {
		float w1 = sin((UV.x * 1.45 - UV.y * 0.85) * 15.0 + u_time * 1.65);
		float w2 = sin((UV.x * 0.85 + UV.y * 1.35) * 12.0 - u_time * 1.25);
		float ribbon = smoothstep(0.62, 0.98, w1) * 0.65 + smoothstep(0.70, 1.0, w2) * 0.35;
		float breath = 0.5 + 0.5 * sin(u_time * 2.1);
		body = body * (1.0 + u_royal_flow * breath * 0.06) + vec3(1.0, 0.89, 0.42) * ribbon * u_royal_flow * 0.22;
		// 顶珠柔和十字星光（缓慢明灭）
		vec2 sp = (UV - vec2(0.50, 0.13)) * vec2(1.0, 1.0);
		float cross = exp(-abs(sp.x) * 75.0) * exp(-abs(sp.y) * 24.0) + exp(-abs(sp.y) * 75.0) * exp(-abs(sp.x) * 24.0);
		float pulse = 0.55 + 0.45 * sin(u_time * 2.8);
		body += vec3(1.0, 0.96, 0.72) * cross * pulse * u_royal_flow * 0.45;
		glow_col.rgb = mix(glow_col.rgb, vec3(1.0, 0.90, 0.48), u_royal_flow * breath * 0.6);
	}

	// 抛光扫掠光带（只在胚子表面内出现）
	float diag = UV.x * 0.62 + UV.y * 0.88;
	float band = smoothstep(0.11, 0.0, abs(diag - u_sweep_pos));
	body += (u_glow_color.rgb * 0.55 + vec3(1.0) * 0.45) * band * u_sweep_alpha * 0.55;

	vec4 main_col = vec4(clamp(body, 0.0, 1.0), c.a);
	COLOR = mix(glow_col, main_col, c.a);
}
"""

# 5 档胚料专属视觉主题色（火花 / 名称 / 徽章 / 台面环色，克制点缀不糊屏）
const TIER_FX := [
	{"star": Color(1.0, 0.60, 0.16), "star2": Color(1.0, 0.86, 0.36), "label": Color(0.66, 0.30, 0.05), "name": Color(0.50, 0.25, 0.12), "ring": Color(0.88, 0.52, 0.22)},
	{"star": Color(0.24, 0.56, 1.0), "star2": Color(0.72, 0.88, 1.0), "label": Color(0.14, 0.34, 0.66), "name": Color(0.18, 0.33, 0.50), "ring": Color(0.50, 0.68, 0.92)},
	{"star": Color(1.0, 0.72, 0.06), "star2": Color(1.0, 0.92, 0.48), "label": Color(0.78, 0.48, 0.04), "name": Color(0.62, 0.39, 0.05), "ring": Color(0.92, 0.70, 0.22)},
	{"star": Color(0.96, 0.20, 0.20), "star2": Color(1.0, 0.56, 0.10), "label": Color(0.78, 0.16, 0.16), "name": Color(0.66, 0.17, 0.17), "ring": Color(0.88, 0.36, 0.28)},
	{"star": Color(0.06, 0.76, 0.42), "star2": Color(0.46, 0.96, 0.66), "label": Color(0.05, 0.56, 0.32), "name": Color(0.07, 0.45, 0.28), "ring": Color(0.26, 0.76, 0.48)},
]

const INK := Color(0.18, 0.16, 0.20)
const INK_SOFT := Color(0.42, 0.39, 0.38)
const PAPER := Color(1.0, 0.992, 0.965)
const PAPER_WARM := Color(0.99, 0.965, 0.90)
const GOLD := Color(0.95, 0.69, 0.14)
const GOLD_DARK := Color(0.76, 0.48, 0.06)
const GOLD_BORDER := Color(0.88, 0.73, 0.42)
const BORDER_SOFT := Color(0.90, 0.86, 0.78)
const RED := Color(0.93, 0.27, 0.28)
const ORANGE := Color(0.95, 0.58, 0.10)
const GREY := Color(0.55, 0.60, 0.65)
const GREEN := Color(0.13, 0.72, 0.36)
const PINK := Color(0.90, 0.27, 0.60)

# 关键矩形（固定 1280x720 坐标，便于点击测试与精确排布）
const RECT_FORGE := Rect2(292, 518, 340, 74)
const RECT_CASH := Rect2(648, 518, 340, 74)
const RECT_STANCE := Rect2(292, 604, 198, 38)
const RECT_STAKE_PILL := Rect2(498, 604, 490, 38)
const RECT_STAKE_MINUS := Rect2(506, 609, 30, 28)
const RECT_STAKE_PLUS := Rect2(542, 609, 30, 28)
const RECT_TIER_UNLOCK := Rect2(800, 609, 180, 28)
const RECT_LEFT_PANEL := Rect2(62, 114, 210, 536)
const RECT_SHOP := Rect2(76, 158, 182, 104)
const RECT_RIGHT_PANEL := Rect2(1004, 114, 214, 538)
const RECT_AUTO_SWITCH := Rect2(1018, 560, 186, 38)
const RECT_AUTO_TARGET := Rect2(1018, 602, 186, 36)
const RECT_SOUND := Rect2(1024, 22, 88, 42)
const RECT_HELP := Rect2(1122, 22, 104, 42)

var econ = null
var sfx: Node = null
var f_reg: Font = null
var f_bold: Font = null

var tex_tiers: Array = []
var tex_ingots: Array = []
var item_mat: ShaderMaterial = null
var _polish_sweep_t := 0.0
var _hit_flash_t := 0.0
var _stage_ring_t := 0.0
var _orbit_t := 0.0
var _royal_time := 0.0
var _royal_flow_val := 0.0
var _last_form_stage := -1
var _prev_frame_level := 0
var tex_hammer: Texture2D = null
var tex_velvet_pad: Texture2D = null
var tex_coin: Texture2D = null
var tex_lock: Texture2D = null
var tex_bolt: Texture2D = null
var tex_gift: Texture2D = null
var tex_treasures: Array = []

# 控件引用
var bank_card: Panel = null
var lbl_bank_num: Label = null
var lbl_bank_cap: Label = null
var header_center_box: Control = null
var lbl_title: Label = null
var lbl_subtitle: Label = null
var top_goal_icons: Array = []
var lbl_top_goal: Label = null
var lbl_sound: Label = null

var board_panel: Panel = null
var lbl_item_name: Label = null
var lbl_level_badge: Label = null
var lbl_val_cap: Label = null
var lbl_value: Label = null
var lbl_profit: Label = null
var frenzy_row: Control = null
var lbl_frenzy_cap: Label = null
var frenzy_pips: Array = []
var prob_bar: Control = null
var prob_labels: Array = []

var item_tex: TextureRect = null
var hammer_tex: TextureRect = null
var lbl_under_item: Label = null
var forge_btn: Panel = null
var lbl_forge_main: Label = null
var lbl_forge_sub: Label = null
var cash_btn: Panel = null
var lbl_cash_main: Label = null
var lbl_cash_sub: Label = null

var stance_box: Control = null
var stance_pill: Panel = null
var lbl_stance: Label = null
var stake_box: Control = null
var lbl_stake: Label = null
var tier_unlock_panel: Panel = null
var lbl_tier_unlock: Label = null
var lbl_bottom: Label = null
var bottom_pill: Panel = null

# 左侧赌具栏
var left_panel: Panel = null
var lbl_ticket_badge: Label = null
var lbl_left_hint: Label = null
var relic_slot_panels: Array = []
var relic_slot_labels: Array = []
var relic_slot_icons: Array = []
var left_tip_lbl: Label = null
var shop_btn_panel: Panel = null
var auto_sw_panel: Panel = null

# 右侧珍宝阁
var right_panel: Panel = null
var treasure_panels: Array = []
var treasure_icons: Array = []
var treasure_name_lbls: Array = []
var treasure_price_lbls: Array = []
var treasure_perk_lbls: Array = []
var lbl_auto_switch: Label = null
var lbl_auto_target: Label = null
var auto_box: Control = null

# 浮层
var offer_overlay: Control = null
var offer_name_lbls: Array = []
var offer_desc_lbls: Array = []
var offer_icon_rects: Array = []
var offer_card_rects: Array = []
var offer_cancel_rect := Rect2(540, 566, 200, 40)
var help_overlay: Control = null
var help_rule_lbls: Array = []
var help_close_rect := Rect2(540, 520, 200, 52)
var win_overlay: Control = null
var win_continue_rect := Rect2(360, 510, 260, 60)
var win_restart_rect := Rect2(660, 510, 260, 60)
var win_shown := false

# 特效与动画状态
var fx_layer: Node2D = null
var particles: Array = []
var _hit_float: Label = null
var _bank_float: Label = null
var _hit_float_t := 0.0
var _bank_float_t := 0.0
var tex_icons: Dictionary = {}
var _item_squash := 0.0
var _item_pop := 1.0
var _last_tier := -1
var _last_fx_tier := -1
var level_badge_bg: Panel = null
var mat_plate_node: Node2D = null
var _plate_ring_col := Color(0.88, 0.73, 0.42)
var _hammer_rebound := 0.0
var _hammer_hold := 0.0
var _cur_head_pos := Vector2(748, 302)
var _cur_angle := -0.4189
var _layout_idx := 0
var _value_shown := 0.0
var _bank_shown := 0.0
var _press_anim: Dictionary = {}
var _toast_text := ""
var _toast_t := 0.0
var _t := 0.0
var _shake := 0.0

# 测试与捕获模式
var capture_mode := false
var capture_freeze := false
var autotest_mode := false
var help_open := false
var _sc_pass := 0
var _sc_fail: Array = []

class ProbBar extends Control:
	var p: Array = [0, 5, 22, 61, 12]
	var cols: Array = []
	func _draw() -> void:
		if cols.is_empty():
			return
		var w := size.x
		var h := size.y
		# 奶油色细凹槽底
		var bg_sb := StyleBoxFlat.new()
		bg_sb.bg_color = Color(0.86, 0.83, 0.76)
		bg_sb.set_corner_radius_all(int(h * 0.5))
		draw_style_box(bg_sb, Rect2(Vector2.ZERO, Vector2(w, h)))
		# 逐段圆角珐琅块，段间细奶油缝，顶部带一道柔光
		var gap := 2.0
		var x := 2.0
		var usable := w - 4.0
		for i in 5:
			var seg_w := maxf(0.0, usable * float(p[i]) / 100.0 - (gap if float(p[i]) > 0 else 0.0))
			if seg_w > 1.5:
				var sb := StyleBoxFlat.new()
				sb.bg_color = cols[i]
				sb.set_corner_radius_all(int(min(seg_w * 0.5, (h - 4.0) * 0.5)))
				draw_style_box(sb, Rect2(Vector2(x, 3.0), Vector2(seg_w, h - 6.0)))
				# 顶面高光
				if seg_w > 8.0:
					draw_rect(Rect2(x + 4.0, 4.5, seg_w - 8.0, 2.2), Color(1, 1, 1, 0.28))
			x += seg_w + (gap if float(p[i]) > 0 else 0.0)

class FxCanvas extends Node2D:
	var particles: Array = []
	var coin_tex: Texture2D = null
	var arc_alpha := 0.0
	var arc_prog := 0.0
	var orbit_count := 0
	var orbit_t := 0.0
	var ring_t := 0.0
	var orbit_col := Color(1.0, 0.8, 0.25)
	func _draw() -> void:
		# 进阶金色扩散冲击环
		if ring_t > 0.01:
			var rp := 1.0 - ring_t / 0.52
			draw_set_transform(Vector2(640, 426), 0.0, Vector2(1.0, 0.52))
			draw_arc(Vector2.ZERO, lerpf(72.0, 205.0, rp), 0.0, TAU, 48, Color(1.0, 0.82, 0.28, (1.0 - rp) * 0.85), lerpf(6.0, 1.5, rp), true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 随等级增多的环绕小金星（椭圆轨道公转，少而精）
		if orbit_count > 0:
			for i in orbit_count:
				var a := orbit_t * 1.15 + float(i) * TAU / float(orbit_count)
				var p := Vector2(640.0 + cos(a) * 128.0, 426.0 + sin(a) * 50.0)
				var r := 6.0
				var pts := PackedVector2Array()
				for k in 8:
					var rr := r if k % 2 == 0 else r * 0.36
					pts.append(p + Vector2(cos(float(k) * PI / 4.0 + orbit_t), sin(float(k) * PI / 4.0 + orbit_t)) * rr)
				draw_colored_polygon(pts, Color(orbit_col.r, orbit_col.g, orbit_col.b, 0.92))
				draw_circle(p, 2.0, Color(1.0, 0.97, 0.85, 0.95))
		if arc_alpha > 0.01:
			# 挥锤破风弧光：以挥锤轨迹圆心画一段极淡暖金弧
			var center := Vector2(730, 286)
			var a0 := lerpf(-1.95, -1.55, arc_prog)
			var a1 := lerpf(-1.35, -0.35, arc_prog)
			draw_arc(center, 128.0, a0, a1, 24, Color(1.0, 0.86, 0.36, arc_alpha * 0.55), 7.0, true)
			draw_arc(center, 128.0, lerpf(a0, a1, 0.2), a1, 20, Color(1.0, 0.97, 0.82, arc_alpha * 0.75), 3.0, true)
		for p in particles:
			var a := float(p.get("alpha", 1.0))
			var pos: Vector2 = p["pos"]
			if String(p["kind"]) == "spark":
				var sp_col: Color = p.get("col", Color(1.0, 0.8, 0.2, 1.0))
				sp_col.a = a
				var sv: Vector2 = p.get("vel", Vector2.ZERO)
				var dir := sv.normalized() if sv.length() > 1.0 else Vector2(0.0, -1.0)
				var seg_len := clampf(sv.length() * 0.032, 5.0, 22.0)
				var w_sp := float(p.get("w", 3.0))
				draw_line(pos, pos - dir * seg_len, Color(sp_col.r, sp_col.g, sp_col.b, sp_col.a * 0.35), w_sp + 2.4, true)
				draw_line(pos, pos - dir * (seg_len * 0.78), sp_col, w_sp, true)
			elif String(p["kind"]) == "coin":
				var s := float(p.get("size", 16.0))
				draw_texture_rect(coin_tex, Rect2(pos - Vector2(s, s), Vector2(s * 2.0, s * 2.0)), false, Color(1, 1, 1, a))
			elif String(p["kind"]) == "shard":
				var s2 := float(p.get("size", 8.0))
				var col: Color = p.get("col", Color(1.0, 0.8, 0.2, 1.0))
				col.a = a
				draw_rect(Rect2(pos - Vector2(s2, s2 * 0.6), Vector2(s2 * 2.0, s2 * 1.2)), col, true)
			else:
				var r := float(p.get("size", 8.0))
				var c: Color = p.get("col", Color(1.0, 0.88, 0.3, 1.0))
				c.a = a
				var pts := PackedVector2Array()
				for k in 8:
					var rr := r if k % 2 == 0 else r * 0.35
					var ang := float(k) * PI / 4.0
					pts.append(pos + Vector2(cos(ang), sin(ang)) * rr)
				draw_colored_polygon(pts, c)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	f_reg = load("res://fonts/ui_regular.otf")
	f_bold = load("res://fonts/ui_bold.otf")
	_load_textures()

	sfx = SfxScript.new()
	add_child(sfx)
	econ = Econ2.new(0)
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)

	_build_scene()

	var args := OS.get_cmdline_user_args()
	if "--capture" in args:
		capture_mode = true
		call_deferred("_run_capture")
	elif "--autotest" in args:
		autotest_mode = true
		call_deferred("_run_autotest")

func _load_textures() -> void:
	for row in INGOT_ART:
		var line: Array = []
		for p in row:
			line.append(load(String(p)))
		tex_ingots.append(line)
	tex_tiers = tex_ingots[0]
	var sh := Shader.new()
	sh.code = INGOT_SHADER_CODE
	item_mat = ShaderMaterial.new()
	item_mat.shader = sh
	tex_hammer = load("res://art/hammer_v4.png")
	tex_velvet_pad = load("res://art/velvet_pad.png")
	tex_coin = load("res://art/icon_coin_gold.png")
	tex_lock = load("res://art/icon_lock.png")
	tex_bolt = load("res://art/icon_bolt.png")
	tex_gift = load("res://art/icon_gift.png")
	tex_icons = {"star_badge": load("res://art/icon_star_badge.png"), "shield": load("res://art/icon_shield.png"), "clover": load("res://art/icon_clover.png"), "coin": tex_coin, "copper": load("res://art/icon_coin_copper.png"), "flame": load("res://art/icon_flame.png")}
	for i in 4:
		tex_treasures.append(load(String(Econ2.TREASURES[i]["art"])))

func sb_style(bg: Color, border: Color, bw := 2, radius := 16, shadow := true, lip := 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = bw
	sb.border_width_top = bw
	sb.border_width_right = bw
	sb.border_width_bottom = maxi(bw, lip)
	sb.set_corner_radius_all(radius)
	if shadow:
		sb.shadow_color = Color(0.03, 0.14, 0.09, 0.16)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 4)
	return sb

func sb_clean(bg: Color, radius := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = 0
	sb.border_width_top = 0
	sb.border_width_right = 0
	sb.border_width_bottom = 0
	sb.set_corner_radius_all(radius)
	sb.shadow_size = 0
	return sb

func add_hl(parent: Node, r: Rect2, col: Color, radius := 7) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", sb_clean(col, radius))
	parent.add_child(p)
	return p

func add_panel(parent: Node, r: Rect2, bg: Color, border := BORDER_SOFT, radius := 16, shadow := true) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", sb_style(bg, border, 2, radius, shadow))
	parent.add_child(p)
	return p

func add_lbl(parent: Node, pos: Vector2, sz: Vector2, text: String, fsz: int, col: Color, bold := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.text = text
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", f_bold if bold else f_reg)
	l.add_theme_font_size_override("font_size", fsz)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func add_tex(parent: Node, pos: Vector2, sz: Vector2, tex: Texture2D) -> TextureRect:
	var t := TextureRect.new()
	t.position = pos
	t.size = sz
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t

func _build_scene() -> void:
	# 背景绒布桌面
	add_tex(self, Vector2.ZERO, Vector2(1280, 720), load("res://art/bg_workshop.jpg"))

	# 顶部钱袋卡片（奶油白底金边）
	bank_card = add_panel(self, Rect2(50, 14, 264, 62), PAPER, GOLD_BORDER, 16)
	add_tex(bank_card, Vector2(10, 9), Vector2(44, 44), tex_coin)
	lbl_bank_cap = add_lbl(bank_card, Vector2(58, 4), Vector2(196, 22), "钱袋（已落袋）", 13, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_bank_num = add_lbl(bank_card, Vector2(58, 24), Vector2(196, 36), "1,200", 27, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)

	# 顶部中间标题（解锁珍宝阁后切换成四宝进度）
	header_center_box = Control.new()
	header_center_box.position = Vector2(350, 10)
	header_center_box.size = Vector2(560, 70)
	header_center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(header_center_box)
	lbl_title = add_lbl(header_center_box, Vector2(0, 0), Vector2(560, 38), "滚  炉", 30, Color(1.0, 0.86, 0.48), true)
	lbl_title.add_theme_color_override("font_outline_color", Color(0.18, 0.12, 0.04, 0.85))
	lbl_title.add_theme_constant_override("outline_size", 6)
	lbl_subtitle = add_lbl(header_center_box, Vector2(0, 39), Vector2(560, 24), "趁热打铁 · 见好就收", 14, Color(0.97, 0.94, 0.84), true)
	lbl_subtitle.add_theme_color_override("font_outline_color", Color(0.06, 0.24, 0.15, 0.8))
	lbl_subtitle.add_theme_constant_override("outline_size", 4)
	lbl_top_goal = add_lbl(header_center_box, Vector2(0, 2), Vector2(560, 26), "集齐四件镇店之宝，盘下金铺", 15, Color(0.99, 0.95, 0.85), true)
	lbl_top_goal.add_theme_color_override("font_outline_color", Color(0.06, 0.24, 0.15, 0.85))
	lbl_top_goal.add_theme_constant_override("outline_size", 4)
	top_goal_icons.clear()
	for i in 4:
		var ic := add_tex(header_center_box, Vector2(146 + i * 70, 26), Vector2(56, 44), tex_treasures[i])
		ic.modulate = Color(1, 1, 1, 0.28)
		top_goal_icons.append(ic)
	lbl_top_goal.visible = false

	# 右上按钮
	var sb_btn = add_panel(self, RECT_SOUND, PAPER, BORDER_SOFT, 12)
	lbl_sound = add_lbl(sb_btn, Vector2.ZERO, sb_btn.size, "音效：开", 15, INK, true)
	var hb = add_panel(self, RECT_HELP, PAPER, BORDER_SOFT, 12)
	add_lbl(hb, Vector2.ZERO, hb.size, "玩法说明", 15, INK, true)

	# 顶部一体信息牌（价值 + 等级 + 狂暴槽 + 五档概率全部在这一块 142px 牌里）
	board_panel = add_panel(self, Rect2(296, 96, 688, 142), PAPER, GOLD_BORDER, 20)
	add_hl(board_panel, Rect2(24, 4, 640, 3), Color(1, 1, 1, 0.85), 2)
	lbl_item_name = add_lbl(board_panel, Vector2(20, 8), Vector2(180, 32), "粗铜坯", 22, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	level_badge_bg = Panel.new()
	var badge_bg := level_badge_bg
	badge_bg.position = Vector2(198, 10)
	badge_bg.size = Vector2(80, 30)
	badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_bg.add_theme_stylebox_override("panel", sb_style(Color(0.98, 0.86, 0.54), GOLD_DARK, 1, 15, false))
	board_panel.add_child(badge_bg)
	lbl_level_badge = add_lbl(badge_bg, Vector2.ZERO, badge_bg.size, "+0", 20, Color(0.35, 0.2, 0.04), true)

	frenzy_row = Control.new()
	frenzy_row.position = Vector2(522, 8)
	frenzy_row.size = Vector2(152, 48)
	frenzy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_panel.add_child(frenzy_row)
	lbl_frenzy_cap = add_lbl(frenzy_row, Vector2(0, 0), Vector2(150, 22), "狂暴 0/10", 13, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	frenzy_pips.clear()
	for i in Econ2.FRENZY_NEED:
		var pip := Panel.new()
		pip.position = Vector2(10 + i * 11, 26)
		pip.size = Vector2(9, 15)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_theme_stylebox_override("panel", sb_style(Color(0.9, 0.88, 0.82), Color(0.8, 0.76, 0.7), 1, 3, false))
		frenzy_row.add_child(pip)
		frenzy_pips.append(pip)
	frenzy_row.visible = false

	lbl_val_cap = add_lbl(board_panel, Vector2(20, 38), Vector2(60, 20), "", 12, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_value = add_lbl(board_panel, Vector2(18, 40), Vector2(386, 52), "100 文", 40, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_value.add_theme_color_override("font_color", Color(0.85, 0.52, 0.04))
	lbl_profit = add_lbl(board_panel, Vector2(398, 40), Vector2(106, 52), "本钱 100\n还没赚", 13, INK_SOFT, true, HORIZONTAL_ALIGNMENT_RIGHT)

	prob_bar = ProbBar.new()
	prob_bar.position = Vector2(22, 100)
	prob_bar.size = Vector2(644, 11)
	prob_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prob_bar.set("cols", [RED, ORANGE, GREY, GREEN, PINK])
	board_panel.add_child(prob_bar)
	prob_labels.clear()
	var short_names := ["碎", "伤", "维持", "升", "暴"]
	var pcols := [RED, ORANGE, GREY.darkened(0.12), GREEN.darkened(0.08), PINK]
	for i in 5:
		var lx := 18.0 + i * 132.0
		prob_labels.append(add_lbl(board_panel, Vector2(lx, 111), Vector2(126, 26), "%s 0%%" % short_names[i], 14, pcols[i], true))

	# 台面承托：香槟丝绒鎏金软垫 + 胚子底部柔和接触阴影（胚子稳稳坐进垫里）
	var pad_tex := add_tex(self, Vector2(640 - 162, 506 - 182), Vector2(324, 182), tex_velvet_pad)
	pad_tex.stretch_mode = TextureRect.STRETCH_SCALE
	pad_tex.modulate = Color(1, 1, 1, 0.98)

	var shadow_layer := Node2D.new()
	shadow_layer.position = Vector2(640, 450)
	shadow_layer.z_index = 0
	add_child(shadow_layer)
	shadow_layer.draw.connect(func() -> void:
		# 多层递减椭圆模拟柔焦接触阴影，随挤压轻微变宽
		var widen := 1.0 + 0.12 * _item_squash
		for k in 7:
			var rr := (92.0 - float(k) * 10.0) * widen
			var alpha := 0.028 + float(k) * 0.006
			shadow_layer.draw_set_transform(Vector2(0, 0), 0.0, Vector2(1.0, 0.30))
			shadow_layer.draw_circle(Vector2.ZERO, rr, Color(0.25, 0.14, 0.03, alpha))
			shadow_layer.draw_set_transform(Vector2(0, 0), 0.0, Vector2.ONE)
	)

	# 胚子精灵（点它也能锤！）
	item_tex = add_tex(self, Vector2(640 - 104.3, 452 - 166.0), Vector2(210, 168), tex_ingots[0][0])
	item_tex.material = item_mat
	item_tex.pivot_offset = Vector2(104.3, 166.0)
	hammer_tex = add_tex(self, Vector2(700, 220), Vector2(85, 212), tex_hammer)
	hammer_tex.stretch_mode = TextureRect.STRETCH_SCALE

	# 两个核心大按钮
	forge_btn = add_panel(self, RECT_FORGE, Color(1.0, 0.55, 0.16), Color(0.83, 0.37, 0.05), 20, true)
	forge_btn.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.55, 0.16), Color(0.80, 0.34, 0.04), 2, 20, true, 7))
	add_hl(forge_btn, Rect2(18, 7, 304, 13), Color(1, 1, 1, 0.20), 7)
	lbl_forge_main = add_lbl(forge_btn, Vector2(0, 8), Vector2(340, 38), "再锻一次", 28, Color(1, 1, 1), true)
	lbl_forge_main.add_theme_color_override("font_outline_color", Color(0.55, 0.22, 0.02, 0.8))
	lbl_forge_main.add_theme_constant_override("outline_size", 4)
	lbl_forge_sub = add_lbl(forge_btn, Vector2(0, 46), Vector2(340, 26), "成功可涨到 160 文", 14, Color(1.0, 0.97, 0.86), true)
	var key_cap1 := add_panel(forge_btn, Rect2(268, 11, 56, 23), Color(1, 1, 1, 0.90), Color(0.85, 0.55, 0.20), 7, false)
	add_lbl(key_cap1, Vector2.ZERO, key_cap1.size, "空格", 13, Color(0.64, 0.28, 0.04), true)

	cash_btn = add_panel(self, RECT_CASH, Color(0.16, 0.75, 0.40), Color(0.08, 0.48, 0.24), 20, true)
	cash_btn.add_theme_stylebox_override("panel", sb_style(Color(0.16, 0.75, 0.40), Color(0.06, 0.46, 0.22), 2, 20, true, 7))
	add_hl(cash_btn, Rect2(18, 7, 304, 13), Color(1, 1, 1, 0.20), 7)
	lbl_cash_main = add_lbl(cash_btn, Vector2(0, 8), Vector2(340, 38), "收手拿钱", 28, Color(1, 1, 1), true)
	lbl_cash_main.add_theme_color_override("font_outline_color", Color(0.03, 0.3, 0.13, 0.85))
	lbl_cash_main.add_theme_constant_override("outline_size", 4)
	lbl_cash_sub = add_lbl(cash_btn, Vector2(0, 46), Vector2(340, 26), "落袋 +100 文", 14, Color(0.92, 1.0, 0.94), true)
	var key_cap2 := add_panel(cash_btn, Rect2(240, 11, 84, 23), Color(1, 1, 1, 0.90), Color(0.24, 0.66, 0.36), 7, false)
	add_lbl(key_cap2, Vector2.ZERO, key_cap2.size, "回车 / S", 13, Color(0.06, 0.40, 0.19), true)

	# 锤势切换（开局就可用：搏锤冲级 / 稳锤保命）
	stance_box = Control.new()
	stance_box.position = Vector2.ZERO
	stance_box.size = Vector2(1280, 720)
	stance_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stance_box)
	stance_pill = add_panel(stance_box, RECT_STANCE, Color(1.0, 0.93, 0.80), Color(0.88, 0.56, 0.14), 19, false)
	lbl_stance = add_lbl(stance_pill, Vector2.ZERO, stance_pill.size, "锤势：搏锤", 17, Color(0.72, 0.36, 0.04), true)

	# 胚料档选择与解锁（第 1 次收手后解锁）
	stake_box = Control.new()
	stake_box.position = Vector2.ZERO
	stake_box.size = Vector2(1280, 720)
	stake_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stake_box)
	add_panel(stake_box, RECT_STAKE_PILL, PAPER, GOLD_BORDER, 19, false)
	var mn := add_panel(stake_box, RECT_STAKE_MINUS, Color(0.95, 0.91, 0.82), BORDER_SOFT, 8, false)
	add_lbl(mn, Vector2.ZERO, mn.size, "◀", 12, INK, true)
	var pl := add_panel(stake_box, RECT_STAKE_PLUS, Color(0.95, 0.91, 0.82), BORDER_SOFT, 8, false)
	add_lbl(pl, Vector2.ZERO, pl.size, "▶", 12, INK, true)
	lbl_stake = add_lbl(stake_box, Vector2(580, 606), Vector2(216, 34), "粗铜坯 · 50 文", 14, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	tier_unlock_panel = add_panel(stake_box, RECT_TIER_UNLOCK, Color(0.95, 0.91, 0.82), BORDER_SOFT, 8, false)
	lbl_tier_unlock = add_lbl(tier_unlock_panel, Vector2.ZERO, tier_unlock_panel.size, "解锁银锭 1,500", 13, INK_SOFT, true)
	stake_box.visible = false

	# 底部一句话铭牌（嵌在台边的奶油金边小铭牌，干净可读）
	bottom_pill = add_panel(self, Rect2(286, 650, 708, 34), Color(1.0, 0.97, 0.90, 0.97), GOLD_BORDER, 17, false)
	lbl_bottom = add_lbl(bottom_pill, Vector2(8, 0), Vector2(692, 34), "", 15, Color(0.36, 0.23, 0.10), true)
	lbl_bottom.add_theme_constant_override("outline_size", 0)

	# 左栏赌具箱（收手满 20 次后解锁，前几分钟保持画面极简）
	left_panel = add_panel(self, RECT_LEFT_PANEL, PAPER_WARM, GOLD_BORDER, 20)
	add_tex(left_panel, Vector2(18, 12), Vector2(30, 30), tex_gift)
	add_lbl(left_panel, Vector2(52, 10), Vector2(140, 34), "赌具箱", 22, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	shop_btn_panel = add_panel(left_panel, Rect2(14, 44, 182, 104), Color(1.0, 0.94, 0.74), GOLD, 16, false)
	lbl_ticket_badge = add_lbl(shop_btn_panel, Vector2(6, 12), Vector2(170, 34), "有 1 张券！", 20, GOLD_DARK, true)
	lbl_left_hint = add_lbl(shop_btn_panel, Vector2(10, 48), Vector2(162, 48), "点这里三选一\n挑一件强力符牌", 14, INK_SOFT)
	lbl_left_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_lbl(left_panel, Vector2(14, 156), Vector2(182, 24), "已装符牌（最多 3 级）", 13, INK_SOFT)
	relic_slot_panels.clear()
	relic_slot_labels.clear()
	relic_slot_icons.clear()
	for i in 8:
		var yy := 184.0 + i * 38.0
		var sp := add_panel(left_panel, Rect2(14, yy, 182, 33), PAPER, BORDER_SOFT, 9, false)
		var ic := add_tex(sp, Vector2(5, 4), Vector2(25, 25), tex_treasures[0])
		var lb := add_lbl(sp, Vector2(34, 0), Vector2(144, 33), "空符槽", 13, INK_SOFT, true, HORIZONTAL_ALIGNMENT_LEFT)
		relic_slot_panels.append(sp)
		relic_slot_icons.append(ic)
		relic_slot_labels.append(lb)
	left_tip_lbl = add_lbl(left_panel, Vector2(12, 492), Vector2(186, 40), "每收手 5 次送 1 张券", 12, INK_SOFT)
	left_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_panel.visible = false

	# 右侧珍宝阁（解锁后出现）
	right_panel = add_panel(self, RECT_RIGHT_PANEL, PAPER_WARM, GOLD_BORDER, 20)
	add_lbl(right_panel, Vector2(0, 10), Vector2(214, 32), "珍 宝 阁", 23, INK, true)
	add_lbl(right_panel, Vector2(0, 40), Vector2(214, 22), "买下四宝，盘下金铺", 13, INK_SOFT)
	treasure_panels.clear()
	treasure_icons.clear()
	treasure_name_lbls.clear()
	treasure_price_lbls.clear()
	treasure_perk_lbls.clear()
	var short_perks := ["收手+8%赏钱", "铜渣回收+12%", "大暴击+5%", "买下即通关"]
	for i in 4:
		var tr := Rect2(14, 64 + i * 96, 186, 88)
		var tp := add_panel(right_panel, tr, PAPER, BORDER_SOFT, 14, false)
		var tic := add_tex(tp, Vector2(4, 12), Vector2(76, 64), tex_treasures[i])
		var tnl := add_lbl(tp, Vector2(80, 6), Vector2(102, 24), String(Econ2.TREASURES[i]["name"]), 16, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var tpl := add_lbl(tp, Vector2(80, 30), Vector2(102, 24), "", 15, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var tkl := add_lbl(tp, Vector2(80, 56), Vector2(104, 24), short_perks[i], 12, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
		treasure_panels.append(tp)
		treasure_icons.append(tic)
		treasure_name_lbls.append(tnl)
		treasure_price_lbls.append(tpl)
		treasure_perk_lbls.append(tkl)
	auto_box = Control.new()
	auto_box.position = Vector2.ZERO
	auto_box.size = Vector2(1280, 720)
	auto_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(auto_box)
	auto_sw_panel = add_panel(auto_box, RECT_AUTO_SWITCH, Color(0.82, 0.86, 0.83), BORDER_SOFT, 12, false)
	lbl_auto_switch = add_lbl(auto_sw_panel, Vector2.ZERO, auto_sw_panel.size, "自动锻打：关", 16, INK, true)
	var atg := add_panel(auto_box, RECT_AUTO_TARGET, PAPER, BORDER_SOFT, 12, false)
	lbl_auto_target = add_lbl(atg, Vector2.ZERO, atg.size, "自动到 +6 收手", 14, INK_SOFT, true)
	auto_box.visible = false
	right_panel.visible = false

	_hit_float = add_lbl(self, Vector2(480, 244), Vector2(320, 40), "", 24, GOLD_DARK, true)
	_hit_float.add_theme_color_override("font_outline_color", Color(1, 0.99, 0.95, 0.98))
	_hit_float.add_theme_constant_override("outline_size", 8)
	_hit_float.visible = false
	_bank_float = add_lbl(self, Vector2(324, 22), Vector2(250, 36), "", 20, GREEN.darkened(0.1), true, HORIZONTAL_ALIGNMENT_LEFT)
	_bank_float.add_theme_color_override("font_outline_color", Color(1, 0.99, 0.95, 0.98))
	_bank_float.add_theme_constant_override("outline_size", 6)
	_bank_float.visible = false

	# 特效画布层
	fx_layer = FxCanvas.new()
	fx_layer.set("coin_tex", tex_coin)
	fx_layer.z_index = 0
	add_child(fx_layer)
	# 让浮字与特效不挡按钮，把它们放到最上层但忽略鼠标
	move_child(fx_layer, get_child_count() - 1)
	# 重新确保浮层在最顶上
	_build_overlays()

func _build_overlays() -> void:
	# 1) 赌具三选一
	offer_overlay = Control.new()
	offer_overlay.position = Vector2.ZERO
	offer_overlay.size = Vector2(1280, 720)
	offer_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	offer_overlay.visible = false
	add_child(offer_overlay)
	var veil := ColorRect.new()
	veil.position = Vector2.ZERO
	veil.size = Vector2(1280, 720)
	veil.color = Color(0.08, 0.22, 0.18, 0.42)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	offer_overlay.add_child(veil)
	add_panel(offer_overlay, Rect2(150, 84, 980, 544), PAPER, GOLD_BORDER, 26)
	add_lbl(offer_overlay, Vector2(150, 106), Vector2(980, 46), "挑一件赌具符牌", 32, INK, true)
	add_lbl(offer_overlay, Vector2(150, 154), Vector2(980, 28), "用掉 1 张兑换券 · 永久生效（每种符牌最多 3 级）", 16, INK_SOFT)
	offer_card_rects.clear()
	offer_name_lbls.clear()
	offer_desc_lbls.clear()
	offer_icon_rects.clear()
	for i in 3:
		var r := Rect2(206 + i * 294, 204, 268, 336)
		offer_card_rects.append(r)
		var cp := add_panel(offer_overlay, r, PAPER_WARM, GOLD, 20, true)
		add_lbl(cp, Vector2(0, 16), Vector2(268, 28), "符 牌", 15, GOLD_DARK, true)
		var holder := add_panel(cp, Rect2(89, 52, 90, 90), Color(1.0, 0.96, 0.82), GOLD_BORDER, 45, false)
		holder.size = Vector2(90, 90)
		offer_icon_rects.append(holder)
		var nl := add_lbl(cp, Vector2(10, 156), Vector2(248, 44), "名称", 28, INK, true)
		offer_name_lbls.append(nl)
		var dl := add_lbl(cp, Vector2(16, 214), Vector2(236, 54), "效果说明", 18, INK_SOFT, false)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		offer_desc_lbls.append(dl)
		var pick_b := add_panel(cp, Rect2(34, 278, 200, 46), Color(1.0, 0.72, 0.2), Color(0.8, 0.5, 0.08), 12, false)
		add_lbl(pick_b, Vector2.ZERO, pick_b.size, "选这张", 20, Color(0.25, 0.15, 0.02), true)
	var cancel_p := add_panel(offer_overlay, offer_cancel_rect, PAPER, BORDER_SOFT, 12, false)
	add_lbl(cancel_p, Vector2.ZERO, cancel_p.size, "先不选（退回券）", 15, INK_SOFT, true)

	# 2) 玩法说明弹窗
	help_overlay = Control.new()
	help_overlay.position = Vector2.ZERO
	help_overlay.size = Vector2(1280, 720)
	help_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help_overlay.visible = false
	add_child(help_overlay)
	var hv := ColorRect.new()
	hv.position = Vector2.ZERO; hv.size = Vector2(1280, 720)
	hv.color = Color(0.08, 0.22, 0.18, 0.42); hv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help_overlay.add_child(hv)
	add_panel(help_overlay, Rect2(270, 110, 740, 490), PAPER, GOLD_BORDER, 26)
	add_lbl(help_overlay, Vector2(270, 126), Vector2(740, 44), "怎么玩？六句话就懂", 30, INK, true)
	var rules := [
		"1. 点橙色【再锻一次】或按空格锤胚子，点绿色【收手拿钱】落袋为安。",
		"2. 每炉只花固定胚价；没收手的胚子若「碎」了，只能捡回铜渣。",
		"3. 连锤疲劳：同一炉锤得越久越容易裂，收手立刻清零炉温！",
		"4. 右键 / Tab 切锤势：搏锤冲级快，稳锤抗碎但卡壳多也费炉温。",
		"5. 收手留最多 4 格狂暴火候；碎裂则火候全光、只赔铜渣！",
		"6. 解锁银锭金坯好料更耐打；买齐四件镇店之宝就盘下金铺！",
	]
	help_rule_lbls.clear()
	for i in rules.size():
		help_rule_lbls.append(add_lbl(help_overlay, Vector2(306, 188 + i * 50), Vector2(668, 44), String(rules[i]), 19, INK, false, HORIZONTAL_ALIGNMENT_LEFT))
	var hb2 := add_panel(help_overlay, help_close_rect, Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 14, false)
	add_lbl(hb2, Vector2.ZERO, hb2.size, "知道啦（Esc）", 21, Color(1, 1, 1), true)

	# 3) 通关庆祝浮层
	win_overlay = Control.new()
	win_overlay.position = Vector2.ZERO
	win_overlay.size = Vector2(1280, 720)
	win_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_overlay.visible = false
	add_child(win_overlay)
	var wv := ColorRect.new()
	wv.position = Vector2.ZERO; wv.size = Vector2(1280, 720)
	wv.color = Color(0.16, 0.14, 0.04, 0.50); wv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_overlay.add_child(wv)
	add_panel(win_overlay, Rect2(180, 96, 920, 530), PAPER, GOLD, 28)
	add_lbl(win_overlay, Vector2(180, 124), Vector2(920, 58), "恭贺发财！盘下金铺！", 42, GOLD_DARK, true)
	add_lbl(win_overlay, Vector2(180, 186), Vector2(920, 32), "四件镇店之宝已齐聚，你靠胆识和手艺翻身当了东家！", 20, INK_SOFT)
	for i in 4:
		var fr := add_panel(win_overlay, Rect2(236 + i * 214, 244, 172, 200), PAPER_WARM, GOLD_BORDER, 18, false)
		add_tex(fr, Vector2(16, 14), Vector2(140, 124), tex_treasures[i])
		add_lbl(fr, Vector2(0, 146), Vector2(172, 34), String(Econ2.TREASURES[i]["name"]), 20, INK, true)
	var wb1 := add_panel(win_overlay, win_continue_rect, Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 16, false)
	add_lbl(wb1, Vector2.ZERO, wb1.size, "继续无尽赚钱", 22, Color(1, 1, 1), true)
	var wb2 := add_panel(win_overlay, win_restart_rect, Color(1.0, 0.72, 0.2), GOLD_DARK, 16, false)
	add_lbl(wb2, Vector2.ZERO, wb2.size, "再开一局", 22, Color(0.25, 0.15, 0.02), true)

# ---------------- 输入入口（真实鼠标点击与测试共用同一函数） ----------------
func _click_at(p: Vector2) -> void:
	if win_overlay.visible:
		if win_continue_rect.has_point(p):
			win_overlay.visible = false
			_press_feedback("win_continue")
		elif win_restart_rect.has_point(p):
			_restart_run()
		return
	if help_open:
		if help_close_rect.has_point(p) or not Rect2(270, 110, 740, 490).has_point(p):
			help_open = false
			help_overlay.visible = false
		return
	if econ.offer_open:
		for i in offer_card_rects.size():
			if (offer_card_rects[i] as Rect2).has_point(p):
				_press_feedback("offer_%d" % i)
				econ.choose_relic(i)
				_sync_offer_overlay()
				_drain_events()
				return
		if offer_cancel_rect.has_point(p) or not Rect2(150, 84, 980, 544).has_point(p):
			econ.close_relic_shop(true)
			_sync_offer_overlay()
			_drain_events()
		return

	if RECT_SOUND.has_point(p):
		sfx.toggle_mute()
		_press_feedback("sound")
	elif RECT_HELP.has_point(p):
		help_open = true
		help_overlay.visible = true
	elif RECT_FORGE.has_point(p) or Rect2(490, 326, 300, 190).has_point(p):
		_press_forge()
	elif RECT_CASH.has_point(p):
		_press_cashout()
	elif econ.stake_unlocked and RECT_STAKE_MINUS.has_point(p):
		econ.adjust_stake(-1)
		_press_feedback("stake_minus")
	elif econ.stake_unlocked and RECT_STAKE_PLUS.has_point(p):
		econ.adjust_stake(1)
		_press_feedback("stake_plus")
	elif stance_box.visible and RECT_STANCE.has_point(p):
		econ.toggle_stance()
		_press_feedback("stance")
	elif econ.stake_unlocked and RECT_TIER_UNLOCK.has_point(p):
		var nt: int = econ.next_locked_tier()
		if nt >= 0:
			econ.select_tier(nt)
		_press_feedback("tier_unlock")
	elif econ.tickets_unlocked and RECT_SHOP.has_point(p):
		econ.open_relic_shop()
		_sync_offer_overlay()
	elif econ.treasure_unlocked:
		if econ.auto_unlocked and RECT_AUTO_SWITCH.has_point(p):
			econ.toggle_auto()
		elif econ.auto_unlocked and RECT_AUTO_TARGET.has_point(p):
			econ.cycle_auto_target()
		else:
			for i in 4:
				var tr: Rect2 = (treasure_panels[i] as Panel).get_global_rect()
				if tr.has_point(p):
					econ.buy_treasure(i)
					_drain_events()
					return
	_drain_events()

func _press_forge() -> void:
	_press_feedback("forge")
	if econ.request_strike():
		# 抬锤预备动作交给 swing_t 驱动
		pass
	_drain_events()

func _press_cashout() -> void:
	_press_feedback("cash")
	econ.cash_out()
	_drain_events()

func _restart_run() -> void:
	win_overlay.visible = false
	win_shown = false
	econ = Econ2.new(0)
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)
	_clear_floats()
	_last_tier = -1
	_drain_events()

func _key_press(key: int) -> void:
	if key == KEY_ESCAPE:
		if win_overlay.visible:
			win_overlay.visible = false
		elif help_open:
			help_open = false
			help_overlay.visible = false
		elif econ.offer_open:
			econ.close_relic_shop(true)
			_sync_offer_overlay()
		else:
			get_tree().quit()
		_drain_events()
		return
	if help_open:
		if key == KEY_ENTER or key == KEY_SPACE or key == KEY_H:
			help_open = false
			help_overlay.visible = false
		return
	if key == KEY_H:
		help_open = true
		help_overlay.visible = true
		return
	if econ.offer_open:
		if key == KEY_1:
			_click_at((offer_card_rects[0] as Rect2).get_center())
		elif key == KEY_2:
			_click_at((offer_card_rects[1] as Rect2).get_center())
		elif key == KEY_3:
			_click_at((offer_card_rects[2] as Rect2).get_center())
		return
	match key:
		KEY_SPACE, KEY_Z:
			_press_forge()
		KEY_ENTER, KEY_KP_ENTER, KEY_C, KEY_S:
			_press_cashout()
		KEY_UP, KEY_RIGHT:
			econ.adjust_stake(1)
		KEY_DOWN, KEY_LEFT:
			econ.adjust_stake(-1)
		KEY_TAB, KEY_Q:
			econ.toggle_stance()
		KEY_T:
			econ.toggle_auto()
	_drain_events()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_click_at(mb.position)
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if not help_open and not econ.offer_open and not win_overlay.visible:
				econ.toggle_stance()
				_press_feedback("stance")
				_drain_events()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			econ.adjust_stake(1)
			_drain_events()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			econ.adjust_stake(-1)
			_drain_events()
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			_key_press(k.keycode)

func _press_feedback(id: String) -> void:
	_press_anim[id] = 1.0

# ---------------- 事件与表现 ----------------
func _drain_events() -> void:
	for ev in econ.drain_events():
		_handle_event(ev)

func _handle_event(ev: Dictionary) -> void:
	var typ := String(ev["type"])
	match typ:
		"result":
			var outc := String(ev["outcome"])
			var val := int(ev["value"])
			_item_squash = 1.0
			_hit_flash_t = 0.14
			if int(ev.get("level", 0)) > _prev_frame_level:
				_polish_sweep_t = 0.34
			var t_idx: int = clampi(int(econ.sel_tier), 0, 4)
			var fx: Dictionary = TIER_FX[t_idx]
			if outc.begins_with("frenzy"):
				sfx.play_tier_strike(t_idx, "frenzy")
				_spawn_sparks(5, fx["star"], fx["star2"])
				_spawn_stars(4, fx["star"])
				_spawn_float(Vector2(640, 300), "狂暴加值！%s 文" % _fmt_int(val), Color(0.92, 0.42, 0.04), 26)
				_hammer_rebound = 0.12
				return
			_shake = 4.0
			match outc:
				"up":
					sfx.play_tier_strike(t_idx, "up")
					_spawn_sparks(12, fx["star"], fx["star2"])
					_spawn_stars(5, fx["star"])
					_spawn_float(Vector2(640, 300), "升 1 级 · 值 %s" % _fmt_int(val), fx["label"], 25)
				"great":
					sfx.play_tier_strike(t_idx, "great")
					_spawn_sparks(26, fx["star"], fx["star2"])
					_spawn_stars(14, fx["star"])
					_spawn_float(Vector2(640, 300), "大暴击 +2！值 %s" % _fmt_int(val), fx["label"], 27)
					_shake = 8.0
				"hold":
					sfx.play_tier_strike(t_idx, "hold")
					_spawn_float(Vector2(640, 300), "稳住火候 · 没涨没跌", GREY.darkened(0.2), 22)
				"hold_up":
					sfx.play_tier_strike(t_idx, "hold")
					_spawn_stars(4, fx["star"])
					_spawn_float(Vector2(640, 300), "文火慢炖 · 微涨！值 %s" % _fmt_int(val), GREEN.darkened(0.15), 23)
				"down":
					sfx.play_tier_strike(t_idx, "down")
					_spawn_shards(7, fx["star2"])
					_spawn_float(Vector2(640, 300), "伤了一下 · 掉 1 级", ORANGE.darkened(0.12), 24)
					_shake = 6.0
			if not econ.in_frenzy():
				_hammer_hold = 0.075
			else:
				_hammer_rebound = 0.12
		"notice":
			_toast_text = String(ev["text"])
			_toast_t = 3.2
		"tier_unlocked":
			var new_t: int = clampi(int(ev.get("tier", 0)), 0, 4)
			sfx.play_tier_strike(new_t, "great")
			sfx.play_fanfare()
			_spawn_sparks(24, TIER_FX[new_t]["star"], TIER_FX[new_t]["star2"])
			_spawn_stars(18, TIER_FX[new_t]["star"])
			_toast_text = "解锁好料【%s】！已切为下一炉胚料，好料基础碎率更低。" % String(ev["name"])
			_toast_t = 3.8
		"stance":
			sfx.play_clutch()
		"cash_out":
			sfx.play_cash()
			_item_squash = 0.0
			_item_pop = 0.0
			_hammer_hold = 0.0
			_hammer_rebound = 0.0
			_spawn_flying_coins(clampi(16 + int(log(maxf(2.0, float(ev["value"]) / maxf(1.0, float(econ.stake)) + 1.0)) * 8.0), 16, 40))
			_spawn_float(Vector2(118, 112), "+%s" % _fmt_int(int(ev["amount"])), GREEN.darkened(0.1), 32)
		"break":
			sfx.play_boom()
			_item_squash = 0.0
			_shake = 13.0
			_spawn_shards(26, Color(0.88, 0.62, 0.2))
			_spawn_stars(18, Color(0.95, 0.4, 0.2))
			# 回收的铜渣自动飞进钱袋，干脆不停顿
			for i in mini(12, 4 + int(int(ev["back"]) / maxi(1, int(ev["lost"]) / 20))):
				particles.append({"kind": "coin", "pos": Vector2(640, 430), "vel": Vector2(randf_range(-140, 140), randf_range(-260, -80)), "age": 0.0, "delay": 0.35 + i * 0.025, "dur": 0.55, "start": Vector2(640, 430), "target": Vector2(78, 45), "size": 13.0, "mode": "fly", "alpha": 1.0})
			_spawn_float(Vector2(640, 300), "碎啦！捡回铜渣 +%s" % _fmt_int(int(ev["back"])), RED, 26)
			_toast_text = "碎了一炉！浮盈没啦，只捡回铜渣 %s 文（火候也烧光了）。" % _fmt_int(int(ev["back"]))
			_toast_t = 2.8
		"bounty":
			sfx.play_coin(true)
			_spawn_float(Vector2(180, 150), "新纪录悬赏 +%d" % int(ev["amount"]), Color(0.12, 0.58, 0.85), 24)
		"frenzy_start":
			sfx.play_fanfare()
			_spawn_stars(36, GOLD)
			_spawn_flying_coins(12)
			_toast_text = "【狂暴免碎】限时免碎狂砸！只涨估值、绝不碎裂，快砸！"
			_toast_t = 2.5
		"frenzy_end":
			_toast_text = "狂暴结束啦，碎率恢复正常——看看是收手还是接着战！"
			_toast_t = 2.4
		"unlock":
			sfx.play_fanfare()
			_toast_text = String(ev["text"])
			_toast_t = 6.0
		"offer_open":
			_clear_floats()
			_sync_offer_overlay()
		"relic_added":
			sfx.play_stamp()
			_toast_text = "已装上【%s】！效果永久生效。" % String(ev["name"])
			_toast_t = 3.0
		"ticket":
			_toast_text = "收手满 5 次奖励 +1 张赌具兑换券！左侧赌具箱亮啦。"
			_toast_t = 3.0
		"treasure_bought":
			sfx.play_fanfare()
			sfx.play_cash()
			_spawn_stars(40, GOLD)
			_toast_text = "喜提镇店之宝【%s】！收入囊中，永久增益生效！" % String(ev["name"])
			_toast_t = 4.0
		"bailout":
			_toast_text = "手头紧了？老店借你 300 文本钱东山再起！"
			_toast_t = 3.0
		"game_won":
			_clear_floats()
			if not win_shown:
				win_shown = true
				win_overlay.visible = true
				sfx.play_fanfare()
				_spawn_stars(80, GOLD)

func _sync_offer_overlay() -> void:
	offer_overlay.visible = bool(econ.offer_open)
	if not econ.offer_open:
		return
	var icon_map := {
		"star": tex_treasures[0],
		"shield": tex_coin,
		"bolt": tex_bolt,
		"coin": tex_coin,
	}
	for i in 3:
		var id := String(econ.offer_choices[i])
		var info: Dictionary = Econ2.RELIC_INFO[id]
		offer_name_lbls[i].text = String(info["name"])
		offer_desc_lbls[i].text = String(info["desc"])
		offer_desc_lbls[i].add_theme_font_size_override("font_size", 18)
		var holder: Panel = offer_icon_rects[i]
		for ch in holder.get_children():
			ch.queue_free()
		add_tex(holder, Vector2(7, 7), Vector2(76, 76), _icon_for_relic(id))

func _process(delta: float) -> void:
	_t += delta
	if not capture_freeze:
		econ.tick(delta)
		_drain_events()
	_step_fx(delta)
	_step_visuals(delta)
	_refresh_ui()

# ---------------- 特效与动画步进 ----------------
func _spawn_stars(n: int, col: Color) -> void:
	for i in n:
		particles.append({
			"kind": "star", "pos": Vector2(640 + randf_range(-80, 80), 428 + randf_range(-30, 20)),
			"vel": Vector2(randf_range(-190, 190), randf_range(-280, -60)),
			"age": 0.0, "life": randf_range(0.45, 0.8), "col": col, "size": randf_range(6, 13),
		})

func _spawn_sparks(n: int, col_a: Color, col_b: Color) -> void:
	# 从锤击接触点向两侧斜上方迸射的淬火火星（带速度拖尾与重力）
	for i in n:
		var side := -1.0 if i % 2 == 0 else 1.0
		particles.append({
			"kind": "spark",
			"pos": Vector2(642.0 + randf_range(-16.0, 16.0), 390.0 + randf_range(-8.0, 6.0)),
			"vel": Vector2(side * randf_range(120.0, 440.0) + randf_range(-50.0, 50.0), randf_range(-540.0, -170.0)),
			"age": 0.0, "life": randf_range(0.32, 0.56),
			"col": col_a if i % 3 != 2 else col_b, "size": 3.0, "w": randf_range(2.4, 3.6), "alpha": 1.0,
		})

func _spawn_shards(n: int, col: Color) -> void:
	for i in n:
		particles.append({
			"kind": "shard", "pos": Vector2(640 + randf_range(-30, 30), 430),
			"vel": Vector2(randf_range(-280, 280), randf_range(-380, -80)),
			"age": 0.0, "life": randf_range(0.55, 0.95), "col": col, "size": randf_range(5, 11),
		})

func _spawn_flying_coins(n: int) -> void:
	for i in n:
		particles.append({
			"kind": "coin", "pos": Vector2(640 + randf_range(-60, 60), 420 + randf_range(-20, 20)),
			"vel": Vector2(randf_range(-80, 80), -200),
			"age": 0.0, "delay": float(i) * 0.014, "dur": randf_range(0.5, 0.72),
			"start": Vector2(640 + randf_range(-50, 50), 420), "target": Vector2(74, 44),
			"size": randf_range(13, 19), "mode": "fly", "alpha": 1.0,
		})

func _step_fx(dt: float) -> void:
	var coin_target := Vector2(74, 44)
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		if String(p["mode"] if p.has("mode") else "") == "fly":
			p["delay"] = maxf(0.0, float(p.get("delay", 0.0)) - dt)
			if float(p["delay"]) > 0.0:
				continue
			p["age"] = float(p["age"]) + dt
			var t := clampf(float(p["age"]) / float(p["dur"]), 0.0, 1.0)
			var start: Vector2 = p["start"]
			var end_p: Vector2 = p.get("target", coin_target)
			# 二次贝塞尔弧线：中间向上拱起
			var ctrl := Vector2(210.0, 340.0)
			var u := 1.0 - t
			p["pos"] = u * u * start + 2.0 * u * t * ctrl + t * t * end_p
			p["alpha"] = 1.0 if t < 0.9 else (1.0 - t) * 10.0
			if t >= 1.0:
				particles.remove_at(i)
				sfx.play_coin(false)
				_press_anim["bank_hit"] = 1.0
		else:
			p["age"] = float(p["age"]) + dt
			if float(p["age"]) >= float(p["life"]):
				particles.remove_at(i)
				continue
			var v: Vector2 = p["vel"]
			v.y += 620.0 * dt
			p["vel"] = v
			p["pos"] = (p["pos"] as Vector2) + v * dt
			p["alpha"] = 1.0 - float(p["age"]) / float(p["life"])
	fx_layer.set("particles", particles)
	fx_layer.queue_redraw()

	if _hit_float_t > 0.0:
		_hit_float_t = maxf(0.0, _hit_float_t - dt)
		_hit_float.position.y -= 22.0 * dt
		_hit_float.modulate.a = clampf(_hit_float_t / 0.35, 0.0, 1.0) if _hit_float_t < 0.35 else 1.0
		_hit_float.visible = _hit_float_t > 0.0 and not (win_overlay.visible or econ.offer_open)
	if _bank_float_t > 0.0:
		_bank_float_t = maxf(0.0, _bank_float_t - dt)
		_bank_float.modulate.a = clampf(_bank_float_t / 0.35, 0.0, 1.0) if _bank_float_t < 0.35 else 1.0
		_bank_float.visible = _bank_float_t > 0.0 and not (win_overlay.visible or econ.offer_open)
	_toast_t = maxf(0.0, _toast_t - dt)
	_shake = maxf(0.0, _shake - dt * 26.0)
	for k in _press_anim.keys():
		_press_anim[k] = maxf(0.0, float(_press_anim[k]) - dt * 5.0)

func _spawn_float(pos: Vector2, text: String, col: Color, fsz: int) -> void:
	# 单槽复用：钱袋提示与击打提示各一条，永不自我堆叠
	if pos.x < 350:
		_bank_float.text = text
		_bank_float.add_theme_font_size_override("font_size", mini(fsz, 24))
		_bank_float.add_theme_color_override("font_color", col)
		_bank_float.modulate.a = 1.0
		_bank_float.visible = true
		_bank_float_t = 1.15
	else:
		_hit_float.text = text
		_hit_float.add_theme_font_size_override("font_size", mini(fsz, 30))
		_hit_float.add_theme_color_override("font_color", col)
		_hit_float.modulate.a = 1.0
		_hit_float.position = Vector2(480, 246)
		_hit_float.visible = true
		_hit_float_t = 0.95


func _clear_floats() -> void:
	_hit_float_t = 0.0
	_bank_float_t = 0.0
	if _hit_float != null:
		_hit_float.visible = false
	if _bank_float != null:
		_bank_float.visible = false


func _step_visuals(dt: float) -> void:
	# 估值与钱袋数字滚动
	_value_shown = lerpf(_value_shown, float(econ.value if econ.on_table else 0), clampf(dt * 16.0, 0.0, 1.0))
	if absf(_value_shown - float(econ.value)) < 0.8:
		_value_shown = float(econ.value if econ.on_table else 0)
	_bank_shown = lerpf(_bank_shown, float(econ.bank), clampf(dt * 18.0, 0.0, 1.0))
	if absf(_bank_shown - float(econ.bank)) < 0.8:
		_bank_shown = float(econ.bank)

	_item_squash = maxf(0.0, _item_squash - dt * 8.0)
	_item_pop = minf(1.0, _item_pop + dt * 5.0)

	item_tex.visible = bool(econ.on_table) and not bool(win_overlay.visible)
	hammer_tex.visible = bool(econ.on_table) and not bool(win_overlay.visible)

	if econ.on_table:
		var t_idx: int = clampi(int(econ.sel_tier), 0, 4)
		var lv_now: int = int(econ.level)
		var st_now: int = _stage_for_level(lv_now)
		if t_idx != _last_tier or st_now != _last_form_stage:
			# 跨器型阶段进阶：金光冲击环 + 礼花 + 号角（换档本身不刷号角只换器型）
			if st_now != _last_form_stage and _last_form_stage >= 0 and st_now > _last_form_stage and t_idx == _last_tier:
				_stage_ring_t = 0.52
				_polish_sweep_t = 0.40
				sfx.play_fanfare()
				_spawn_sparks(28, TIER_FX[t_idx]["star"], TIER_FX[t_idx]["star2"])
				_spawn_stars(18, TIER_FX[t_idx]["star"])
				_spawn_float(Vector2(640, 268), "百炼进阶 · %s！" % STAGE_NAMES[st_now], TIER_FX[t_idx]["label"], 28)
			_last_tier = t_idx
			_last_form_stage = st_now
			_layout_idx = t_idx * 5 + st_now
			item_tex.texture = tex_ingots[t_idx][st_now]
			_item_pop = 0.45 if _item_pop > 0.9 else maxf(_item_pop, 0.45)
		var lay: Vector4 = INGOT_LAYOUT[clampi(_layout_idx, 0, 24)]
		item_tex.size = Vector2(lay.x, lay.y)
		item_tex.pivot_offset = Vector2(lay.z, lay.w)
		item_tex.position = Vector2(640.0 - lay.z, 452.0 - lay.w)
		var base_s := lerpf(0.55, 1.0, _item_pop) * 0.98
		var sx := base_s * (1.0 + 0.24 * _item_squash)
		var sy := base_s * maxf(0.5, 1.0 - 0.32 * _item_squash)
		item_tex.scale = Vector2(sx, sy)
		item_tex.modulate = Color(1, 1, 1)

		# 抛光扫掠 / 亮闪 / 金晕参数随等级与触发状态更新
		_polish_sweep_t = maxf(0.0, _polish_sweep_t - dt)
		_hit_flash_t = maxf(0.0, _hit_flash_t - dt)
		_stage_ring_t = maxf(0.0, _stage_ring_t - dt)
		_orbit_t += dt
		_royal_time += dt
		_royal_flow_val = move_toward(_royal_flow_val, (1.0 if st_now == 4 else 0.0), dt * 2.5)
		if item_mat != null:
			item_mat.set_shader_parameter("u_time", _royal_time)
			item_mat.set_shader_parameter("u_royal_flow", _royal_flow_val)
			var tex_obj: Texture2D = item_tex.texture
			if tex_obj != null and tex_obj.get_width() > 0:
				item_mat.set_shader_parameter("u_texel_size", Vector2(1.0 / float(tex_obj.get_width()), 1.0 / float(tex_obj.get_height())))
			item_mat.set_shader_parameter("u_glow_strength", clampf(float(lv_now) / 11.0, 0.0, 1.0) * 0.85)
			item_mat.set_shader_parameter("u_glow_radius", 2.0 + minf(float(lv_now), 24.0) * 0.20)
			item_mat.set_shader_parameter("u_glow_color", (TIER_FX[t_idx]["star"] as Color).lerp(Color(1.0, 0.82, 0.3), 0.45))
			item_mat.set_shader_parameter("u_warmth", clampf(float(lv_now) * 0.06, 0.0, 1.0))
			item_mat.set_shader_parameter("u_flash", (_hit_flash_t / 0.14) if _hit_flash_t > 0.0 else 0.0)
			if _polish_sweep_t > 0.0:
				var dur_s := 0.40 if lv_now >= 3 and st_now == _stage_for_level(lv_now) else 0.34
				var prog := clampf(1.0 - _polish_sweep_t / 0.36, 0.0, 1.0)
				item_mat.set_shader_parameter("u_sweep_pos", lerpf(-0.2, 1.75, prog))
				item_mat.set_shader_parameter("u_sweep_alpha", sin(PI * prog) * 0.95)
			else:
				item_mat.set_shader_parameter("u_sweep_alpha", 0.0)
		fx_layer.set("orbit_count", mini(8, lv_now / 3))
		fx_layer.set("orbit_t", _orbit_t)
		fx_layer.set("ring_t", _stage_ring_t)
		fx_layer.set("orbit_col", TIER_FX[t_idx]["star"])
		_prev_frame_level = lv_now

		# 新鎏金雕花锻锤立绘（锤头在上木柄在下）：旋转支点为锤面接触点
		var is_frz: bool = bool(econ.in_frenzy())
		var cur_h := 212.0 if not is_frz else 218.0
		var cur_w := cur_h * (745.0 / 1862.0)
		hammer_tex.size = Vector2(cur_w, cur_h)
		hammer_tex.scale = Vector2.ONE
		var face_local := Vector2(cur_w * 0.4991, cur_h * 0.035)
		hammer_tex.pivot_offset = face_local

		var rest_pos := Vector2(762.0, 296.0)
		var rest_ang := deg_to_rad(-24.0)
		var wind_pos := Vector2(730.0, 268.0)
		var wind_ang := deg_to_rad(-8.0)
		var hit_pos := Vector2(636.0, 386.0) + Vector2(0.0, _item_squash * 7.0)
		var hit_ang := deg_to_rad(-126.0)

		var target_pos := rest_pos
		var target_ang := rest_ang
		var snap := false
		fx_layer.set("arc_alpha", 0.0)
		if float(econ.swing_t) > 0.0:
			_hammer_hold = 0.0
			_hammer_rebound = 0.0
			var frac := clampf(1.0 - float(econ.swing_t) / maxf(0.01, float(econ.swing_total)), 0.0, 1.0)
			if is_frz:
				var e := frac * frac
				target_pos = rest_pos.lerp(hit_pos, e)
				target_ang = lerpf(deg_to_rad(-40.0), hit_ang, e)
				snap = frac > 0.85
			elif frac < 0.28:
				var k := 1.0 - pow(1.0 - frac / 0.28, 2.0)
				target_pos = rest_pos.lerp(wind_pos, k)
				target_ang = lerpf(rest_ang, wind_ang, k)
			else:
				var u := (frac - 0.28) / 0.72
				var k2 := u * u
				target_pos = wind_pos.lerp(hit_pos, k2)
				target_ang = lerpf(wind_ang, hit_ang, k2)
				snap = frac > 0.96
				# 加速下落时画一道淡金破风弧光
				fx_layer.set("arc_alpha", sin(PI * clampf(u * 1.15, 0.0, 1.0)) * 0.85)
				fx_layer.set("arc_prog", u)
		elif _hammer_hold > 0.0:
			_hammer_hold = maxf(0.0, _hammer_hold - dt)
			target_pos = hit_pos
			target_ang = hit_ang
			snap = true
			if _hammer_hold <= 0.0:
				_hammer_rebound = 0.24
		elif _hammer_rebound > 0.0:
			_hammer_rebound = maxf(0.0, _hammer_rebound - dt)
			var rp := 1.0 - _hammer_rebound / 0.24
			var e2 := 1.0 - pow(1.0 - rp, 3.0)
			target_pos = hit_pos.lerp(rest_pos, e2)
			target_ang = lerpf(hit_ang, rest_ang, e2)
		elif float(econ.swing_t) <= 0.0 and not econ.on_table:
			snap = true

		if snap:
			_cur_head_pos = target_pos
			_cur_angle = target_ang
		else:
			var smooth := clampf(dt * 28.0, 0.0, 1.0)
			_cur_head_pos = _cur_head_pos.lerp(target_pos, smooth)
			_cur_angle = lerpf(_cur_angle, target_ang, smooth)

		hammer_tex.position = _cur_head_pos - face_local
		hammer_tex.rotation = _cur_angle
		hammer_tex.modulate = Color(1.10, 1.05, 0.88) if is_frz else Color(1, 1, 1)
	else:
		_last_form_stage = -1
		_prev_frame_level = 0
		_polish_sweep_t = 0.0
		_stage_ring_t = 0.0
		_royal_flow_val = 0.0
		fx_layer.set("orbit_count", 0)
		fx_layer.set("ring_t", 0.0)
		fx_layer.set("arc_alpha", 0.0)
		_hammer_rebound = 0.0
		_hammer_hold = 0.0
		var cur_h2 := 212.0
		var cur_w2 := cur_h2 * (745.0 / 1862.0)
		hammer_tex.size = Vector2(cur_w2, cur_h2)
		var face2 := Vector2(cur_w2 * 0.4991, cur_h2 * 0.035)
		hammer_tex.pivot_offset = face2
		_cur_head_pos = Vector2(762.0, 296.0)
		_cur_angle = deg_to_rad(-24.0)
		hammer_tex.position = _cur_head_pos - face2
		hammer_tex.rotation = _cur_angle
	_apply_btn_motion(forge_btn, RECT_FORGE, "forge", "forge")
	_apply_btn_motion(cash_btn, RECT_CASH, "cash", "cash")

func _apply_btn_motion(p: Panel, base_r: Rect2, press_id: String, kind: String) -> void:
	var mp := get_viewport().get_mouse_position()
	var hover := base_r.has_point(mp)
	var press := float(_press_anim.get(press_id, 0.0))
	p.position = Vector2(base_r.position.x, base_r.position.y - (2.0 if hover else 0.0) + press * 5.0)

# ---------------- UI 刷新（干净克制，按解锁显示） ----------------
func _refresh_ui() -> void:
	# 钱袋数字与缩放
	lbl_bank_num.text = _fmt_int(roundi(_bank_shown))
	var bank_hit := float(_press_anim.get("bank_hit", 0.0))
	bank_card.scale = Vector2.ONE * (1.0 + 0.07 * bank_hit)
	bank_card.pivot_offset = Vector2(30, 31)

	# 顶部右侧或中间四宝小图标
	if econ.treasure_unlocked:
		lbl_title.visible = false
		lbl_subtitle.visible = false
		lbl_top_goal.visible = true
		for i in 4:
			var ic: TextureRect = top_goal_icons[i]
			ic.visible = true
			ic.modulate = Color(1, 1, 1, 1) if bool(econ.owned_treasures[i]) else Color(1, 1, 1, 0.62)
	else:
		lbl_title.visible = true
		lbl_subtitle.visible = true
		lbl_top_goal.visible = false
		for i in 4:
			top_goal_icons[i].visible = false

	lbl_sound.text = "音效：关" if sfx.muted else "音效：开"

	# 决策板内容
	if econ.on_table:
		lbl_item_name.text = String(INGOT_STAGE_LABELS[clampi(int(econ.sel_tier), 0, 4)][_stage_for_level(int(econ.level))])
		lbl_level_badge.text = "+%d" % int(econ.level)
		lbl_value.text = "%s 文" % _fmt_int(roundi(_value_shown))
		var pf := int(econ.profit())
		lbl_profit.text = "本钱 %s\n%s" % [_fmt_int(int(econ.stake)), ("+" + _fmt_int(pf)) if pf > 0 else "未涨"]
		lbl_profit.add_theme_color_override("font_color", GREEN.darkened(0.12) if pf > 0 else INK_SOFT)
	else:
		lbl_item_name.text = "空台歇火"
		lbl_level_badge.text = "+0"
		lbl_value.text = "马上开新炉"
		lbl_profit.text = "稍等片刻\n铜坯就上桌"
		lbl_profit.add_theme_color_override("font_color", INK_SOFT)

	# 胚料主题色点缀：胚子名、等级徽章、台面外环
	var cur_tier: int = clampi(int(econ.sel_tier), 0, 4)
	if not econ.on_table:
		lbl_item_name.add_theme_color_override("font_color", INK_SOFT)
		_last_fx_tier = -1
	else:
		lbl_item_name.add_theme_color_override("font_color", TIER_FX[cur_tier]["name"])
	if econ.on_table and cur_tier != _last_fx_tier:
		_last_fx_tier = cur_tier
		var fx0: Dictionary = TIER_FX[cur_tier]
		if level_badge_bg != null:
			level_badge_bg.add_theme_stylebox_override("panel", sb_style((fx0["ring"] as Color).lightened(0.68), fx0["ring"], 2, 15, false))
		_plate_ring_col = fx0["ring"]

	# 概率条与文字
	var probs: Array = econ.prob_percents()
	prob_bar.set("p", probs)
	prob_bar.queue_redraw()
	var names := ["碎", "伤", "稳", "升", "暴"]
	for i in 5:
		prob_labels[i].text = "%s %d%%" % [names[i], int(probs[i])]
		# 狂暴或 0% 时淡显但保持清晰
		prob_labels[i].modulate.a = 1.0 if int(probs[i]) > 0 else 0.55

	# 狂暴槽显示
	frenzy_row.visible = bool(econ.frenzy_unlocked)
	if econ.in_frenzy():
		lbl_frenzy_cap.text = "免碎狂涨中"
		lbl_frenzy_cap.add_theme_color_override("font_color", Color(0.95, 0.3, 0.05))
	else:
		lbl_frenzy_cap.text = "狂暴 %d/%d" % [int(econ.charge), Econ2.FRENZY_NEED]
		lbl_frenzy_cap.add_theme_color_override("font_color", GOLD_DARK)
	for i in frenzy_pips.size():
		var pip: Panel = frenzy_pips[i]
		var lit: bool = bool(econ.in_frenzy()) or i < int(econ.charge)
		pip.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.78, 0.18) if lit else Color(0.9, 0.88, 0.82), GOLD if lit else Color(0.82, 0.78, 0.7), 1, 4, false))

	# 大按钮文案与配色状态
	if econ.in_frenzy():
		lbl_forge_main.text = "免碎狂砸！"
		lbl_forge_sub.text = "剩 %.1f 秒 · 只涨估值绝不会碎！" % float(econ.frenzy_t)
		forge_btn.add_theme_stylebox_override("panel", sb_style(Color(0.98, 0.72, 0.12), Color(0.78, 0.48, 0.04), 2, 20, true, 7))
	else:
		lbl_forge_main.text = "再锻一次"
		if econ.on_table:
			lbl_forge_sub.text = "升价至 %s · 暴到 %s" % [_fmt_int(econ.preview_up_value()), _fmt_int(econ.preview_great_value())]
		else:
			lbl_forge_sub.text = "新铜坯准备中"
		forge_btn.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.55, 0.16), Color(0.80, 0.34, 0.04), 2, 20, true, 7))
	lbl_forge_main.modulate.a = 1.0 if econ.can_strike() else 0.75

	if econ.on_table:
		var pay_est := int(round(float(econ.value) * (1.08 if bool(econ.owned_treasures[0]) else 1.0)))
		lbl_cash_main.text = "收手拿钱"
		lbl_cash_sub.text = "落袋 +%s 文（清零疲劳）" % _fmt_int(pay_est)
		cash_btn.add_theme_stylebox_override("panel", sb_style(Color(0.16, 0.75, 0.40), Color(0.06, 0.46, 0.22), 2, 20, true, 7))
	else:
		lbl_cash_main.text = "收手拿钱"
		lbl_cash_sub.text = "新炉上桌后即可收"
		cash_btn.add_theme_stylebox_override("panel", sb_style(Color(0.62, 0.72, 0.65), Color(0.45, 0.56, 0.5), 2, 20, true, 7))
	lbl_cash_main.modulate.a = 1.0 if econ.can_cash_out() else 0.8

	# 锤势与胚料档控件
	stance_box.visible = bool(econ.stance_unlocked) and not econ.offer_open and not win_overlay.visible
	lbl_stance.text = "锤势：稳锤" if int(econ.stance) == 1 else "锤势：搏锤"
	if int(econ.stance) == 1:
		stance_pill.add_theme_stylebox_override("panel", sb_style(Color(0.86, 0.96, 0.94), Color(0.18, 0.58, 0.50), 2, 19, false))
		lbl_stance.add_theme_color_override("font_color", Color(0.08, 0.45, 0.38))
	else:
		stance_pill.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.93, 0.80), Color(0.88, 0.56, 0.14), 2, 19, false))
		lbl_stance.add_theme_color_override("font_color", Color(0.72, 0.36, 0.04))

	stake_box.visible = bool(econ.stake_unlocked) and not econ.offer_open and not win_overlay.visible
	if econ.stake_unlocked:
		var nt_next := clampi(int(econ.next_tier), 0, 4)
		lbl_stake.text = "下一炉：%s %s文" % [TIER_SHORT[nt_next], _fmt_int(econ.cost_of(nt_next))]
		var lock_idx: int = econ.next_locked_tier()
		if lock_idx < 0:
			lbl_tier_unlock.text = "好料已全部解锁"
			tier_unlock_panel.add_theme_stylebox_override("panel", sb_style(Color(0.94, 0.92, 0.87), BORDER_SOFT, 1, 8, false))
			lbl_tier_unlock.add_theme_color_override("font_color", GREEN.darkened(0.15))
		else:
			var fee := int(econ.fee_of(lock_idx))
			lbl_tier_unlock.text = "解锁%s %s" % [TIER_SHORT[lock_idx], _fmt_int(fee)]
			var can_fee := int(econ.bank) >= fee
			tier_unlock_panel.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.82, 0.30) if can_fee else Color(0.95, 0.91, 0.82), GOLD_DARK if can_fee else BORDER_SOFT, 1, 8, false))
			lbl_tier_unlock.add_theme_color_override("font_color", Color(0.32, 0.18, 0.02) if can_fee else INK_SOFT)

	# 底部一句话；浮层打开时隐藏保持干净
	bottom_pill.visible = not (econ.offer_open or help_open or win_overlay.visible)
	lbl_bottom.text = _bottom_line()
	var mp := get_viewport().get_mouse_position()
	# 悬停锤击概率或锤势时小提示（仍只一行）
	if prob_bar.get_global_rect().grow(14).has_point(mp):
		lbl_bottom.text = "碎=整炉碎掉(含疲劳+%d%%) · 伤=掉1级 · 稳=不变 · 升=+1级 · 暴=+2级" % roundi(float(econ.fatigue_pct()))
	elif RECT_STANCE.has_point(mp):
		lbl_bottom.text = "搏锤：冲级快、大暴多｜稳锤：碎率打四折、但维持变多。右键/Tab 也能切！"

	# 左栏赌具箱
	left_panel.visible = bool(econ.tickets_unlocked) and not econ.offer_open
	if left_panel.visible:
		lbl_ticket_badge.text = "有 %d 张券！" % int(econ.relic_tickets) if int(econ.relic_tickets) > 0 else "暂无兑换券"
		lbl_left_hint.text = "点这里三选一\n挑一件强力符牌" if int(econ.relic_tickets) > 0 else "每收手 5 次\n送 1 张兑换券"
		shop_btn_panel.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.9, 0.52) if int(econ.relic_tickets) > 0 else Color(0.95, 0.92, 0.86), GOLD if int(econ.relic_tickets) > 0 else BORDER_SOFT, 2, 16, false))
		_fill_relic_slots()

	# 右栏珍宝阁
	right_panel.visible = bool(econ.treasure_unlocked) and not econ.offer_open
	auto_box.visible = econ.auto_unlocked and right_panel.visible
	if right_panel.visible:
		_refresh_treasures()
		if econ.auto_unlocked:
			lbl_auto_switch.text = "自动锻打：开" if econ.auto_on else "自动锻打：关"
			auto_sw_panel.add_theme_stylebox_override("panel", sb_style(Color(0.16, 0.75, 0.40) if econ.auto_on else Color(0.86, 0.84, 0.78), GREEN.darkened(0.25) if econ.auto_on else BORDER_SOFT, 2, 12, false))
			lbl_auto_switch.add_theme_color_override("font_color", Color(1, 1, 1) if econ.auto_on else INK)
			lbl_auto_target.text = "自动到 +%d 收手" % int(econ.auto_target)

	_sync_offer_overlay()

func _bottom_line() -> String:
	var guide: String = econ.guide_line()
	if guide != "" and _toast_t <= 0.0:
		return guide
	if _toast_t > 0.0:
		return _toast_text
	var mp := get_viewport().get_mouse_position()
	# 悬停在左栏符牌上时显示该符牌效果
	if bool(econ.tickets_unlocked) and RECT_LEFT_PANEL.has_point(mp):
		var keys: Array = econ.relics.keys()
		for i in keys.size():
			if i < 8 and i < relic_slot_panels.size():
				var r: Rect2 = (relic_slot_panels[i] as Panel).get_global_rect()
				if r.has_point(mp):
					return String(Econ2.RELIC_INFO[String(keys[i])]["desc"])
		if RECT_SHOP.has_point(mp):
			return "赌具箱：消耗 1 张券三选一强化。取消不选会把券退回。"
	# 悬停在宝物卡上显示完整说明
	if bool(econ.treasure_unlocked):
		for i in 4:
			var tr: Rect2 = (treasure_panels[i] as Panel).get_global_rect()
			if tr.has_point(mp):
				return String(Econ2.TREASURES[i]["name"]) + "：" + String(Econ2.TREASURES[i]["perk"])
		if econ.auto_unlocked and (RECT_AUTO_SWITCH.has_point(mp) or RECT_AUTO_TARGET.has_point(mp)):
			return "自动锻打：小锤替你连砸，到设定等级自动收手（爆裂也按概率承担）。快捷键 T。"
	# 平静状态下的极简提示
	if econ.in_frenzy():
		return "狂暴免碎中：绝不会碎，每锤都在加估值，狠狠砸！"
	if int(econ.strikes_in_pot) >= 5 and econ.on_table:
		return "本炉已锤 %d 次，连锤疲劳让碎率 +%d%%（点绿色收手立即清零）" % [int(econ.strikes_in_pot), roundi(float(econ.fatigue_pct()))]
	if int(econ.prob_percents()[0]) >= 22 and int(econ.profit()) > int(econ.stake):
		return "碎率不低了！点绿色【收手拿钱】落袋为安，或者右键切稳锤搏一搏。"
	return "空格=锻造 · 回车/S=收手 · 右键/Tab=切锤势｜同一炉锤久了更容易裂"

func _fill_relic_slots() -> void:
	var keys: Array = econ.relics.keys()
	for i in relic_slot_panels.size():
		var ic: TextureRect = relic_slot_icons[i]
		var lb: Label = relic_slot_labels[i]
		if i < keys.size():
			var id := String(keys[i])
			ic.texture = _icon_for_relic(id)
			ic.modulate = Color(1, 1, 1, 1)
			lb.text = "%s Lv.%d" % [String(Econ2.RELIC_INFO[id]["name"]), int(econ.relics[id])]
			lb.add_theme_color_override("font_color", INK)
		else:
			ic.texture = tex_lock
			ic.modulate = Color(1, 1, 1, 0.20)
			lb.text = "空符槽"
			lb.add_theme_color_override("font_color", Color(0.72, 0.7, 0.65))


func _icon_for_relic(id: String) -> Texture2D:
	if Econ2.RELIC_INFO.has(id):
		var k := String(Econ2.RELIC_INFO[id]["icon"])
		if tex_icons.has(k):
			return tex_icons[k]
	return tex_gift


func _refresh_treasures() -> void:
	for i in 4:
		var tp: Panel = treasure_panels[i]
		var owned: bool = bool(econ.owned_treasures[i])
		var price: int = econ.price_of_treasure(i)
		treasure_name_lbls[i].text = String(Econ2.TREASURES[i]["name"])
		if owned:
			treasure_price_lbls[i].text = "✓ 已入阁"
			treasure_price_lbls[i].add_theme_color_override("font_color", GREEN.darkened(0.12))
			tp.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.95, 0.76), GOLD, 2, 14, false))
			treasure_icons[i].modulate = Color(1, 1, 1, 1)
		else:
			treasure_price_lbls[i].text = _fmt_int(price) + " 文"
			var afford := int(econ.bank) >= price
			treasure_price_lbls[i].add_theme_color_override("font_color", GREEN.darkened(0.15) if afford else GOLD_DARK)
			tp.add_theme_stylebox_override("panel", sb_style(PAPER if not afford else Color(0.94, 1.0, 0.95), BORDER_SOFT if not afford else GREEN, 2, 14, false))
			treasure_icons[i].modulate = Color(1, 1, 1, 1.0 if afford else 0.62)
		top_goal_icons[i].modulate = Color(1, 1, 1, 1) if owned else Color(1, 1, 1, 0.62)

func _fmt_int(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3, 3) + out
		s = s.substr(0, s.length() - 3)
	out = s + out
	return ("-" if n < 0 else "") + out

# ---------------- 自动化测试（真实点击映射与引导解锁流程） ----------------
func _wait_frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _wait_until(pred: Callable, max_frames := 600) -> bool:
	for i in max_frames:
		if bool(pred.call()):
			return true
		await get_tree().process_frame
	return bool(pred.call())

func _scene_check(cond: bool, msg: String) -> void:
	if cond:
		_sc_pass += 1
	else:
		_sc_fail.append(msg)
		printerr("SCENE2_FAIL: " + msg)

func _run_autotest() -> void:
	_sc_pass = 0
	_sc_fail.clear()
	econ = Econ2.new(777)
	econ.force_queue.append("up")
	_clear_floats()
	_drain_events()
	await _wait_frames(3)

	# 1. 新人开局极简性验证：左栏、胚料栏、右栏、狂暴槽全部隐藏，锤势可见
	_refresh_ui()
	_scene_check(not left_panel.visible and not right_panel.visible and not stake_box.visible and not frenzy_row.visible and not stance_box.visible, "新人第一屏左侧赌具栏、底部胚料与锤势、珍宝阁、狂暴槽全部隐藏")
	_scene_check(item_tex.visible and forge_btn.visible and cash_btn.visible, "第一屏只有中央胚子与两个核心大按钮，极简纯净")

	# 2. 通过屏幕坐标点击【再锻一次】与【收手拿钱】
	econ.force_queue.append("up")
	_click_at(RECT_FORGE.get_center())
	_drain_events()
	var s_after1 := await _wait_until(func() -> bool: return econ.swing_t <= 0.0 and int(econ.level) >= 1, 300)
	_scene_check(s_after1 and int(econ.value) > int(econ.stake), "点击橙色锻造按钮后胚子升值")

	# 2b. 首次收手后解锁锤势并测试切换（不改估值）；第 2 次收手才解锁胚料栏
	_click_at(RECT_CASH.get_center())
	_drain_events()
	await _wait_frames(3)
	_refresh_ui()
	_scene_check(int(econ.cashout_count) == 1 and bool(econ.stance_unlocked) and stance_box.visible and not stake_box.visible, "首次收手落袋成功并解锁锤势胶囊（胚料栏仍保持隐藏）")
	var v_before_stance: int = int(econ.value)
	var st_before: int = int(econ.stance)
	_click_at(RECT_STANCE.get_center())
	_drain_events()
	_scene_check(int(econ.stance) == 1 - st_before and int(econ.value) == v_before_stance, "点击锤势胶囊切换搏锤/稳锤且不改变当前估值")
	_key_press(KEY_TAB)
	_drain_events()
	_scene_check(int(econ.stance) == st_before, "按 Tab 键切回原锤势")
	econ.swing_t = 0.0
	_click_at(RECT_CASH.get_center())
	_drain_events()
	await _wait_frames(3)
	_refresh_ui()
	_scene_check(int(econ.cashout_count) == 2 and bool(econ.stake_unlocked) and stake_box.visible, "第 2 次收手后解锁胚料栏")

	# 2c. 点击胚料解锁按钮：钱够解锁银锭并自动设为下一炉，扣解锁费与胚价规则正确
	econ.bank = int(econ.fee_of(1)) + 50
	var b_before: int = int(econ.bank)
	_click_at(RECT_TIER_UNLOCK.get_center())
	_drain_events()
	_scene_check(bool(econ.tier_unlocked[1]) and int(econ.next_tier) == 1 and int(econ.bank) == b_before - int(econ.fee_of(1)), "点击解锁胚料按钮扣解锁费并切到精银锭")

	# 3. 解锁狂暴槽（打到 +5）
	var guard_loop := 0
	while int(econ.max_level_reached) < 5 and guard_loop < 20:
		guard_loop += 1
		econ.force_queue.append("great")
		econ.tick(0.5)
		econ.request_strike()
		econ.tick(0.4)
		_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.frenzy_unlocked) and frenzy_row.visible, "达到 +5 级后狂暴槽点亮出现")

	# 4. 收手满 20 次解锁赌具箱并真实点击符牌
	while int(econ.cashout_count) < 20:
		econ.swing_t = 0.0
		econ.cash_out()
		_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.tickets_unlocked) and left_panel.visible and int(econ.relic_tickets) >= 1, "收手满 20 次后左侧赌具箱栏亮起且赠送兑换券")
	_click_at(RECT_SHOP.get_center())
	await _wait_frames(2)
	_scene_check(econ.offer_open and offer_overlay.visible, "点击赌具箱打开三选一符牌浮层")
	_click_at((offer_card_rects[0] as Rect2).get_center())
	await _wait_frames(2)
	_scene_check(not econ.offer_open and not offer_overlay.visible and econ.relics.size() == 1 and left_panel.visible, "点击第一张符牌装上并回到主界面")
	_refresh_ui()
	_scene_check(relic_slot_panels.size() == 8 and str(relic_slot_labels[0].text) != "空符槽" and str(relic_slot_labels[0].text).contains("Lv."), "左栏第一个槽位正确显示已装符牌名与等级")

	# 5. 珍宝阁解锁与购买宝物、开启自动锻打
	econ.cashout_count = maxi(int(econ.cashout_count), 10)
	econ.lifetime_earned = 3500
	econ._check_unlocks()
	econ.bank = maxi(int(econ.bank), int(econ.price_of_treasure(0)) + 500)
	_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(econ.treasure_unlocked and right_panel.visible, "珍宝阁解锁后右侧橱窗显示")
	var t0r: Rect2 = (treasure_panels[0] as Panel).get_global_rect()
	_click_at(t0r.get_center())
	_drain_events()
	_refresh_ui()
	_scene_check(bool(econ.owned_treasures[0]) and econ.auto_unlocked and auto_box.visible, "点击第一件宝物购买成功并解锁自动锻打控件")
	_click_at(RECT_AUTO_SWITCH.get_center())
	_scene_check(econ.auto_on, "点击自动锻打开关成功开启")
	_click_at(RECT_AUTO_SWITCH.get_center())
	_scene_check(not econ.auto_on, "再次点击自动开关成功关闭")

	# 6. 说明弹窗开关与缩放压力
	_click_at(RECT_HELP.get_center())
	_scene_check(help_open and help_overlay.visible, "点击玩法说明打开说明卡")
	var help_panel_r := Rect2(270, 110, 740, 490)
	var all_inside := help_rule_lbls.size() == 6
	for rl in help_rule_lbls:
		if not help_panel_r.encloses((rl as Label).get_global_rect()):
			all_inside = false
	_scene_check(all_inside, "玩法说明 6 行正文全部位于说明面板内部无错位越界")
	_click_at(help_close_rect.get_center())
	_scene_check(not help_open and not help_overlay.visible, "点击知道啦关闭说明卡")

	# 6b. 疲劳随锤数累积、开新炉清零；右键切锤势
	econ.force_queue.clear()
	var fat_before: float = float(econ.fatigue_pct())
	econ.force_queue.append("hold")
	econ.request_strike()
	econ.tick(0.4)
	_drain_events()
	_scene_check(float(econ.fatigue_pct()) > fat_before and int(econ.strikes_in_pot) >= 1, "同一炉每结算一锤连锤疲劳上升")
	econ.swing_t = 0.0
	econ.cash_out()
	_drain_events()
	_scene_check(int(econ.strikes_in_pot) == 0 and float(econ.fatigue_pct()) == 0.0, "收手开新炉后疲劳清零")

	# 6c. 器型随等级蜕变 & 每次真实升级触发抛光扫掠
	econ.cash_out()
	econ.drain_events()
	var tex_s0: Texture2D = item_tex.texture
	econ.force_queue.append("great")
	econ.request_strike()
	econ.tick(0.5)
	_drain_events()
	_step_visuals(0.016)
	_scene_check(_polish_sweep_t > 0.0, "胚子真实升级后触发抛光金光扫掠反馈")
	econ.level = 6
	_step_visuals(0.016)
	_scene_check(item_tex.texture != tex_s0 and int(item_tex.texture.get_size().x) > 0 and tex_ingots[0][2] == item_tex.texture, "等级提升到 +6 后器型立绘切换为百炼宝锭形态")

	# 6d. 快捷键 S 与空格触发锻造和收手
	econ.swing_t = 0.0
	if not bool(econ.on_table):
		econ.restart_cd = 0.0
		econ.start_pot()
	econ.drain_events()
	var co_before_s: int = int(econ.cashout_count)
	_key_press(KEY_S)
	_drain_events()
	_scene_check(int(econ.cashout_count) == co_before_s + 1, "按 S 键触发收手拿钱落袋")
	var lv_before_space: int = int(econ.level)
	econ.force_queue.append("up")
	_key_press(KEY_SPACE)
	econ.tick(0.5)
	_drain_events()
	_scene_check(int(econ.level) > lv_before_space, "按空格键触发锻造升级")

	print("SCENE2_TEST_RESULT passed=%d failed=%d" % [_sc_pass, _sc_fail.size()])
	get_tree().quit(0 if _sc_fail.is_empty() and _sc_pass >= 19 else 1)

# ---------------- 自动截图（6 个代表性时刻） ----------------
func _save_shot(filename: String) -> void:
	_refresh_ui()
	_step_visuals(0.016)
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://artifacts_v2/" + filename)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts_v2"))
	get_viewport().get_texture().get_image().save_png(path)
	print("SAVED_SHOT " + path)

func _run_capture() -> void:
	econ = Econ2.new(20261229)
	_clear_floats()
	_drain_events()
	capture_freeze = true
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)
	await _wait_frames(3)
	await _save_shot("v2_1_first_boot.png")

	# 2. 新手打了几锤，铜坯升级成大金元宝，刚解锁狂暴槽
	econ.force_queue.clear()
	for i in 5:
		econ.force_queue.append("up" if i != 3 else "great")
	for i in 5:
		econ.request_strike()
		econ.tick(0.4)
		_drain_events()
	econ.swing_t = 0.0
	_hammer_hold = 0.0
	_hammer_rebound = 0.0
	_item_pop = 1.0
	_value_shown = float(econ.value)
	capture_freeze = true
	await _wait_frames(3)
	await _save_shot("v2_2_gold_profit.png")

	# 2b. 挥锤弧线与命中瞬间（验证 180° 铁锤砸在胚子顶面的姿态）
	_clear_floats()
	capture_freeze = false
	econ.force_queue.clear()
	econ.force_queue.append("up")
	econ.request_strike()
	for i in 15:
		econ.tick(0.016)
		_step_visuals(0.016)
		_drain_events()
	capture_freeze = true
	await _save_shot("v2_2b_swing_mid.png")

	capture_freeze = false
	var guard_f := 0
	while guard_f < 120:
		guard_f += 1
		econ.tick(0.016)
		_step_visuals(0.016)
		_drain_events()
		if _hammer_hold > 0.0:
			break
	_step_fx(0.016)
	_step_fx(0.016)
	capture_freeze = true
	await _save_shot("v2_2c_impact.png")

	# 3. 狂暴免碎爆发时刻
	_clear_floats()
	econ.frenzy_t = 2.2
	econ.sel_tier = 3
	econ.level = 16
	econ.extra_mult = 1.42
	econ.stake = 7500
	econ._sync_value()
	_value_shown = float(econ.value)
	_item_squash = 0.5
	_spawn_flying_coins(24)
	_spawn_stars(32, GOLD)
	for i in 5:
		_step_fx(0.03)
	await _wait_frames(2)
	await _save_shot("v2_3_frenzy.png")

	# 4. 中期全解锁桌面：左栏赌具与符牌、右栏珍宝阁、自动开关
	econ.frenzy_t = 0.0
	econ.cashout_count = 5
	econ.stake_unlocked = true
	econ.frenzy_unlocked = true
	econ.tickets_unlocked = true
	econ.treasure_unlocked = true
	econ.relic_tickets = 2
	econ.relics = {"guard": 1, "lucky": 2, "great": 1}
	econ.owned_treasures[0] = true
	econ.tier_unlocked = [true, true, true, false, false]
	econ.next_tier = 2
	econ.auto_unlocked = true
	econ.bank = 18450
	_bank_shown = 18450.0
	econ.sel_tier = 2
	econ.stake = 1500
	econ.level = 11
	econ.strikes_in_pot = 8
	econ._sync_value()
	_value_shown = float(econ.value)
	_item_pop = 1.0
	_item_squash = 0.0
	particles.clear()
	_clear_floats()
	await _wait_frames(3)
	await _save_shot("v2_4_midgame.png")

	# 4b. 帝王玉胚大暴击：翡翠绿火星与玉色点缀
	econ.sel_tier = 4
	econ.tier_unlocked = [true, true, true, true, true]
	econ.stake = 36000
	econ.level = 16
	econ._sync_value()
	_value_shown = float(econ.value)
	_last_tier = -1
	_last_fx_tier = -1
	_royal_time = 1.4
	_royal_flow_val = 1.0
	_handle_event({"type": "result", "outcome": "great", "value": econ.value, "level": int(econ.level)})
	for i in 2:
		_step_fx(0.016)
		_step_visuals(0.016)
	_royal_flow_val = 1.0
	_royal_time = 1.4
	_step_visuals(0.016)
	_royal_flow_val = 1.0
	if item_mat != null:
		item_mat.set_shader_parameter("u_royal_flow", 1.0)
		item_mat.set_shader_parameter("u_time", 1.4)
	await _wait_frames(2)
	# 注意 _process 每帧会调 _step_visuals(dt)，这里手动设置最终渲染参数保证流光显示
	if item_mat != null:
		item_mat.set_shader_parameter("u_royal_flow", 1.0)
		item_mat.set_shader_parameter("u_time", 1.4)
	await _save_shot("v2_8_jade_sparks.png")

	# 5. 赌具三选一浮层
	econ.open_relic_shop()
	_drain_events()
	_sync_offer_overlay()
	_clear_floats()
	_toast_t = 0.0
	await _wait_frames(3)
	await _save_shot("v2_5_relic_offer.png")
	econ.close_relic_shop(true)
	_drain_events()
	_sync_offer_overlay()

	# 6. 通关庆祝画面
	econ.owned_treasures = [true, true, true, true]
	econ.game_won = true
	_toast_t = 0.0
	_clear_floats()
	_handle_event({"type": "game_won"})
	await _wait_frames(3)
	await _save_shot("v2_6_game_won.png")

	# 7. 玩法说明弹窗排版检查
	win_overlay.visible = false
	help_open = true
	help_overlay.visible = true
	await _wait_frames(3)
	await _save_shot("v2_9_help.png")
	help_open = false
	help_overlay.visible = false

	# 8. 跨器型阶段进阶瞬间：铜料 +10 进阶华饰重宝，金光冲击环与抛光扫掠
	econ = Econ2.new(4242)
	_drain_events()
	capture_freeze = true
	econ.sel_tier = 0
	econ.tier_unlocked = [true, true, false, false, false]
	econ.stake = 50
	econ.level = 10
	econ._sync_value()
	_value_shown = float(econ.value)
	_last_tier = 0
	_last_form_stage = 1
	_item_pop = 1.0
	_item_squash = 0.35
	_step_visuals(0.016)
	for i in 2:
		_step_fx(0.03)
		_stage_ring_t = 0.42
	await _save_shot("v2_10_stage_evolve.png")

	print("CAPTURE2_DONE")
	get_tree().quit(0)
