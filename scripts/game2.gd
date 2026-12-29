extends Control

# 《滚炉 V0.3》明亮干净 2D 主界面 —— 固定胚价分档 + 连锤疲劳 + 锤势博弈 + 慢速有力挥锤
# 设计参考：ForgeTax 的铁砧概率板 + CloverPit 的局内主动微决策，画面克制不堆要素

const Econ3 = preload("res://scripts/econ3.gd")
const SfxScript = preload("res://scripts/sfx.gd")

# 5 档材质 x 31 级独立生成完整立绘 = 155 张精修统一画风立绘（WebP 小体积，无代码贴件叠加）
const INGOT_ART: Array = [
	["res://art/ing31_m0_lv00.webp", "res://art/ing31_m0_lv01.webp", "res://art/ing31_m0_lv02.webp", "res://art/ing31_m0_lv03.webp", "res://art/ing31_m0_lv04.webp", "res://art/ing31_m0_lv05.webp", "res://art/ing31_m0_lv06.webp", "res://art/ing31_m0_lv07.webp", "res://art/ing31_m0_lv08.webp", "res://art/ing31_m0_lv09.webp", "res://art/ing31_m0_lv10.webp", "res://art/ing31_m0_lv11.webp", "res://art/ing31_m0_lv12.webp", "res://art/ing31_m0_lv13.webp", "res://art/ing31_m0_lv14.webp", "res://art/ing31_m0_lv15.webp", "res://art/ing31_m0_lv16.webp", "res://art/ing31_m0_lv17.webp", "res://art/ing31_m0_lv18.webp", "res://art/ing31_m0_lv19.webp", "res://art/ing31_m0_lv20.webp", "res://art/ing31_m0_lv21.webp", "res://art/ing31_m0_lv22.webp", "res://art/ing31_m0_lv23.webp", "res://art/ing31_m0_lv24.webp", "res://art/ing31_m0_lv25.webp", "res://art/ing31_m0_lv26.webp", "res://art/ing31_m0_lv27.webp", "res://art/ing31_m0_lv28.webp", "res://art/ing31_m0_lv29.webp", "res://art/ing31_m0_lv30.webp"],
	["res://art/ing31_m1_lv00.webp", "res://art/ing31_m1_lv01.webp", "res://art/ing31_m1_lv02.webp", "res://art/ing31_m1_lv03.webp", "res://art/ing31_m1_lv04.webp", "res://art/ing31_m1_lv05.webp", "res://art/ing31_m1_lv06.webp", "res://art/ing31_m1_lv07.webp", "res://art/ing31_m1_lv08.webp", "res://art/ing31_m1_lv09.webp", "res://art/ing31_m1_lv10.webp", "res://art/ing31_m1_lv11.webp", "res://art/ing31_m1_lv12.webp", "res://art/ing31_m1_lv13.webp", "res://art/ing31_m1_lv14.webp", "res://art/ing31_m1_lv15.webp", "res://art/ing31_m1_lv16.webp", "res://art/ing31_m1_lv17.webp", "res://art/ing31_m1_lv18.webp", "res://art/ing31_m1_lv19.webp", "res://art/ing31_m1_lv20.webp", "res://art/ing31_m1_lv21.webp", "res://art/ing31_m1_lv22.webp", "res://art/ing31_m1_lv23.webp", "res://art/ing31_m1_lv24.webp", "res://art/ing31_m1_lv25.webp", "res://art/ing31_m1_lv26.webp", "res://art/ing31_m1_lv27.webp", "res://art/ing31_m1_lv28.webp", "res://art/ing31_m1_lv29.webp", "res://art/ing31_m1_lv30.webp"],
	["res://art/ing31_m2_lv00.webp", "res://art/ing31_m2_lv01.webp", "res://art/ing31_m2_lv02.webp", "res://art/ing31_m2_lv03.webp", "res://art/ing31_m2_lv04.webp", "res://art/ing31_m2_lv05.webp", "res://art/ing31_m2_lv06.webp", "res://art/ing31_m2_lv07.webp", "res://art/ing31_m2_lv08.webp", "res://art/ing31_m2_lv09.webp", "res://art/ing31_m2_lv10.webp", "res://art/ing31_m2_lv11.webp", "res://art/ing31_m2_lv12.webp", "res://art/ing31_m2_lv13.webp", "res://art/ing31_m2_lv14.webp", "res://art/ing31_m2_lv15.webp", "res://art/ing31_m2_lv16.webp", "res://art/ing31_m2_lv17.webp", "res://art/ing31_m2_lv18.webp", "res://art/ing31_m2_lv19.webp", "res://art/ing31_m2_lv20.webp", "res://art/ing31_m2_lv21.webp", "res://art/ing31_m2_lv22.webp", "res://art/ing31_m2_lv23.webp", "res://art/ing31_m2_lv24.webp", "res://art/ing31_m2_lv25.webp", "res://art/ing31_m2_lv26.webp", "res://art/ing31_m2_lv27.webp", "res://art/ing31_m2_lv28.webp", "res://art/ing31_m2_lv29.webp", "res://art/ing31_m2_lv30.webp"],
	["res://art/ing31_m3_lv00.webp", "res://art/ing31_m3_lv01.webp", "res://art/ing31_m3_lv02.webp", "res://art/ing31_m3_lv03.webp", "res://art/ing31_m3_lv04.webp", "res://art/ing31_m3_lv05.webp", "res://art/ing31_m3_lv06.webp", "res://art/ing31_m3_lv07.webp", "res://art/ing31_m3_lv08.webp", "res://art/ing31_m3_lv09.webp", "res://art/ing31_m3_lv10.webp", "res://art/ing31_m3_lv11.webp", "res://art/ing31_m3_lv12.webp", "res://art/ing31_m3_lv13.webp", "res://art/ing31_m3_lv14.webp", "res://art/ing31_m3_lv15.webp", "res://art/ing31_m3_lv16.webp", "res://art/ing31_m3_lv17.webp", "res://art/ing31_m3_lv18.webp", "res://art/ing31_m3_lv19.webp", "res://art/ing31_m3_lv20.webp", "res://art/ing31_m3_lv21.webp", "res://art/ing31_m3_lv22.webp", "res://art/ing31_m3_lv23.webp", "res://art/ing31_m3_lv24.webp", "res://art/ing31_m3_lv25.webp", "res://art/ing31_m3_lv26.webp", "res://art/ing31_m3_lv27.webp", "res://art/ing31_m3_lv28.webp", "res://art/ing31_m3_lv29.webp", "res://art/ing31_m3_lv30.webp"],
	["res://art/ing31_m4_lv00.webp", "res://art/ing31_m4_lv01.webp", "res://art/ing31_m4_lv02.webp", "res://art/ing31_m4_lv03.webp", "res://art/ing31_m4_lv04.webp", "res://art/ing31_m4_lv05.webp", "res://art/ing31_m4_lv06.webp", "res://art/ing31_m4_lv07.webp", "res://art/ing31_m4_lv08.webp", "res://art/ing31_m4_lv09.webp", "res://art/ing31_m4_lv10.webp", "res://art/ing31_m4_lv11.webp", "res://art/ing31_m4_lv12.webp", "res://art/ing31_m4_lv13.webp", "res://art/ing31_m4_lv14.webp", "res://art/ing31_m4_lv15.webp", "res://art/ing31_m4_lv16.webp", "res://art/ing31_m4_lv17.webp", "res://art/ing31_m4_lv18.webp", "res://art/ing31_m4_lv19.webp", "res://art/ing31_m4_lv20.webp", "res://art/ing31_m4_lv21.webp", "res://art/ing31_m4_lv22.webp", "res://art/ing31_m4_lv23.webp", "res://art/ing31_m4_lv24.webp", "res://art/ing31_m4_lv25.webp", "res://art/ing31_m4_lv26.webp", "res://art/ing31_m4_lv27.webp", "res://art/ing31_m4_lv28.webp", "res://art/ing31_m4_lv29.webp", "res://art/ing31_m4_lv30.webp"],
]
const LEVEL_NAMES: Array = ["粗料原条", "方孔通宝", "切方正坯", "八卦手镜", "八棱晶柱", "鎏金法铃", "束腰飞边", "素面元宝", "玲珑金葫", "如意金杖", "菱纹宝匣", "海棠宝花", "瑞兽貔貅", "三足宝鼎", "摇钱宝树", "仙鹤衔芝", "鎏金方牌", "玲珑宝塔", "兽首衔环", "天子宝剑", "四扉宝尊", "金蟾献宝", "丹凤朝阳", "雷纹方鼎", "浑天星仪", "玄武镇海", "九龙宝座", "莲座宝盏", "蟠龙戏珠", "金帆宝船", "混元镇国天玺"]
const MAT_PREFIX: Array = ["铜·", "银·", "金·", "赤·", "翠·"]
const STAGE_MIN_LV := [0, 6, 11, 16, 21, 26]
const STAGE_NAMES := ["粗坯开炉", "百炼成珍", "灵宝生辉", "匠心传世", "瑞兽祥器", "镇国神工"]

static func _stage_for_level(lv: int) -> int:
	if lv >= 26:
		return 5
	if lv >= 21:
		return 4
	if lv >= 16:
		return 3
	if lv >= 11:
		return 2
	if lv >= 6:
		return 1
	return 0

static func _ingot_label(t_idx: int, lv: int) -> String:
	return String(MAT_PREFIX[clampi(t_idx, 0, 4)]) + String(LEVEL_NAMES[clampi(lv, 0, 30)])

# INGOT_LAYOUT_BEGIN（离线生成：155 项 Vector4(box_w, box_h, pv_x, pv_y)，无底座纯本体可见底落 y=468、主体中心 x=632）
const INGOT_LAYOUT := [
	Vector4(159.05, 130.27, 79.72, 129.14), Vector4(131.15, 132.73, 65.57, 131.46), Vector4(150.70, 134.91, 75.35, 133.48), Vector4(119.90, 137.21, 59.95, 135.91), Vector4(156.13, 139.77, 77.88, 138.29),
	Vector4(81.59, 141.01, 40.79, 139.67), Vector4(141.89, 143.94, 70.94, 142.57), Vector4(195.55, 146.19, 97.54, 144.80), Vector4(77.00, 147.00, 38.50, 145.95), Vector4(148.16, 149.94, 74.08, 148.51),
	Vector4(162.79, 153.10, 81.40, 151.55), Vector4(161.42, 155.27, 80.71, 153.74), Vector4(146.49, 158.17, 73.43, 156.66), Vector4(146.74, 159.25, 73.37, 157.74), Vector4(152.23, 162.28, 76.12, 159.96),
	Vector4(85.24, 165.74, 42.62, 162.18), Vector4(167.59, 166.39, 83.60, 164.80), Vector4(75.11, 167.80, 37.55, 166.20), Vector4(230.04, 171.98, 115.02, 169.79), Vector4(173.10, 172.27, 87.17, 171.04),
	Vector4(122.74, 172.41, 61.37, 172.00), Vector4(200.45, 178.02, 100.22, 176.11), Vector4(176.40, 178.96, 88.84, 178.10), Vector4(163.22, 179.45, 81.61, 179.45), Vector4(119.80, 184.31, 59.90, 182.56),
	Vector4(190.25, 187.53, 94.90, 184.81), Vector4(134.73, 189.26, 67.37, 187.45), Vector4(192.44, 191.07, 96.22, 189.23), Vector4(165.33, 192.35, 82.66, 190.97), Vector4(183.94, 194.11, 91.74, 192.72),
	Vector4(183.64, 197.77, 91.82, 195.88), Vector4(140.73, 130.68, 70.37, 129.34), Vector4(135.02, 132.77, 67.51, 131.49), Vector4(150.70, 134.55, 75.35, 133.48), Vector4(120.23, 137.21, 60.11, 135.91),
	Vector4(144.00, 139.54, 72.00, 138.17), Vector4(93.44, 139.67, 46.72, 139.33), Vector4(133.66, 143.94, 66.83, 142.57), Vector4(199.43, 146.25, 99.95, 144.82), Vector4(81.79, 148.07, 40.72, 146.66),
	Vector4(148.16, 149.22, 73.90, 147.80), Vector4(171.66, 153.27, 85.83, 151.63), Vector4(154.79, 155.16, 77.21, 153.68), Vector4(152.90, 157.78, 76.45, 155.53), Vector4(153.94, 159.64, 76.97, 158.12),
	Vector4(162.67, 162.67, 81.14, 160.74), Vector4(72.17, 166.55, 36.09, 164.57), Vector4(170.51, 166.45, 85.25, 164.82), Vector4(83.11, 170.26, 41.55, 168.64), Vector4(199.98, 171.41, 99.99, 169.50),
	Vector4(177.85, 172.76, 89.35, 171.49), Vector4(123.62, 173.65, 61.81, 173.24), Vector4(188.57, 178.24, 94.28, 176.00), Vector4(179.84, 180.70, 89.92, 178.55), Vector4(158.04, 179.88, 79.24, 179.46),
	Vector4(142.62, 184.31, 71.31, 182.56), Vector4(188.40, 188.85, 94.65, 186.15), Vector4(124.36, 187.88, 62.18, 186.54), Vector4(196.28, 191.14, 98.14, 189.27), Vector4(157.77, 190.96, 78.89, 190.51),
	Vector4(191.34, 193.64, 94.52, 192.72), Vector4(168.23, 196.81, 83.88, 196.81), Vector4(149.75, 130.85, 74.87, 129.43), Vector4(139.86, 132.86, 69.93, 131.53), Vector4(148.68, 135.23, 74.34, 133.82),
	Vector4(122.57, 136.55, 61.29, 135.58), Vector4(139.12, 138.79, 70.06, 137.46), Vector4(90.32, 141.01, 45.16, 140.01), Vector4(121.32, 143.94, 60.49, 142.57), Vector4(178.19, 146.37, 89.31, 145.10),
	Vector4(90.17, 147.35, 45.08, 146.30), Vector4(158.36, 151.19, 78.80, 149.31), Vector4(160.71, 152.68, 80.36, 151.15), Vector4(161.42, 155.27, 80.71, 153.74), Vector4(157.41, 157.78, 78.70, 155.90),
	Vector4(149.76, 159.64, 74.69, 158.12), Vector4(161.49, 161.49, 81.71, 159.57), Vector4(111.79, 165.33, 55.90, 161.79), Vector4(169.66, 166.03, 84.83, 164.82), Vector4(86.54, 169.85, 43.27, 168.64),
	Vector4(198.85, 170.91, 99.42, 169.49), Vector4(169.39, 171.85, 85.10, 170.62), Vector4(138.76, 174.49, 69.38, 173.25), Vector4(196.15, 178.40, 98.08, 176.07), Vector4(179.39, 179.39, 89.91, 178.11),
	Vector4(171.70, 181.19, 85.85, 179.89), Vector4(143.93, 186.57, 72.19, 183.47), Vector4(183.44, 185.65, 91.72, 183.88), Vector4(131.02, 186.53, 65.51, 186.09), Vector4(194.34, 192.03, 97.17, 190.18),
	Vector4(142.43, 192.35, 71.44, 190.52), Vector4(198.41, 195.11, 98.97, 193.22), Vector4(150.68, 197.77, 75.34, 196.35), Vector4(141.10, 130.69, 70.55, 129.34), Vector4(129.88, 132.73, 64.94, 131.46),
	Vector4(149.89, 135.25, 74.94, 133.83), Vector4(121.33, 135.89, 60.67, 134.60), Vector4(136.14, 139.46, 68.07, 138.13), Vector4(82.93, 141.01, 41.46, 140.01), Vector4(132.35, 142.90, 66.18, 141.88),
	Vector4(213.57, 146.96, 106.79, 145.43), Vector4(80.54, 147.71, 40.09, 146.30), Vector4(156.36, 149.66, 77.62, 148.54), Vector4(154.03, 152.57, 77.02, 151.47), Vector4(172.30, 155.48, 86.15, 153.84),
	Vector4(151.39, 158.17, 75.51, 156.28), Vector4(149.76, 159.64, 74.69, 158.12), Vector4(155.72, 161.88, 77.86, 159.96), Vector4(83.45, 165.33, 41.73, 162.18), Vector4(170.08, 166.84, 85.04, 164.82),
	Vector4(77.46, 169.43, 38.73, 167.82), Vector4(243.57, 171.08, 121.79, 169.34), Vector4(169.80, 171.43, 85.10, 170.21), Vector4(134.14, 172.82, 67.28, 172.00), Vector4(204.94, 178.10, 102.47, 176.15),
	Vector4(173.42, 178.53, 86.71, 177.25), Vector4(167.41, 180.75, 83.71, 180.32), Vector4(147.97, 183.86, 73.98, 182.11), Vector4(186.57, 187.46, 93.06, 184.79), Vector4(141.23, 186.53, 70.62, 186.53),
	Vector4(197.76, 191.17, 98.64, 189.28), Vector4(150.67, 192.35, 75.34, 190.97), Vector4(190.40, 196.00, 95.20, 194.13), Vector4(152.46, 198.25, 76.23, 196.36), Vector4(134.74, 130.57, 67.37, 129.28),
	Vector4(127.36, 132.41, 63.68, 131.15), Vector4(138.67, 135.04, 69.34, 133.72), Vector4(112.11, 136.88, 56.06, 135.58), Vector4(137.80, 139.80, 68.90, 138.46), Vector4(86.41, 140.67, 43.21, 139.67),
	Vector4(141.54, 143.59, 70.94, 142.23), Vector4(226.42, 147.17, 113.21, 145.56), Vector4(72.80, 147.00, 36.57, 146.30), Vector4(158.76, 150.82, 79.19, 149.31), Vector4(156.72, 152.61, 78.17, 151.12),
	Vector4(159.81, 155.24, 79.90, 153.72), Vector4(151.43, 155.88, 75.90, 154.77), Vector4(151.29, 159.25, 75.46, 157.74), Vector4(160.71, 160.71, 80.36, 159.95), Vector4(96.60, 164.93, 48.30, 162.57),
	Vector4(173.97, 166.51, 86.98, 164.86), Vector4(76.21, 170.26, 38.11, 168.64), Vector4(222.06, 171.30, 111.29, 169.19), Vector4(176.52, 172.74, 88.68, 171.48), Vector4(149.37, 172.82, 74.68, 172.41),
	Vector4(196.68, 177.95, 98.57, 176.07), Vector4(172.56, 179.39, 86.28, 177.68), Vector4(162.68, 180.75, 80.91, 179.46), Vector4(158.42, 184.31, 79.43, 182.56), Vector4(188.38, 187.49, 93.97, 184.79),
	Vector4(130.36, 188.80, 65.18, 187.00), Vector4(204.97, 191.30, 102.48, 189.35), Vector4(147.11, 191.88, 73.33, 190.97), Vector4(193.19, 195.05, 96.60, 193.19), Vector4(173.18, 198.73, 86.59, 198.73),
]
# INGOT_LAYOUT_END

# INGOT_BODY_W_BEGIN（离线生成：155 项每件立绘主体可见宽度 px，用于贴合投影）
const INGOT_BODY_W := [
	157.16, 128.62, 148.55, 117.28, 153.53, 78.90, 139.14, 192.29, 74.20, 145.30,
	159.69, 158.35, 143.86, 144.47, 149.14, 82.08, 164.80, 71.91, 225.66, 168.56,
	119.46, 196.63, 174.27, 159.80, 116.29, 187.08, 131.13, 188.77, 161.66, 179.78,
	179.87, 138.05, 132.45, 149.26, 117.61, 141.26, 90.78, 130.92, 196.11, 79.32,
	144.96, 168.39, 152.20, 150.64, 150.90, 159.96, 69.00, 167.26, 79.86, 196.17,
	173.61, 119.49, 184.98, 177.26, 155.04, 138.23, 185.70, 120.78, 192.54, 154.14,
	185.35, 164.01, 146.90, 137.19, 145.85, 119.97, 137.46, 87.63, 118.92, 176.07,
	87.36, 156.09, 158.42, 158.35, 154.40, 147.10, 158.03, 108.65, 167.24, 83.31,
	195.06, 165.30, 135.44, 192.41, 177.25, 168.25, 138.15, 180.79, 127.46, 190.64,
	139.22, 195.11, 146.91, 138.41, 127.36, 147.03, 118.75, 133.48, 80.24, 129.63,
	209.51, 77.37, 154.50, 151.10, 169.02, 148.75, 147.10, 152.63, 80.30, 166.84,
	74.23, 238.93, 166.13, 130.44, 201.04, 170.02, 163.97, 144.46, 183.45, 137.68,
	194.46, 147.01, 186.67, 148.69, 132.17, 124.84, 136.03, 109.51, 135.14, 83.73,
	139.15, 224.26, 70.35, 156.12, 154.10, 156.77, 148.83, 148.64, 158.42, 93.46,
	170.66, 72.97, 218.36, 172.32, 146.08, 193.40, 169.14, 159.23, 152.71, 185.24,
	126.76, 201.06, 143.91, 189.48, 169.40,
]
# INGOT_BODY_W_END

const INGOT_CX := 632.0
const INGOT_GROUND_Y := 468.0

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
const RECT_LEFT_PANEL := Rect2(62, 114, 210, 536)
const RECT_SHOP := Rect2(76, 158, 182, 104)
const RECT_RIGHT_PANEL := Rect2(1004, 114, 214, 538)
const RECT_AUTO_SWITCH := Rect2(1018, 560, 186, 38)
const RECT_AUTO_TARGET := Rect2(1018, 602, 186, 36)


const TREASURE_SHORT_PERKS := ["赏钱+6%·自动", "铜渣回收+6%", "大暴+2.5%", "小成·赏+8%", "碎率-8%", "赏钱+20%", "狂暴9格·抗疲", "大通关神器"]
const CRAFT_ORDER := ["start", "value", "fatigue", "salvage"]

# 顶部按钮
const RECT_SOUND := Rect2(930, 22, 88, 42)
const RECT_CRAFT := Rect2(1024, 22, 88, 42)
const RECT_HELP := Rect2(1122, 22, 104, 42)

# 底部胶囊（锤势 / 注额 / 材料库）
const RECT_STANCE := Rect2(292, 604, 182, 38)
const RECT_STAKE_PILL := Rect2(482, 604, 262, 38)
const RECT_MAT := Rect2(752, 604, 236, 38)

# 弹窗面板全局矩形与按钮矩形（全部在面板内，子 Label 用面板内局部坐标）
const HELP_PANEL_R := Rect2(250, 84, 780, 552)
const HELP_CLOSE_L := Vector2(290, 474)
const HELP_CLOSE_R := Rect2(540, 558, 200, 52)

const MAT_PANEL_R := Rect2(170, 64, 940, 592)
const MAT_CLOSE_R := Rect2(970, 80, 116, 36)
const MAT_ROW_Y0 := 158.0
const MAT_ROW_STEP := 94.0
const MAT_USE_GLOBAL_X := 732.0   # 170 + 562
const MAT_REFINE_GLOBAL_X := 888.0 # 170 + 718
const MAT_BTN_GLOBAL_Y_OFF := 20.0

const CRAFT_PANEL_R := Rect2(210, 104, 860, 512)
const CRAFT_CLOSE_R := Rect2(930, 120, 116, 36)
const CRAFT_ROW_Y0 := 182.0
const CRAFT_ROW_STEP := 92.0
const CRAFT_BUY_GLOBAL_X := 792.0 # 210 + 582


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
var _last_indep_lv := -1
var _prev_frame_level := 0
var tex_hammer: Texture2D = null
var tex_coin: Texture2D = null
var tex_lock: Texture2D = null
var tex_bolt: Texture2D = null
var tex_gift: Texture2D = null
var tex_treasures: Array = []
const BET_SHORT := ["小注×0.5", "中注×1", "大注×2.5"]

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
var lbl_right_sub: Label = null
var craft_btn_panel: Panel = null
var lbl_craft_btn: Label = null
var bet_pill_panel: Panel = null
var mat_entry_panel: Panel = null
var lbl_mat_entry: Label = null
var orn_pool: Array = []
var tex_ornaments: Array = []

var mat_overlay: Control = null
var mat_panel: Panel = null
var mat_row_panels: Array = []
var mat_name_lbls: Array = []
var mat_info_lbls: Array = []
var mat_use_panels: Array = []
var mat_use_lbls: Array = []
var mat_refine_panels: Array = []
var mat_refine_lbls: Array = []
var mat_open := false
var mat_close_panel: Panel = null

var craft_overlay: Control = null
var craft_panel: Panel = null
var craft_row_panels: Array = []
var craft_name_lbls: Array = []
var craft_desc_lbls: Array = []
var craft_buy_panels: Array = []
var craft_buy_lbls: Array = []
var craft_open := false
var craft_close_panel: Panel = null

# 浮层
var offer_overlay: Control = null
var offer_name_lbls: Array = []
var offer_desc_lbls: Array = []
var offer_icon_rects: Array = []
var offer_card_rects: Array = []
var offer_cancel_rect := Rect2(540, 566, 200, 40)
var help_overlay: Control = null
var help_rule_lbls: Array = []
var help_close_rect := Rect2(540, 558, 200, 52)
var win_overlay: Control = null
var win_continue_rect := Rect2(360, 510, 260, 60)
var win_restart_rect := Rect2(660, 510, 260, 60)
var win_shown := false

# 特效与动画状态
var fx_layer: Node2D = null
var shadow_layer: Node2D = null
var _shadow_half_w := 62.0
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
var help_panel_node: Panel = null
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
			draw_set_transform(Vector2(632, 378), 0.0, Vector2(1.0, 0.52))
			draw_arc(Vector2.ZERO, lerpf(72.0, 205.0, rp), 0.0, TAU, 48, Color(1.0, 0.82, 0.28, (1.0 - rp) * 0.85), lerpf(6.0, 1.5, rp), true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 随等级增多的环绕小金星（椭圆轨道公转，少而精）
		if orbit_count > 0:
			for i in orbit_count:
				var a := orbit_t * 1.15 + float(i) * TAU / float(orbit_count)
				var p := Vector2(632.0 + cos(a) * 122.0, 378.0 + sin(a) * 56.0)
				var r := 6.0
				var pts := PackedVector2Array()
				for k in 8:
					var rr := r if k % 2 == 0 else r * 0.36
					pts.append(p + Vector2(cos(float(k) * PI / 4.0 + orbit_t), sin(float(k) * PI / 4.0 + orbit_t)) * rr)
				draw_colored_polygon(pts, Color(orbit_col.r, orbit_col.g, orbit_col.b, 0.92))
				draw_circle(p, 2.0, Color(1.0, 0.97, 0.85, 0.95))
		if arc_alpha > 0.01:
			# 挥锤破风弧光：以挥锤轨迹圆心画一段极淡暖金弧
			var center := Vector2(800, 258)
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
	econ = Econ3.new(0)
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
	tex_coin = load("res://art/icon_coin_gold.png")
	tex_lock = load("res://art/icon_lock.png")
	tex_bolt = load("res://art/icon_bolt.png")
	tex_gift = load("res://art/icon_gift.png")
	tex_icons = {"star_badge": load("res://art/icon_star_badge.png"), "shield": load("res://art/icon_shield.png"), "clover": load("res://art/icon_clover.png"), "coin": tex_coin, "copper": load("res://art/icon_coin_copper.png"), "flame": load("res://art/icon_flame.png")}
	for i in 8:
		tex_treasures.append(load(String(Econ3.TREASURES[i]["art"])))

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
	l.custom_minimum_size = Vector2.ZERO
	parent.add_child(l)
	l.size = sz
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
	lbl_bank_num = add_lbl(bank_card, Vector2(58, 24), Vector2(196, 36), "500", 25, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)

	# 顶部中间标题（解锁珍宝阁后切换成当前卷宝物进度）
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
	lbl_top_goal = add_lbl(header_center_box, Vector2(0, 2), Vector2(560, 26), "集齐上卷四宝，金铺小成", 15, Color(0.99, 0.95, 0.85), true)
	lbl_top_goal.add_theme_color_override("font_outline_color", Color(0.06, 0.24, 0.15, 0.85))
	lbl_top_goal.add_theme_constant_override("outline_size", 4)
	top_goal_icons.clear()
	for i in 4:
		var ic := add_tex(header_center_box, Vector2(146 + i * 70, 26), Vector2(56, 44), tex_treasures[i])
		ic.modulate = Color(1, 1, 1, 0.28)
		top_goal_icons.append(ic)
	lbl_top_goal.visible = false

	# 右上按钮：音效（930）、秘技（1024，解锁后出现）、玩法说明（1122）
	var sb_btn = add_panel(self, RECT_SOUND, PAPER, BORDER_SOFT, 12)
	lbl_sound = add_lbl(sb_btn, Vector2.ZERO, sb_btn.size, "音效：开", 15, INK, true)
	craft_btn_panel = add_panel(self, RECT_CRAFT, Color(1.0, 0.94, 0.76), GOLD_BORDER, 12)
	lbl_craft_btn = add_lbl(craft_btn_panel, Vector2.ZERO, craft_btn_panel.size, "秘技 G", 15, Color(0.65, 0.36, 0.04), true)
	craft_btn_panel.visible = false
	var hb = add_panel(self, RECT_HELP, PAPER, BORDER_SOFT, 12)
	add_lbl(hb, Vector2.ZERO, hb.size, "玩法说明", 15, INK, true)

	# 顶部一体信息牌（器型名 + 等级 + 品阶 + 估值 + 狂暴槽 + 五档概率）
	board_panel = add_panel(self, Rect2(296, 96, 688, 142), PAPER, GOLD_BORDER, 20)
	add_hl(board_panel, Rect2(24, 4, 640, 3), Color(1, 1, 1, 0.85), 2)
	lbl_item_name = add_lbl(board_panel, Vector2(18, 8), Vector2(180, 30), "粗铜原条", 20, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	level_badge_bg = Panel.new()
	var badge_bg := level_badge_bg
	badge_bg.position = Vector2(202, 9)
	badge_bg.size = Vector2(66, 28)
	badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_bg.add_theme_stylebox_override("panel", sb_style(Color(0.98, 0.86, 0.54), GOLD_DARK, 1, 14, false))
	board_panel.add_child(badge_bg)
	lbl_level_badge = add_lbl(badge_bg, Vector2.ZERO, badge_bg.size, "+0", 18, Color(0.35, 0.2, 0.04), true)
	lbl_val_cap = add_lbl(board_panel, Vector2(276, 10), Vector2(170, 26), "凡品料", 13, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)

	frenzy_row = Control.new()
	frenzy_row.position = Vector2(516, 8)
	frenzy_row.size = Vector2(158, 48)
	frenzy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_panel.add_child(frenzy_row)
	lbl_frenzy_cap = add_lbl(frenzy_row, Vector2(0, 0), Vector2(154, 22), "狂暴 0/12", 13, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	frenzy_pips.clear()
	for i in Econ3.FRENZY_NEED:
		var pip := Panel.new()
		pip.position = Vector2(10 + i * 11, 26)
		pip.size = Vector2(9, 15)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_theme_stylebox_override("panel", sb_style(Color(0.9, 0.88, 0.82), Color(0.8, 0.76, 0.7), 1, 3, false))
		frenzy_row.add_child(pip)
		frenzy_pips.append(pip)
	frenzy_row.visible = false

	lbl_value = add_lbl(board_panel, Vector2(18, 44), Vector2(378, 50), "50 文", 38, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_value.add_theme_color_override("font_color", Color(0.85, 0.52, 0.04))
	lbl_profit = add_lbl(board_panel, Vector2(398, 44), Vector2(124, 50), "本钱 50\n未涨", 12, INK_SOFT, true, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_profit.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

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

	# 台面去掉丝绒软垫与一切底座承托：只留器物本体，正下方一层贴合体宽的柔和椭圆接触投影
	shadow_layer = Node2D.new()
	shadow_layer.position = Vector2(INGOT_CX, INGOT_GROUND_Y + 2.0)
	shadow_layer.z_index = 0
	add_child(shadow_layer)
	shadow_layer.draw.connect(func() -> void:
		var widen := 1.0 + 0.10 * _item_squash
		for k in 8:
			var t_k := float(k) / 7.0
			var rx := lerpf(_shadow_half_w * 1.32, _shadow_half_w * 0.28, t_k) * widen
			var alpha := 0.032 + t_k * 0.050
			shadow_layer.draw_set_transform(Vector2(0, 0), 0.0, Vector2(1.0, 0.22))
			shadow_layer.draw_circle(Vector2.ZERO, maxf(8.0, rx), Color(0.0, 0.05, 0.025, alpha))
			shadow_layer.draw_set_transform(Vector2(0, 0), 0.0, Vector2.ONE)
	)

	# 胚子精灵（点它也能锤！）；每级独立完整立绘直接替换本体，orn_pool 保持隐藏不再叠加
	item_tex = add_tex(self, Vector2(640 - 104.3, 452 - 166.0), Vector2(210, 168), tex_ingots[0][0])
	item_tex.material = item_mat
	item_tex.pivot_offset = Vector2(104.3, 166.0)
	orn_pool.clear()
	for i in 40:
		var orc := TextureRect.new()
		orc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		orc.stretch_mode = TextureRect.STRETCH_SCALE
		orc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		orc.visible = false
		item_tex.add_child(orc)
		orn_pool.append(orc)

	hammer_tex = add_tex(self, Vector2(700, 220), Vector2(85, 212), tex_hammer)
	hammer_tex.stretch_mode = TextureRect.STRETCH_SCALE

	# 两个核心大按钮
	forge_btn = add_panel(self, RECT_FORGE, Color(1.0, 0.55, 0.16), Color(0.83, 0.37, 0.05), 20, true)
	forge_btn.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.55, 0.16), Color(0.80, 0.34, 0.04), 2, 20, true, 7))
	add_hl(forge_btn, Rect2(18, 7, 304, 13), Color(1, 1, 1, 0.20), 7)
	lbl_forge_main = add_lbl(forge_btn, Vector2(0, 8), Vector2(340, 38), "再锻一次", 28, Color(1, 1, 1), true)
	lbl_forge_main.add_theme_color_override("font_outline_color", Color(0.55, 0.22, 0.02, 0.8))
	lbl_forge_main.add_theme_constant_override("outline_size", 4)
	lbl_forge_sub = add_lbl(forge_btn, Vector2(0, 46), Vector2(340, 26), "成功可涨到 60 文", 14, Color(1.0, 0.97, 0.86), true)
	var key_cap1 := add_panel(forge_btn, Rect2(268, 11, 56, 23), Color(1, 1, 1, 0.90), Color(0.85, 0.55, 0.20), 7, false)
	add_lbl(key_cap1, Vector2.ZERO, key_cap1.size, "空格", 13, Color(0.64, 0.28, 0.04), true)

	cash_btn = add_panel(self, RECT_CASH, Color(0.16, 0.75, 0.40), Color(0.08, 0.48, 0.24), 20, true)
	cash_btn.add_theme_stylebox_override("panel", sb_style(Color(0.16, 0.75, 0.40), Color(0.06, 0.46, 0.22), 2, 20, true, 7))
	add_hl(cash_btn, Rect2(18, 7, 304, 13), Color(1, 1, 1, 0.20), 7)
	lbl_cash_main = add_lbl(cash_btn, Vector2(0, 8), Vector2(340, 38), "收手拿钱", 28, Color(1, 1, 1), true)
	lbl_cash_main.add_theme_color_override("font_outline_color", Color(0.03, 0.3, 0.13, 0.85))
	lbl_cash_main.add_theme_constant_override("outline_size", 4)
	lbl_cash_sub = add_lbl(cash_btn, Vector2(0, 46), Vector2(340, 26), "落袋 +50 文", 14, Color(0.92, 1.0, 0.94), true)
	var key_cap2 := add_panel(cash_btn, Rect2(240, 11, 84, 23), Color(1, 1, 1, 0.90), Color(0.24, 0.66, 0.36), 7, false)
	add_lbl(key_cap2, Vector2.ZERO, key_cap2.size, "回车 / S", 13, Color(0.06, 0.40, 0.19), true)

	# 锤势胶囊
	stance_box = Control.new()
	stance_box.position = Vector2.ZERO
	stance_box.size = Vector2(1280, 720)
	stance_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stance_box)
	stance_pill = add_panel(stance_box, RECT_STANCE, Color(1.0, 0.93, 0.80), Color(0.88, 0.56, 0.14), 19, false)
	lbl_stance = add_lbl(stance_pill, Vector2(0, 0), Vector2(150, 38), "锤势：搏锤", 16, Color(0.72, 0.36, 0.04), true)
	var stance_cap := add_panel(stance_pill, Rect2(RECT_STANCE.size.x - 40, 7, 32, 24), Color(1, 1, 1, 0.85), BORDER_SOFT, 7, false)
	add_lbl(stance_cap, Vector2.ZERO, stance_cap.size, "Tab", 11, INK_SOFT, true)

	# 底部注额胶囊（点击或 B 键切小/中/大注）与材料库入口（点击或 M 键）
	stake_box = Control.new()
	stake_box.position = Vector2.ZERO
	stake_box.size = Vector2(1280, 720)
	stake_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stake_box)
	bet_pill_panel = add_panel(stake_box, RECT_STAKE_PILL, PAPER, GOLD_BORDER, 19, false)
	lbl_stake = add_lbl(bet_pill_panel, Vector2(10, 0), Vector2(208, 38), "中注×1 · 胚50", 14, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	var bet_cap := add_panel(bet_pill_panel, Rect2(RECT_STAKE_PILL.size.x - 40, 7, 32, 24), Color(0.96, 0.93, 0.85), BORDER_SOFT, 7, false)
	add_lbl(bet_cap, Vector2.ZERO, bet_cap.size, "B", 12, INK, true)

	mat_entry_panel = add_panel(stake_box, RECT_MAT, Color(1.0, 0.95, 0.82), GOLD_BORDER, 19, false)
	lbl_mat_entry = add_lbl(mat_entry_panel, Vector2(10, 0), Vector2(188, 38), "粗铜料·凡品", 14, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	var mat_cap := add_panel(mat_entry_panel, Rect2(RECT_MAT.size.x - 40, 7, 32, 24), Color(1, 1, 1, 0.88), GOLD_BORDER, 7, false)
	add_lbl(mat_cap, Vector2.ZERO, mat_cap.size, "M", 12, GOLD_DARK, true)
	stake_box.visible = false

	# 底部一句话铭牌
	bottom_pill = add_panel(self, Rect2(286, 650, 708, 34), Color(1.0, 0.97, 0.90, 0.97), GOLD_BORDER, 17, false)
	lbl_bottom = add_lbl(bottom_pill, Vector2(8, 0), Vector2(692, 34), "", 15, Color(0.36, 0.23, 0.10), true)
	lbl_bottom.add_theme_constant_override("outline_size", 0)

	# 左栏赌具箱
	left_panel = add_panel(self, RECT_LEFT_PANEL, PAPER_WARM, GOLD_BORDER, 20)
	add_tex(left_panel, Vector2(18, 12), Vector2(30, 30), tex_gift)
	add_lbl(left_panel, Vector2(52, 10), Vector2(140, 34), "赌具箱", 22, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	shop_btn_panel = add_panel(left_panel, Rect2(14, 44, 182, 104), Color(1.0, 0.94, 0.74), GOLD, 16, false)
	lbl_ticket_badge = add_lbl(shop_btn_panel, Vector2(6, 12), Vector2(170, 34), "有 1 张券！", 20, GOLD_DARK, true)
	lbl_left_hint = add_lbl(shop_btn_panel, Vector2(10, 48), Vector2(162, 48), "点这里三选一\n挑一件强力符牌", 14, INK_SOFT)
	lbl_left_hint.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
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
	left_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	left_panel.visible = false

	# 右侧珍宝阁（上下卷各 4 件，phase_one_done 后自动切换下卷）
	right_panel = add_panel(self, RECT_RIGHT_PANEL, PAPER_WARM, GOLD_BORDER, 20)
	add_lbl(right_panel, Vector2(0, 8), Vector2(214, 32), "珍 宝 阁", 23, INK, true)
	lbl_right_sub = add_lbl(right_panel, Vector2(0, 38), Vector2(214, 22), "上卷 · 集四宝小成", 13, INK_SOFT)
	treasure_panels.clear()
	treasure_icons.clear()
	treasure_name_lbls.clear()
	treasure_price_lbls.clear()
	treasure_perk_lbls.clear()
	for i in 4:
		var tr := Rect2(14, 64 + i * 96, 186, 88)
		var tp := add_panel(right_panel, tr, PAPER, BORDER_SOFT, 14, false)
		var tic := add_tex(tp, Vector2(4, 12), Vector2(72, 64), tex_treasures[i])
		var tnl := add_lbl(tp, Vector2(78, 6), Vector2(106, 24), String(Econ3.TREASURES[i]["name"]), 15, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var tpl := add_lbl(tp, Vector2(78, 30), Vector2(106, 24), "", 14, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var tkl := add_lbl(tp, Vector2(78, 56), Vector2(106, 24), TREASURE_SHORT_PERKS[i], 11, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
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
	lbl_auto_target = add_lbl(atg, Vector2.ZERO, atg.size, "自动到 +5 收手", 14, INK_SOFT, true)
	auto_box.visible = false
	right_panel.visible = false

	_hit_float = add_lbl(self, Vector2(480, 244), Vector2(320, 40), "", 24, GOLD_DARK, true)
	_hit_float.add_theme_color_override("font_outline_color", Color(1, 0.99, 0.95, 0.98))
	_hit_float.add_theme_constant_override("outline_size", 8)
	_hit_float.visible = false
	_bank_float = add_lbl(self, Vector2(324, 22), Vector2(280, 36), "", 20, GREEN.darkened(0.1), true, HORIZONTAL_ALIGNMENT_LEFT)
	_bank_float.add_theme_color_override("font_outline_color", Color(1, 0.99, 0.95, 0.98))
	_bank_float.add_theme_constant_override("outline_size", 6)
	_bank_float.visible = false

	fx_layer = FxCanvas.new()
	fx_layer.set("coin_tex", tex_coin)
	fx_layer.z_index = 0
	add_child(fx_layer)
	move_child(fx_layer, get_child_count() - 1)
	_build_overlays()

func _build_overlays() -> void:
	# 1) 赌具三选一（卡片内子 Label 均为卡片局部坐标）
	offer_overlay = Control.new()
	offer_overlay.position = Vector2.ZERO
	offer_overlay.size = Vector2(1280, 720)
	offer_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	offer_overlay.visible = false
	add_child(offer_overlay)
	var veil := ColorRect.new()
	veil.position = Vector2.ZERO; veil.size = Vector2(1280, 720)
	veil.color = Color(0.08, 0.22, 0.18, 0.42); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	offer_overlay.add_child(veil)
	var op := add_panel(offer_overlay, Rect2(150, 84, 980, 544), PAPER, GOLD_BORDER, 26)
	add_lbl(op, Vector2(0, 20), Vector2(980, 46), "挑一件赌具符牌", 32, INK, true)
	add_lbl(op, Vector2(0, 70), Vector2(980, 28), "用掉 1 张兑换券 · 永久生效（每种符牌最多 3 级，数字键 1~3 快选）", 15, INK_SOFT)
	offer_card_rects.clear()
	offer_name_lbls.clear()
	offer_desc_lbls.clear()
	offer_icon_rects.clear()
	for i in 3:
		var r := Rect2(206 + i * 294, 204, 268, 336)
		offer_card_rects.append(r)
		# 局部相对 op（150,84）：卡片局部位置 = r.position - op.position
		var lp := r.position - Vector2(150, 84)
		var cp := add_panel(op, Rect2(lp.x, lp.y, r.size.x, r.size.y), PAPER_WARM, GOLD, 20, true)
		add_lbl(cp, Vector2(0, 16), Vector2(268, 28), "符 牌", 15, GOLD_DARK, true)
		var holder := add_panel(cp, Rect2(89, 52, 90, 90), Color(1.0, 0.96, 0.82), GOLD_BORDER, 45, false)
		offer_icon_rects.append(holder)
		var nl := add_lbl(cp, Vector2(10, 156), Vector2(248, 44), "名称", 28, INK, true)
		offer_name_lbls.append(nl)
		var dl := add_lbl(cp, Vector2(12, 216), Vector2(244, 56), "效果说明", 16, INK_SOFT, false)
		dl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		offer_desc_lbls.append(dl)
		var pick_b := add_panel(cp, Rect2(34, 282, 200, 44), Color(1.0, 0.72, 0.2), Color(0.8, 0.5, 0.08), 12, false)
		add_lbl(pick_b, Vector2.ZERO, pick_b.size, "选这张（%d）" % (i + 1), 18, Color(0.25, 0.15, 0.02), true)
	# 三选一卡全局点击矩形按 op 全局位置修正（op 位于全局 (150,84)，上面 lp 用对了，r 保持全局原值即可）
	var cancel_p := add_panel(op, Rect2(offer_cancel_rect.position - Vector2(150, 84), offer_cancel_rect.size), PAPER, BORDER_SOFT, 12, false)
	add_lbl(cancel_p, Vector2.ZERO, cancel_p.size, "先不选（退回券 Esc）", 14, INK_SOFT, true)

	# 2) 玩法说明弹窗：全部挂为 help_panel 的子节点，局部坐标，自动换行
	help_overlay = Control.new()
	help_overlay.position = Vector2.ZERO; help_overlay.size = Vector2(1280, 720)
	help_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; help_overlay.visible = false
	add_child(help_overlay)
	var hv := ColorRect.new()
	hv.position = Vector2.ZERO; hv.size = Vector2(1280, 720)
	hv.color = Color(0.08, 0.22, 0.18, 0.45); hv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help_overlay.add_child(hv)
	var hp := add_panel(help_overlay, HELP_PANEL_R, PAPER, GOLD_BORDER, 26)
	help_panel_node = hp
	add_lbl(hp, Vector2(0, 14), Vector2(780, 42), "怎 么 玩？六句话上手", 28, INK, true)
	add_lbl(hp, Vector2(0, 58), Vector2(780, 24), "赌的是胆识，更是收手的时机", 14, INK_SOFT)
	var rules := [
		"1. 空格（或橙钮）锤它冲级；回车 / S（或绿钮）收手落袋。",
		"2. 没落的估值爆了只捡回铜渣；收手立刻清零炉温疲劳。",
		"3. Tab / 右键切锤势：搏锤冲得快，稳锤更抗碎。",
		"4. B 切注额大小；M 开材料库换好料、升品翻倍胚价。",
		"5. G 开工坊秘技永久强化；攒狂暴触发免碎狂涨。",
		"6. 珍宝阁上下卷共 8 件：集上卷小成，请齐下卷大通关！",
	]
	help_rule_lbls.clear()
	for i in rules.size():
		var rl := add_lbl(hp, Vector2(36, 92 + i * 55), Vector2(708, 48), String(rules[i]), 17, INK, false, HORIZONTAL_ALIGNMENT_LEFT)
		rl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		rl.custom_minimum_size = Vector2.ZERO
		rl.size = Vector2(708, 48)
		help_rule_lbls.append(rl)
	var foot_tip := add_lbl(hp, Vector2(16, 430), Vector2(748, 26), "快捷键：空格锻造 · S/回车收手 · Tab 锤势 · B 注额 · M 材料 · G 秘技 · T 自动", 13, INK_SOFT)
	foot_tip.size = Vector2(748, 26)
	var hcl_pos := HELP_CLOSE_R.position - HELP_PANEL_R.position
	var hb2 := add_panel(hp, Rect2(hcl_pos.x, hcl_pos.y, HELP_CLOSE_R.size.x, HELP_CLOSE_R.size.y), Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 14, false)
	add_lbl(hb2, Vector2.ZERO, hb2.size, "知道啦（Esc / H）", 19, Color(1, 1, 1), true)

	# 3) 材料库弹窗（选用材料 / 解锁新材料 / 精炼升品）
	mat_overlay = Control.new()
	mat_overlay.position = Vector2.ZERO; mat_overlay.size = Vector2(1280, 720)
	mat_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; mat_overlay.visible = false
	add_child(mat_overlay)
	var mv := ColorRect.new()
	mv.position = Vector2.ZERO; mv.size = Vector2(1280, 720)
	mv.color = Color(0.08, 0.22, 0.18, 0.45); mv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat_overlay.add_child(mv)
	mat_panel = add_panel(mat_overlay, MAT_PANEL_R, PAPER, GOLD_BORDER, 24)
	add_lbl(mat_panel, Vector2(24, 12), Vector2(740, 38), "材料库 · 好料与精炼升品", 26, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	add_lbl(mat_panel, Vector2(26, 50), Vector2(880, 24), "升品使该料胚价翻倍、品质提升并换品阶称号（15 品后品质圆满，继续翻倍胚价，上限 30 品混元）", 13, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
	mat_close_panel = add_panel(mat_panel, Rect2(800, 16, 116, 36), PAPER, BORDER_SOFT, 10, false)
	add_lbl(mat_close_panel, Vector2.ZERO, mat_close_panel.size, "关闭 Esc", 14, INK, true)

	mat_row_panels.clear(); mat_name_lbls.clear(); mat_info_lbls.clear()
	mat_use_panels.clear(); mat_use_lbls.clear(); mat_refine_panels.clear(); mat_refine_lbls.clear()
	for t in 5:
		var rp := add_panel(mat_panel, Rect2(24, 92 + t * 94, 892, 84), PAPER_WARM, BORDER_SOFT, 14, false)
		add_tex(rp, Vector2(10, 12), Vector2(62, 60), tex_ingots[t][0])
		var nl := add_lbl(rp, Vector2(80, 6), Vector2(468, 28), "粗铜料 · 凡品", 18, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var il := add_lbl(rp, Vector2(80, 34), Vector2(470, 44), "", 12, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
		il.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		var ub := add_panel(rp, Rect2(562, 20, 146, 44), PAPER, GOLD_BORDER, 11, false)
		var ul := add_lbl(ub, Vector2.ZERO, ub.size, "选用", 15, INK, true)
		var rb := add_panel(rp, Rect2(720, 20, 158, 44), Color(1.0, 0.88, 0.50), GOLD_BORDER, 11, false)
		var rl2 := add_lbl(rb, Vector2.ZERO, rb.size, "升品", 14, INK, true)
		mat_row_panels.append(rp)
		mat_name_lbls.append(nl); mat_info_lbls.append(il)
		mat_use_panels.append(ub); mat_use_lbls.append(ul)
		mat_refine_panels.append(rb); mat_refine_lbls.append(rl2)

	# 4) 工坊秘技弹窗（4 项永久秘技）
	craft_overlay = Control.new()
	craft_overlay.position = Vector2.ZERO; craft_overlay.size = Vector2(1280, 720)
	craft_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; craft_overlay.visible = false
	add_child(craft_overlay)
	var cv := ColorRect.new()
	cv.position = Vector2.ZERO; cv.size = Vector2(1280, 720)
	cv.color = Color(0.08, 0.22, 0.18, 0.45); cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	craft_overlay.add_child(cv)
	craft_panel = add_panel(craft_overlay, CRAFT_PANEL_R, PAPER, GOLD_BORDER, 24)
	add_lbl(craft_panel, Vector2(24, 12), Vector2(680, 38), "工坊秘技 · 永久强化", 26, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	add_lbl(craft_panel, Vector2(26, 52), Vector2(780, 24), "永久提升手艺品质 · 弹窗内可直接按数字键 1～4 升级对应秘技", 13, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
	craft_close_panel = add_panel(craft_panel, Rect2(720, 16, 116, 36), PAPER, BORDER_SOFT, 10, false)
	add_lbl(craft_close_panel, Vector2.ZERO, craft_close_panel.size, "关闭 Esc", 14, INK, true)

	craft_row_panels.clear(); craft_name_lbls.clear(); craft_desc_lbls.clear()
	craft_buy_panels.clear(); craft_buy_lbls.clear()
	for i in 4:
		var key := String(CRAFT_ORDER[i])
		var info: Dictionary = Econ3.CRAFT_INFO[key]
		var crp := add_panel(craft_panel, Rect2(24, 86 + i * 96, 812, 86), PAPER_WARM, BORDER_SOFT, 14, false)
		var hd := add_panel(crp, Rect2(12, 16, 54, 54), Color(1.0, 0.96, 0.82), GOLD_BORDER, 27, false)
		var ico_tex: Texture2D = tex_icons.get("flame")
		if i == 1:
			ico_tex = tex_bolt
		elif i == 2:
			ico_tex = tex_icons.get("shield")
		elif i == 3:
			ico_tex = tex_coin
		add_tex(hd, Vector2(7, 7), Vector2(40, 40), ico_tex)
		var cn := add_lbl(crp, Vector2(78, 6), Vector2(484, 28), String(info["name"]), 18, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var cd := add_lbl(crp, Vector2(78, 36), Vector2(486, 44), String(info["desc"]), 13, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
		cd.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		var cb := add_panel(crp, Rect2(574, 21, 220, 44), Color(1.0, 0.80, 0.28), GOLD_DARK, 11, false)
		var cbl := add_lbl(cb, Vector2.ZERO, cb.size, "升级", 14, Color(0.25, 0.15, 0.02), true)
		craft_row_panels.append(crp)
		craft_name_lbls.append(cn); craft_desc_lbls.append(cd)
		craft_buy_panels.append(cb); craft_buy_lbls.append(cbl)

	# 5) 通关庆祝浮层
	win_overlay = Control.new()
	win_overlay.position = Vector2.ZERO; win_overlay.size = Vector2(1280, 720)
	win_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; win_overlay.visible = false
	add_child(win_overlay)
	var wv := ColorRect.new()
	wv.position = Vector2.ZERO; wv.size = Vector2(1280, 720)
	wv.color = Color(0.16, 0.14, 0.04, 0.50); wv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_overlay.add_child(wv)
	add_panel(win_overlay, Rect2(180, 96, 920, 530), PAPER, GOLD, 28)
	add_lbl(win_overlay, Vector2(180, 122), Vector2(920, 58), "恭贺发财！登临御用金铺！", 42, GOLD_DARK, true)
	add_lbl(win_overlay, Vector2(180, 184), Vector2(920, 32), "上下两卷八件镇店之宝齐聚，你靠胆识和手艺成了御用金铺大东家！", 20, INK_SOFT)
	for i in 4:
		var fr := add_panel(win_overlay, Rect2(236 + i * 214, 242, 172, 200), PAPER_WARM, GOLD_BORDER, 18, false)
		add_tex(fr, Vector2(16, 14), Vector2(140, 124), tex_treasures[i + 4])
		add_lbl(fr, Vector2(0, 146), Vector2(172, 34), String(Econ3.TREASURES[i + 4]["name"]), 19, INK, true)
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
		if HELP_CLOSE_R.has_point(p) or not HELP_PANEL_R.has_point(p):
			help_open = false
			help_overlay.visible = false
		return
	if mat_open:
		if mat_close_panel.get_global_rect().has_point(p) or not MAT_PANEL_R.has_point(p):
			mat_open = false
			mat_overlay.visible = false
			return
		for t in 5:
			if (mat_use_panels[t] as Panel).get_global_rect().has_point(p):
				if bool(econ.tier_unlocked[t]):
					econ.select_tier(t)
				else:
					econ.select_tier(t)
				_press_feedback("mat_use")
				_drain_events()
				return
			if (mat_refine_panels[t] as Panel).get_global_rect().has_point(p):
				if not bool(econ.refine_unlocked):
					econ.events.append({"type": "notice", "text": "收手满 6 次解锁【精炼升品】后再来升品！"})
				else:
					econ.refine_tier(t)
				_press_feedback("mat_refine")
				_drain_events()
				return
		return
	if craft_open:
		if craft_close_panel.get_global_rect().has_point(p) or not CRAFT_PANEL_R.has_point(p):
			craft_open = false
			craft_overlay.visible = false
			return
		for i in 4:
			if (craft_buy_panels[i] as Panel).get_global_rect().has_point(p):
				econ.buy_craft(String(CRAFT_ORDER[i]))
				_press_feedback("craft_buy")
				_drain_events()
				return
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
	elif RECT_CRAFT.has_point(p) and bool(econ.craft_unlocked):
		craft_open = true
		craft_overlay.visible = true
	elif RECT_FORGE.has_point(p) or Rect2(490, 326, 300, 190).has_point(p):
		_press_forge()
	elif RECT_CASH.has_point(p):
		_press_cashout()
	elif econ.stake_unlocked and RECT_STAKE_PILL.has_point(p):
		econ.cycle_bet_mode()
		_press_feedback("bet_mode")
		_toast_text = "注额切为【%s】，下炉胚价 %s 文" % [String(Econ3.BET_NAMES[int(econ.bet_mode)]), _fmt_money(econ.raw_stake_for(int(econ.next_tier)))]
		_toast_t = 2.2
	elif econ.stake_unlocked and RECT_MAT.has_point(p):
		mat_open = true
		mat_overlay.visible = true
	elif stance_box.visible and RECT_STANCE.has_point(p):
		econ.toggle_stance()
		_press_feedback("stance")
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
					var idx: int = i + (4 if bool(econ.phase_one_done) else 0)
					econ.buy_treasure(idx)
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
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	craft_open = false; craft_overlay.visible = false
	econ = Econ3.new(0)
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)
	_last_tier = -1
	_last_form_stage = -1
	_clear_floats()
	_drain_events()

func _key_press(key: int) -> void:
	if key == KEY_ESCAPE:
		if win_overlay.visible:
			win_overlay.visible = false
		elif help_open:
			help_open = false; help_overlay.visible = false
		elif mat_open:
			mat_open = false; mat_overlay.visible = false
		elif craft_open:
			craft_open = false; craft_overlay.visible = false
		elif econ.offer_open:
			econ.close_relic_shop(true)
			_sync_offer_overlay()
		else:
			get_tree().quit()
		_drain_events()
		return
	if help_open:
		if key in [KEY_ENTER, KEY_SPACE, KEY_H]:
			help_open = false
			help_overlay.visible = false
		return
	if mat_open:
		if key in [KEY_ENTER, KEY_SPACE, KEY_M]:
			mat_open = false
			mat_overlay.visible = false
		return
	if craft_open:
		if key in [KEY_ENTER, KEY_SPACE, KEY_G]:
			craft_open = false
			craft_overlay.visible = false
		elif key in [KEY_1, KEY_2, KEY_3, KEY_4]:
			var idx := int(key - KEY_1)
			econ.buy_craft(String(CRAFT_ORDER[idx]))
			_drain_events()
		return
	if key == KEY_H:
		help_open = true
		help_overlay.visible = true
		return
	if econ.offer_open:
		if key in [KEY_1, KEY_2, KEY_3]:
			_click_at((offer_card_rects[int(key - KEY_1)] as Rect2).get_center())
		return
	match key:
		KEY_SPACE, KEY_Z:
			_press_forge()
		KEY_ENTER, KEY_KP_ENTER, KEY_C, KEY_S:
			_press_cashout()
		KEY_TAB, KEY_Q:
			econ.toggle_stance()
		KEY_B:
			if bool(econ.stake_unlocked):
				econ.cycle_bet_mode()
		KEY_M:
			if bool(econ.stake_unlocked):
				mat_open = true
				mat_overlay.visible = true
		KEY_G:
			if bool(econ.craft_unlocked):
				craft_open = true
				craft_overlay.visible = true
			else:
				_toast_text = "收手满 8 次或解锁精银料后，解锁【工坊秘技】（快捷键 G）。"
				_toast_t = 3.0
		KEY_LEFT:
			econ.set_bet_mode((int(econ.bet_mode) + 2) % 3)
		KEY_RIGHT:
			econ.set_bet_mode((int(econ.bet_mode) + 1) % 3)
		KEY_T:
			econ.toggle_auto()
	_drain_events()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_click_at(mb.position)
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if not help_open and not mat_open and not craft_open and not econ.offer_open and not win_overlay.visible:
				econ.toggle_stance()
				_press_feedback("stance")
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
			var val := float(ev["value"])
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
				_spawn_float(Vector2(640, 300), "狂暴加值！%s" % _fmt_money(val), Color(0.92, 0.42, 0.04), 25)
				_hammer_rebound = 0.12
				return
			_shake = 4.0
			match outc:
				"up":
					sfx.play_tier_strike(t_idx, "up")
					_spawn_sparks(12, fx["star"], fx["star2"])
					_spawn_stars(5, fx["star"])
					_spawn_float(Vector2(640, 300), "升 1 级 · 值 %s" % _fmt_money(val), fx["label"], 25)
				"great":
					sfx.play_tier_strike(t_idx, "great")
					_spawn_sparks(26, fx["star"], fx["star2"])
					_spawn_stars(14, fx["star"])
					_spawn_float(Vector2(640, 300), "大暴击 +2！值 %s" % _fmt_money(val), fx["label"], 27)
					_shake = 8.0
				"hold":
					sfx.play_tier_strike(t_idx, "hold")
					_spawn_float(Vector2(640, 300), "稳住火候 · 没涨没跌", GREY.darkened(0.2), 22)
				"hold_up":
					sfx.play_tier_strike(t_idx, "hold")
					_spawn_stars(4, fx["star"])
					_spawn_float(Vector2(640, 300), "文火慢炖 · 微涨！值 %s" % _fmt_money(val), GREEN.darkened(0.15), 23)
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
			_toast_text = "解锁好料【%s】！已选为下炉用料，胚价基数更高、料性更耐打。" % String(ev["name"])
			_toast_t = 3.8
		"tier_refined":
			sfx.play_cash()
			sfx.play_stamp()
			_spawn_stars(22, GOLD)
			_polish_sweep_t = 0.40
			_toast_text = "精炼升品成功！【%s】臻至 %s，胚价翻倍、品质更优！" % [String(ev["name"]), String(ev["title"])]
			_toast_t = 3.6
		"craft_upgraded":
			sfx.play_stamp()
			_spawn_stars(12, GOLD)
			_toast_text = "工坊秘技【%s】升至 Lv.%d，永久生效！" % [String(ev["name"]), int(ev["level"])]
			_toast_t = 2.8
		"phase_one":
			sfx.play_fanfare()
			_spawn_stars(70, GOLD)
			_spawn_flying_coins(26)
			_stage_ring_t = 0.52
			_toast_text = "恭贺金铺小成！【下卷 · 传世四神器】开启，右栏已切换为下卷神器！"
			_toast_t = 6.0
		"stance":
			sfx.play_clutch()
		"cash_out":
			sfx.play_cash()
			_item_squash = 0.0
			_item_pop = 0.0
			_hammer_hold = 0.0
			_hammer_rebound = 0.0
			_spawn_flying_coins(24)
			_spawn_float(Vector2(118, 112), "+%s" % _fmt_money(float(ev["amount"])), GREEN.darkened(0.1), 26)
		"break":
			sfx.play_boom()
			_item_squash = 0.0
			_shake = 13.0
			_spawn_shards(26, Color(0.88, 0.62, 0.2))
			_spawn_stars(18, Color(0.95, 0.4, 0.2))
			var back_v := float(ev["back"])
			for i in mini(12, 5 + int(back_v / 5000.0)):
				particles.append({"kind": "coin", "pos": Vector2(640, 430), "vel": Vector2(randf_range(-140, 140), randf_range(-260, -80)), "age": 0.0, "delay": 0.35 + i * 0.025, "dur": 0.55, "start": Vector2(640, 430), "target": Vector2(78, 45), "size": 13.0, "mode": "fly", "alpha": 1.0})
			_spawn_float(Vector2(640, 300), "碎啦！捡回铜渣 +%s" % _fmt_money(back_v), RED, 26)
			_toast_text = "碎了一炉！浮盈没啦，只捡回铜渣 %s 文（火候也烧光了）。" % _fmt_money(back_v)
			_toast_t = 2.8
		"bounty":
			sfx.play_coin(true)
			_spawn_float(Vector2(180, 150), "新纪录悬赏 +%s" % _fmt_money(float(ev["amount"])), Color(0.12, 0.58, 0.85), 22)
		"frenzy_start":
			sfx.play_fanfare()
			_spawn_stars(36, GOLD)
			_spawn_flying_coins(12)
			_toast_text = "【狂暴免碎】限时免碎狂砸！只涨估值、绝不碎裂，快砸！"
			_toast_t = 2.5
		"frenzy_end":
			_toast_text = "狂暴结束啦，碎率恢复——估值已高就按回车/S 收手落袋！"
			_toast_t = 2.8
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
			_toast_text = "喜提镇店之宝【%s】！永久增益已生效！" % String(ev["name"])
			_toast_t = 4.0
		"bailout":
			_toast_text = "手头紧了？老店借你 %s 文本钱东山再起！" % _fmt_money(float(ev.get("amount", 300)))
			_toast_t = 3.4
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
		var info: Dictionary = Econ3.RELIC_INFO[id]
		offer_name_lbls[i].text = String(info["name"])
		offer_desc_lbls[i].text = String(info["desc"])
		offer_desc_lbls[i].add_theme_font_size_override("font_size", 16)
		var holder: Panel = offer_icon_rects[i]
		for ch in holder.get_children():
			ch.queue_free()
		add_tex(holder, Vector2(7, 7), Vector2(76, 76), _icon_for_relic(id))

func _process(delta: float) -> void:
	_t += delta
	var modal_pause: bool = help_open or mat_open or craft_open
	if not capture_freeze and not modal_pause:
		econ.tick(delta)
		_drain_events()
	_step_fx(delta)
	_step_visuals(delta)
	_refresh_ui()

# ---------------- 特效与动画步进 ----------------
func _spawn_stars(n: int, col: Color) -> void:
	for i in n:
		particles.append({
			"kind": "star", "pos": Vector2(632 + randf_range(-80, 80), 372 + randf_range(-32, 32)),
			"vel": Vector2(randf_range(-190, 190), randf_range(-280, -60)),
			"age": 0.0, "life": randf_range(0.45, 0.8), "col": col, "size": randf_range(6, 13),
		})

func _spawn_sparks(n: int, col_a: Color, col_b: Color) -> void:
	# 从锤击接触点向两侧斜上方迸射的淬火火星（带速度拖尾与重力）
	for i in n:
		var side := -1.0 if i % 2 == 0 else 1.0
		particles.append({
			"kind": "spark",
			"pos": Vector2(652.0 + randf_range(-22.0, 22.0), 358.0 + randf_range(-14.0, 10.0)),
			"vel": Vector2(side * randf_range(120.0, 440.0) + randf_range(-50.0, 50.0), randf_range(-540.0, -170.0)),
			"age": 0.0, "life": randf_range(0.32, 0.56),
			"col": col_a if i % 3 != 2 else col_b, "size": 3.0, "w": randf_range(2.4, 3.6), "alpha": 1.0,
		})

func _spawn_shards(n: int, col: Color) -> void:
	for i in n:
		particles.append({
			"kind": "shard", "pos": Vector2(632 + randf_range(-30, 30), 422),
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
	_value_shown = lerpf(_value_shown, float(econ.value if econ.on_table else 0), clampf(dt * 16.0, 0.0, 1.0))
	if absf(_value_shown - float(econ.value)) < 0.5:
		_value_shown = float(econ.value if econ.on_table else 0)
	_bank_shown = lerpf(_bank_shown, float(econ.bank), clampf(dt * 18.0, 0.0, 1.0))
	if absf(_bank_shown - float(econ.bank)) < 0.5:
		_bank_shown = float(econ.bank)

	_item_squash = maxf(0.0, _item_squash - dt * 8.0)
	_item_pop = minf(1.0, _item_pop + dt * 5.0)

	var body_vis: bool = bool(econ.on_table) and not bool(win_overlay.visible)
	item_tex.visible = body_vis
	hammer_tex.visible = body_vis
	_sync_ornaments(body_vis)

	if econ.on_table:
		var t_idx: int = clampi(int(econ.sel_tier), 0, 4)
		var lv_now: int = clampi(int(econ.level), 0, 30)
		var st_now: int = _stage_for_level(lv_now)
		if t_idx != _last_tier or lv_now != _last_indep_lv:
			if st_now != _last_form_stage and _last_form_stage >= 0 and st_now > _last_form_stage and t_idx == _last_tier:
				_stage_ring_t = 0.52
				_polish_sweep_t = 0.40
				sfx.play_fanfare()
				_spawn_sparks(28, TIER_FX[t_idx]["star"], TIER_FX[t_idx]["star2"])
				_spawn_stars(18, TIER_FX[t_idx]["star"])
				_spawn_float(Vector2(640, 268), "百炼进阶 · %s！" % STAGE_NAMES[clampi(st_now, 0, STAGE_NAMES.size() - 1)], TIER_FX[t_idx]["label"], 28)
			_last_tier = t_idx
			_last_form_stage = st_now
			_last_indep_lv = lv_now
			_layout_idx = clampi(t_idx * 31 + lv_now, 0, 154)
			var cand_tex: Texture2D = tex_ingots[t_idx][lv_now]
			if cand_tex == null:
				cand_tex = tex_ingots[t_idx][0]
			item_tex.texture = cand_tex
			_item_pop = 0.62 if lv_now > 0 else 0.75
		var lay: Vector4 = INGOT_LAYOUT[clampi(t_idx * 31 + lv_now, 0, 154)]
		item_tex.size = Vector2(lay.x, lay.y)
		item_tex.pivot_offset = Vector2(lay.z, lay.w)
		item_tex.position = Vector2(INGOT_CX - lay.z, INGOT_GROUND_Y - lay.w)
		var base_s := lerpf(0.55, 1.0, _item_pop) * 0.98
		var sx := base_s * (1.0 + 0.24 * _item_squash)
		var sy := base_s * maxf(0.5, 1.0 - 0.32 * _item_squash)
		item_tex.scale = Vector2(sx, sy)
		item_tex.modulate = Color(1, 1, 1)
		if shadow_layer != null:
			shadow_layer.visible = body_vis
			var bw_arr: float = float(INGOT_BODY_W[clampi(t_idx * 31 + lv_now, 0, 154)]) if INGOT_BODY_W.size() == 155 else 120.0
			_shadow_half_w = maxf(28.0, bw_arr * 0.5 * base_s * sx)
			shadow_layer.queue_redraw()
		_sync_ornaments(body_vis)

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
			item_mat.set_shader_parameter("u_glow_radius", 2.0 + minf(float(lv_now), 30.0) * 0.20)
			item_mat.set_shader_parameter("u_glow_color", (TIER_FX[t_idx]["star"] as Color).lerp(Color(1.0, 0.82, 0.3), 0.45))
			item_mat.set_shader_parameter("u_warmth", clampf(float(lv_now) * 0.05, 0.0, 1.0))
			item_mat.set_shader_parameter("u_flash", (_hit_flash_t / 0.14) if _hit_flash_t > 0.0 else 0.0)
			if _polish_sweep_t > 0.0:
				var prog := clampf(1.0 - _polish_sweep_t / 0.36, 0.0, 1.0)
				item_mat.set_shader_parameter("u_sweep_pos", lerpf(-0.2, 1.75, prog))
				item_mat.set_shader_parameter("u_sweep_alpha", sin(PI * prog) * 0.95)
			else:
				item_mat.set_shader_parameter("u_sweep_alpha", 0.0)
		fx_layer.set("orbit_count", mini(8, lv_now / 4))
		fx_layer.set("orbit_t", _orbit_t)
		fx_layer.set("ring_t", _stage_ring_t)
		fx_layer.set("orbit_col", TIER_FX[t_idx]["star"])
		_prev_frame_level = lv_now

		# 鎏金雕花锻锤（锤头在上木柄在下）：支点为锤面接触点
		var is_frz: bool = bool(econ.in_frenzy())
		var cur_h := 212.0 if not is_frz else 218.0
		var cur_w := cur_h * (745.0 / 1862.0)
		hammer_tex.size = Vector2(cur_w, cur_h)
		hammer_tex.scale = Vector2.ONE
		var face_local := Vector2(cur_w * 0.4991, cur_h * 0.035)
		hammer_tex.pivot_offset = face_local

		var rest_pos := Vector2(858.0, 286.0)
		var rest_ang := deg_to_rad(-26.0)
		var wind_pos := Vector2(816.0, 246.0)
		var wind_ang := deg_to_rad(-8.0)
		var hit_pos := Vector2(654.0, 356.0) + Vector2(0.0, _item_squash * 7.0)
		var hit_ang := deg_to_rad(-124.0)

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
		_last_indep_lv = -1
		_prev_frame_level = 0
		if shadow_layer != null:
			shadow_layer.visible = false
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
		_cur_head_pos = Vector2(858.0, 286.0)
		_cur_angle = deg_to_rad(-26.0)
		hammer_tex.position = _cur_head_pos - face2
		hammer_tex.rotation = _cur_angle
	_apply_btn_motion(forge_btn, RECT_FORGE, "forge", "forge")
	_apply_btn_motion(cash_btn, RECT_CASH, "cash", "cash")


func _modal_any_open() -> bool:
	return help_open or mat_open or craft_open or bool(econ.offer_open) or bool(win_overlay.visible)


func _body_rect_local(t_idx: int, st: int) -> Rect2:
	return Rect2(0, 0, 200, 160)

func _sync_ornaments(visible_now: bool) -> void:
	# 每级都由独立生成的完整立绘直接呈现，关闭代码叠加金饰节点
	for o in orn_pool:
		(o as TextureRect).visible = false

func _apply_btn_motion(p: Panel, base_r: Rect2, press_id: String, kind: String) -> void:
	var mp := get_viewport().get_mouse_position()
	var hover := base_r.has_point(mp)
	var press := float(_press_anim.get(press_id, 0.0))
	p.position = Vector2(base_r.position.x, base_r.position.y - (2.0 if hover else 0.0) + press * 5.0)

# ---------------- UI 刷新（干净克制，按解锁显示） ----------------
func _fmt_money(v: float) -> String:
	return Econ3.fmt_money(v)


func _fit_font(lbl: Label, text: String, base_fsz: int, min_fsz: int) -> void:
	lbl.text = text
	var fnt: Font = lbl.get_theme_font("font")
	if fnt == null:
		fnt = f_bold if f_bold != null else f_reg
	var fsz := base_fsz
	var max_w := maxf(10.0, lbl.size.x - 4.0)
	while fsz > min_fsz and fnt != null and fnt.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x > max_w:
		fsz -= 1
	lbl.add_theme_font_size_override("font_size", fsz)


func _text_fits(lbl: Label) -> bool:
	var fnt: Font = lbl.get_theme_font("font")
	if fnt == null:
		return true
	var fsz := int(lbl.get_theme_font_size("font_size"))
	return fnt.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x <= lbl.size.x + 2.0


func _refresh_ui() -> void:
	_fit_font(lbl_bank_num, _fmt_money(_bank_shown), 25, 14)
	var bank_hit := float(_press_anim.get("bank_hit", 0.0))
	bank_card.scale = Vector2.ONE * (1.0 + 0.07 * bank_hit)
	bank_card.pivot_offset = Vector2(30, 31)

	# 顶部中央：未开珍宝阁显示标题，开后显示当前卷进度
	var phase_off := 4 if bool(econ.phase_one_done) else 0
	if econ.treasure_unlocked:
		lbl_title.visible = false
		lbl_subtitle.visible = false
		lbl_top_goal.visible = true
		var cnt := 0
		for i in 4:
			var owned: bool = bool(econ.owned_treasures[i + phase_off])
			if owned:
				cnt += 1
			var ic: TextureRect = top_goal_icons[i]
			ic.texture = tex_treasures[i + phase_off]
			ic.visible = true
			ic.modulate = Color(1, 1, 1, 1) if owned else Color(1, 1, 1, 0.30)
		lbl_top_goal.text = ("下卷神器 %d/4 · 请齐大通关" if phase_off > 0 else "上卷四宝 %d/4 · 集齐金铺小成") % cnt
	else:
		lbl_title.visible = true
		lbl_subtitle.visible = true
		lbl_top_goal.visible = false
		for i in 4:
			top_goal_icons[i].visible = false

	lbl_sound.text = "音效：关" if sfx.muted else "音效：开"
	craft_btn_panel.visible = bool(econ.craft_unlocked) and not _modal_any_open()

	# 决策板
	if econ.on_table:
		var t_now := clampi(int(econ.sel_tier), 0, 4)
		_fit_font(lbl_item_name, _ingot_label(t_now, int(econ.level)), 20, 13)
		lbl_level_badge.text = "+%d" % int(econ.level)
		lbl_val_cap.text = "%s料" % String(econ.fmt_rank_title(t_now))
		_fit_font(lbl_value, "%s 文" % _fmt_money(_value_shown), 38, 19)
		var pf := float(econ.profit())
		lbl_profit.text = "本钱 %s\n%s" % [_fmt_money(float(econ.stake)), ("+" + _fmt_money(pf)) if pf > 0.5 else "未涨"]
		lbl_profit.add_theme_color_override("font_color", GREEN.darkened(0.12) if pf > 0.5 else INK_SOFT)
	else:
		lbl_item_name.text = "空台歇火"
		lbl_level_badge.text = "+0"
		lbl_val_cap.text = ""
		lbl_value.text = "马上开新炉"
		lbl_value.add_theme_font_size_override("font_size", 32)
		lbl_profit.text = "稍等片刻\n新料上桌"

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
			level_badge_bg.add_theme_stylebox_override("panel", sb_style((fx0["ring"] as Color).lightened(0.68), fx0["ring"], 2, 14, false))
		_plate_ring_col = fx0["ring"]

	# 概率条
	var probs: Array = econ.prob_percents()
	prob_bar.set("p", probs)
	prob_bar.queue_redraw()
	var names := ["碎", "伤", "稳", "升", "暴"]
	for i in 5:
		prob_labels[i].text = "%s %d%%" % [names[i], int(probs[i])]
		prob_labels[i].modulate.a = 1.0 if int(probs[i]) > 0 else 0.55

	# 狂暴槽
	frenzy_row.visible = bool(econ.frenzy_unlocked) and not mat_open and not craft_open
	lbl_frenzy_cap.text = ("免碎狂涨中" if econ.in_frenzy() else "狂暴 %d/%d" % [int(econ.charge), int(econ.fatigue_need())])
	lbl_frenzy_cap.add_theme_color_override("font_color", Color(0.95, 0.3, 0.05) if econ.in_frenzy() else GOLD_DARK)
	for i in frenzy_pips.size():
		var pip: Panel = frenzy_pips[i]
		var lit: bool = bool(econ.in_frenzy()) or i < int(econ.charge)
		pip.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.78, 0.18) if lit else Color(0.9, 0.88, 0.82), GOLD if lit else Color(0.82, 0.76, 0.7), 1, 4, false))

	# 两个核心大按钮
	if econ.in_frenzy():
		lbl_forge_main.text = "免碎狂砸！"
		lbl_forge_sub.text = "剩 %.1f 秒 · 只涨估值绝不会碎！" % float(econ.frenzy_t)
		forge_btn.add_theme_stylebox_override("panel", sb_style(Color(0.98, 0.72, 0.12), Color(0.78, 0.48, 0.04), 2, 20, true, 7))
	else:
		lbl_forge_main.text = "再锻一次"
		if econ.on_table and int(econ.level) >= int(Econ3.MAX_LEVEL):
			_fit_font(lbl_forge_sub, "已至巅峰满级 · 点绿钮收手落袋！", 14, 11)
		elif econ.on_table:
			_fit_font(lbl_forge_sub, "升价至 %s · 暴到 %s" % [_fmt_money(float(econ.preview_up_value())), _fmt_money(float(econ.preview_great_value()))], 14, 11)
		else:
			lbl_forge_sub.text = "新铜料准备中"
		forge_btn.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.55, 0.16), Color(0.80, 0.34, 0.04), 2, 20, true, 7))
	lbl_forge_main.modulate.a = 1.0 if econ.can_strike() else 0.75

	if econ.on_table:
		var bonus_rate := (0.06 if bool(econ.owned_treasures[0]) else 0.0) + (0.08 if bool(econ.owned_treasures[3]) else 0.0) + (0.20 if bool(econ.owned_treasures[5]) else 0.0)
		var pay_est := float(econ.value) * (1.0 + bonus_rate)
		lbl_cash_main.text = "收手拿钱"
		_fit_font(lbl_cash_sub, "落袋 +%s（清零疲劳）" % _fmt_money(pay_est), 14, 11)
		cash_btn.add_theme_stylebox_override("panel", sb_style(Color(0.16, 0.75, 0.40), Color(0.06, 0.46, 0.22), 2, 20, true, 7))
	else:
		lbl_cash_main.text = "收手拿钱"
		lbl_cash_sub.text = "新炉上桌后即可收"
		cash_btn.add_theme_stylebox_override("panel", sb_style(Color(0.62, 0.72, 0.65), Color(0.45, 0.56, 0.5), 2, 20, true, 7))
	lbl_cash_main.modulate.a = 1.0 if econ.can_cash_out() else 0.8

	# 底部三胶囊（锤势 / 注额 / 材料库）
	stance_box.visible = bool(econ.stance_unlocked) and not _modal_any_open()
	lbl_stance.text = "锤势：稳锤" if int(econ.stance) == 1 else "锤势：搏锤"
	if int(econ.stance) == 1:
		stance_pill.add_theme_stylebox_override("panel", sb_style(Color(0.86, 0.96, 0.94), Color(0.18, 0.58, 0.50), 2, 19, false))
		lbl_stance.add_theme_color_override("font_color", Color(0.08, 0.45, 0.38))
	else:
		stance_pill.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.93, 0.80), Color(0.88, 0.56, 0.14), 2, 19, false))
		lbl_stance.add_theme_color_override("font_color", Color(0.72, 0.36, 0.04))

	stake_box.visible = bool(econ.stake_unlocked) and not _modal_any_open()
	if econ.stake_unlocked:
		var nt_next := clampi(int(econ.next_tier), 0, 4)
		_fit_font(lbl_stake, "%s · 胚%s" % [String(BET_SHORT[clampi(int(econ.bet_mode), 0, 2)]), _fmt_money(econ.raw_stake_for(nt_next))], 14, 11)
		_fit_font(lbl_mat_entry, "%s·%s" % [String(Econ3.TIER_NAMES[nt_next]), String(econ.fmt_rank_title(nt_next))], 14, 11)

	# 底部铭牌
	bottom_pill.visible = not _modal_any_open()
	lbl_bottom.text = _bottom_line()
	var mp := get_viewport().get_mouse_position()
	if prob_bar.get_global_rect().grow(14).has_point(mp):
		lbl_bottom.text = "碎=整炉报废(含疲劳+%d%%) · 伤=掉1级 · 稳=不变 · 升=+1级 · 暴=+2级" % roundi(float(econ.fatigue_pct()))
	elif stance_box.visible and RECT_STANCE.has_point(mp):
		lbl_bottom.text = "搏锤：冲级快、大暴多｜稳锤：碎率大幅降低、但更求稳。右键 / Tab 切换！"
	elif stake_box.visible and RECT_STAKE_PILL.has_point(mp):
		lbl_bottom.text = "注额档（按 B 或点击切换）：小注稳、中注均衡、大注刺激——当前下炉胚价 %s 文" % _fmt_money(econ.raw_stake_for(int(econ.next_tier)))
	elif stake_box.visible and RECT_MAT.has_point(mp):
		lbl_bottom.text = "材料库（按 M）：解锁好料、切换用料、花秘法费精炼升品翻倍胚价！"

	# 左栏
	left_panel.visible = bool(econ.tickets_unlocked) and not _modal_any_open()
	if left_panel.visible:
		lbl_ticket_badge.text = "有 %d 张券！" % int(econ.relic_tickets) if int(econ.relic_tickets) > 0 else "暂无兑换券"
		lbl_left_hint.text = "点这里三选一\n挑一件强力符牌" if int(econ.relic_tickets) > 0 else "每收手 5 次\n送 1 张兑换券"
		shop_btn_panel.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.9, 0.52) if int(econ.relic_tickets) > 0 else Color(0.95, 0.92, 0.86), GOLD if int(econ.relic_tickets) > 0 else BORDER_SOFT, 2, 16, false))
		_fill_relic_slots()

	# 右栏珍宝阁（上/下卷切换）
	right_panel.visible = bool(econ.treasure_unlocked) and not _modal_any_open()
	auto_box.visible = econ.auto_unlocked and right_panel.visible
	if right_panel.visible:
		_refresh_treasures()
		lbl_right_sub.text = "下卷 · 四神器登御用" if bool(econ.phase_one_done) else "上卷 · 集四宝小成"
		if econ.auto_unlocked:
			lbl_auto_switch.text = "自动锻打：开" if econ.auto_on else "自动锻打：关"
			auto_sw_panel.add_theme_stylebox_override("panel", sb_style(Color(0.16, 0.75, 0.40) if econ.auto_on else Color(0.86, 0.84, 0.78), GREEN.darkened(0.25) if econ.auto_on else BORDER_SOFT, 2, 12, false))
			lbl_auto_switch.add_theme_color_override("font_color", Color(1, 1, 1) if econ.auto_on else INK)
			lbl_auto_target.text = "自动到 +%d 收手" % int(econ.auto_target)

	offer_overlay.visible = bool(econ.offer_open)
	_sync_offer_overlay()
	_sync_modal_labels()


func _sync_modal_labels() -> void:
	for ri in help_rule_lbls.size():
		var hrl := help_rule_lbls[ri] as Label
		hrl.position = Vector2(36, 92 + ri * 55)
		hrl.size = Vector2(708, 48)
	mat_overlay.visible = mat_open
	if mat_open:
		for t in 5:
			var rank := int(econ.tier_rank[t])
			mat_name_lbls[t].text = "%s · %s" % [String(Econ3.TIER_NAMES[t]), String(econ.fmt_rank_title(t))]
			var cur_use_mark := "（当前选用）" if int(econ.next_tier) == t else ""
			var info1 := "中注胚价 %s%s · 已精炼 %d 品" % [_fmt_money(econ.raw_stake_for(t, 1)), cur_use_mark, rank]
			var info2 := "升品：胚价翻倍、碎率相对降低、大暴更易" if rank < 15 else "15 品品质圆满，升品继续翻倍胚价"
			mat_info_lbls[t].text = info1 + "\n" + info2
			var ub: Panel = mat_use_panels[t]
			var ul: Label = mat_use_lbls[t]
			if not bool(econ.tier_unlocked[t]):
				var fee := float(econ.fee_of(t))
				_fit_font(ul, "解锁 %s" % _fmt_money(fee), 13, 10)
				var can_f: bool = econ.bank >= fee and (t == 0 or bool(econ.tier_unlocked[t - 1]))
				ub.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.84, 0.32) if can_f else Color(0.92, 0.89, 0.82), GOLD_DARK if can_f else BORDER_SOFT, 1, 11, false))
				ul.add_theme_color_override("font_color", Color(0.3, 0.18, 0.02) if can_f else INK_SOFT)
			elif int(econ.next_tier) == t:
				ul.text = "✓ 当前选用"
				ub.add_theme_stylebox_override("panel", sb_style(Color(0.88, 0.98, 0.90), GREEN, 1, 11, false))
				ul.add_theme_color_override("font_color", GREEN.darkened(0.18))
			else:
				ul.text = "选用此料"
				ub.add_theme_stylebox_override("panel", sb_style(PAPER, GOLD_BORDER, 1, 11, false))
				ul.add_theme_color_override("font_color", INK)

			var rb: Panel = mat_refine_panels[t]
			var rl: Label = mat_refine_lbls[t]
			if rank >= int(Econ3.MAX_RANK):
				rl.text = "已满混元阶"
				rb.add_theme_stylebox_override("panel", sb_style(Color(0.92, 0.9, 0.85), BORDER_SOFT, 1, 11, false))
			elif not bool(econ.refine_unlocked):
				rl.text = "收手6次解锁"
				rb.add_theme_stylebox_override("panel", sb_style(Color(0.93, 0.91, 0.86), BORDER_SOFT, 1, 11, false))
			else:
				var fee_r := float(econ.refine_fee(t))
				_fit_font(rl, "升品 %s" % _fmt_money(fee_r), 13, 10)
				var can_r: bool = econ.bank >= fee_r and bool(econ.tier_unlocked[t])
				rb.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.82, 0.32) if can_r else Color(0.93, 0.90, 0.84), GOLD_DARK if can_r else BORDER_SOFT, 1, 11, false))
				rl.add_theme_color_override("font_color", Color(0.28, 0.16, 0.02) if can_r else INK_SOFT)

	craft_overlay.visible = craft_open
	if craft_open:
		for i in 4:
			var key := String(CRAFT_ORDER[i])
			var info: Dictionary = Econ3.CRAFT_INFO[key]
			var lv := int(econ.craft.get(key, 0))
			var mx := int(info["max"])
			craft_name_lbls[i].text = "%s   Lv.%d / %d" % [String(info["name"]), lv, mx]
			craft_desc_lbls[i].text = String(info["desc"])
			var cb: Panel = craft_buy_panels[i]
			var cbl: Label = craft_buy_lbls[i]
			if lv >= mx:
				cbl.text = "✓ 已臻化境"
				cb.add_theme_stylebox_override("panel", sb_style(Color(0.88, 0.96, 0.90), GREEN, 1, 11, false))
				cbl.add_theme_color_override("font_color", GREEN.darkened(0.15))
			else:
				var fee := float(econ.craft_fee(key))
				_fit_font(cbl, "(%d) 升级 · %s" % [i + 1, _fmt_money(fee)], 13, 10)
				var can_b: bool = econ.bank >= fee
				cb.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.80, 0.28) if can_b else Color(0.93, 0.90, 0.84), GOLD_DARK if can_b else BORDER_SOFT, 1, 11, false))
				cbl.add_theme_color_override("font_color", Color(0.25, 0.15, 0.02) if can_b else INK_SOFT)

func _bottom_line() -> String:
	var guide: String = econ.guide_line()
	if guide != "" and _toast_t <= 0.0:
		return guide
	if _toast_t > 0.0:
		return _toast_text
	var mp := get_viewport().get_mouse_position()
	if bool(econ.tickets_unlocked) and left_panel.visible and RECT_LEFT_PANEL.has_point(mp):
		var keys: Array = econ.relics.keys()
		for i in keys.size():
			if i < 8 and i < relic_slot_panels.size():
				var r: Rect2 = (relic_slot_panels[i] as Panel).get_global_rect()
				if r.has_point(mp):
					return String(Econ3.RELIC_INFO[String(keys[i])]["desc"])
		if RECT_SHOP.has_point(mp):
			return "赌具箱：消耗 1 张券三选一强化。取消不选会把券退回。"
	if bool(econ.treasure_unlocked) and right_panel.visible:
		var off := 4 if bool(econ.phase_one_done) else 0
		for i in 4:
			var tr: Rect2 = (treasure_panels[i] as Panel).get_global_rect()
			if tr.has_point(mp):
				return String(Econ3.TREASURES[i + off]["name"]) + "：" + String(Econ3.TREASURES[i + off]["perk"])
		if econ.auto_unlocked and (RECT_AUTO_SWITCH.has_point(mp) or RECT_AUTO_TARGET.has_point(mp)):
			return "自动锻打：小锤替你连砸，到设定等级或高碎率自动收手（快捷键 T）。"
	if bool(econ.craft_unlocked) and RECT_CRAFT.has_point(mp):
		return "工坊秘技（G）：永久升级抢火、降碎、控温、回炉四大手艺。"
	if econ.in_frenzy():
		return "狂暴免碎中：绝不会碎，每锤都在加估值，狠狠砸！"
	if int(econ.strikes_in_pot) >= 5 and econ.on_table:
		return "本炉已锤 %d 次，连锤疲劳让碎率 +%d%%（收手立即清零）" % [int(econ.strikes_in_pot), roundi(float(econ.fatigue_pct()))]
	if int(econ.prob_percents()[0]) >= 22 and float(econ.profit()) > 0.0:
		return "碎率不低了！按回车/S 收手落袋为安，或者右键切稳锤。"
	return "空格=锻造 · 回车/S=收手 · Tab=锤势 · B=注额 · M=材料库 · G=秘技"

func _fill_relic_slots() -> void:
	var keys: Array = econ.relics.keys()
	for i in relic_slot_panels.size():
		var ic: TextureRect = relic_slot_icons[i]
		var lb: Label = relic_slot_labels[i]
		if i < keys.size():
			var id := String(keys[i])
			ic.texture = _icon_for_relic(id)
			ic.modulate = Color(1, 1, 1, 1)
			lb.text = "%s Lv.%d" % [String(Econ3.RELIC_INFO[id]["name"]), int(econ.relics[id])]
			lb.add_theme_color_override("font_color", INK)
		else:
			ic.texture = tex_lock
			ic.modulate = Color(1, 1, 1, 0.20)
			lb.text = "空符槽"
			lb.add_theme_color_override("font_color", Color(0.72, 0.7, 0.65))


func _icon_for_relic(id: String) -> Texture2D:
	if Econ3.RELIC_INFO.has(id):
		var k := String(Econ3.RELIC_INFO[id]["icon"])
		if tex_icons.has(k):
			return tex_icons[k]
	return tex_gift


func _refresh_treasures() -> void:
	var off := 4 if bool(econ.phase_one_done) else 0
	for i in 4:
		var idx := i + off
		var tp: Panel = treasure_panels[i]
		var owned: bool = bool(econ.owned_treasures[idx])
		var price := float(econ.price_of_treasure(idx))
		treasure_name_lbls[i].text = String(Econ3.TREASURES[idx]["name"])
		treasure_perk_lbls[i].text = String(TREASURE_SHORT_PERKS[idx])
		treasure_icons[i].texture = tex_treasures[idx]
		if owned:
			treasure_price_lbls[i].text = "✓ 已入阁"
			treasure_price_lbls[i].add_theme_font_size_override("font_size", 14)
			treasure_price_lbls[i].add_theme_color_override("font_color", GREEN.darkened(0.12))
			tp.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.95, 0.76), GOLD, 2, 14, false))
			treasure_icons[i].modulate = Color(1, 1, 1, 1)
		else:
			_fit_font(treasure_price_lbls[i], _fmt_money(price), 14, 10)
			var seq_ok: bool = (idx == 0 or bool(econ.owned_treasures[idx - 1]))
			var afford: bool = econ.bank >= price and seq_ok
			treasure_price_lbls[i].text = _fmt_money(price) if seq_ok else "先请前宝"
			treasure_price_lbls[i].add_theme_color_override("font_color", GREEN.darkened(0.15) if afford else GOLD_DARK)
			var bg_c := Color(1.0, 0.97, 0.88) if off > 0 else PAPER
			var bd_c: Color = GOLD_BORDER if off > 0 else BORDER_SOFT
			if afford:
				bg_c = Color(0.94, 1.0, 0.95)
				bd_c = GREEN
			tp.add_theme_stylebox_override("panel", sb_style(bg_c, bd_c, 2, 14, false))
			treasure_icons[i].modulate = Color(1, 1, 1, 1) if afford else Color(0.82, 0.82, 0.82, 0.68)


func _fmt_int(n: int) -> String:
	return Econ3.fmt_money(float(n))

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

func _ensure_test_pot() -> void:
	if not bool(econ.on_table):
		econ.restart_cd = 0.0
		econ.offer_open = false
		econ.start_pot()
	econ.swing_t = 0.0
	econ.drain_events()


func _all_textures_distinct(m: int) -> bool:
	var seen := []
	for lv in range(31):
		var t: Texture2D = tex_ingots[m][lv]
		if t == null or (t in seen):
			return false
		seen.append(t)
	return seen.size() == 31


func _count_visible_ornaments() -> int:
	var c := 0
	for o in orn_pool:
		if (o as TextureRect).visible:
			c += 1
	return c


func _check_labels_inside(labels: Array, panel: Panel, tag: String) -> void:
	var pr := panel.get_global_rect()
	var ok := true
	for l in labels:
		var lb := l as Label
		if not pr.encloses(lb.get_global_rect()):
			ok = false
	_scene_check(ok, tag)


func _run_autotest() -> void:
	_sc_pass = 0
	_sc_fail.clear()
	econ = Econ3.new(777)
	_clear_floats()
	_drain_events()
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	craft_open = false; craft_overlay.visible = false
	await _wait_frames(3)

	# 1. 新手第一屏极简纯净
	_refresh_ui()
	_scene_check(not left_panel.visible and not right_panel.visible and not stake_box.visible and not frenzy_row.visible and not stance_box.visible and not craft_btn_panel.visible, "第一屏左侧赌具、底部注额/材料、珍宝阁、狂暴与秘技按钮全部隐藏")
	_scene_check(item_tex.visible and forge_btn.visible and cash_btn.visible, "第一屏仅中央器型与两个核心大按钮可见")

	# 2. 真实点击锻造与收手
	econ.force_queue.append("up")
	_click_at(RECT_FORGE.get_center())
	var ok1 := await _wait_until(func() -> bool: return float(econ.swing_t) <= 0.0 and int(econ.level) >= 1, 300)
	_drain_events()
	_scene_check(ok1 and float(econ.value) > float(econ.stake), "点击再锻一次后胚子估值上涨")
	_click_at(RECT_CASH.get_center())
	await _wait_frames(3)
	_refresh_ui()
	_scene_check(int(econ.cashout_count) == 1 and bool(econ.stance_unlocked) and stance_box.visible and not stake_box.visible, "首次收手落袋并解锁锤势胶囊")

	var st_b: int = int(econ.stance)
	_click_at(RECT_STANCE.get_center())
	_scene_check(int(econ.stance) == 1 - st_b, "点击锤势胶囊切换搏/稳锤")
	_key_press(KEY_TAB)
	_scene_check(int(econ.stance) == st_b, "按 Tab 切回原锤势")

	_ensure_test_pot()
	econ.cash_out()
	_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(int(econ.cashout_count) >= 2 and bool(econ.stake_unlocked) and stake_box.visible, "第 2 次收手后解锁注额与材料胶囊")

	# 3. 注额档切换（点击胶囊与 B 键）
	econ.set_bet_mode(1)
	var bm0 := int(econ.bet_mode)
	_click_at(RECT_STAKE_PILL.get_center())
	_scene_check(int(econ.bet_mode) != bm0, "点击注额胶囊切换注额档")
	_key_press(KEY_B)
	_scene_check(int(econ.bet_mode) == (bm0 + 2) % 3, "按 B 键循环切换注额档")
	econ.set_bet_mode(1)

	# 4. 材料库弹窗：开关、文字不越界、解锁/选用、精炼升品翻倍
	_key_press(KEY_M)
	_drain_events()
	_refresh_ui()
	_scene_check(mat_open and mat_overlay.visible, "按 M 打开材料库弹窗（游戏计时暂停）")
	_check_labels_inside(mat_name_lbls + mat_info_lbls + mat_use_lbls + mat_refine_lbls, mat_panel, "材料库所有文字标签均在材料面板内部无错位越界")
	var rows_in_ok := true
	for t in 5:
		var rr := (mat_row_panels[t] as Panel).get_global_rect()
		for l in [mat_name_lbls[t], mat_info_lbls[t], mat_use_lbls[t], mat_refine_lbls[t]]:
			if not rr.encloses((l as Label).get_global_rect()):
				rows_in_ok = false
	_scene_check(rows_in_ok, "材料库每行文字与按钮均在行卡矩形内不串行")

	econ.bank = float(econ.fee_of(1)) + 5000.0
	_click_at((mat_use_panels[1] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(bool(econ.tier_unlocked[1]) and int(econ.next_tier) == 1, "在材料库点击解锁精银并自动设为下炉材料")

	econ.refine_unlocked = true
	econ.bank = 1.0e8
	var st_before_ref := float(econ.raw_stake_for(1, 1))
	_click_at((mat_refine_panels[1] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(int(econ.tier_rank[1]) == 1 and absf(float(econ.raw_stake_for(1, 1)) - st_before_ref * 2.0) < 0.01, "在材料库点击升品使精银品阶 +1 且胚价翻倍")
	_refresh_ui()
	_key_press(KEY_ESCAPE)
	_scene_check(not mat_open and not mat_overlay.visible, "按 Esc 关闭材料库弹窗")

	# 5. 狂暴解锁与符牌三选一
	econ.max_level_reached = maxi(int(econ.max_level_reached), 5)
	econ._check_unlocks()
	_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.frenzy_unlocked) and frenzy_row.visible, "达到 +5 后狂暴槽点亮")

	while int(econ.cashout_count) < 20:
		_ensure_test_pot()
		econ.cash_out()
		econ.drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.tickets_unlocked) and left_panel.visible and int(econ.relic_tickets) >= 1, "收手满 20 次后赌具箱出现并送券")
	_click_at(RECT_SHOP.get_center())
	await _wait_frames(2)
	_scene_check(bool(econ.offer_open) and offer_overlay.visible, "点击赌具箱打开三选一浮层")
	_click_at((offer_card_rects[0] as Rect2).get_center())
	await _wait_frames(2)
	_scene_check(not bool(econ.offer_open) and econ.relics.size() >= 1, "选择第一张符牌成功装上")

	# 6. 珍宝阁与自动锻打
	econ.cashout_count = maxi(int(econ.cashout_count), 10)
	econ._check_unlocks()
	econ.bank = float(econ.price_of_treasure(0)) + 5000.0
	econ.drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.treasure_unlocked) and right_panel.visible, "珍宝阁解锁后右栏显示")
	_click_at((treasure_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_refresh_ui()
	_scene_check(bool(econ.owned_treasures[0]) and bool(econ.auto_unlocked) and auto_box.visible, "购买金算盘成功并解锁自动锻打控件")
	_click_at(RECT_AUTO_SWITCH.get_center())
	_scene_check(bool(econ.auto_on), "点击开启自动锻打")
	_click_at(RECT_AUTO_SWITCH.get_center())
	_scene_check(not bool(econ.auto_on), "再次点击关闭自动锻打")

	# 7. 工坊秘技弹窗：G 打开、文字在框内、按钮与数字键购买
	econ.craft_unlocked = true
	econ.bank = 1.0e9
	_key_press(KEY_G)
	_drain_events()
	_refresh_ui()
	_scene_check(craft_open and craft_overlay.visible and craft_btn_panel.visible == false, "按 G 打开工坊秘技弹窗且背景秘技按钮收起")
	_check_labels_inside(craft_name_lbls + craft_desc_lbls + craft_buy_lbls, craft_panel, "工坊秘技所有文字均在秘技面板内部无错位越界")
	var craft_rows_ok := true
	for i in 4:
		var rr := (craft_row_panels[i] as Panel).get_global_rect()
		for l in [craft_name_lbls[i], craft_desc_lbls[i], craft_buy_lbls[i]]:
			if not rr.encloses((l as Label).get_global_rect()):
				craft_rows_ok = false
	_scene_check(craft_rows_ok, "秘技每行文字与购买按钮均在行卡内不串行")
	_click_at((craft_buy_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(int(econ.craft["start"]) == 1, "点击购买秘制抢火升级成功")
	_key_press(KEY_2)
	_drain_events()
	_scene_check(int(econ.craft["value"]) == 1, "在秘技弹窗按数字键 2 购买淬火锋锐成功")
	_key_press(KEY_ESCAPE)
	_scene_check(not craft_open and not craft_overlay.visible, "Esc 关闭秘技弹窗")

	# 8. 玩法说明弹窗文字对齐与关闭
	_click_at(RECT_HELP.get_center())
	_drain_events()
	_scene_check(help_open and help_overlay.visible, "点击玩法说明打开说明卡")
	_check_labels_inside(help_rule_lbls, help_panel_node, "玩法说明 6 条规则 Label 均在说明面板矩形内部")
	_scene_check(help_rule_lbls.size() == 6 and HELP_PANEL_R.encloses((help_rule_lbls[5] as Label).get_global_rect()), "第 6 条规则不超出说明面板下沿")
	_click_at(HELP_CLOSE_R.get_center())
	_scene_check(not help_open and not help_overlay.visible, "点击知道啦关闭说明弹窗")

	# 9. 疲劳累积与收手清零
	_ensure_test_pot()
	var fat0 := float(econ.fatigue_pct())
	econ.force_queue.append("hold")
	econ.request_strike()
	econ.tick(0.4)
	econ.drain_events()
	_scene_check(float(econ.fatigue_pct()) > fat0 and int(econ.strikes_in_pot) >= 1, "同炉每结算一锤疲劳上升")
	econ.swing_t = 0.0
	econ.cash_out()
	econ.drain_events()
	_scene_check(int(econ.strikes_in_pot) == 0 and float(econ.fatigue_pct()) == 0.0, "收手开新炉疲劳清零")

	# 10. 31 级独立立绘逐级别精确对应、31 张贴图互不相同、无代码金饰叠加
	_ensure_test_pot()
	econ.sel_tier = 0
	econ.tier_rank = [0, 0, 0, 0, 0]
	var all_loaded_ok := true
	for lv_u in range(31):
		var tx: Texture2D = tex_ingots[0][lv_u]
		if tx == null or tx.get_width() <= 0 or tx.get_height() <= 0:
			all_loaded_ok = false
	_scene_check(all_loaded_ok and _all_textures_distinct(0), "粗铜档 +0～+30 共 31 张独立立绘全部加载成功且 31 张两两不同")
	var all_mat_ok := true
	for m_u in range(5):
		if tex_ingots[m_u].size() != 31 or not _all_textures_distinct(m_u):
			all_mat_ok = false
	_scene_check(all_mat_ok, "全部 5 种材质各有 31 张互不相同且可用的独立立绘（共 155 张）")

	var exact_lv_ok := true
	for test_lv in range(31):
		_ensure_test_pot()
		econ.level = int(test_lv)
		econ._sync_value()
		_last_tier = -1
		_last_indep_lv = -1
		_step_visuals(0.016)
		var lay_now: Vector4 = INGOT_LAYOUT[clampi(int(econ.sel_tier) * 31 + test_lv, 0, 154)]
		var bottom_y := item_tex.position.y + lay_now.w
		var center_x := item_tex.position.x + lay_now.z
		if item_tex.texture != tex_ingots[0][test_lv] or _count_visible_ornaments() != 0 or absf(bottom_y - INGOT_GROUND_Y) > 0.5 or absf(center_x - INGOT_CX) > 0.5:
			exact_lv_ok = false
	_scene_check(exact_lv_ok, "+0 到 +30 每一级显示立绘都与该级独立立绘精确一致且无代码叠加件")

	_ensure_test_pot()
	econ.sel_tier = 4
	econ.level = 30
	econ._sync_value()
	_last_tier = -1
	_last_indep_lv = -1
	_step_visuals(0.016)
	_scene_check(item_tex.texture == tex_ingots[4][30] and _ingot_label(4, 30).contains("天玺"), "翡翠满级 +30 精确显示翡翠专属天玺立绘与器型名")
	_scene_check(_ingot_label(2, 14) != _ingot_label(2, 15) and _ingot_label(1, 3) != _ingot_label(1, 4), "相邻 +1 等级的器型名称各不相同")
	var names_set := {}
	for lv_n in range(31):
		names_set[_ingot_label(2, lv_n)] = true
	_scene_check(names_set.size() == 31, "同一材质 31 个等级的宝物专属名称 31 个全部互不相同（跨品类宝物谱系）")

	# 抛光扫掠触发检查
	econ.force_queue.clear()
	econ.sel_tier = 0
	econ.level = 3
	econ._sync_value()
	econ.force_queue.append("up")
	_polish_sweep_t = 0.0
	_prev_frame_level = 3
	econ.request_strike()
	econ.tick(0.5)
	_drain_events()
	_step_visuals(0.016)
	_scene_check(_polish_sweep_t > 0.0, "胚子真实升级触发抛光金光扫掠")

	# 11. 大数字格式化与 UI 自适应不溢出
	_ensure_test_pot()
	econ.sel_tier = 4
	econ.stake = 491520000000.0
	econ.level = 25
	econ.extra_mult = 1.3
	econ._sync_value()
	_value_shown = float(econ.value)
	econ.bank = 2.56e16
	_bank_shown = float(econ.bank)
	_refresh_ui()
	_scene_check((_fmt_money(_value_shown).contains("万亿") or _fmt_money(_value_shown).contains("亿")) and _text_fits(lbl_value), "万亿/亿级大额估值格式化正确且 lbl_value 自适应字号不溢出")
	_scene_check(_text_fits(lbl_bank_num) and _text_fits(lbl_forge_sub) and _text_fits(lbl_cash_sub), "超大钱袋与按钮副标题均自动缩字号不溢出")

	# 12. 上下卷切换与下卷购买
	_ensure_test_pot()
	econ.bank = 1.0e25
	for i in 4:
		econ.owned_treasures[i] = false
	for i in 4:
		econ.buy_treasure(i)
		econ.drain_events()
	_refresh_ui()
	_scene_check(bool(econ.phase_one_done) and not bool(econ.game_won) and String(treasure_name_lbls[0].text) == String(Econ3.TREASURES[4]["name"]), "买齐上卷后开启下卷（未通关）且右栏切换为下卷四神器")
	_click_at((treasure_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(bool(econ.owned_treasures[4]), "点击下卷第一卡成功请回九龙金鼎")

	# 13. 真实输入路由（InputEventKey -> _unhandled_input -> _key_press）与快捷键 S/空格
	_ensure_test_pot()
	var co_s := int(econ.cashout_count)
	var ev_s := InputEventKey.new()
	ev_s.keycode = KEY_S
	ev_s.pressed = true
	_unhandled_input(ev_s)
	_drain_events()
	_scene_check(int(econ.cashout_count) == co_s + 1, "真实键盘 InputEventKey 经 _unhandled_input 路由触发 S 收手")
	_ensure_test_pot()
	var lv_sp := int(econ.level)
	econ.force_queue.append("up")
	_key_press(KEY_SPACE)
	econ.tick(0.5)
	_drain_events()
	_scene_check(int(econ.level) > lv_sp, "按空格键触发锻造升级")

	print("SCENE2_TEST_RESULT passed=%d failed=%d" % [_sc_pass, _sc_fail.size()])
	get_tree().quit(0 if _sc_fail.is_empty() and _sc_pass >= 44 else 1)


func _save_shot(filename: String) -> void:
	_refresh_ui()
	_step_visuals(0.016)
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://artifacts_v2/" + filename)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts_v2"))
	get_viewport().get_texture().get_image().save_png(path)
	print("SAVED_SHOT " + path)


func _run_capture() -> void:
	econ = Econ3.new(20261229)
	_clear_floats()
	_drain_events()
	capture_freeze = true
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)
	help_open = false; mat_open = false; craft_open = false
	win_shown = false; win_overlay.visible = false
	await _wait_frames(3)
	await _save_shot("v5_01_first_boot.png")

	# 2. 粗铜 +4 八棱晶柱（第 4 级独立完整立绘）
	econ.level = 4
	econ._sync_value()
	_item_squash = 0.0
	_last_tier = -1
	_last_indep_lv = -1
	_value_shown = float(econ.value)
	_toast_t = 0.0
	await _wait_frames(3)
	_item_pop = 1.0
	await _save_shot("v5_02_plus4_indep.png")

	# 2b. 挥锤中段动作
	capture_freeze = false
	econ.force_queue.append("up")
	econ.request_strike()
	for i in 15:
		econ.tick(0.016)
		_step_visuals(0.016)
		_drain_events()
	capture_freeze = true
	await _save_shot("v5_03_swing_mid.png")

	# 2c. 命中瞬间（先结清上一锤再发一锤，走 _drain_events 触发顿帧与火星）
	econ.swing_t = 0.0
	_hammer_hold = 0.0
	econ.force_queue.append("up")
	econ.request_strike()
	capture_freeze = false
	var guard_f := 0
	while guard_f < 120:
		guard_f += 1
		econ.tick(0.016)
		_drain_events()
		_step_visuals(0.016)
		if _hammer_hold > 0.0:
			break
	_step_fx(0.016)
	_step_fx(0.016)
	capture_freeze = true
	await _save_shot("v5_04_impact.png")

	# 3. 中期大金料 +14 摇钱宝树（第 14 级独立完整立绘）+ 全功能栏
	_clear_floats()
	econ.cashout_count = 26
	econ.stance_unlocked = true
	econ.stake_unlocked = true
	econ.refine_unlocked = true
	econ.craft_unlocked = true
	econ.frenzy_unlocked = true
	econ.tickets_unlocked = true
	econ.treasure_unlocked = true
	econ.relic_tickets = 2
	econ.relics = {"guard": 1, "lucky": 2, "great": 1, "simmer": 1}
	econ.owned_treasures[0] = true
	econ.owned_treasures[1] = true
	econ.tier_unlocked = [true, true, true, true, false]
	econ.tier_rank = [1, 3, 2, 0, 0]
	econ.next_tier = 2
	econ.sel_tier = 2
	econ.auto_unlocked = true
	econ.craft = {"start": 2, "value": 4, "fatigue": 2, "salvage": 1}
	econ.bank = 3280000.0
	_bank_shown = econ.bank
	econ.stake = float(econ.raw_stake_for(2))
	econ.level = 14
	econ.strikes_in_pot = 5
	econ._sync_value()
	_value_shown = float(econ.value)
	_item_pop = 1.0
	_item_squash = 0.0
	particles.clear()
	_toast_t = 0.0
	_last_tier = -1
	_last_indep_lv = -1
	await _wait_frames(3)
	_item_pop = 1.0
	await _save_shot("v5_05_midgame_plus14.png")

	# 4. 后期翡翠 +30 混元镇国天玺（第 30 级独立完整立绘）+ 超大数字钱袋估值
	econ.sel_tier = 4
	econ.next_tier = 4
	econ.tier_unlocked = [true, true, true, true, true]
	econ.tier_rank = [2, 4, 6, 10, 18]
	econ.stake = float(econ.raw_stake_for(4))
	econ.level = 30
	econ.extra_mult = 1.28
	econ._sync_value()
	econ.bank = 2.68e16
	_bank_shown = float(econ.bank)
	_value_shown = float(econ.value)
	econ.owned_treasures = [true, true, true, true, true, true, false, false]
	econ.treasures_bought = 6
	econ.phase_one_done = true
	econ.treasures_bought = 7 - 1
	_royal_flow_val = 1.0
	_royal_time = 1.5
	_last_tier = -1
	_last_indep_lv = -1
	particles.clear()
	_toast_t = 0.0
	await _wait_frames(3)
	_item_pop = 1.0
	if item_mat != null:
		item_mat.set_shader_parameter("u_royal_flow", 1.0)
	await _save_shot("v5_06_endgame_plus30_indep.png")

	# 5. 下卷珍宝阁视图特写（保持右栏下卷）
	await _save_shot("v5_07_phase2_treasures.png")

	# 6. 材料库弹窗（展示多档材料与品阶与升品）
	mat_open = true
	mat_overlay.visible = true
	_toast_t = 0.0
	await _wait_frames(3)
	await _save_shot("v5_08_material_library.png")
	mat_open = false
	mat_overlay.visible = false

	# 7. 工坊秘技弹窗
	craft_open = true
	craft_overlay.visible = true
	await _wait_frames(3)
	await _save_shot("v5_09_craft_workshop.png")
	craft_open = false
	craft_overlay.visible = false

	# 8. 玩法说明弹窗（验证文字排版）
	help_open = true
	help_overlay.visible = true
	await _wait_frames(3)
	await _save_shot("v5_10_help.png")
	help_open = false
	help_overlay.visible = false

	# 9. 符牌三选一浮层
	econ.offer_open = true
	econ.offer_choices = ["guard", "great", "frenzy"]
	_sync_offer_overlay()
	_toast_t = 0.0
	await _wait_frames(3)
	await _save_shot("v5_11_relic_offer.png")
	econ.offer_open = false
	econ.offer_choices.clear()
	_sync_offer_overlay()

	# 10. 通关庆祝画面
	econ.owned_treasures = [true, true, true, true, true, true, true, true]
	econ.treasures_bought = 8
	econ.game_won = true
	_handle_event({"type": "game_won"})
	await _wait_frames(3)
	await _save_shot("v5_12_game_won.png")

	print("CAPTURE2_DONE")
	get_tree().quit(0)
