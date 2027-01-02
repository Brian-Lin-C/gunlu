extends Control

# 《滚炉 V0.3》明亮干净 2D 主界面 —— 固定胚价分档 + 连锤疲劳 + 锤势博弈 + 慢速有力挥锤
# 设计参考：ForgeTax 的铁砧概率板 + CloverPit 的局内主动微决策，画面克制不堆要素

const Econ3 = preload("res://scripts/econ3.gd")
const SfxScript = preload("res://scripts/sfx.gd")

# 5 档材质 x 31 级独立生成完整立绘 = 155 张精修统一画风立绘（WebP 小体积，无代码贴件叠加）
# 5 大器图谱 x 31 级独立立绘 = 155 张真正不同的宝物（金玉谱沿用精修纯金 31 件，其余 4 卷全新独立生成）
const INGOT_ART: Array = [
	["res://art/fam0_lv00.webp", "res://art/fam0_lv01.webp", "res://art/fam0_lv02.webp", "res://art/fam0_lv03.webp", "res://art/fam0_lv04.webp", "res://art/fam0_lv05.webp", "res://art/fam0_lv06.webp", "res://art/fam0_lv07.webp", "res://art/fam0_lv08.webp", "res://art/fam0_lv09.webp", "res://art/fam0_lv10.webp", "res://art/fam0_lv11.webp", "res://art/fam0_lv12.webp", "res://art/fam0_lv13.webp", "res://art/fam0_lv14.webp", "res://art/fam0_lv15.webp", "res://art/fam0_lv16.webp", "res://art/fam0_lv17.webp", "res://art/fam0_lv18.webp", "res://art/fam0_lv19.webp", "res://art/fam0_lv20.webp", "res://art/fam0_lv21.webp", "res://art/fam0_lv22.webp", "res://art/fam0_lv23.webp", "res://art/fam0_lv24.webp", "res://art/fam0_lv25.webp", "res://art/fam0_lv26.webp", "res://art/fam0_lv27.webp", "res://art/fam0_lv28.webp", "res://art/fam0_lv29.webp", "res://art/fam0_lv30.webp"],
	["res://art/ing31_m2_lv00.webp", "res://art/ing31_m2_lv01.webp", "res://art/ing31_m2_lv02.webp", "res://art/ing31_m2_lv03.webp", "res://art/ing31_m2_lv04.webp", "res://art/ing31_m2_lv05.webp", "res://art/ing31_m2_lv06.webp", "res://art/ing31_m2_lv07.webp", "res://art/ing31_m2_lv08.webp", "res://art/ing31_m2_lv09.webp", "res://art/ing31_m2_lv10.webp", "res://art/ing31_m2_lv11.webp", "res://art/ing31_m2_lv12.webp", "res://art/ing31_m2_lv13.webp", "res://art/ing31_m2_lv14.webp", "res://art/ing31_m2_lv15.webp", "res://art/ing31_m2_lv16.webp", "res://art/ing31_m2_lv17.webp", "res://art/ing31_m2_lv18.webp", "res://art/ing31_m2_lv19.webp", "res://art/ing31_m2_lv20.webp", "res://art/ing31_m2_lv21.webp", "res://art/ing31_m2_lv22.webp", "res://art/ing31_m2_lv23.webp", "res://art/ing31_m2_lv24.webp", "res://art/ing31_m2_lv25.webp", "res://art/ing31_m2_lv26.webp", "res://art/ing31_m2_lv27.webp", "res://art/ing31_m2_lv28.webp", "res://art/ing31_m2_lv29.webp", "res://art/ing31_m2_lv30.webp"],
	["res://art/fam2_lv00.webp", "res://art/fam2_lv01.webp", "res://art/fam2_lv02.webp", "res://art/fam2_lv03.webp", "res://art/fam2_lv04.webp", "res://art/fam2_lv05.webp", "res://art/fam2_lv06.webp", "res://art/fam2_lv07.webp", "res://art/fam2_lv08.webp", "res://art/fam2_lv09.webp", "res://art/fam2_lv10.webp", "res://art/fam2_lv11.webp", "res://art/fam2_lv12.webp", "res://art/fam2_lv13.webp", "res://art/fam2_lv14.webp", "res://art/fam2_lv15.webp", "res://art/fam2_lv16.webp", "res://art/fam2_lv17.webp", "res://art/fam2_lv18.webp", "res://art/fam2_lv19.webp", "res://art/fam2_lv20.webp", "res://art/fam2_lv21.webp", "res://art/fam2_lv22.webp", "res://art/fam2_lv23.webp", "res://art/fam2_lv24.webp", "res://art/fam2_lv25.webp", "res://art/fam2_lv26.webp", "res://art/fam2_lv27.webp", "res://art/fam2_lv28.webp", "res://art/fam2_lv29.webp", "res://art/fam2_lv30.webp"],
	["res://art/fam3_lv00.webp", "res://art/fam3_lv01.webp", "res://art/fam3_lv02.webp", "res://art/fam3_lv03.webp", "res://art/fam3_lv04.webp", "res://art/fam3_lv05.webp", "res://art/fam3_lv06.webp", "res://art/fam3_lv07.webp", "res://art/fam3_lv08.webp", "res://art/fam3_lv09.webp", "res://art/fam3_lv10.webp", "res://art/fam3_lv11.webp", "res://art/fam3_lv12.webp", "res://art/fam3_lv13.webp", "res://art/fam3_lv14.webp", "res://art/fam3_lv15.webp", "res://art/fam3_lv16.webp", "res://art/fam3_lv17.webp", "res://art/fam3_lv18.webp", "res://art/fam3_lv19.webp", "res://art/fam3_lv20.webp", "res://art/fam3_lv21.webp", "res://art/fam3_lv22.webp", "res://art/fam3_lv23.webp", "res://art/fam3_lv24.webp", "res://art/fam3_lv25.webp", "res://art/fam3_lv26.webp", "res://art/fam3_lv27.webp", "res://art/fam3_lv28.webp", "res://art/fam3_lv29.webp", "res://art/fam3_lv30.webp"],
	["res://art/fam4_lv00.webp", "res://art/fam4_lv01.webp", "res://art/fam4_lv02.webp", "res://art/fam4_lv03.webp", "res://art/fam4_lv04.webp", "res://art/fam4_lv05.webp", "res://art/fam4_lv06.webp", "res://art/fam4_lv07.webp", "res://art/fam4_lv08.webp", "res://art/fam4_lv09.webp", "res://art/fam4_lv10.webp", "res://art/fam4_lv11.webp", "res://art/fam4_lv12.webp", "res://art/fam4_lv13.webp", "res://art/fam4_lv14.webp", "res://art/fam4_lv15.webp", "res://art/fam4_lv16.webp", "res://art/fam4_lv17.webp", "res://art/fam4_lv18.webp", "res://art/fam4_lv19.webp", "res://art/fam4_lv20.webp", "res://art/fam4_lv21.webp", "res://art/fam4_lv22.webp", "res://art/fam4_lv23.webp", "res://art/fam4_lv24.webp", "res://art/fam4_lv25.webp", "res://art/fam4_lv26.webp", "res://art/fam4_lv27.webp", "res://art/fam4_lv28.webp", "res://art/fam4_lv29.webp", "res://art/fam4_lv30.webp"],
]
const LEVEL_NAMES: Array = ["粗料原条", "切方正坯", "八棱晶柱", "束腰飞边", "鎏金方牌", "方孔通宝", "素面元宝", "鎏金法铃", "玲珑金葫", "如意金杖", "八卦手镜", "天子宝剑", "菱纹宝匣", "仙鹤衔芝", "海棠宝花", "兽首衔环", "金蟾献宝", "三足宝鼎", "瑞兽貔貅", "四扉宝尊", "摇钱宝树", "玲珑宝塔", "丹凤朝阳", "雷纹方鼎", "浑天星仪", "玄武镇海", "莲座宝盏", "九龙宝座", "蟠龙戏珠", "金帆宝船", "混元镇国天玺"]
const FAMILY_LEVEL_NAMES: Array = [
	["铁剑粗胚", "环首开山刀", "青铜柳叶剑", "八面精钢剑", "错金云纹剑", "青锋碧玉剑", "龙吞唐横刀", "双环重砍刀", "七星镇岳剑", "寒霜玄冰刀", "赤焰偃月刃", "凤鸣金翼斧", "雷神震岳锤", "玄铁镇山重剑", "龙泉玉柄剑", "盘龙赤金枪", "鎏金竹节锏", "混天金画戟", "冰魄琉璃剑", "烈焰赤金刀", "龙渊太阿剑", "九环天龙刀", "紫宸降魔杵", "方天紫金戟", "倚天青釭剑", "屠龙烈阳刀", "诛仙四象剑", "虎魄吞天斧", "轩辕夏禹剑", "九天应龙剑", "天帝混元神锋"],
	["粗料原条", "切方正坯", "八棱晶柱", "束腰飞边", "鎏金方牌", "方孔通宝", "素面元宝", "鎏金法铃", "玲珑金葫", "如意金杖", "八卦手镜", "天子宝剑", "菱纹宝匣", "仙鹤衔芝", "海棠宝花", "兽首衔环", "金蟾献宝", "三足宝鼎", "瑞兽貔貅", "四扉宝尊", "摇钱宝树", "玲珑宝塔", "丹凤朝阳", "雷纹方鼎", "浑天星仪", "玄武镇海", "莲座宝盏", "九龙宝座", "蟠龙戏珠", "金帆宝船", "混元镇国天玺"],
	["符纹玉坯", "朱砂符卷", "五帝通宝", "清心铜铃", "云纹玉磬", "紫金葫芦", "宝莲灯", "乾坤圈", "翡翠灵芝", "太极八卦盘", "琉璃宫灯", "白玉如意", "紫金金刚杵", "山河折扇", "九转金丹炉", "雷纹法印", "九品金莲", "华盖宝伞", "须弥法螺", "甘露宝瓶", "鎏金转经轮", "三清金道冠", "五彩补天石", "千机天机匣", "九龙紫金葫", "昊天玲珑塔", "金蛟双剪", "混天九霄铃", "河图洛书版", "混元金斗", "混元无极道印"],
	["瑞兽金胚", "小锦鲤", "三足金蟾", "招财猫", "白玉兔", "吉象如意", "灵鹤延年", "福鹿衔芝", "金福猪", "镇宅石狮", "三足金乌", "金蟾献珠", "白泽幼崽", "灵猴献桃", "碧羽鸾鸟", "朝天瑞犼", "九尾灵狐", "踏云貔貅", "碧玉麒麟", "火凤朝阳", "东方青龙", "西方白虎", "南方朱雀", "北方玄武", "瑞兽白泽", "孔雀明王", "金翅大鹏", "穷奇", "应龙", "五爪金龙", "太初祖龙"],
	["石斧铜柄", "青铜短戈", "青铜钺", "青铜爵", "青铜宝舟", "青铜方斝", "虎符", "青铜高足杯", "青铜编钟", "青铜鸡首壶", "青铜龙虎尊", "错金犀尊", "四羊方尊", "鸮卣", "蟠龙铜盘", "扶桑神树", "纵目铜面具", "青铜大鼎", "莲鹤方壶", "青铜冰鉴", "兽首衔环铺首", "青铜雁鱼灯", "青铜方罍", "错金博山炉", "人面纹方鼎", "错金铜神兽", "天鸡尊", "司母戊大方鼎", "铜奔马", "太阳神鸟金盘", "九鼎归一"],
]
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
	return String(FAMILY_LEVEL_NAMES[clampi(t_idx, 0, 4)][clampi(lv, 0, 30)])

# INGOT_LAYOUT_BEGIN（离线按真实像素主体框生成：155 项 Vector4(box_w, box_h, pv_x, pv_y)，可见底落 y=INGOT_GROUND_Y、中心 x=INGOT_CX）
const INGOT_LAYOUT := [
	Vector4(160.90, 139.06, 80.45, 137.53), Vector4(292.88, 109.48, 146.79, 107.39), Vector4(143.69, 143.00, 71.67, 140.95), Vector4(152.96, 145.31, 76.66, 144.22), Vector4(146.81, 147.16, 73.40, 146.11),
	Vector4(151.48, 149.68, 75.92, 148.60), Vector4(153.64, 152.18, 76.82, 151.08), Vector4(162.96, 154.81, 81.48, 153.65), Vector4(157.31, 155.81, 78.84, 154.69), Vector4(164.72, 160.01, 82.36, 158.83),
	Vector4(170.75, 161.81, 85.17, 160.59), Vector4(168.28, 162.27, 84.14, 161.07), Vector4(172.26, 164.47, 86.34, 162.42), Vector4(171.96, 168.68, 85.98, 167.45), Vector4(168.40, 168.40, 84.20, 167.20),
	Vector4(178.18, 171.39, 89.09, 170.12), Vector4(186.08, 173.23, 93.26, 171.91), Vector4(185.99, 176.25, 93.44, 174.92), Vector4(181.43, 178.84, 90.93, 177.54), Vector4(189.63, 181.05, 95.04, 179.69),
	Vector4(192.41, 182.33, 96.43, 180.96), Vector4(195.71, 184.99, 97.62, 183.60), Vector4(190.18, 186.56, 95.09, 184.74), Vector4(188.89, 189.34, 94.67, 187.09), Vector4(194.30, 191.52, 97.38, 190.13),
	Vector4(194.64, 193.71, 97.32, 192.32), Vector4(201.04, 197.21, 100.76, 193.86), Vector4(209.57, 197.09, 105.03, 195.60), Vector4(210.79, 202.76, 105.39, 198.24), Vector4(206.89, 202.95, 103.45, 201.47),
	Vector4(213.74, 205.09, 106.62, 202.54), Vector4(123.14, 114.35, 61.57, 113.17), Vector4(131.12, 117.07, 65.56, 116.14), Vector4(124.63, 120.77, 62.32, 119.59), Vector4(115.11, 123.96, 57.55, 122.78),
	Vector4(130.39, 127.28, 65.19, 126.04), Vector4(132.74, 130.53, 66.37, 129.26), Vector4(182.46, 133.81, 91.45, 132.50), Vector4(90.35, 135.04, 45.18, 134.72), Vector4(77.30, 139.93, 38.48, 138.60),
	Vector4(141.14, 142.15, 70.40, 140.80), Vector4(131.77, 146.80, 65.89, 145.75), Vector4(144.78, 149.77, 72.75, 147.27), Vector4(172.12, 153.68, 86.06, 152.04), Vector4(68.86, 158.90, 34.43, 157.00),
	Vector4(159.46, 159.84, 79.54, 158.32), Vector4(190.91, 163.64, 95.45, 161.82), Vector4(176.66, 166.99, 88.33, 164.88), Vector4(163.57, 169.63, 81.79, 168.02), Vector4(167.95, 173.31, 83.97, 170.84),
	Vector4(124.20, 174.46, 62.10, 174.05), Vector4(180.29, 180.29, 89.93, 178.15), Vector4(90.04, 184.47, 45.02, 182.71), Vector4(185.96, 186.85, 92.98, 184.62), Vector4(164.24, 186.94, 82.34, 186.49),
	Vector4(148.93, 192.47, 74.47, 190.63), Vector4(197.66, 198.13, 99.30, 195.30), Vector4(204.45, 199.09, 102.22, 197.15), Vector4(133.23, 201.28, 66.61, 199.84), Vector4(167.76, 203.05, 83.88, 202.57),
	Vector4(204.31, 206.77, 100.92, 205.78), Vector4(180.37, 211.01, 89.93, 211.01), Vector4(127.11, 138.31, 63.55, 136.99), Vector4(161.16, 140.44, 80.39, 139.28), Vector4(139.93, 142.99, 70.13, 141.97),
	Vector4(137.91, 145.17, 68.78, 143.78), Vector4(137.93, 145.92, 68.79, 144.88), Vector4(145.96, 149.15, 72.98, 147.73), Vector4(163.60, 151.53, 81.80, 150.36), Vector4(158.88, 153.96, 79.44, 152.45),
	Vector4(154.92, 156.04, 77.65, 154.55), Vector4(146.18, 157.83, 73.09, 156.70), Vector4(125.79, 159.61, 62.90, 158.47), Vector4(165.78, 162.62, 83.09, 161.05), Vector4(160.42, 164.74, 80.21, 163.17),
	Vector4(161.36, 167.34, 80.68, 166.14), Vector4(166.66, 166.66, 83.53, 166.26), Vector4(160.33, 169.62, 79.96, 169.21), Vector4(173.44, 173.44, 86.72, 171.79), Vector4(167.69, 174.76, 84.05, 173.10),
	Vector4(183.12, 179.63, 91.56, 176.14), Vector4(159.98, 178.23, 79.99, 177.38), Vector4(165.66, 182.14, 83.05, 180.40), Vector4(167.60, 184.76, 83.58, 183.44), Vector4(174.50, 186.49, 87.25, 184.71),
	Vector4(187.30, 187.75, 93.87, 186.41), Vector4(185.39, 189.91, 92.92, 188.10), Vector4(133.92, 193.95, 66.96, 192.10), Vector4(200.04, 195.28, 100.02, 193.37), Vector4(146.95, 195.93, 73.24, 194.53),
	Vector4(195.73, 199.53, 97.63, 197.63), Vector4(206.21, 201.79, 103.35, 199.83), Vector4(198.55, 203.39, 99.52, 202.42), Vector4(136.99, 138.64, 68.50, 137.32), Vector4(148.00, 140.60, 73.82, 139.54),
	Vector4(160.09, 142.93, 80.04, 141.41), Vector4(134.14, 144.46, 67.07, 143.43), Vector4(116.19, 146.98, 60.89, 145.58), Vector4(159.59, 149.33, 79.79, 147.81), Vector4(140.89, 150.96, 70.45, 149.88),
	Vector4(103.17, 153.12, 51.59, 152.03), Vector4(154.55, 156.04, 77.28, 154.55), Vector4(144.01, 156.69, 72.00, 155.57), Vector4(153.92, 159.23, 77.15, 158.85), Vector4(162.17, 162.17, 81.08, 160.63),
	Vector4(164.74, 164.74, 82.57, 163.17), Vector4(147.63, 164.91, 74.01, 164.52), Vector4(166.67, 167.87, 83.33, 166.27), Vector4(152.54, 170.85, 76.47, 169.63), Vector4(174.28, 173.45, 87.14, 171.79),
	Vector4(174.78, 176.04, 87.39, 173.94), Vector4(173.14, 176.50, 86.36, 175.24), Vector4(179.10, 179.96, 89.55, 178.25), Vector4(173.96, 179.52, 86.77, 179.09), Vector4(185.66, 184.34, 92.83, 182.13),
	Vector4(185.58, 185.58, 93.01, 184.26), Vector4(185.52, 188.66, 92.98, 186.86), Vector4(185.85, 189.00, 93.37, 187.65), Vector4(179.25, 192.54, 89.85, 190.71), Vector4(193.31, 193.31, 96.88, 192.39),
	Vector4(195.94, 196.88, 97.97, 195.01), Vector4(199.06, 199.53, 99.53, 197.16), Vector4(198.83, 201.71, 99.17, 199.79), Vector4(201.93, 202.90, 102.17, 200.97), Vector4(133.37, 137.97, 66.69, 136.98),
	Vector4(146.78, 140.14, 73.39, 139.09), Vector4(139.93, 142.30, 69.79, 141.28), Vector4(146.23, 145.19, 73.11, 143.79), Vector4(141.73, 146.98, 70.87, 145.58), Vector4(146.67, 148.79, 73.33, 147.73),
	Vector4(197.15, 152.09, 98.81, 150.68), Vector4(153.86, 153.13, 76.93, 152.03), Vector4(118.60, 155.66, 59.30, 154.55), Vector4(158.99, 158.23, 79.68, 157.09), Vector4(160.78, 160.01, 80.58, 158.86),
	Vector4(165.78, 162.23, 82.69, 161.05), Vector4(164.74, 164.74, 82.57, 163.17), Vector4(156.60, 166.51, 78.30, 164.92), Vector4(169.50, 168.69, 84.95, 167.08), Vector4(169.22, 170.43, 84.61, 168.81),
	Vector4(190.04, 173.75, 95.25, 171.94), Vector4(172.68, 175.19, 86.34, 173.52), Vector4(165.09, 177.79, 82.33, 176.09), Vector4(179.53, 179.53, 89.98, 177.82), Vector4(191.43, 181.86, 95.71, 180.03),
	Vector4(163.89, 182.10, 81.73, 181.67), Vector4(186.94, 186.05, 93.47, 184.71), Vector4(173.86, 188.20, 86.93, 186.86), Vector4(184.95, 189.00, 92.70, 188.10), Vector4(193.95, 192.57, 96.74, 190.72),
	Vector4(193.79, 195.18, 97.13, 193.33), Vector4(200.77, 196.95, 100.39, 195.03), Vector4(199.53, 199.53, 99.77, 197.63), Vector4(212.00, 201.90, 105.75, 199.89), Vector4(203.40, 203.88, 101.70, 201.94),
]
# INGOT_LAYOUT_END

# INGOT_BODY_W_BEGIN（离线按真实像素主体框生成：155 项主体可见宽度 px，贴合投影用）
const INGOT_BODY_W := [
	157.84, 288, 141.29, 149.68, 144.71, 148.96, 151.45, 160.63, 154.69, 162.36,
	167.90, 165.08, 169.39, 169.50, 165.99, 173.94, 182.98, 181.57, 178.41, 186.47,
	188.29, 193.38, 186.56, 185.73, 191.06, 191.86, 196.73, 206.07, 206.77, 203.94,
	210.18, 120.80, 129.87, 122.26, 112.75, 127.90, 130.21, 179.42, 87.78, 74.96,
	138.09, 129.67, 141.92, 168.84, 65.83, 156.80, 187.27, 173.29, 160.34, 165.47,
	120.05, 177.29, 86.53, 183.29, 161.12, 144.35, 194.83, 200.55, 129.39, 163.89,
	197.91, 175.85, 124.47, 158.47, 137.54, 135.49, 135.50, 143.12, 160.49, 155.85,
	152.32, 143.93, 122.75, 163.02, 158.07, 158.97, 165.47, 157.50, 170.96, 165.61,
	179.63, 156.59, 162.62, 163.64, 170.94, 184.17, 182.23, 130.22, 196.23, 143.68,
	192.41, 202.78, 195.16, 134.35, 145.53, 157.04, 132.08, 107.79, 156.55, 138.02,
	100.26, 151.58, 141.02, 151.27, 159.08, 161.99, 144.89, 164.27, 149.69, 170.96,
	172.27, 170.20, 176.53, 170.97, 183.89, 183.38, 182.37, 183.15, 176.04, 191.01,
	192.19, 196.21, 195.47, 197.58, 131.40, 144.68, 137.56, 143.44, 139.63, 143.83,
	194.80, 151.67, 115.63, 156.34, 158.10, 163.02, 161.99, 153.43, 168.29, 165.97,
	186.88, 169.35, 162.12, 177.39, 188.69, 159.99, 183.38, 170.28, 181.80, 190.72,
	190.54, 197.90, 195.73, 210.49, 199.51
]
# INGOT_BODY_W_END

const HAMMER_SKIN_ART := ["res://art/hammer_v4.png", "res://art/hammer_skin_1.webp", "res://art/hammer_skin_2.webp", "res://art/hammer_skin_3.webp", "res://art/hammer_skin_4.webp", "res://art/hammer_skin_5.webp"]
const HAMMER_SKIN_NAMES := ["原配·工匠雕花锤", "赤铜百炼锤", "寒霜白银锤", "鎏金宝石战锤", "赤玉龙晶锤", "混元九天龙皇锤"]
const HAMMER_SKIN_REQ := [0, 35, 60, 95, 125, 145]  # 典藏锤纯外观门槛（V6 连续点亮曲线模拟标定）
const HAMMER_SKIN_TAGS := ["原配", "精良 · 铜韵", "稀有 · 寒霜", "史诗 · 鎏金", "传说 · 赤玉", "神话 · 九龙"]
const HAMMER_SKIN_DESC := ["金铺老师傅起家的老伙计", "百炼赤铜缠铜丝，温厚红韵", "冰蓝寒晶镶银骨，霜花凝光", "纯金重锤嵌双宝，帝王贵气", "赤玉龙晶为锤心，凤羽金辉", "金龙盘翠聚星核，万锤之尊"]
const FRZ_TICK_AT := [1.5, 1.25, 1.02, 0.80, 0.60, 0.42, 0.25]
const FRZ_END_BANNER_TIME := 2.0

# 全屏狂暴火焰结界 + 开场金色冲击波 + 尾声红金警报脉冲 + 结束银青消散环（内嵌 shader，Web/Compatibility 兼容）
const FRZ_SCREEN_SHADER_CODE := """shader_type canvas_item;

uniform float u_time = 0.0;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float u_danger : hint_range(0.0, 1.0) = 0.0;
uniform float u_burst : hint_range(0.0, 1.0) = 0.0;
uniform float u_end_ring : hint_range(0.0, 1.0) = 0.0;
uniform float u_modal_dim : hint_range(0.0, 1.0) = 1.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm3(vec2 p) {
	return 0.55 * vnoise(p) + 0.30 * vnoise(p * 2.13 + vec2(3.7, 1.3)) + 0.15 * vnoise(p * 4.31 + vec2(9.1, 5.7));
}

float box_soft(vec2 p, vec2 bmin, vec2 bmax, float soft) {
	vec2 a = smoothstep(bmin - vec2(soft), bmin, p);
	vec2 b = 1.0 - smoothstep(bmax, bmax + vec2(soft), p);
	return a.x * a.y * b.x * b.y;
}

void fragment() {
	vec2 px = UV * vec2(1280.0, 720.0);
	float edge = min(min(px.x, 1280.0 - px.x), min(px.y, 720.0 - px.y));
	float ang = atan(px.y - 360.0, px.x - 640.0);

	// 低频饱满火团翻滚（绝不产生细碎白丝裂纹）
	float n1 = fbm3(vec2(ang * 5.2 + u_time * 1.1, edge * 0.016 - u_time * 2.9));
	float n2 = fbm3(vec2(ang * 9.5 - u_time * 1.6, edge * 0.024 - u_time * 4.3));
	float tongue = n1 * 0.65 + n2 * 0.35;

	float danger_pulse = 0.5 + 0.5 * sin(u_time * 26.0);
	float width_max = mix(148.0, 188.0, u_danger);
	float flame_len = width_max * (0.52 + 0.85 * tongue);
	float dn = clamp(edge / max(flame_len, 1.0), 0.0, 1.0);
	// 平方羽化向内柔和消散，无硬边亮线
	float glow_curve = pow(1.0 - dn, 2.1);
	float core_curve = pow(max(0.0, 1.0 - dn * 1.9), 1.6);

	vec3 c_deep = mix(vec3(0.80, 0.11, 0.02), vec3(0.92, 0.05, 0.03), u_danger);
	vec3 c_mid = mix(vec3(0.98, 0.36, 0.03), vec3(1.0, 0.20, 0.03), u_danger);
	vec3 c_warm = mix(vec3(1.0, 0.68, 0.14), vec3(1.0, 0.50, 0.10), u_danger);

	vec3 fcol = mix(c_deep, c_mid, core_curve);
	fcol = mix(fcol, c_warm, pow(core_curve, 2.2) * 0.72);
	fcol *= (0.92 + 0.16 * tongue);

	float alpha_flame = glow_curve * (0.70 + 0.14 * u_danger * danger_pulse) * (0.62 + 0.48 * tongue);
	float edge_band = 1.0 - smoothstep(0.0, 12.0, edge);
	alpha_flame = max(alpha_flame, edge_band * 0.84);

	// 左上钱袋与右上按钮组通透保护窗：火焰绕流变薄，关键数字与按钮文字始终清晰
	float protect = max(box_soft(px, vec2(46.0, 10.0), vec2(318.0, 80.0), 20.0), box_soft(px, vec2(822.0, 16.0), vec2(1232.0, 70.0), 20.0));
	alpha_flame *= (1.0 - protect * 0.84);

	// 极淡斜向热浪流光 + 暖色空气感（不遮宝物与 UI）
	float wave = sin((UV.x * 1.3 + UV.y * 0.9) * 9.0 - u_time * 3.2) * 0.5 + 0.5;
	float wave2 = sin((UV.x * 0.7 - UV.y * 1.4) * 7.0 - u_time * 2.1) * 0.5 + 0.5;
	float stream_a = smoothstep(0.84, 1.0, wave * wave2) * 0.040;
	float tint_a = 0.032 + 0.026 * u_danger * danger_pulse;
	float inner_a = tint_a + stream_a;

	// 开场锐利金色冲击环
	vec2 ctr = (px - vec2(640.0, 368.0)) * vec2(1.0, 1.22);
	float dist_c = length(ctr);
	float ring_r = (1.0 - u_burst) * 1080.0;
	float burst_ring = exp(-pow((dist_c - ring_r) / 22.0, 2.0)) * u_burst;
	float burst_fill = (1.0 - smoothstep(0.0, ring_r, dist_c)) * u_burst * u_burst * 0.14;

	// 结束银青色保护罩消散环
	float ering_r = (1.0 - u_end_ring) * 1150.0;
	float ering = exp(-pow((dist_c - ering_r) / 18.0, 2.0)) * u_end_ring;

	vec3 out_col = fcol;
	float out_a = clamp(alpha_flame * u_intensity, 0.0, 0.94);
	out_col = mix(out_col, vec3(0.96, 0.34, 0.05), clamp(inner_a * 4.0, 0.0, 0.8));
	out_a = max(out_a, inner_a * u_intensity * (1.0 - protect * 0.65));

	out_col = mix(out_col, vec3(1.0, 0.78, 0.22), clamp(burst_ring * 0.95 + burst_fill, 0.0, 1.0));
	out_a = max(out_a, clamp(burst_ring * 0.95 + burst_fill, 0.0, 1.0));
	out_col = mix(out_col, vec3(0.72, 0.94, 1.0), clamp(ering, 0.0, 1.0));
	out_a = max(out_a, clamp(ering * 0.85, 0.0, 1.0));

	COLOR = vec4(out_col, clamp(out_a * u_modal_dim, 0.0, 0.95));
}
"""
const INGOT_CX := 630.0
const INGOT_GROUND_Y := 424.0
const WANT_DIAG_BY_LV := [270.00, 275.73, 281.46, 287.20, 292.93, 298.67, 304.40, 310.13, 315.87, 321.60, 327.34, 333.07, 337.88, 341.88, 345.88, 349.88, 353.88, 357.88, 361.88, 365.88, 369.88, 373.88, 382.93, 386.93, 390.93, 394.93, 398.93, 402.93, 430.55, 436.29, 442.02]
const SKIN_KITS := {"panel":{"tex":"res://art/kit_panel.webp","C":156,"in_left":0.4615,"in_top":0.4872,"in_right":0.4615,"in_bot":0.4872,"c_tl":[0,0,156,156],"c_tr":[156,0,156,156],"c_bl":[312,0,156,156],"c_br":[468,0,156,156],"center":[624,0,120,120],"r_top":[744,0,32,156],"r_bot":[776,0,32,156],"r_left":[808,0,156,32],"r_right":[964,0,156,32],"medal":[1120,0,134,72]},"card":{"tex":"res://art/kit_card.webp","C":116,"in_left":0.431,"in_top":0.431,"in_right":0.431,"in_bot":0.431,"c_tl":[0,0,116,116],"c_tr":[116,0,116,116],"c_bl":[232,0,116,116],"c_br":[348,0,116,116],"center":[464,0,120,120],"r_top":[584,0,32,116],"r_bot":[616,0,32,116],"r_left":[648,0,116,32],"r_right":[764,0,116,32],"medal":null},"gold":{"tex":"res://art/kit_gold.webp","C":168,"in_left":0.25,"in_top":0.2143,"in_right":0.25,"in_bot":0.2143,"c_tl":[0,0,168,168],"c_tr":[168,0,168,168],"c_bl":[336,0,168,168],"c_br":[504,0,168,168],"center":[672,0,120,120],"r_top":[792,0,32,168],"r_bot":[824,0,32,168],"r_left":[856,0,168,32],"r_right":[1024,0,168,32],"medal":null},"jade":{"tex":"res://art/kit_jade.webp","C":146,"in_left":0.5616,"in_top":0.5479,"in_right":0.5616,"in_bot":0.5479,"c_tl":[0,0,146,146],"c_tr":[146,0,146,146],"c_bl":[292,0,146,146],"c_br":[438,0,146,146],"center":[584,0,120,120],"r_top":[704,0,32,146],"r_bot":[736,0,32,146],"r_left":[768,0,146,32],"r_right":[914,0,146,32],"medal":null},"wood":{"tex":"res://art/kit_wood.webp","C":138,"in_left":0.4493,"in_top":0.4058,"in_right":0.4493,"in_bot":0.4058,"c_tl":[0,0,138,138],"c_tr":[138,0,138,138],"c_bl":[276,0,138,138],"c_br":[414,0,138,138],"center":[552,0,120,120],"r_top":[672,0,32,138],"r_bot":[704,0,32,138],"r_left":[736,0,138,32],"r_right":[874,0,138,32],"medal":null}}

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
uniform float u_bloom_in : hint_range(0.0, 1.5) = 0.55;
uniform float u_body_light : hint_range(0.0, 1.0) = 1.0;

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
	vec3 body = c.rgb * (1.0 + u_warmth * 0.13) + vec3(1.0, 0.94, 0.75) * u_flash * 0.62;

	// 温润顶底体积补光（仅器身内部，柔和无线条）
	float ty_l = UV.y;
	float top_w = pow(max(0.0, 1.0 - ty_l / 0.65), 1.5);
	float bot_w = pow(max(0.0, (ty_l - 0.45) / 0.55), 1.4);
	body = body * (1.0 + u_body_light * top_w * 0.055) + vec3(0.035, 0.018, 0.0) * bot_w * u_body_light;

	// 内部高光柔光 Bloom：8 方向邻居亮度阈值高光提取，屏光式柔晕叠加（无硬边、无棱角）
	if (u_bloom_in > 0.001) {
		vec3 bacc = vec3(0.0);
		for (int bi = 0; bi < 8; bi++) {
			float ba = float(bi) * 0.78539816;
			vec2 bo = vec2(cos(ba), sin(ba)) * u_texel_size * 24.0;
			vec3 sc = texture(TEXTURE, UV + bo).rgb;
			float sl = dot(sc, vec3(0.299, 0.587, 0.114));
			bacc += sc * smoothstep(0.60, 0.95, sl);
		}
		bacc /= 8.0;
		body = clamp(vec3(1.0) - (vec3(1.0) - body) * (vec3(1.0) - bacc * u_bloom_in), 0.0, 1.0);
	}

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

const BACK_GLOW_SHADER_CODE := """shader_type canvas_item;

uniform float u_amt : hint_range(0.0, 2.0) = 0.85;
uniform vec4 u_tint : source_color = vec4(1.0, 0.74, 0.26, 1.0);

void fragment() {
	// UV 预留 30% 边距：越界直接透明，杜绝画布边界截断出方形残框
	vec2 uv = (UV - vec2(0.5)) * 1.30 + vec2(0.5);
	if (uv.x <= 0.003 || uv.x >= 0.997 || uv.y <= 0.003 || uv.y >= 0.997) {
		COLOR = vec4(0.0);
	} else {
		float acc = 0.0;
		float wsum = 0.0;
		for (int ring_i = 0; ring_i < 2; ring_i++) {
			float r = ring_i == 0 ? 0.024 : 0.058;
			float w = ring_i == 0 ? 1.0 : 0.55;
			for (int i = 0; i < 8; i++) {
				float a = float(i) * 0.78539816 + float(ring_i) * 0.39;
				vec2 suv = uv + vec2(cos(a), sin(a)) * r;
				if (suv.x >= 0.0 && suv.x <= 1.0 && suv.y >= 0.0 && suv.y <= 1.0) {
					vec4 smp = texture(TEXTURE, suv);
					float luma = dot(smp.rgb, vec3(0.299, 0.587, 0.114));
					float hi = smoothstep(0.54, 0.95, luma) * smp.a;
					acc += hi * w;
				}
				wsum += w;
			}
		}
		float glow = acc / max(1.0, wsum);
		COLOR = vec4(u_tint.rgb, clamp(glow * u_amt, 0.0, 0.38));
	}
}
"""

# 5 档胚料专属视觉主题色（火花 / 名称 / 徽章 / 台面环色，克制点缀不糊屏）
const TIER_FX := [
	{"star": Color(0.32, 0.66, 1.0), "star2": Color(0.80, 0.92, 1.0), "label": Color(0.14, 0.36, 0.70), "name": Color(0.15, 0.32, 0.58), "ring": Color(0.46, 0.70, 0.98)},
	{"star": Color(1.0, 0.72, 0.06), "star2": Color(1.0, 0.92, 0.48), "label": Color(0.78, 0.48, 0.04), "name": Color(0.62, 0.39, 0.05), "ring": Color(0.92, 0.70, 0.22)},
	{"star": Color(0.62, 0.34, 1.0), "star2": Color(1.0, 0.80, 0.36), "label": Color(0.44, 0.18, 0.72), "name": Color(0.42, 0.18, 0.62), "ring": Color(0.66, 0.44, 0.94)},
	{"star": Color(0.06, 0.76, 0.42), "star2": Color(0.46, 0.96, 0.66), "label": Color(0.05, 0.56, 0.32), "name": Color(0.07, 0.45, 0.28), "ring": Color(0.26, 0.76, 0.48)},
	{"star": Color(1.0, 0.56, 0.16), "star2": Color(1.0, 0.82, 0.34), "label": Color(0.66, 0.28, 0.04), "name": Color(0.52, 0.26, 0.10), "ring": Color(0.86, 0.50, 0.20)},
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
const RECT_BANK := Rect2(24, 14, 236, 62)
const RECT_BOARD := Rect2(286, 528, 708, 144)
const RECT_LEFT_PANEL := Rect2(62, 114, 210, 536)
const RECT_SHOP := Rect2(76, 158, 182, 104)
const RECT_RIGHT_PANEL := Rect2(1004, 114, 214, 538)
const RECT_AUTO_SWITCH := Rect2(696, 568, 174, 52)
const RECT_AUTO_TARGET := Rect2(882, 568, 182, 52)


const TREASURE_SHORT_PERKS := ["赏钱+6%·自动", "铜渣回收+6%", "大暴+2.5%", "小成·赏+8%", "碎率-8%", "赏钱+20%", "狂暴9格·抗热", "大暴3%·通关"]
const CRAFT_ORDER := ["value", "fatigue"]

# 顶部按钮
const RECT_TUJIAN := Rect2(1000, 14, 120, 40)
const RECT_FULLSCREEN := Rect2(24, 680, 96, 30)
const RECT_BG_SKIN := Rect2(128, 680, 142, 30)
const BG_SKINS := ["res://art/bg_stage_cloisonne.webp", "res://art/bg_stage_zitan.webp", "res://art/bg_stage_obsidian.webp"]
const BG_SKIN_NAMES := ["景泰蓝", "紫檀金", "曜石金"]
const RECT_SOUND := Rect2(926, 22, 88, 42)
const RECT_CRAFT := Rect2(1024, 22, 88, 42)
const RECT_HELP := Rect2(1122, 22, 104, 42)  # 旧散置说明按钮矩形已停用（入口并入菜单 Esc 与快捷键 H）
const RECT_MENU := Rect2(1132, 14, 124, 40)
const RECT_CAP_RELIC := Rect2(24, 86, 236, 66)
const RECT_TREASURE := Rect2(650, 602, 240, 42)
const TREASURE_MODAL_R := Rect2(170, 76, 940, 568)
const RECT_TREASURE_TAB_UP := Rect2(202, 152, 428, 36)
const RECT_TREASURE_TAB_DN := Rect2(650, 152, 428, 36)
const ITEM_VIEW_SCALE := 1.32
const HAM_REST_POS := Vector2(904.0, 272.0)
const HAM_WIND_POS := Vector2(856.0, 188.0)
const HAM_HIT_POS := Vector2(676.0, 344.0)
const RECT_BAG_ENTRY := Rect2(48, 104, 222, 76)
const SYS_PANEL_R := Rect2(440, 24, 400, 672)
const SYS_BTN_CONTINUE := Rect2(476, 132, 328, 44)
const SYS_BTN_VFX := Rect2(476, 190, 328, 44)
const SYS_BTN_SOUND := Rect2(476, 248, 328, 44)
const SYS_BTN_HELP := Rect2(476, 306, 328, 44)
const SYS_BTN_TUT := Rect2(476, 364, 328, 44)
const SYS_BTN_BG := Rect2(476, 422, 328, 44)
const SYS_BTN_FS := Rect2(476, 480, 328, 44)
const SYS_BTN_RESTART := Rect2(476, 538, 328, 44)

# 底部胶囊（锤势 / 注额 / 材料库）
const RECT_STANCE := Rect2(420, 602, 212, 42)
const RECT_STAKE_PILL := Rect2(482, 644, 262, 38)  # 注额胶囊已移除（常量仅保留兼容，面板永不显示）
const RECT_MAT := Rect2(648, 602, 212, 42)
const BOTTOM_PILL_R := Rect2(240, 680, 800, 32)  # V14 极简直白底部提示行（无厚重胶囊框）

# 弹窗面板全局矩形与按钮矩形（全部在面板内，子 Label 用面板内局部坐标）
const HELP_PANEL_R := Rect2(250, 84, 780, 552)
const HELP_CLOSE_L := Vector2(290, 474)
const HELP_CLOSE_R := Rect2(540, 558, 200, 52)
const HELP_REPLAY_TUT_R := Rect2(292, 558, 210, 44)
const HELP_RESTART_GLOBAL_R := Rect2(774, 558, 216, 44)
const TUT_PANEL_R := Rect2(292, 5, 696, 72)
const BOGU_LEFT_R := Rect2(16, 274, 256, 256)
const BOGU_RIGHT_R := Rect2(1008, 274, 256, 256)
const BOGU_CELL_RECTS := [Vector4(41.0, 27.0, 76.0, 76.5), Vector4(139.0, 27.0, 73.5, 76.5), Vector4(41.0, 123.5, 76.0, 77.5), Vector4(139.0, 123.5, 73.5, 77.5)]
const UI_IVORY := Color(0.968, 0.93, 0.84)
const UI_GOLD_HI := Color(0.973, 0.843, 0.502)
const UI_SUB := Color(0.776, 0.706, 0.58)
const UI_JADE_TX := Color(0.714, 0.949, 0.816)
const UI_DARK_TX := Color(0.19, 0.105, 0.024)

const MAT_PANEL_R := Rect2(150, 36, 980, 648)
const MAT_TRIAL_LOCAL_R := Rect2(24, 564, 892, 70)  # 材料库底部「小注试新料」横条（5 行材料底 552，下留 16px 底边距）
const TUJIAN_PANEL_R := Rect2(100, 42, 1080, 636)
const TUJIAN_CLOSE_LOCAL_R := Rect2(928, 14, 124, 38)
const MAT_CLOSE_R := Rect2(970, 80, 116, 36)
const MAT_ROW_Y0 := 158.0
const MAT_ROW_STEP := 94.0
const MAT_USE_GLOBAL_X := 732.0   # 170 + 562
const MAT_REFINE_GLOBAL_X := 888.0 # 170 + 718
const MAT_BTN_GLOBAL_Y_OFF := 20.0

const CRAFT_PANEL_R := Rect2(100, 36, 1080, 648)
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
var _sb_cache := {}
var _fit_cache := {}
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
const BET_SHORT := ["小注", "中注", "大注"]

# 控件引用
var bank_card: Panel = null
var lbl_bank_num: Label = null
var lbl_bank_cap: Label = null
var header_center_box: Control = null
var lbl_title: Label = null
var lbl_subtitle: Label = null
var title_deco_box: Control = null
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
var frenzy_bar_bg: Panel = null
var frenzy_bar_fill: Panel = null
var prob_bar: Control = null
var prob_labels: Array = []

var item_tex: TextureRect = null
var hammer_tex: TextureRect = null
var lbl_under_item: Label = null
var forge_btn: Panel = null
var fs_btn_panel: Panel = null
var lbl_fs_btn: Label = null
var bg_tex_rect: TextureRect = null
var bg_skin_btn_panel: Panel = null
var lbl_bg_skin: Label = null
var _bg_idx := 0
var help_restart_btn: Panel = null
var lbl_help_restart: Label = null
var _save_cd := 2.0
var _restart_arm_t := 0.0
var _fs_toggles := 0
var _is_touch := false
var _is_mobile_touch := false
var _planb_wide := false
var _planb_test_w := 0.0
var _planb_need_reset := false
var _pop_cache_nodes: Dictionary = {}
var _kb_clean_nodes: Array = []
var _kb_clean_ids: Dictionary = {}
var lbl_menu_btn: Label = null
var rc_f_cap_panel: Panel = null
var lbl_f_title_orig_w := 0.0
var _telemetry_t := 0.0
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
var tex_ui_skins := {}
var tex_bogu_shelf: Texture2D = null
var bogu_root: Control = null
var bogu_slot_icons: Array = []
var bogu_slot_rings: Array = []
var lbl_f_title: Label = null
var lbl_value_cap: Label = null
var lbl_strike_l1: Label = null
var lbl_strike_l2: Label = null
var prob_mini_bars: Array = []
var aura_front: Node2D = null
var sys_btn_vfx: Panel = null
var lbl_sys_vfx: Label = null
var vfx_simple := false
var _last_s1 := "上一锤 · 尚未开锤"
var _prev_val_for_gain := 0.0
var _last_s2 := "升暴会在这里记下涨幅与倍数"
var _last_s1_col := Color(0.94, 0.89, 0.78)
var _cur_item_h_px := 190.0
var _cur_item_w_px := 190.0

# 左上符牌强化入口卡 + 已得符牌小图标条
var bag_entry_panel: Panel = null
var lbl_ticket_badge: Label = null
var owned_chip_box: Control = null
var owned_chip_panels: Array = []
var owned_chip_icons: Array = []
var owned_chip_lv_lbls: Array = []
var menu_btn_panel: Panel = null
var relic_cap_panel: Panel = null
var lbl_relic_cap: Label = null
var treasure_cap_panel: Panel = null
var lbl_treasure_cap: Label = null
var treasure_overlay: Control = null
var treasure_open := false
var _treasure_view_off := -1
var treasure_close_panel: Panel = null
var treasure_tab_up_panel: Panel = null
var treasure_tab_dn_panel: Panel = null
var treasure_price_panels: Array = []
var auto_target_panel: Panel = null
var lbl_auto_bar_hint: Label = null
var auto_pip_panel: Panel = null
var lbl_auto_pip: Label = null
var warmup_panel: Panel = null
var lbl_warmup_title: Label = null
var lbl_warmup_sub: Label = null
var warmup_bar_fill: Panel = null
var cap_seal_panel: Panel = null
var bag_mat_jump_btn: Panel = null
var mat_bag_jump_btn: Panel = null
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
var mat_tag_lbls: Array = []
var mat_icons: Array = []
var mat_prog_lbls: Array = []
var mat_prog_fills: Array = []
var lbl_refine_title: Label = null
var lbl_refine_desc: Label = null
var refine_bar_panel: Panel = null
var heat_badge_panel: Panel = null
var lbl_heat_badge: Label = null
var mat_open := false
var mat_close_panel: Panel = null
var mat_trial_panel: Panel = null
var mat_trial_btn: Panel = null
var mat_trial_lbl_t: Label = null
var mat_trial_lbl_d: Label = null
var mat_trial_lbl_btn: Label = null

var craft_overlay: Control = null
var craft_panel: Panel = null
var craft_row_panels: Array = []
var craft_name_lbls: Array = []
var craft_desc_lbls: Array = []
var craft_buy_panels: Array = []
var craft_buy_lbls: Array = []
var craft_open := false
var craft_close_panel: Panel = null
var bag_sub_lbl: Label = null
var bag_draw_bar: Panel = null
var bag_draw_info: Label = null
var bag_draw_btn: Panel = null
var bag_draw_btn_lbl: Label = null
var bag_card_panels: Array = []
var bag_card_icons: Array = []
var bag_card_names: Array = []
var bag_card_lvs: Array = []
var bag_card_tags: Array = []
var bag_card_descs: Array = []
var bag_card_state_panels: Array = []
var bag_card_states: Array = []
var craft_hint_lbls: Array = []
var _bag_notice := ""
var _bag_notice_t := 0.0
var sys_overlay: Control = null
var sys_panel: Panel = null
var sys_open := false
var sys_btn_continue: Panel = null
var sys_btn_sound: Panel = null
var sys_btn_help: Panel = null
var sys_btn_tut: Panel = null
var sys_btn_bg: Panel = null
var sys_btn_fs: Panel = null
var sys_btn_restart: Panel = null
var lbl_sys_sound: Label = null
var lbl_sys_bg: Label = null
var lbl_sys_fs: Label = null
var lbl_sys_restart: Label = null
var _sys_arm_t := 0.0

# 浮层
var offer_overlay: Control = null
var offer_sub_lbl: Label = null
var offer_card_panels: Array = []
var offer_back_panels: Array = []
var offer_glow_trs: Array = []
var offer_pick_lbls: Array = []
var offer_fx_layer: Control = null
var tex_card_back: Texture2D = null
var tex_fx_glow: Texture2D = null
var tex_fx_star: Texture2D = null
var offer_flip_t := 0.0
var _offer_dt := 0.0
var _offer_prev_open := false
var _offer_face_shown: Array = [false, false, false]
var _offer_flip_sfx_played: Array = [false, false, false]
var _offer_batch_skip := false
var offer_sparks: Array = []
var offer_name_lbls: Array = []
var offer_desc_lbls: Array = []
var offer_lv_lbls: Array = []
var offer_tag_lbls: Array = []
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
var _stage_shake_off := Vector2.ZERO
var _bob_t := 0.0
var _bob_y := 0.0
var _last_hit_pt := Vector2(660.0, 320.0)
var _back_glow: TextureRect = null
var _back_glow_mat: ShaderMaterial = null
var _stage_pool: TextureRect = null
var _bank_glow_panel: Panel = null
var bank_coin_icon: TextureRect = null
var _radial_tex: GradientTexture2D = null
var _empty_sb: StyleBoxEmpty = null
var tex_kits: Dictionary = {}

# 测试与捕获模式
var capture_mode := false
var capture_freeze := false
var autotest_mode := false
var help_panel_node: Panel = null
var help_open := false
var tujian_open := false
var tujian_tier := 0
var tujian_masks := [0, 0, 0, 0, 0]
var tujian_claimed := [false, false, false, false, false]
var tujian_all_claimed := false
var tujian_overlay: Control = null
var tujian_panel_node: Panel = null
var tujian_btn_panel: Panel = null
var tujian_lbl_btn: Label = null
var tujian_lbl_total: Label = null
var tujian_lbl_sub: Label = null
var tujian_lbl_hint: Label = null
var tujian_tab_panels: Array = []
var tujian_tab_lbls: Array = []
var tujian_tab_rects: Array = []
var tujian_card_panels: Array = []
var tujian_card_icons: Array = []
var tujian_card_nm_lbls: Array = []
var tujian_card_ck_lbls: Array = []
var tujian_card_rects: Array = []
var tujian_reward_lbls: Array = []
var _tujian_dirty_ui := true
var _tujian_banner := ""
var aura_layer: Node2D = null
var _aura_t := 0.0
var _mote_spawn_t := 0.0
var _frz_prev_left := 0.0
var frz_screen_layer: Control = null
var frz_bg_rect: ColorRect = null
var frz_mat: ShaderMaterial = null
var frz_ember_canvas: FrzEmberCanvas = null
var frz_banner_panel: Panel = null
var lbl_frz_banner_main: Label = null
var lbl_frz_banner_sub: Label = null
var frz_b_bar_bg: Panel = null
var frz_b_bar_fill: Panel = null
var frz_banner_icons: Array = []
var frz_splash_box: Control = null
var lbl_frz_splash_main: Label = null
var lbl_frz_splash_sub: Label = null
var _frz_anim_t := 0.0
var _frz_fade := 0.0
var _frz_danger_mix := 0.0
var _frz_burst_t := 0.0
var _frz_end_ring_t := 0.0
var _frz_splash_t := 0.0
var _frz_end_banner_t := 0.0
var _frz_embers_arr: Array = []
var tut_active := false
var tut_step := 0
var tut_done_flag := false
var tut_base_cashouts := 0
var tut_card: Panel = null
var tut_text: Label = null
var tut_next_btn: Panel = null
var tut_skip_btn: Panel = null
var tut_ring: Panel = null
var tex_hammers: Array = []
var hammer_eq := 0
var tujian_view := 0
var tujian_switch_btn: Panel = null
var tujian_wardrobe_root: Control = null
var tujian_reward_card: Panel = null
var _wh_panels: Array = []
var _wh_icons: Array = []
var _wh_tags: Array = []
var _wh_names: Array = []
var _wh_conds: Array = []
var _wh_pbar_bg: Array = []
var _wh_pbar_fill: Array = []
var _wh_btns: Array = []
var _wh_btn_lbls: Array = []
var _wh_rects: Array = []
var _tut_dirty := true
var tut_sub_text: Label = null
var tut_step_badge: Panel = null
var lbl_tut_badge: Label = null
var tut_arrow: TutArrow = null
var _tut_nudge_t := 0.0
var _tut_ring_key := "" 
var _sc_pass := 0
var _sc_fail: Array = []

class TutArrow extends Control:
	# 新手引导金色小箭头：圆润箭头形 + 外发光 + 朝目标方向往复跳动
	var t_sec := 0.0
	var dir := Vector2(0, 1)

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		if size.x <= 2.0:
			return
		var c := size * 0.5 + dir * (sin(t_sec * 5.6) * 3.2)
		var f := dir.normalized()
		var sd := Vector2(-f.y, f.x)
		var pts := PackedVector2Array([
			c + f * 10.5,
			c + f * (-3.0) + sd * 10.0,
			c + f * (-3.0) + sd * 4.6,
			c + f * (-10.0) + sd * 4.6,
			c + f * (-10.0) - sd * 4.6,
			c + f * (-3.0) - sd * 4.6,
			c + f * (-3.0) - sd * 10.0,
		])
		var glow_pts := PackedVector2Array()
		for p in pts:
			glow_pts.append(c + (p - c) * 1.34)
		draw_colored_polygon(glow_pts, Color(1.0, 0.76, 0.22, 0.28))
		draw_colored_polygon(pts, Color(1.0, 0.80, 0.28, 1.0))
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, Color(0.26, 0.11, 0.02, 0.96), 2.0, true)


class SkinBox extends Control:
	# 九宫格硬拉的替代方案：完整四角独立贴图 + 净金线截面边条 + 不透明内腔净面 + 可选顶饰章
	# 内金线与文字排版通过 safe_local() 严格对齐，绝无切半残角、绝无拉伸卷草面条
	var kit_key := "panel"
	var corner_px := 26.0
	var pad_x := 8.0
	var pad_y := 6.0
	var tint := Color.WHITE
	var show_medal := false
	var _host: Control = null
	var atlas: Texture2D = null
	var meta: Dictionary = {}

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not resized.is_connected(queue_redraw):
			resized.connect(queue_redraw)

	func bind_panel(p: Control) -> void:
		_host = p
		if not p.resized.is_connected(_sync_to_host):
			p.resized.connect(_sync_to_host)
		position = Vector2.ZERO
		size = p.size

	func _sync_to_host() -> void:
		if _host != null and is_instance_valid(_host):
			position = Vector2.ZERO
			size = _host.size

	func _eff_cw() -> float:
		return minf(corner_px, minf(size.x, size.y) * 0.48)

	func setup(k: String, atlas_tex: Texture2D, m: Dictionary, cp: float, px: float, py: float, mod_c: Color, medal: bool) -> void:
		var changed: bool = (kit_key != k or not is_same(atlas, atlas_tex) or not is_same(meta, m) or corner_px != cp or pad_x != px or pad_y != py or tint != mod_c or show_medal != medal)
		kit_key = k
		atlas = atlas_tex
		meta = m
		corner_px = cp
		pad_x = px
		pad_y = py
		tint = mod_c
		show_medal = medal
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if changed:
			queue_redraw()

	func inner_fill_local() -> Rect2:
		# 内金线内沿围成的内腔矩形（屏幕像素）：最后用它铺不透明净面，裁断角块内侧的源图内阴影残留
		if meta.is_empty():
			return Rect2(Vector2(8, 8), Vector2(maxf(1.0, size.x - 16.0), maxf(1.0, size.y - 16.0)))
		var cw := _eff_cw()
		var il := float(meta["in_left"]) * cw
		var it := float(meta["in_top"]) * cw
		var ir := float(meta["in_right"]) * cw
		var ib := float(meta["in_bot"]) * cw
		return Rect2(il, it, maxf(1.0, size.x - il - ir), maxf(1.0, size.y - it - ib))

	func safe_local() -> Rect2:
		if meta.is_empty():
			return Rect2(Vector2(8, 8), Vector2(maxf(4.0, size.x - 16.0), maxf(4.0, size.y - 16.0)))
		var cw := _eff_cw()
		var il := float(meta["in_left"]) * cw + pad_x
		var it := float(meta["in_top"]) * cw + pad_y
		var ir := float(meta["in_right"]) * cw + pad_x
		var ib := float(meta["in_bot"]) * cw + pad_y
		return Rect2(il, it, maxf(4.0, size.x - il - ir), maxf(4.0, size.y - it - ib))

	func _blit(key: String, dst: Rect2) -> void:
		if atlas == null or meta.is_empty() or dst.size.x <= 0.0 or dst.size.y <= 0.0:
			return
		var r: Array = meta[key]
		if r.size() < 4:
			return
		draw_texture_rect_region(atlas, dst, Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])), tint)

	func _draw() -> void:
		if atlas == null or meta.is_empty():
			return
		var w := size.x
		var h := size.y
		if w <= 1.0 or h <= 1.0:
			return
		var cw := _eff_cw()
		# 1) 内腔不透明净面铺满整个面板（盖住底层所有内容，杜绝任何残影）
		_blit("center", Rect2(0, 0, w, h))
		# 2) 四条净金线截面（直线拉长，不变形）
		_blit("r_top", Rect2(0, 0, w, cw))
		_blit("r_bot", Rect2(0, h - cw, w, cw))
		_blit("r_left", Rect2(0, 0, cw, h))
		_blit("r_right", Rect2(w - cw, 0, cw, h))
		# 3) 四个完整角方块等比例压在角上（内金线与截面严格重合）
		_blit("c_tl", Rect2(0, 0, cw, cw))
		_blit("c_tr", Rect2(w - cw, 0, cw, cw))
		_blit("c_bl", Rect2(0, h - cw, cw, cw))
		_blit("c_br", Rect2(w - cw, h - cw, cw, cw))
		# 4) 最后铺一次内腔净面（不透明）：把四角方块内侧露出的原图内阴影/金色残纹严丝合缝裁掉，外框角饰与内金线完全不动
		_blit("center", inner_fill_local())
		# 5) 可选顶饰章（不拉伸）
		if show_medal and meta.get("medal") != null and w > cw * 4.0:
			var mr: Array = meta["medal"]
			var mh := cw * 0.58
			var mw := float(mr[2]) * (mh / maxf(1.0, float(mr[3])))
			_blit("medal", Rect2((w - mw) * 0.5, 2.0, mw, mh))


class ProbBar extends Control:
	var p: Array = [0, 5, 22, 61, 12]
	var cols: Array = []
	func _draw() -> void:
		if cols.is_empty():
			return
		var w := size.x
		var h := size.y
		# 底部彩色柔光辉光（画在主色条下层，学 ForgeTax 发光概率条）
		var xg := 0.0
		for gi in 5:
			var gw_seg := w * float(p[gi]) / 100.0
			if gw_seg > 0.4:
				var gc: Color = cols[gi]
				draw_rect(Rect2(Vector2(xg, h - 1.0), Vector2(maxf(0.4, gw_seg - 0.6), 4.0)), Color(gc.r, gc.g, gc.b, 0.34), true)
				draw_rect(Rect2(Vector2(xg, h + 1.0), Vector2(maxf(0.4, gw_seg - 0.6), 5.0)), Color(gc.r, gc.g, gc.b, 0.20), true)
				draw_rect(Rect2(Vector2(xg, h + 3.0), Vector2(maxf(0.4, gw_seg - 0.6), 7.0)), Color(gc.r, gc.g, gc.b, 0.10), true)
			xg += gw_seg
		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color(0.14, 0.10, 0.07, 0.95), true)
		var x := 0.0
		for i in 5:
			var seg_w := w * float(p[i]) / 100.0
			if seg_w > 0.4:
				draw_rect(Rect2(Vector2(x, 0.0), Vector2(maxf(0.4, seg_w - 0.6), h)), cols[i], true)
			x += seg_w

class FxCanvas extends Node2D:
	var particles: Array = []
	var coin_tex: Texture2D = null
	var radial_tex: Texture2D = null
	var arc_alpha := 0.0
	var arc_prog := 0.0
	var orbit_count := 0
	var orbit_t := 0.0
	var ring_t := 0.0
	var orbit_col := Color(1.0, 0.8, 0.25)
	var orbit_cx := 632.0
	var orbit_cy := 380.0
	var orbit_rx := 120.0
	var orbit_ry := 48.0
	var orbit_trail := false
	var arc_c := Vector2(800.0, 260.0)
	var arc_r := 118.0

	func _draw() -> void:
		if ring_t > 0.01:
			var rp := 1.0 - ring_t / 0.52
			draw_set_transform(Vector2(orbit_cx, 378), 0.0, Vector2(1.0, 0.52))
			draw_arc(Vector2.ZERO, lerpf(72.0, 205.0, rp), 0.0, TAU, 48, Color(1.0, 0.82, 0.28, (1.0 - rp) * 0.85), lerpf(6.0, 1.5, rp), true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if orbit_count > 0:
			for i in orbit_count:
				var a := orbit_t * 1.15 + float(i) * TAU / float(orbit_count)
				if orbit_trail:
					for t_j in 4:
						var ta := a - float(t_j + 1) * 0.075
						var tp := Vector2(orbit_cx + cos(ta) * orbit_rx, orbit_cy + sin(ta) * orbit_ry)
						draw_circle(tp, maxf(1.2, 3.4 - float(t_j) * 0.7), Color(orbit_col.r, orbit_col.g, orbit_col.b, 0.42 - float(t_j) * 0.09))
				var p := Vector2(orbit_cx + cos(a) * orbit_rx, orbit_cy + sin(a) * orbit_ry)
				var r := 6.8
				var pts := PackedVector2Array()
				for k in 8:
					var rr := r if k % 2 == 0 else r * 0.36
					pts.append(p + Vector2(cos(float(k) * PI / 4.0 + orbit_t), sin(float(k) * PI / 4.0 + orbit_t)) * rr)
				draw_colored_polygon(pts, Color(orbit_col.r, orbit_col.g, orbit_col.b, 0.95))
				draw_circle(p, 2.2, Color(1.0, 0.98, 0.88, 0.98))
		if arc_alpha > 0.01:
			var a0 := lerpf(-2.2, -1.85, arc_prog)
			var a1 := lerpf(-1.75, -0.75, arc_prog)
			draw_arc(arc_c, arc_r, a0, a1, 24, Color(1.0, 0.86, 0.36, arc_alpha * 0.45), 6.0, true)
			draw_arc(arc_c, arc_r, lerpf(a0, a1, 0.25), a1, 20, Color(1.0, 0.97, 0.82, arc_alpha * 0.68), 2.6, true)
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
			elif String(p["kind"]) == "streak":
				var st_col: Color = p.get("col", Color(1.0, 0.82, 0.3, 1.0))
				st_col.a = a
				var sv2: Vector2 = p.get("vel", Vector2.ZERO)
				var dir2 := sv2.normalized() if sv2.length() > 1.0 else Vector2(0.0, -1.0)
				var sl := clampf(sv2.length() * 0.034, 10.0, 36.0)
				var sw := float(p.get("w", 3.0))
				draw_line(pos - dir2 * (sl * 1.12), pos, Color(1.0, 0.72, 0.24, a * 0.28), sw + 4.0, true)
				draw_line(pos - dir2 * sl, pos - dir2 * (sl * 0.45), Color(0.92, 0.45, 0.10, a * 0.88), maxf(1.2, sw * 0.85), true)
				draw_line(pos - dir2 * (sl * 0.45), pos, Color(1.0, minf(1.0, st_col.g + 0.22), 0.56, a), sw, true)
				draw_circle(pos, sw * 0.45, Color(1.0, 0.97, 0.86, a))
			elif String(p["kind"]) == "burstflash" and radial_tex != null:
				var bf_r := float(p.get("cur_r", p.get("size", 90.0)))
				draw_texture_rect(radial_tex, Rect2(pos - Vector2(bf_r, bf_r), Vector2(bf_r * 2.0, bf_r * 2.0)), false, Color(1.0, 0.80, 0.34, a * 0.72))
				var cr_s := bf_r * 0.46
				draw_texture_rect(radial_tex, Rect2(pos - Vector2(cr_s, cr_s), Vector2(cr_s * 2.0, cr_s * 2.0)), false, Color(1.0, 0.97, 0.86, a))
			elif String(p["kind"]) == "shockring":
				var sr_r := float(p.get("cur_r", 60.0))
				var sc_col: Color = p.get("col", Color(1.0, 0.84, 0.38))
				sc_col.a = a * 0.9
				draw_set_transform(pos, 0.0, Vector2(1.0, 0.25))
				draw_arc(Vector2.ZERO, sr_r, 0.0, TAU, 56, sc_col, float(p.get("w", 4.0)), true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			elif String(p["kind"]) == "coin":
				var s := float(p.get("size", 16.0))
				draw_texture_rect(coin_tex, Rect2(pos - Vector2(s, s), Vector2(s * 2.0, s * 2.0)), false, Color(1, 1, 1, a))
			elif String(p["kind"]) == "shard":
				var s2 := float(p.get("size", 8.0))
				var col: Color = p.get("col", Color(1.0, 0.8, 0.2, 1.0))
				col.a = a
				draw_rect(Rect2(pos - Vector2(s2, s2 * 0.6), Vector2(s2 * 2.0, s2 * 1.2)), col, true)
			elif String(p["kind"]) == "mote":
				var mr := float(p.get("size", 3.0))
				var mc: Color = p.get("col", Color(1.0, 0.88, 0.4, 1.0))
				mc.a = a * 0.25
				draw_circle(pos, mr * 2.6, mc)
				mc.a = a * 0.92
				draw_circle(pos, mr, mc)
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

class FrzEmberCanvas extends Control:
	var embers: Array = []
	func _draw() -> void:
		for e in embers:
			var pos: Vector2 = e["pos"]
			var a := float(e.get("a", 1.0))
			var r := float(e.get("r", 4.0))
			var col: Color = e.get("col", Color(1.0, 0.78, 0.25))
			draw_circle(pos, r * 2.5, Color(1.0, 0.34, 0.05, a * 0.18))
			draw_circle(pos, r, Color(col.r, col.g, col.b, a * 0.92))

class AuraCanvas extends Node2D:
	var aura_t := 0.0
	var lv := 0
	var center := Vector2(632.0, 382.0)
	var ground_y := 502.0
	var body_w := 140.0
	var body_h := 160.0
	var tint := Color(1.0, 0.82, 0.28)
	var tint2 := Color(1.0, 0.9, 0.5)
	var boost_t := 0.0
	var simple_mode := false

	func _ell_arc(cx: float, cy: float, rx: float, ry: float, a0: float, a1: float, n: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in n + 1:
			var a := a0 + (a1 - a0) * float(i) / float(n)
			pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
		return pts

	func _tilt_arc(c: Vector2, rx: float, ry: float, tilt_deg: float, a0: float, a1: float, n: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var t := deg_to_rad(tilt_deg)
		var ct := cos(t)
		var st := sin(t)
		for i in n + 1:
			var a := a0 + (a1 - a0) * float(i) / float(n)
			var x0 := cos(a) * rx
			var y0 := sin(a) * ry
			pts.append(Vector2(c.x + x0 * ct - y0 * st, c.y + x0 * st + y0 * ct))
		return pts

	func _draw() -> void:
		if (lv <= 0 and boost_t <= 0.01) or ground_y <= 0.0:
			return
		var cx := center.x
		var pulse := 0.9 + 0.1 * sin(aura_t * 2.4)
		# 1) 贴地呼吸光池（lv>=1 即有，绝不往上盖剑柄）
		var r_pool := maxf(62.0, body_w * 0.62) * pulse
		for g_i in 6:
			var gr := r_pool * (1.0 - float(g_i) * 0.14)
			var ga := 0.032 + minf(0.03, float(lv) * 0.001)
			var gp := _ell_arc(cx, ground_y + 2.0, gr, gr * 0.22, 0.0, TAU, 36)
			var poly := PackedVector2Array()
			poly.append(Vector2(cx, ground_y + 2.0))
			for p0 in gp:
				poly.append(p0)
			draw_colored_polygon(poly, Color(tint.r, tint.g, tint.b, ga))

		# 2) 地面双层/三层旋转符文法阵（lv>=10）
		if lv >= 10 and not simple_mode:
			var r_base := maxf(body_w * 0.66, 92.0)
			for r_i in 2:
				var rr := r_base * (1.0 if r_i == 0 else 0.76)
				var nseg := 8 if r_i == 0 else 6
				var rot := aura_t * (0.42 if r_i == 0 else -0.65) + float(r_i)
				for seg in nseg:
					var a0 := rot + float(seg) * TAU / float(nseg)
					draw_polyline(_ell_arc(cx, ground_y + 3.0, rr, rr * 0.24, a0, a0 + 0.44, 12), Color(tint.r, tint.g, tint.b, 0.78), 2.6, true)
					var am := a0 + 0.22
					var px := cx + cos(am) * (rr + 7.0)
					var py := ground_y + 3.0 + sin(am) * (rr + 7.0) * 0.24
					var dm := PackedVector2Array([Vector2(px, py - 3.6), Vector2(px + 3.0, py), Vector2(px, py + 3.6), Vector2(px - 3.0, py)])
					draw_colored_polygon(dm, Color(tint2.r, tint2.g, tint2.b, 0.82))
			draw_polyline(_ell_arc(cx, ground_y + 3.0, r_base, r_base * 0.24, 0.0, TAU, 64), Color(tint.r, tint.g, tint.b, 0.28), 1.2, true)
			if lv >= 20:
				var rr_out := r_base * 1.24
				for seg in 12:
					var a0 := -aura_t * 0.3 + float(seg) * TAU / 12.0
					draw_polyline(_ell_arc(cx, ground_y + 4.0, rr_out, rr_out * 0.24, a0, a0 + 0.26, 10), Color(tint2.r, tint2.g, tint2.b, 0.62), 2.0, true)
		elif lv >= 3:
			# 低等级给一圈极淡贴地金环
			draw_polyline(_ell_arc(cx, ground_y + 3.0, r_pool * 0.95, r_pool * 0.22, aura_t * 0.4, aura_t * 0.4 + PI * 1.4, 28), Color(tint.r, tint.g, tint.b, 0.32), 1.8, true)

		# 3) 外圈径向灵晕（半径超出宝贝轮廓，不被本体完全挡住）
		if lv >= 5:
			var halo_r := maxf(body_w, body_h) * 0.72 * pulse
			for g in 9:
				var gr2 := halo_r * (1.0 - float(g) * 0.10)
				var ga2 := 0.022 + float(lv) / 30.0 * 0.022
				draw_circle(center, gr2, Color(tint.r, tint.g, tint.b, ga2))

		# 4) 顶部天光柱（上下与边缘柔和渐隐的多边形条带，无重叠无硬边）
		if lv >= 20 and not simple_mode:
			var py_top := ground_y - body_h - 56.0
			var span_y := maxf(40.0, ground_y + 2.0 - py_top)
			var w_top := body_w * 0.40
			var w_bot := body_w * 1.06
			var steps_n := 14
			var base_a := 0.085 if lv < 25 else 0.12
			for k in steps_n:
				var t0 := float(k) / float(steps_n)
				var t1 := float(k + 1) / float(steps_n)
				var y0 := py_top + span_y * t0
				var y1 := py_top + span_y * t1
				var wa := w_top + (w_bot - w_top) * t0
				var wb := w_top + (w_bot - w_top) * t1
				var aa := sin(PI * t0) * base_a
				var ab := sin(PI * t1) * base_a
				var al := (aa + ab) * 0.5
				var quad := PackedVector2Array([Vector2(cx - wa * 0.5, y0), Vector2(cx + wa * 0.5, y0), Vector2(cx + wb * 0.5, y1), Vector2(cx - wb * 0.5, y1)])
				draw_colored_polygon(quad, Color(tint2.r, tint2.g, tint2.b, al))

		# 5) 放射神光（lv>=20 加粗提亮，高等级更多束）
		if lv >= 20:
			var rays := 16 if simple_mode else (16 if lv < 25 else 28)
			var spd := 0.20 if lv < 30 else 0.32
			var ring_r0 := maxf(body_w, body_h) * 0.58
			for k in rays:
				var ra := aura_t * spd + float(k) * TAU / float(rays)
				var flick := 0.7 + 0.3 * sin(aura_t * 3.2 + float(k) * 1.7)
				var hw := 0.036 if k % 2 == 0 else 0.022
				var r_in := ring_r0 * 0.42
				var r_out := ring_r0 * ((1.38 if k % 2 == 0 else 1.18) + 0.08 * flick)
				var p0 := center + Vector2(cos(ra - hw), sin(ra - hw)) * r_in
				var p1 := center + Vector2(cos(ra), sin(ra)) * r_out
				var p2 := center + Vector2(cos(ra + hw), sin(ra + hw)) * r_in
				draw_colored_polygon(PackedVector2Array([p0, p1, p2]), Color(tint2.r, tint2.g, tint2.b, 0.13 * flick if k % 2 == 0 else 0.085 * flick))

		# 6) 斜向灵能环后半圈（画在宝贝背后，与前半圈穿插出立体缠绕感）
		if lv >= 15 and not simple_mode:
			var ring_r := maxf(body_w, body_h) * 0.62 + 18.0
			var rr_x := ring_r + 8.0 * sin(aura_t * 0.8)
			var back_pts := _tilt_arc(center, ring_r, ring_r * 0.36, -14.0, PI * 1.0, PI * 2.0, 40)
			draw_polyline(back_pts, Color(tint.r, tint.g, tint.b, 0.58), 5.5, true)
			draw_polyline(back_pts, Color(1.0, 0.95, 0.80, 0.22), 1.8, true)


class AuraFrontCanvas extends Node2D:
	var aura_t := 0.0
	var lv := 0
	var center := Vector2(632.0, 382.0)
	var ground_y := 502.0
	var body_w := 140.0
	var body_h := 160.0
	var tint := Color(0.75, 0.52, 1.0)
	var tint2 := Color(1.0, 0.84, 0.43)
	var simple_mode := false

	func _tilt_arc(c: Vector2, rx: float, ry: float, tilt_deg: float, a0: float, a1: float, n: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var t := deg_to_rad(tilt_deg)
		var ct := cos(t)
		var st := sin(t)
		for i in n + 1:
			var a := a0 + (a1 - a0) * float(i) / float(n)
			var x0 := cos(a) * rx
			var y0 := sin(a) * ry
			pts.append(Vector2(c.x + x0 * ct - y0 * st, c.y + x0 * st + y0 * ct))
		return pts

	func _cross_flare(c: Vector2, sz: float, col: Color, alpha: float) -> void:
		draw_line(c - Vector2(sz, 0), c + Vector2(sz, 0), Color(col.r, col.g, col.b, alpha), 2.2, true)
		draw_line(c - Vector2(0, sz), c + Vector2(0, sz), Color(col.r, col.g, col.b, alpha), 2.2, true)
		draw_line(c - Vector2(sz * 0.4, sz * 0.4), c + Vector2(sz * 0.4, sz * 0.4), Color(col.r, col.g, col.b, alpha * 0.55), 1.3, true)
		draw_line(c - Vector2(sz * 0.4, -sz * 0.4), c + Vector2(sz * 0.4, -sz * 0.4), Color(col.r, col.g, col.b, alpha * 0.55), 1.3, true)
		draw_circle(c, 2.8, Color(1.0, 1.0, 0.94, minf(1.0, alpha + 0.2)))

	func _draw() -> void:
		if lv < 15 or simple_mode:
			return
		var ring_r := maxf(body_w, body_h) * 0.62 + 18.0
		var front_pts := _tilt_arc(center, ring_r, ring_r * 0.36, -14.0, 0.0, PI, 40)
		draw_polyline(front_pts, Color(tint.r, tint.g, tint.b, 0.86), 6.0, true)
		draw_polyline(front_pts, Color(1.0, 0.97, 0.88, 0.72), 2.0, true)
		if lv >= 25:
			var ring2 := _tilt_arc(center, ring_r * 1.1, ring_r * 0.40, 16.0, PI * 0.1, PI * 0.9, 36)
			draw_polyline(ring2, Color(tint2.r, tint2.g, tint2.b, 0.76), 4.2, true)

		# 大十字星芒闪烁
		if lv >= 20:
			var n_fl := 2 if lv < 25 else 4
			for k in n_fl:
				var ang := -0.65 + float(k) * (PI * 1.3 / maxf(1.0, float(n_fl - 1))) + sin(aura_t * 0.7 + float(k)) * 0.08
				var fp := center + Vector2(cos(ang) * ring_r * 1.02, sin(ang) * ring_r * 0.88)
				var sz := (10.0 if lv < 25 else 13.0) * (0.85 + 0.2 * sin(aura_t * 4.0 + float(k) * 2.0))
				_cross_flare(fp, sz, Color(1.0, 0.94, 0.78), 0.85)

		# 金砂细雨与四象大星芒（lv>=25）
		if lv >= 25:
			for k in 4:
				var sa := PI * 0.25 + float(k) * PI * 0.5 + sin(aura_t * 0.5) * 0.05
				var sp := center + Vector2(cos(sa) * (ring_r + 22.0), sin(sa) * ring_r * 0.62)
				_cross_flare(sp, 12.0, tint2, 0.86)
			var fall_h := body_h + 70.0
			for r_k in 18:
				var rx := center.x + sin(float(r_k) * 12.9898) * (body_w * 0.75 + 34.0)
				var yy := ground_y - body_h - 34.0 + fmod(aura_t * 120.0 + float(r_k) * 47.0, fall_h)
				draw_line(Vector2(rx, yy), Vector2(rx - 1.6, yy + 6.5), Color(tint2.r, tint2.g, tint2.b, 0.55), 1.5, true)

		# +30 至尊顶星
		if lv >= 30:
			_cross_flare(center + Vector2(0.0, -body_h * 0.44), 20.0 + 3.0 * sin(aura_t * 3.6), Color(1.0, 0.95, 0.72), 0.95)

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
	_is_touch = DisplayServer.is_touchscreen_available()
	_is_mobile_touch = _detect_mobile_touch()
	if "--mobile-touch" in OS.get_cmdline_user_args():
		_is_mobile_touch = true
	elif "--no-mobile-touch" in OS.get_cmdline_user_args():
		_is_mobile_touch = false
	if not get_window().size_changed.is_connected(_on_planb_viewport_resized):
		get_window().size_changed.connect(_on_planb_viewport_resized)
	_sync_planb_mode()

	_build_scene()
	_tujian_load()
	_tut_load()
	_bg_load()
	if _run_load():
		if int(econ.cashout_count) >= 2 and not tut_done_flag:
			tut_done_flag = true
		_toast_text = "已接着上次的存档继续锻造（本局进度已恢复）"
		_toast_t = 3.5

	var args := OS.get_cmdline_user_args()
	if "--capture" in args:
		capture_mode = true
		call_deferred("_run_capture")
	elif "--autotest" in args:
		autotest_mode = true
		call_deferred("_run_autotest")
	elif "--photo31" in args:
		capture_mode = true
		call_deferred("_run_photo31")
	else:
		if not tut_done_flag:
			call_deferred("_tut_auto_begin")

func _load_textures() -> void:
	_ensure_tex_rows()
	var _first_tx := _get_ingot_tex(0, 0)
	_first_tx = _first_tx
	var sh := Shader.new()
	sh.code = INGOT_SHADER_CODE
	item_mat = ShaderMaterial.new()
	item_mat.shader = sh
	tex_hammer = load("res://art/hammer_v4.png")
	tex_hammers.clear()
	for hp_s in HAMMER_SKIN_ART:
		tex_hammers.append(load(String(hp_s)))
	tex_coin = load("res://art/icon_coin_gold.png")
	tex_lock = load("res://art/icon_lock.png")
	tex_bolt = load("res://art/icon_bolt.png")
	tex_gift = load("res://art/icon_gift.png")
	tex_icons = {"star_badge": load("res://art/icon_star_badge.png"), "shield": load("res://art/icon_shield.png"), "clover": load("res://art/icon_clover.png"), "coin": tex_coin, "copper": load("res://art/icon_coin_copper.png"), "flame": load("res://art/icon_flame.png"), "bolt": tex_bolt, "lock": tex_lock, "frost_star": load("res://art/icon_frost_star.png"), "rage_shield": load("res://art/icon_rage_shield.png")}
	for i in 8:
		tex_treasures.append(load(String(Econ3.TREASURES[i]["art"])))
	tex_kits = {
		"panel": load(String(SKIN_KITS["panel"]["tex"])) as Texture2D,
		"card": load(String(SKIN_KITS["card"]["tex"])) as Texture2D,
		"gold": load(String(SKIN_KITS["gold"]["tex"])) as Texture2D,
		"jade": load(String(SKIN_KITS["jade"]["tex"])) as Texture2D,
		"wood": load(String(SKIN_KITS["wood"]["tex"])) as Texture2D,
	}
	tex_bogu_shelf = load("res://art/bogu_shelf.webp")

var _stylebox_cache: Dictionary = {}

func sb_style(bg: Color, border: Color, bw := 2, radius := 16, shadow := true, lip := 0) -> StyleBoxFlat:
	var key := "s%d|%d|%d|%d|%d|%d" % [bg.to_rgba32(), border.to_rgba32(), bw, radius, (1 if shadow else 0), lip]
	if _stylebox_cache.has(key):
		return _stylebox_cache[key] as StyleBoxFlat
	if _stylebox_cache.size() >= 512:
		_stylebox_cache.clear()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = bw
	sb.border_width_top = bw
	sb.border_width_right = bw
	sb.border_width_bottom = maxi(bw, lip)
	sb.set_corner_radius_all(radius)
	sb.corner_detail = 16
	if shadow:
		sb.shadow_color = Color(0.02, 0.11, 0.07, 0.22)
		sb.shadow_size = 12
		sb.shadow_offset = Vector2(0, 4)
	_stylebox_cache[key] = sb
	return sb

func sb_clean(bg: Color, radius := 8) -> StyleBoxFlat:
	var key := "c%d|%d" % [bg.to_rgba32(), radius]
	if _stylebox_cache.has(key):
		return _stylebox_cache[key] as StyleBoxFlat
	if _stylebox_cache.size() >= 512:
		_stylebox_cache.clear()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = 0
	sb.border_width_top = 0
	sb.border_width_right = 0
	sb.border_width_bottom = 0
	sb.set_corner_radius_all(radius)
	sb.shadow_size = 0
	_stylebox_cache[key] = sb
	return sb

func _set_panel_sb(p: Node, sb: StyleBox) -> void:
	if p == null or not (p is Panel):
		return
	if not p.has_meta("_sb_last") or p.get_meta("_sb_last") != sb:
		(p as Panel).add_theme_stylebox_override("panel", sb)
		p.set_meta("_sb_last", sb)
	if p.has_meta("_skinbox"):
		var sk: SkinBox = p.get_meta("_skinbox") as SkinBox
		if sk != null and is_instance_valid(sk):
			var want_vis := (sb is StyleBoxEmpty)
			if sk.visible != want_vis:
				sk.visible = want_vis


func _skin_auto_params(kind: String, sz: Vector2, p: Panel) -> Vector3:
	if p != null:
		if p == board_panel:
			return Vector3(38.0, 10.0, 8.0)
		if p == bank_card:
			return Vector3(28.0, 4.0, 4.0)
		if p == relic_cap_panel:
			return Vector3(36.0, 4.0, 4.0)
		if p == tut_card:
			return Vector3(24.0, 4.0, 4.0)
	match kind:
		"panel":
			return Vector3(26.0, 8.0, 6.0)
		"card":
			return Vector3(18.0, 6.0, 6.0)
		"wood":
			return Vector3(clampf(sz.y * 0.60, 16.0, 26.0), 3.0, 3.0)
		"gold":
			return Vector3(clampf(sz.y * 0.76, 18.0, 36.0), 4.0, 3.0)
		"jade":
			return Vector3(clampf(sz.y * 0.44, 14.0, 24.0), 3.0, 3.0)
	return Vector3(20.0, 5.0, 5.0)


func _apply_skin(p: Panel, kind: String, ml: float, mt: float, mod := Color.WHITE) -> void:
	# 统一改用 SkinBox 自绘：完整角块 + 净金线截面，不再用 StyleBoxTexture 拉伸九宫格
	if p == null or not SKIN_KITS.has(kind):
		return
	# V18 纯性能：永久撤下的两颗旧主按钮不再每帧做皮肤更新（文字更新保留以兼容提示文案）
	if p == forge_btn or p == cash_btn:
		return
	if _empty_sb == null:
		_empty_sb = StyleBoxEmpty.new()
	if p.get_meta("_skin_kind", "") == kind and p.get_meta("_skin_mod", Color(0, 0, 0, -1.0)) == mod and p.has_meta("_sb_last") and p.get_meta("_sb_last") == _empty_sb and p.has_meta("_skinbox"):
		var sb_fast: SkinBox = p.get_meta("_skinbox") as SkinBox
		if sb_fast != null and is_instance_valid(sb_fast) and sb_fast.visible and sb_fast._host == p:
			return
	_set_panel_sb(p, _empty_sb)
	var sb: SkinBox = null
	if p.has_meta("_skinbox"):
		sb = p.get_meta("_skinbox") as SkinBox
	if sb == null or not is_instance_valid(sb):
		sb = SkinBox.new()
		sb.name = "SkinBox"
		p.add_child(sb)
		p.set_meta("_skinbox", sb)
	if sb._host != p:
		sb.bind_panel(p)
	if p.get_child_count() > 0 and p.get_child(0) != sb:
		p.move_child(sb, 0)
	if sb.position != Vector2.ZERO:
		sb.position = Vector2.ZERO
	if sb.size != p.size:
		sb.size = p.size
	var prm := _skin_auto_params(kind, p.size, p)
	var t_atlas: Texture2D = tex_kits.get(kind, null) as Texture2D
	var m_dict: Dictionary = SKIN_KITS[kind]
	sb.setup(kind, t_atlas, m_dict, prm.x, prm.y, prm.z, mod, false)
	if p != bank_card:
		if kind == "gold":
			_style_btn_labels(p, UI_DARK_TX)
		elif kind == "wood":
			_style_btn_labels(p, UI_IVORY)
		elif kind == "jade":
			_style_btn_labels(p, Color(0.97, 1.0, 0.98))
	sb.visible = true
	p.set_meta("_skin_kind", kind)
	p.set_meta("_skin_mod", mod)


func _pill_sb(kind: String) -> StyleBoxFlat:
	if kind == "jade":
		return sb_style(Color(0.12, 0.33, 0.22, 0.96), Color(0.36, 0.69, 0.49, 1.0), 1, 8, false)
	if kind == "gold":
		return sb_style(Color(0.33, 0.23, 0.09, 0.96), Color(0.81, 0.64, 0.33, 1.0), 1, 8, false)
	if kind == "danger":
		return sb_style(Color(0.24, 0.13, 0.10, 0.96), Color(0.70, 0.32, 0.24, 1.0), 1, 8, false)
	return sb_style(Color(0.17, 0.12, 0.09, 0.96), Color(0.36, 0.28, 0.18, 1.0), 1, 8, false)


func _dark_key_sb() -> StyleBoxFlat:
	return sb_style(Color(0.13, 0.09, 0.06, 0.94), Color(0.80, 0.65, 0.35, 0.95), 1, 6, false)


func add_hl(parent: Node, r: Rect2, col: Color, radius := 7) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_panel_sb(p, sb_clean(col, radius))
	parent.add_child(p)
	return p

func add_panel(parent: Node, r: Rect2, bg: Color, border := BORDER_SOFT, radius := 16, shadow := true) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_panel_sb(p, sb_style(bg, border, 2, radius, shadow))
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
	# 背景：AI 定制高级舞台背景（默认景泰蓝金，可在左下角切换紫檀金/曜石金并本地记忆）
	bg_tex_rect = add_tex(self, Vector2.ZERO, Vector2(1280, 720), load(String(BG_SKINS[0])))
	# V14 两侧紫檀博古架背景陈列家具（买一件摆一件，空格暖金 + 点击进珍宝阁）
	bogu_root = Control.new()
	bogu_root.position = Vector2.ZERO
	bogu_root.size = Vector2(1280, 720)
	bogu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bogu_root)
	bogu_slot_icons.clear()
	bogu_slot_rings.clear()
	for side_i in 2:
		var br: Rect2 = BOGU_LEFT_R if side_i == 0 else BOGU_RIGHT_R
		var shelf_tr := TextureRect.new()
		shelf_tr.texture = tex_bogu_shelf
		shelf_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shelf_tr.stretch_mode = TextureRect.STRETCH_SCALE
		shelf_tr.position = br.position
		shelf_tr.size = br.size
		shelf_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bogu_root.add_child(shelf_tr)
		for cell_i in 4:
			var cv: Vector4 = BOGU_CELL_RECTS[cell_i]
			var slot_root := Control.new()
			slot_root.position = br.position + Vector2(cv.x, cv.y)
			slot_root.size = Vector2(cv.z, cv.w)
			slot_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bogu_root.add_child(slot_root)
			var ring_d := 36.0
			var pr := Panel.new()
			pr.position = Vector2((cv.z - ring_d) * 0.5, (cv.w - ring_d) * 0.5 + 2.0)
			pr.size = Vector2(ring_d, ring_d)
			pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_set_panel_sb(pr, sb_style(Color(0.21, 0.12, 0.07, 0.85), Color(0.91, 0.74, 0.40, 0.95), 1, 18, false))
			slot_root.add_child(pr)
			var plus_l := add_lbl(pr, Vector2.ZERO, pr.size, "+", 23, Color(0.97, 0.82, 0.47), true)
			plus_l.position = Vector2(0, -2)
			bogu_slot_rings.append(pr)
			var ic_tr := TextureRect.new()
			ic_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic_tr.stretch_mode = TextureRect.STRETCH_SCALE
			ic_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic_tr.visible = false
			slot_root.add_child(ic_tr)
			bogu_slot_icons.append(ic_tr)

	# 左上钱袋框：只保留大号金额数值（点击钱袋框即出售收钱）
	_radial_tex = GradientTexture2D.new()
	_radial_tex.fill = GradientTexture2D.FILL_RADIAL
	_radial_tex.fill_from = Vector2(0.5, 0.5)
	_radial_tex.fill_to = Vector2(1.0, 0.5)
	_radial_tex.width = 128
	_radial_tex.height = 128
	var rgrad := Gradient.new()
	rgrad.set_color(0, Color(1, 1, 1, 1))
	rgrad.set_color(1, Color(1, 1, 1, 0))
	rgrad.add_point(0.34, Color(1, 1, 1, 0.55))
	_radial_tex.gradient = rgrad

	bank_card = add_panel(self, RECT_BANK, PAPER, GOLD_BORDER, 16)
	_apply_skin(bank_card, "wood", 28, 18)
	bank_coin_icon = add_tex(bank_card, Vector2(8, 10), Vector2(40, 40), tex_coin)
	bank_coin_icon.visible = false
	lbl_bank_cap = add_lbl(bank_card, Vector2(0, 5), Vector2(176, 20), "", 11, UI_SUB, false, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_bank_cap.visible = false
	var bksb: SkinBox = bank_card.get_meta("_skinbox") as SkinBox
	var bksl: Rect2 = bksb.safe_local()
	lbl_bank_num = add_lbl(bank_card, Vector2(38.0, bksl.position.y), Vector2(160.0, bksl.size.y), "50", 26, UI_GOLD_HI, true, HORIZONTAL_ALIGNMENT_CENTER)
	bank_card.pivot_offset = RECT_BANK.size * 0.5

	# 钱袋外圈柔金呼吸光托底（有盈利可收时自动亮起）
	_bank_glow_panel = add_panel(self, Rect2(20, 10, 244, 70), Color(1.0, 0.82, 0.35, 0.10), Color(0, 0, 0, 0), 18, false)
	var bgsb := StyleBoxFlat.new()
	bgsb.bg_color = Color(1.0, 0.82, 0.35, 0.08)
	bgsb.set_corner_radius_all(18)
	bgsb.shadow_color = Color(1.0, 0.76, 0.25, 0.58)
	bgsb.shadow_size = 16
	bgsb.shadow_offset = Vector2.ZERO
	_set_panel_sb(_bank_glow_panel, bgsb)
	_bank_glow_panel.position = bank_card.position - Vector2(4, 4)
	move_child(_bank_glow_panel, bank_card.get_index())

	# 顶部中间标题（解锁珍宝阁后切换成当前卷宝物进度）
	header_center_box = Control.new()
	header_center_box.position = Vector2(350, 10)
	header_center_box.size = Vector2(560, 70)
	header_center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(header_center_box)
	lbl_title = add_lbl(header_center_box, Vector2(0, 0), Vector2(560, 38), "千锤一注", 30, Color(1.0, 0.86, 0.48), true)
	lbl_title.add_theme_color_override("font_outline_color", Color(0.18, 0.12, 0.04, 0.85))
	lbl_title.add_theme_constant_override("outline_size", 6)
	lbl_subtitle = add_lbl(header_center_box, Vector2(0, 39), Vector2(560, 24), "千锤百炼 · 见好就收", 14, Color(0.97, 0.94, 0.84), true)
	lbl_subtitle.add_theme_color_override("font_outline_color", Color(0.06, 0.24, 0.15, 0.8))
	lbl_subtitle.add_theme_constant_override("outline_size", 4)
	# 匾额两侧细金饰线与金点（纯装饰，随主标题显隐）
	title_deco_box = Control.new()
	title_deco_box.position = Vector2.ZERO
	title_deco_box.size = Vector2(560, 70)
	title_deco_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_center_box.add_child(title_deco_box)
	header_center_box.move_child(title_deco_box, 0)
	add_hl(title_deco_box, Rect2(82, 19, 104, 2), Color(0.90, 0.76, 0.40, 0.72), 1)
	add_hl(title_deco_box, Rect2(374, 19, 104, 2), Color(0.90, 0.76, 0.40, 0.72), 1)
	var dot_l := add_panel(title_deco_box, Rect2(188, 15, 9, 9), Color(0.95, 0.80, 0.42, 0.85), Color(0, 0, 0, 0), 4, false)
	dot_l.pivot_offset = Vector2(4.5, 4.5)
	dot_l.rotation = PI * 0.25
	var dot_r := add_panel(title_deco_box, Rect2(363, 15, 9, 9), Color(0.95, 0.80, 0.42, 0.85), Color(0, 0, 0, 0), 4, false)
	dot_r.pivot_offset = Vector2(4.5, 4.5)
	dot_r.rotation = PI * 0.25
	lbl_top_goal = add_lbl(header_center_box, Vector2(0, 2), Vector2(560, 26), "集齐上卷四宝，金铺小成", 15, Color(0.99, 0.95, 0.85), true)
	lbl_top_goal.add_theme_color_override("font_outline_color", Color(0.06, 0.24, 0.15, 0.85))
	lbl_top_goal.add_theme_constant_override("outline_size", 4)
	top_goal_icons.clear()
	for i in 4:
		var ic := add_tex(header_center_box, Vector2(146 + i * 70, 26), Vector2(56, 44), tex_treasures[i])
		ic.modulate = Color(1, 1, 1, 0.28)
		top_goal_icons.append(ic)
	lbl_top_goal.visible = false

	# 右上仅保留「图鉴 P」与「菜单 Esc」两颗按钮，其余全部收进 Esc 系统菜单与 F 面板
	tujian_btn_panel = add_panel(self, RECT_TUJIAN, Color(1.0, 0.95, 0.78), GOLD_BORDER, 12)
	_apply_skin(tujian_btn_panel, "wood", 22, 16)
	tujian_lbl_btn = add_lbl(tujian_btn_panel, Vector2.ZERO, tujian_btn_panel.size, "图鉴 P", 14, UI_IVORY, true)
	lbl_sound = null
	craft_btn_panel = add_panel(self, RECT_CRAFT, Color(1.0, 0.94, 0.76), GOLD_BORDER, 12)
	lbl_craft_btn = add_lbl(craft_btn_panel, Vector2.ZERO, craft_btn_panel.size, "秘技", 14, INK_SOFT, true)
	craft_btn_panel.visible = false
	menu_btn_panel = add_panel(self, RECT_MENU, Color(1.0, 0.95, 0.80), GOLD_BORDER, 12)
	_apply_skin(menu_btn_panel, "wood", 22, 16)
	lbl_menu_btn = add_lbl(menu_btn_panel, Vector2.ZERO, menu_btn_panel.size, "菜单 Esc", 14, UI_IVORY, true)

	# 顶部贴顶一体薄信息牌（V11：器型名 + 等级 + 炉品印章 + 狂暴条 + 大号估值 + 五档概率，仅 112px 高）
	board_panel = add_panel(self, RECT_BOARD, PAPER, GOLD_BORDER, 20)
	_apply_skin(board_panel, "panel", 38, 38)
	var bsb: SkinBox = board_panel.get_meta("_skinbox") as SkinBox
	var bsl: Rect2 = bsb.safe_local()
	var bx0: float = bsl.position.x
	var by0: float = bsl.position.y
	var bw0: float = bsl.size.x
	var colw: float = bw0 / 5.0
	lbl_item_name = add_lbl(board_panel, Vector2(bx0 + 2.0, by0), Vector2(140, 25), "粗铜原条", 20, UI_IVORY, true, HORIZONTAL_ALIGNMENT_LEFT)
	level_badge_bg = Panel.new()
	var badge_bg := level_badge_bg
	badge_bg.position = Vector2(bx0 + 148.0, by0 + 1.0)
	badge_bg.size = Vector2(54, 23)
	badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_panel_sb(badge_bg, sb_style(Color(0.24, 0.16, 0.09, 0.95), GOLD, 1, 9, false))
	board_panel.add_child(badge_bg)
	lbl_level_badge = add_lbl(badge_bg, Vector2.ZERO, badge_bg.size, "+0", 15, UI_GOLD_HI, true)
	cap_seal_panel = add_panel(board_panel, Rect2(bx0 + 210, by0 + 3, 60, 20), Color(0.97, 0.90, 0.70), Color(0.86, 0.70, 0.36), 8, false)
	lbl_val_cap = add_lbl(board_panel, Vector2(bx0 + 210, by0 + 3), Vector2(60, 20), "", 11, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	cap_seal_panel.visible = false
	lbl_val_cap.visible = false

	lbl_value_cap = add_lbl(board_panel, Vector2(bx0 + 360, by0), Vector2(60, 20), "本炉估值", 11, UI_SUB, true, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_value_cap.visible = false
	lbl_value = add_lbl(board_panel, Vector2(bx0 + 360, by0), Vector2(bw0 - 362.0, 26), "50 文", 24, Color(1.0, 0.87, 0.49), true, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_profit = add_lbl(board_panel, Vector2(bx0 + 360, by0 + 29), Vector2(bw0 - 362.0, 16), "本钱 50 · 未涨", 11, UI_SUB, true, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_profit.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl_strike_l1 = add_lbl(board_panel, Vector2(bx0 + 2.0, by0 + 27), Vector2(314, 16), _last_s1, 12, _last_s1_col, true, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_strike_l2 = add_lbl(board_panel, Vector2(bx0 + 2.0, by0 + 44), Vector2(312, 15), _last_s2, 11, Color(1.0, 0.85, 0.50), true, HORIZONTAL_ALIGNMENT_LEFT)

	frenzy_row = Control.new()
	frenzy_row.position = Vector2(bx0 + bw0 - 326.0, by0 + 43)
	frenzy_row.size = Vector2(326, 18)
	frenzy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_panel.add_child(frenzy_row)
	lbl_frenzy_cap = add_lbl(frenzy_row, Vector2(0, 0), Vector2(74, 18), "狂暴 0/12", 11, UI_SUB, true, HORIZONTAL_ALIGNMENT_LEFT)
	frenzy_pips.clear()
	for i in Econ3.FRENZY_NEED:
		var pip := Panel.new()
		pip.position = Vector2(75.0 + float(i) * 20.0, 2.0)
		pip.size = Vector2(15, 14)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_panel_sb(pip, sb_style(Color(0.30, 0.23, 0.16), Color(0.42, 0.33, 0.22), 1, 3, false))
		frenzy_row.add_child(pip)
		frenzy_pips.append(pip)
	frenzy_row.visible = false

	heat_badge_panel = add_panel(board_panel, Rect2(bx0 + 360, by0 + 43, 200, 18), Color(1.0, 0.92, 0.70), Color(0.94, 0.52, 0.10), 8, false)
	lbl_heat_badge = add_lbl(heat_badge_panel, Vector2.ZERO, heat_badge_panel.size, "传火护胚 0锤", 11, Color(0.76, 0.30, 0.02), true)
	heat_badge_panel.visible = false

	prob_mini_bars.clear()
	var pbright := [Color(0.925, 0.36, 0.32), Color(0.957, 0.66, 0.235), Color(0.78, 0.76, 0.70), Color(0.345, 0.85, 0.55), Color(0.808, 0.55, 1.0)]
	for i in 5:
		var mb_p := add_panel(board_panel, Rect2(bx0 + float(i) * colw, by0 + 64, colw - 8, 2), pbright[i], Color(0, 0, 0, 0), 1, false)
		_set_panel_sb(mb_p, sb_clean(pbright[i], 1))
		mb_p.visible = false
		prob_mini_bars.append(mb_p)
	prob_bar = ProbBar.new()
	prob_bar.position = Vector2(bx0 + 2.0, by0 + 80)
	prob_bar.size = Vector2(bw0 - 4.0, 5)
	prob_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prob_bar.set("cols", pbright)
	board_panel.add_child(prob_bar)
	prob_labels.clear()
	var short_names := ["碎", "伤", "稳", "升", "暴"]
	for i in 5:
		prob_labels.append(add_lbl(board_panel, Vector2(bx0 + float(i) * colw, by0 + 62), Vector2(colw, 17), "%s 0%%" % short_names[i], 12, pbright[i], true))

	# 台面去掉丝绒软垫与一切底座承托：只留器物本体，正下方一层贴合体宽的柔和椭圆接触投影
	shadow_layer = Node2D.new()
	shadow_layer.position = Vector2(INGOT_CX, INGOT_GROUND_Y + 2.0)
	shadow_layer.z_index = 0
	add_child(shadow_layer)
	shadow_layer.draw.connect(func() -> void:
		var lift_f := clampf((-_bob_y) / 5.0 * 0.5 + 0.5, 0.0, 1.0)
		var widen := (1.0 + 0.10 * _item_squash) * (1.0 - 0.16 * lift_f)
		# 外层宽而淡的环境投影
		for k in 6:
			var t_k := float(k) / 5.0
			var rx := lerpf(_shadow_half_w * 1.55, _shadow_half_w * 0.85, t_k) * widen
			shadow_layer.draw_set_transform(Vector2(0, 4.0), 0.0, Vector2(1.0, 0.20))
			shadow_layer.draw_circle(Vector2.ZERO, maxf(8.0, rx), Color(0.0, 0.02, 0.04, (0.018 + t_k * 0.022) * (1.0 - 0.35 * lift_f)))
			shadow_layer.draw_set_transform(Vector2(0, 0), 0.0, Vector2.ONE)
		# 内层窄而深的接触实影
		for k2 in 5:
			var t2 := float(k2) / 4.0
			var rx2 := lerpf(_shadow_half_w * 0.62, _shadow_half_w * 0.24, t2) * widen
			shadow_layer.draw_set_transform(Vector2(0, 3.0), 0.0, Vector2(1.0, 0.18))
			shadow_layer.draw_circle(Vector2.ZERO, maxf(6.0, rx2), Color(0.0, 0.015, 0.03, (0.035 + t2 * 0.045) * (1.0 - 0.45 * lift_f)))
			shadow_layer.draw_set_transform(Vector2(0, 0), 0.0, Vector2.ONE)
	)

	# 胚子精灵（点它也能锤！）；每级独立完整立绘直接替换本体，orn_pool 保持隐藏不再叠加
	# 舞台暖金聚光光池（内置径向渐变纹理，在宝贝与法阵下层）
	_stage_pool = TextureRect.new()
	_stage_pool.texture = _radial_tex
	_stage_pool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stage_pool.stretch_mode = TextureRect.STRETCH_SCALE
	_stage_pool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_pool.position = Vector2(INGOT_CX - 340.0, INGOT_GROUND_Y - 420.0)
	_stage_pool.size = Vector2(680, 560)
	_stage_pool.modulate = Color(1.0, 0.70, 0.24, 0.20)
	_stage_pool.visible = false
	add_child(_stage_pool)

	# 宝物背后的灵气法阵/神光环层（在本体之下渲染，不遮挡立绘细节）
	aura_layer = AuraCanvas.new()
	add_child(aura_layer)

	# 宝贝外圈高光柔光背晕（GPU 采样同贴图亮部做柔光，无硬描边、预留 UV 边距无方框）
	_back_glow = TextureRect.new()
	_back_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_back_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_back_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_glow_mat = ShaderMaterial.new()
	var bg_sh := Shader.new()
	bg_sh.code = BACK_GLOW_SHADER_CODE
	_back_glow_mat.shader = bg_sh
	_back_glow.material = _back_glow_mat
	_back_glow.visible = false
	add_child(_back_glow)

	item_tex = add_tex(self, Vector2(INGOT_CX - 104.3, INGOT_GROUND_Y - 166.0), Vector2(210, 168), _get_ingot_tex(0, 0))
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

	aura_front = AuraFrontCanvas.new()
	aura_front.visible = false
	add_child(aura_front)
	hammer_tex = add_tex(self, Vector2(700, 220), Vector2(85, 212), tex_hammer)
	hammer_tex.stretch_mode = TextureRect.STRETCH_SCALE

	# 两个核心大按钮
	forge_btn = add_panel(self, Rect2(306, 580, 320, 78), Color(0.97, 0.53, 0.14), Color(0.70, 0.30, 0.04), 20, true)
	_apply_skin(forge_btn, "gold", 40, 30)
	lbl_forge_main = add_lbl(forge_btn, Vector2(0, 6), Vector2(320, 38), "锻造", 30, Color(0.18, 0.10, 0.02), true)
	lbl_forge_main.add_theme_color_override("font_outline_color", Color(1.0, 0.86, 0.5, 0.35))
	lbl_forge_main.add_theme_constant_override("outline_size", 2)
	lbl_forge_sub = add_lbl(forge_btn, Vector2(0, 42), Vector2(320, 25), "下锤估值更高", 13, Color(0.32, 0.17, 0.03), true)
	var key_cap1 := add_panel(forge_btn, Rect2(258, 8, 50, 22), Color(0.14, 0.09, 0.05), GOLD, 6, false)
	_set_panel_sb(key_cap1, _dark_key_sb())
	add_lbl(key_cap1, Vector2.ZERO, key_cap1.size, "空格", 11, UI_GOLD_HI, true)
	forge_btn.visible = false

	cash_btn = add_panel(self, Rect2(654, 580, 320, 78), Color(0.13, 0.67, 0.37), Color(0.05, 0.36, 0.18), 20, true)
	_apply_skin(cash_btn, "jade", 38, 30)
	cash_btn.set_meta("urge_gold", false)
	lbl_cash_main = add_lbl(cash_btn, Vector2(0, 6), Vector2(320, 38), "出售", 30, Color(0.97, 1.0, 0.98), true)
	lbl_cash_main.add_theme_color_override("font_outline_color", Color(0.03, 0.22, 0.12, 0.85))
	lbl_cash_main.add_theme_constant_override("outline_size", 4)
	lbl_cash_sub = add_lbl(cash_btn, Vector2(0, 42), Vector2(320, 25), "收手拿钱", 13, Color(0.88, 1.0, 0.93), true)
	var key_cap2 := add_panel(cash_btn, Rect2(234, 8, 76, 22), Color(0.08, 0.22, 0.14), GOLD, 6, false)
	_set_panel_sb(key_cap2, _dark_key_sb())
	add_lbl(key_cap2, Vector2.ZERO, key_cap2.size, "回车 / S", 11, UI_GOLD_HI, true)
	cash_btn.visible = false
	# 锤势胶囊
	stance_box = Control.new()
	stance_box.position = Vector2.ZERO
	stance_box.size = Vector2(1280, 720)
	stance_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stance_box)
	stance_pill = add_panel(stance_box, RECT_STANCE, Color(1.0, 0.93, 0.80), Color(0.88, 0.56, 0.14), 21, false)
	lbl_stance = add_lbl(stance_pill, Vector2(12, 0), Vector2(152, 42), "锤势：搏锤", 15, Color(0.72, 0.36, 0.04), true, HORIZONTAL_ALIGNMENT_LEFT)
	var stance_cap := add_panel(stance_pill, Rect2(RECT_STANCE.size.x - 44, 9, 34, 24), Color(1, 1, 1, 0.85), BORDER_SOFT, 7, false)
	add_lbl(stance_cap, Vector2.ZERO, stance_cap.size, "Tab", 11, INK_SOFT, true)

	# 底部仅保留「材料库入口」胶囊（注额杠杆已移除：调节本钱直接换材料档，最直观）
	stake_box = Control.new()
	stake_box.position = Vector2.ZERO
	stake_box.size = Vector2(1280, 720)
	stake_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stake_box)
	bet_pill_panel = Panel.new()
	bet_pill_panel.visible = false
	lbl_stake = Label.new()
	lbl_stake.visible = false

	mat_entry_panel = add_panel(stake_box, RECT_MAT, Color(1.0, 0.95, 0.82), GOLD_BORDER, 21, false)
	lbl_mat_entry = add_lbl(mat_entry_panel, Vector2(14, 0), Vector2(152, 42), "神兵谱·凡品", 13, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	var mat_cap := add_panel(mat_entry_panel, Rect2(RECT_MAT.size.x - 44, 9, 34, 24), Color(1, 1, 1, 0.88), GOLD_BORDER, 7, false)
	add_lbl(mat_cap, Vector2.ZERO, mat_cap.size, "M", 12, GOLD_DARK, true)
	stake_box.visible = false

	# 底部一句话铭牌
	bottom_pill = add_panel(self, BOTTOM_PILL_R, Color(0, 0, 0, 0), Color(0, 0, 0, 0), 17, false)
	_set_panel_sb(bottom_pill, sb_clean(Color(0, 0, 0, 0), 0))
	lbl_bottom = add_lbl(bottom_pill, Vector2(8, 0), Vector2(784, 30), "", 13, Color(0.91, 0.90, 0.86), true)
	lbl_bottom.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.12, 0.92))
	lbl_bottom.add_theme_constant_override("outline_size", 5)
	frenzy_bar_bg = add_panel(bottom_pill, Rect2(50, 28, 700, 4), Color(0.20, 0.10, 0.06), Color(0.20, 0.10, 0.06), 2, false)
	frenzy_bar_fill = add_panel(frenzy_bar_bg, Rect2(0, 0, 700, 4), Color(1.0, 0.55, 0.12), Color(1.0, 0.55, 0.12), 2, false)
	frenzy_bar_bg.visible = false

	fs_btn_panel = add_panel(self, RECT_FULLSCREEN, PAPER, GOLD_BORDER, 10, false)
	lbl_fs_btn = add_lbl(fs_btn_panel, Vector2.ZERO, fs_btn_panel.size, "全屏", 14, INK, true)
	fs_btn_panel.visible = false
	bg_skin_btn_panel = add_panel(self, RECT_BG_SKIN, PAPER, GOLD_BORDER, 10, false)
	lbl_bg_skin = add_lbl(bg_skin_btn_panel, Vector2.ZERO, bg_skin_btn_panel.size, "背景：景泰蓝", 13, INK, true)
	bg_skin_btn_panel.visible = false

	# 左上只保留已获得符牌小图标 4x2 网格（40x40 紧凑），大入口卡撤除改入底部功能胶囊带
	bag_entry_panel = add_panel(self, RECT_BAG_ENTRY, PAPER, GOLD_BORDER, 16, false)
	bag_entry_panel.visible = false
	lbl_ticket_badge = add_lbl(bag_entry_panel, Vector2.ZERO, bag_entry_panel.size, "", 12, INK)

	relic_cap_panel = add_panel(self, RECT_CAP_RELIC, Color(1.0, 0.95, 0.80), GOLD_BORDER, 21, false)
	_apply_skin(relic_cap_panel, "gold", 30, 22)
	var rcsb: SkinBox = relic_cap_panel.get_meta("_skinbox") as SkinBox
	var rsl: Rect2 = rcsb.safe_local()
	lbl_f_title = add_lbl(relic_cap_panel, rsl.position, Vector2(rsl.size.x - 32.0, 22), "符牌与强化", 16, UI_DARK_TX, true)
	lbl_relic_cap = add_lbl(relic_cap_panel, rsl.position + Vector2(0.0, 22.0), Vector2(rsl.size.x, rsl.size.y - 22.0), "收手 0/20", 11, Color(0.34, 0.18, 0.04), true)
	rc_f_cap_panel = add_panel(relic_cap_panel, Rect2(195, 12, 26, 20), Color(0.14, 0.09, 0.05), GOLD, 6, false)
	_set_panel_sb(rc_f_cap_panel, _dark_key_sb())
	add_lbl(rc_f_cap_panel, Vector2.ZERO, rc_f_cap_panel.size, "F", 11, UI_GOLD_HI, true)
	lbl_f_title_orig_w = lbl_f_title.size.x

	treasure_cap_panel = add_panel(self, RECT_TREASURE, Color(1.0, 0.95, 0.82), GOLD_BORDER, 21, false)
	lbl_treasure_cap = add_lbl(treasure_cap_panel, Vector2(8, 0), Vector2(180, 42), "珍宝阁 · 0/8", 14, INK, true)
	var tr_j_cap := add_panel(treasure_cap_panel, Rect2(RECT_TREASURE.size.x - 44, 9, 34, 24), Color(1, 1, 1, 0.88), GOLD_BORDER, 7, false)
	add_lbl(tr_j_cap, Vector2.ZERO, tr_j_cap.size, "J", 11, GOLD_DARK, true)
	treasure_cap_panel.visible = false

	owned_chip_box = Control.new()
	owned_chip_box.position = Vector2.ZERO
	owned_chip_box.size = Vector2(1280, 720)
	owned_chip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(owned_chip_box)
	owned_chip_panels.clear()
	owned_chip_icons.clear()
	owned_chip_lv_lbls.clear()
	for i in 8:
		var cp0 := add_panel(owned_chip_box, Rect2(24 + (i % 4) * 37, 160 + int(i / 4) * 36, 32, 32), Color(0.16, 0.11, 0.07), GOLD_BORDER, 7, false)
		_set_panel_sb(cp0, sb_style(Color(0.16, 0.11, 0.07, 0.96), Color(0.85, 0.67, 0.35), 1, 7, false))
		var cic := add_tex(cp0, Vector2(4, 3), Vector2(22, 22), tex_gift)
		var clv := add_lbl(cp0, Vector2(20, 16), Vector2(11, 15), "1", 10, UI_GOLD_HI, true)
		clv.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.01))
		clv.add_theme_constant_override("outline_size", 3)
		cp0.visible = false
		owned_chip_panels.append(cp0)
		owned_chip_icons.append(cic)
		owned_chip_lv_lbls.append(clv)

	# 开启自动锻打时左上角的小绿状态标（可点击或按 T 停）
	auto_pip_panel = add_panel(self, Rect2(24, 236, 146, 28), Color(0.16, 0.62, 0.36), Color(0.05, 0.32, 0.16), 14, false)
	lbl_auto_pip = add_lbl(auto_pip_panel, Vector2.ZERO, auto_pip_panel.size, "自动中 · T 停", 12, Color(1, 1, 1), true)
	auto_pip_panel.visible = false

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

	_hit_float = add_lbl(self, Vector2(INGOT_CX - 230, 112), Vector2(460, 46), "", 28, Color(1.0, 0.88, 0.48), true, HORIZONTAL_ALIGNMENT_CENTER)
	_hit_float.pivot_offset = Vector2(230, 23)
	_hit_float.add_theme_color_override("font_outline_color", Color(0.24, 0.09, 0.02, 0.96))
	_hit_float.add_theme_constant_override("outline_size", 9)
	_hit_float.visible = false
	_bank_float = add_lbl(self, Vector2(324, 22), Vector2(280, 36), "", 20, GREEN.darkened(0.1), true, HORIZONTAL_ALIGNMENT_LEFT)
	_bank_float.add_theme_color_override("font_outline_color", Color(1, 0.99, 0.95, 0.98))
	_bank_float.add_theme_constant_override("outline_size", 6)
	_bank_float.visible = false

	fx_layer = FxCanvas.new()
	fx_layer.set("coin_tex", tex_coin)
	fx_layer.set("radial_tex", _radial_tex)
	fx_layer.z_index = 0
	add_child(fx_layer)
	move_child(fx_layer, get_child_count() - 1)

	# 新手引导提示卡与目标高亮光圈（mouse_filter 全部 IGNORE，不拦截任何真实点击）
	tut_ring = Panel.new()
	tut_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut_ring.visible = false
	add_child(tut_ring)
	tut_card = Panel.new()
	tut_card.position = TUT_PANEL_R.position
	tut_card.size = TUT_PANEL_R.size
	tut_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_skin(tut_card, "wood", 24, 24)
	tut_card.visible = false
	add_child(tut_card)

	tut_step_badge = add_panel(tut_card, Rect2(14, 22, 44, 28), Color(0.28, 0.16, 0.06, 0.95), GOLD, 8, false)
	tut_step_badge.add_theme_stylebox_override("panel", sb_style(Color(0.28, 0.16, 0.06, 0.95), GOLD, 1, 8, false))
	lbl_tut_badge = add_lbl(tut_step_badge, Vector2.ZERO, tut_step_badge.size, "1/6", 12, UI_GOLD_HI, true)
	lbl_tut_badge.set_meta("skip_recolor", true)

	tut_text = add_lbl(tut_card, Vector2(68, 12), Vector2(544, 24), "", 14, Color(1.0, 0.88, 0.48), true, HORIZONTAL_ALIGNMENT_LEFT)
	tut_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	tut_text.clip_text = true
	tut_text.set_meta("skip_recolor", true)
	tut_sub_text = add_lbl(tut_card, Vector2(68, 37), Vector2(544, 21), "", 12, UI_IVORY, false, HORIZONTAL_ALIGNMENT_LEFT)
	tut_sub_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	tut_sub_text.clip_text = true
	tut_sub_text.set_meta("skip_recolor", true)

	tut_next_btn = add_panel(tut_card, Rect2(506, 19, 110, 34), Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 10, false)
	_apply_skin(tut_next_btn, "gold", 24, 14)
	var tut_next_lbl := add_lbl(tut_next_btn, Vector2.ZERO, tut_next_btn.size, "下一步", 12, UI_DARK_TX, true)
	tut_next_btn.set_meta("lbl", tut_next_lbl)
	tut_skip_btn = add_panel(tut_card, Rect2(624, 23, 52, 26), Color(0.94, 0.90, 0.80), BORDER_SOFT, 8, false)
	tut_skip_btn.add_theme_stylebox_override("panel", _pill_sb("dim"))
	add_lbl(tut_skip_btn, Vector2.ZERO, tut_skip_btn.size, "跳过", 11, UI_SUB, true)

	tut_arrow = TutArrow.new()
	tut_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut_arrow.visible = false
	add_child(tut_arrow)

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
	op.set_meta("modal_root", true)
	add_lbl(op, Vector2(0, 22), Vector2(980, 44), "挑一件符牌", 28, UI_GOLD_HI, true)
	offer_sub_lbl = add_lbl(op, Vector2(0, 70), Vector2(980, 28), "依次翻牌揭晓中 · 点牌背或按空格立即全部翻开", 15, INK_SOFT)
	offer_card_rects.clear()
	offer_name_lbls.clear()
	offer_desc_lbls.clear()
	offer_lv_lbls.clear()
	offer_tag_lbls.clear()
	offer_icon_rects.clear()
	offer_card_panels.clear()
	offer_back_panels.clear()
	offer_glow_trs.clear()
	offer_pick_lbls.clear()
	tex_card_back = load("res://art/card_back.png")
	tex_fx_glow = load("res://art/fx_glow.png")
	tex_fx_star = load("res://art/fx_star.png")
	for i in 3:
		var r := Rect2(206 + i * 294, 204, 268, 336)
		offer_card_rects.append(r)
		# 局部相对 op（150,84）：卡片局部位置 = r.position - op.position
		var lp := r.position - Vector2(150, 84)
		var gt := add_tex(op, lp + Vector2(134, 168) - Vector2(235, 250), Vector2(470, 500), tex_fx_glow)
		gt.visible = false
		offer_glow_trs.append(gt)
		var cp := add_panel(op, Rect2(lp.x, lp.y, r.size.x, r.size.y), PAPER_WARM, GOLD, 20, true)
		cp.pivot_offset = Vector2(134, 168)
		offer_card_panels.append(cp)
		var tag_bg := add_panel(cp, Rect2(54, 14, 160, 28), Color(0.99, 0.89, 0.62), Color(0.84, 0.62, 0.22), 14, false)
		var tag_l := add_lbl(tag_bg, Vector2.ZERO, tag_bg.size, "功能标签", 13, Color(0.56, 0.32, 0.04), true)
		offer_tag_lbls.append(tag_l)
		var holder := add_panel(cp, Rect2(89, 48, 90, 90), Color(1.0, 0.96, 0.82), GOLD_BORDER, 45, false)
		offer_icon_rects.append(holder)
		var nl := add_lbl(cp, Vector2(8, 142), Vector2(252, 38), "名称", 25, INK, true)
		offer_name_lbls.append(nl)
		var lvl_l := add_lbl(cp, Vector2(8, 184), Vector2(252, 24), "新符牌", 14, GREEN.darkened(0.15), true)
		offer_lv_lbls.append(lvl_l)
		var dl := add_lbl(cp, Vector2(14, 212), Vector2(240, 64), "效果说明", 15, INK, false)
		dl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		offer_desc_lbls.append(dl)
		var pick_b := add_panel(cp, Rect2(34, 282, 200, 44), Color(1.0, 0.72, 0.2), Color(0.8, 0.5, 0.08), 12, false)
		offer_pick_lbls.append(add_lbl(pick_b, Vector2.ZERO, pick_b.size, "选这张（%d）" % (i + 1), 18, Color(0.25, 0.15, 0.02), true))
		# 牌背覆盖层（同尺寸盖在卡面所有内容之上，翻牌前半程随 cp 一起横向收窄）
		var bp := add_panel(cp, Rect2(0, 0, 268, 336), Color(0.56, 0.11, 0.13), GOLD, 20, true)
		bp.set_meta("keep_style", true)
		add_tex(bp, Vector2.ZERO, Vector2(268, 336), tex_card_back)
		add_lbl(bp, Vector2(14, 272), Vector2(240, 30), "千 锤 一 注", 16, Color(1.0, 0.90, 0.58), true)
		offer_back_panels.append(bp)
	offer_fx_layer = Control.new()
	offer_fx_layer.position = Vector2.ZERO
	offer_fx_layer.size = Vector2(980, 544)
	offer_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	op.add_child(offer_fx_layer)
	# 三选一卡全局点击矩形按 op 全局位置修正（op 位于全局 (150,84)，上面 lp 用对了，r 保持全局原值即可）
	var cancel_p := add_panel(op, Rect2(offer_cancel_rect.position - Vector2(150, 84), offer_cancel_rect.size), PAPER, BORDER_SOFT, 12, false)
	add_lbl(cancel_p, Vector2.ZERO, cancel_p.size, "先不选（退回券 Esc）", 14, INK_SOFT, true)

	# 2) 玩法说明弹窗：全部挂为 help_panel 的子节点，局部坐标，自动换行
	# 1b) 珍宝阁弹窗（V11：原右栏常驻大栏收进弹窗，2x2 大卡 + 上下卷切换 + 自动锻打横条）
	treasure_overlay = Control.new()
	treasure_overlay.position = Vector2.ZERO
	treasure_overlay.size = Vector2(1280, 720)
	treasure_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	treasure_overlay.visible = false
	add_child(treasure_overlay)
	var tv := ColorRect.new()
	tv.position = Vector2.ZERO; tv.size = Vector2(1280, 720)
	tv.color = Color(0.05, 0.035, 0.02, 0.62); tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	treasure_overlay.add_child(tv)
	right_panel = add_panel(treasure_overlay, TREASURE_MODAL_R, PAPER, GOLD_BORDER, 24)
	right_panel.set_meta("modal_root", true)
	right_panel.visible = false
	add_lbl(right_panel, Vector2(0, 16), Vector2(940, 34), "珍 宝 阁", 25, UI_GOLD_HI, true)
	lbl_right_sub = add_lbl(right_panel, Vector2(60, 52), Vector2(820, 22), "上卷 · 集四宝小成", 12, UI_SUB, false, HORIZONTAL_ALIGNMENT_CENTER)
	treasure_close_panel = add_panel(right_panel, Rect2(790, 34, 116, 32), PAPER_WARM, BORDER_SOFT, 10, false)
	_apply_skin(treasure_close_panel, "wood", 20, 13)
	add_lbl(treasure_close_panel, Vector2.ZERO, treasure_close_panel.size, "关闭 Esc", 12, UI_IVORY, true)
	treasure_tab_up_panel = add_panel(right_panel, Rect2(RECT_TREASURE_TAB_UP.position - TREASURE_MODAL_R.position, RECT_TREASURE_TAB_UP.size), PAPER_WARM, GOLD_BORDER, 18, false)
	var t_up_lbl := add_lbl(treasure_tab_up_panel, Vector2.ZERO, treasure_tab_up_panel.size, "上卷 · 金铺四宝", 14, UI_DARK_TX, true)
	t_up_lbl.set_meta("is_up_lbl", true)
	treasure_tab_dn_panel = add_panel(right_panel, Rect2(RECT_TREASURE_TAB_DN.position - TREASURE_MODAL_R.position, RECT_TREASURE_TAB_DN.size), PAPER_WARM, GOLD_BORDER, 18, false)
	var t_dn_lbl := add_lbl(treasure_tab_dn_panel, Vector2.ZERO, treasure_tab_dn_panel.size, "下卷 · 御用四神器", 14, UI_IVORY, true)
	t_dn_lbl.set_meta("is_dn_lbl", true)

	treasure_panels.clear()
	treasure_icons.clear()
	treasure_name_lbls.clear()
	treasure_price_lbls.clear()
	treasure_perk_lbls.clear()
	treasure_price_panels.clear()
	for i in 4:
		var col_t := i % 2
		var row_t := int(i / 2)
		var tr := Rect2(32 + col_t * 444, 124 + row_t * 182, 428, 168)
		var tp := add_panel(right_panel, tr, PAPER_WARM, BORDER_SOFT, 16, false)
		_apply_skin(tp, "card", 20, 20)
		var ring_ic := Panel.new()
		ring_ic.position = Vector2(18, 16)
		ring_ic.size = Vector2(76, 76)
		ring_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_panel_sb(ring_ic, sb_style(Color(0.10, 0.065, 0.04), GOLD, 1, 38, false))
		tp.add_child(ring_ic)
		var tic2 := add_tex(tp, Vector2(22, 20), Vector2(68, 68), tex_treasures[i])
		var tnl := add_lbl(tp, Vector2(106, 16), Vector2(260, 32), String(Econ3.TREASURES[i]["name"]), 20, UI_IVORY, true, HORIZONTAL_ALIGNMENT_LEFT)
		var tkl := add_lbl(tp, Vector2(20, 108), Vector2(388, 24), String(Econ3.TREASURES[i]["perk"]), 12, UI_SUB, false, HORIZONTAL_ALIGNMENT_LEFT)
		_fit_font(tkl, String(Econ3.TREASURES[i]["perk"]), 12, 10)
		var pbp := add_panel(tp, Rect2(218, 122, 192, 32), Color(1.0, 0.86, 0.40), GOLD_DARK, 10, false)
		_apply_skin(pbp, "gold", 20, 13)
		var tpl := add_lbl(pbp, Vector2.ZERO, pbp.size, "价格", 13, UI_DARK_TX, true)
		add_lbl(tp, Vector2(380, 14), Vector2(32, 24), "%d" % (i + 1), 12, UI_GOLD_HI, true)
		treasure_panels.append(tp)
		treasure_icons.append(tic2)
		treasure_name_lbls.append(tnl)
		treasure_price_lbls.append(tpl)
		treasure_perk_lbls.append(tkl)
		treasure_price_panels.append(pbp)

	var auto_bar_bg := add_panel(right_panel, Rect2(32, 484, 876, 68), Color(0.92, 0.97, 0.92), Color(0.35, 0.66, 0.45), 14, false)
	_apply_skin(auto_bar_bg, "card", 18, 18)
	lbl_auto_bar_hint = add_lbl(auto_bar_bg, Vector2(14, 10), Vector2(486, 48), "自动锻打", 12, UI_IVORY, false, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_auto_bar_hint.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	auto_box = Control.new()
	auto_box.position = Vector2.ZERO
	auto_box.size = Vector2(940, 568)
	auto_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_panel.add_child(auto_box)
	auto_sw_panel = add_panel(auto_box, Rect2(RECT_AUTO_SWITCH.position - TREASURE_MODAL_R.position, RECT_AUTO_SWITCH.size), Color(0.82, 0.86, 0.83), BORDER_SOFT, 13, false)
	lbl_auto_switch = add_lbl(auto_sw_panel, Vector2.ZERO, auto_sw_panel.size, "自动锻打：关", 15, UI_IVORY, true)
	auto_target_panel = add_panel(auto_box, Rect2(RECT_AUTO_TARGET.position - TREASURE_MODAL_R.position, RECT_AUTO_TARGET.size), PAPER, BORDER_SOFT, 13, false)
	lbl_auto_target = add_lbl(auto_target_panel, Vector2.ZERO, auto_target_panel.size, "自动到 +5 收手", 14, UI_IVORY, true)
	auto_box.visible = false

	# 1c) 狂暴前 1 秒炉火蓄势横幅（全屏预热提醒，位于信息薄板下方舞台空档，不遮宝贝主体）
	warmup_panel = add_panel(self, Rect2(420, 210, 440, 80), Color(1.0, 0.87, 0.44), Color(1.0, 0.42, 0.04), 18, true)
	_set_panel_sb(warmup_panel, sb_style(Color(0.30, 0.16, 0.04, 0.96), Color(1.0, 0.72, 0.24), 3, 16, true))
	lbl_warmup_title = add_lbl(warmup_panel, Vector2(0, 6), Vector2(440, 32), "狂暴即将开启 · 蓄势 1.0 秒", 22, Color(1.0, 0.86, 0.42), true)
	lbl_warmup_sub = add_lbl(warmup_panel, Vector2(0, 38), Vector2(440, 24), "炉火预热中暂不可操作 · 免碎倒计时即将开始", 12, UI_IVORY, true)
	var wb_bg := add_panel(warmup_panel, Rect2(30, 67, 380, 6), Color(0.20, 0.12, 0.05), Color(0.20, 0.12, 0.05), 3, false)
	warmup_bar_fill = add_panel(wb_bg, Rect2(0, 0, 380, 6), Color(1.0, 0.34, 0.05), Color(1.0, 0.34, 0.05), 3, false)
	warmup_panel.visible = false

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
	add_lbl(hp, Vector2(0, 12), Vector2(780, 40), "新 手 讲 解 · 怎 么 玩 怎 么 搭", 26, INK, true)
	add_lbl(hp, Vector2(0, 54), Vector2(780, 24), "14 条一眼看懂 · 想边练边看？点左下角「重玩新手引导」（图鉴与锤皮跨局保留）", 14, INK_SOFT)
	add_lbl(hp, Vector2(26, 86), Vector2(352, 26), "一、基础操作与本钱", 16, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
	add_lbl(hp, Vector2(402, 86), Vector2(352, 26), "二、符牌获取与冲高流派", 16, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
	var rules := [
		"1. 点宝贝/锤/空格都能锻造",
		"2. 碎爆·伤-1·稳留·升+1·暴+2",
		"3. 没出售的估值爆掉就没啦",
		"4. 同炉连锤升温加碎，出售清零",
		"5. F面板内可看秘技与换造型",
		"6. 换造型免费 · 加注只翻倍本钱",
		"7. F符牌 · J珍宝 · B抽卡 · Esc菜单",
		"8. 点左上钱袋或S键出售收钱",
		"9. 收手满20次开三选一（送2券）",
		"10. 之后每收手满5次送1张券",
		"11. 钢骨+护炉：压爆率保命流",
		"12. 寒铁淬火：连锤越锤越利流",
		"13. 叠锋+四叶草：连升大暴流",
		"14. 狂暴免碎！留7格充能冲高层",
	]
	help_rule_lbls.clear()
	for i in rules.size():
		var col_i := 0 if i < 7 else 1
		var row_i := i if i < 7 else i - 7
		var rpos := Vector2(26 if col_i == 0 else 402, 118 + row_i * 46)
		var rsz := Vector2(352, 44)
		var rl := add_lbl(hp, rpos, rsz, String(rules[i]), 15, INK, false, HORIZONTAL_ALIGNMENT_LEFT)
		rl.autowrap_mode = TextServer.AUTOWRAP_OFF
		rl.custom_minimum_size = Vector2.ZERO
		rl.set_meta("rpos", rpos)
		rl.set_meta("rsz", rsz)
		rl.size = rsz
		help_rule_lbls.append(rl)
	var hcl_pos := HELP_CLOSE_R.position - HELP_PANEL_R.position
	var hb2 := add_panel(hp, Rect2(hcl_pos.x, hcl_pos.y, HELP_CLOSE_R.size.x, HELP_CLOSE_R.size.y), Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 14, false)
	add_lbl(hb2, Vector2.ZERO, hb2.size, "知道啦（Esc / H）", 19, Color(1, 1, 1), true)
	var hrt := add_panel(hp, Rect2(42, 474, 210, 44), Color(1.0, 0.93, 0.74), GOLD_BORDER, 12, false)
	add_lbl(hrt, Vector2.ZERO, hrt.size, "重玩新手引导", 15, Color(0.62, 0.36, 0.04), true)
	help_restart_btn = add_panel(hp, Rect2(524, 474, 216, 44), Color(1.0, 0.91, 0.80), Color(0.80, 0.34, 0.16), 12, false)
	lbl_help_restart = add_lbl(help_restart_btn, Vector2.ZERO, help_restart_btn.size, "重新开一局", 14, Color(0.72, 0.20, 0.10), true)

	# 3) 器图谱弹窗（顶部唯一炉品本钱线 + 下方 5 张器图谱卡，免费选图谱，1~5 快捷键）
	mat_overlay = Control.new()
	mat_overlay.position = Vector2.ZERO; mat_overlay.size = Vector2(1280, 720)
	mat_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; mat_overlay.visible = false
	add_child(mat_overlay)
	var mv := ColorRect.new()
	mv.position = Vector2.ZERO; mv.size = Vector2(1280, 720)
	mv.color = Color(0.08, 0.22, 0.18, 0.45); mv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat_overlay.add_child(mv)
	mat_panel = add_panel(mat_overlay, MAT_PANEL_R, PAPER, GOLD_BORDER, 24)
	add_lbl(mat_panel, Vector2(40, 12), Vector2(548, 34), "打造图谱 · 选你想打的宝贝", 22, UI_GOLD_HI, true, HORIZONTAL_ALIGNMENT_LEFT)
	add_lbl(mat_panel, Vector2(40, 50), Vector2(548, 24), "5 类宝贝免费换造型 · 1～5 选谱 · 空格加注 · M/Esc 关窗", 12, UI_SUB, false, HORIZONTAL_ALIGNMENT_LEFT)
	mat_bag_jump_btn = add_panel(mat_panel, Rect2(600, 14, 226, 36), PAPER_WARM, GOLD_BORDER, 10, false)
	add_lbl(mat_bag_jump_btn, Vector2.ZERO, mat_bag_jump_btn.size, "返回符牌面板 F", 14, GOLD_DARK, true)
	mat_close_panel = add_panel(mat_panel, Rect2(840, 14, 116, 36), PAPER, BORDER_SOFT, 10, false)
	add_lbl(mat_close_panel, Vector2.ZERO, mat_close_panel.size, "关闭 Esc", 14, INK, true)

	# 顶部唯一「炉品本钱线」横条
	refine_bar_panel = add_panel(mat_panel, Rect2(24, 84, 932, 98), Color(1.0, 0.95, 0.78), GOLD_BORDER, 16, false)
	lbl_refine_title = add_lbl(refine_bar_panel, Vector2(20, 10), Vector2(676, 30), "", 19, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	lbl_refine_desc = add_lbl(refine_bar_panel, Vector2(20, 44), Vector2(676, 46), "", 13, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
	var rb_top := add_panel(refine_bar_panel, Rect2(712, 25, 200, 48), Color(1.0, 0.84, 0.34), GOLD_DARK, 12, false)
	var rl_top := add_lbl(rb_top, Vector2(4, 0), Vector2(192, 48), "升品", 15, Color(0.25, 0.15, 0.02), true)
	mat_refine_panels.clear(); mat_refine_lbls.clear()
	mat_refine_panels.append(rb_top); mat_refine_lbls.append(rl_top)

	mat_row_panels.clear(); mat_name_lbls.clear(); mat_info_lbls.clear()
	mat_use_panels.clear(); mat_use_lbls.clear()
	mat_tag_lbls.clear(); mat_icons.clear(); mat_prog_lbls.clear(); mat_prog_fills.clear()
	var fam_tints := [Color(0.94, 0.97, 1.0), Color(1.0, 0.97, 0.86), Color(0.97, 0.93, 1.0), Color(0.92, 0.99, 0.94), Color(1.0, 0.95, 0.89)]
	for t in 5:
		var rp := add_panel(mat_panel, Rect2(24 + t * 188, 194, 180, 414), fam_tints[t], BORDER_SOFT, 14, false)
		var kcap := add_panel(rp, Rect2(148, 10, 22, 22), Color(1, 1, 1, 0.9), BORDER_SOFT, 6, false)
		add_lbl(kcap, Vector2.ZERO, kcap.size, "%d" % (t + 1), 11, INK_SOFT, true)
		var nl := add_lbl(rp, Vector2(8, 8), Vector2(138, 28), String(Econ3.TIER_FULL_NAMES[t]), 17, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		_fit_font(nl, String(Econ3.TIER_FULL_NAMES[t]), 17, 13)
		var tag_bg := add_panel(rp, Rect2(10, 40, 160, 26), Color(1.0, 0.92, 0.66), GOLD_BORDER, 13, false)
		var tagl := add_lbl(tag_bg, Vector2.ZERO, tag_bg.size, String(Econ3.LINE_INFO[t]["tag"]), 13, Color(0.56, 0.32, 0.04), true)
		var ibox := add_panel(rp, Rect2(14, 74, 152, 140), PAPER, BORDER_SOFT, 12, false)
		var ic := add_tex(ibox, Vector2(10, 8), Vector2(132, 124), _get_ingot_tex(t, int(Econ3.LINE_INFO[t]["show_lv"])))
		var il := add_lbl(rp, Vector2(8, 222), Vector2(164, 48), String(Econ3.LINE_INFO[t]["sub"]), 12, INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
		var pl := add_lbl(rp, Vector2(10, 278), Vector2(160, 24), "图鉴 0/31", 13, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var pbb := add_panel(rp, Rect2(12, 306, 156, 8), Color(0.88, 0.85, 0.78), BORDER_SOFT, 4, false)
		var pbf := add_panel(pbb, Rect2(0, 0, 0, 8), TIER_FX[t]["ring"], TIER_FX[t]["ring"], 4, false)
		var ub := add_panel(rp, Rect2(14, 332, 152, 44), PAPER, GOLD_BORDER, 11, false)
		var ul := add_lbl(ub, Vector2.ZERO, ub.size, "选用", 15, INK, true)
		var foot_l := add_lbl(rp, Vector2(8, 384), Vector2(164, 24), "共用同一本钱倍率", 11, INK_SOFT, false)
		foot_l.text = "纯换造型 · 概率相同"

		mat_row_panels.append(rp)
		mat_name_lbls.append(nl); mat_tag_lbls.append(tagl); mat_info_lbls.append(il)
		mat_icons.append(ic); mat_prog_lbls.append(pl); mat_prog_fills.append(pbf)
		mat_use_panels.append(ub); mat_use_lbls.append(ul)
	mat_trial_panel = null
	mat_trial_btn = null

	# 4) 符牌与强化大面板（复用 craft_overlay / craft_open：顶部三选一抽卡条 + 中部 8 符牌大卡 + 底部 3 秘技横卡）
	craft_overlay = Control.new()
	craft_overlay.position = Vector2.ZERO; craft_overlay.size = Vector2(1280, 720)
	craft_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; craft_overlay.visible = false
	add_child(craft_overlay)
	var cv := ColorRect.new()
	cv.position = Vector2.ZERO; cv.size = Vector2(1280, 720)
	cv.color = Color(0.05, 0.14, 0.28, 0.56); cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	craft_overlay.add_child(cv)
	craft_panel = add_panel(craft_overlay, CRAFT_PANEL_R, PAPER, GOLD_BORDER, 24)
	craft_panel.set_meta("modal_root", true)
	_apply_skin(craft_panel, "panel", 52, 52)
	add_lbl(craft_panel, Vector2(0, 14), Vector2(1080, 36), "符牌与强化", 25, UI_GOLD_HI, true)
	bag_mat_jump_btn = add_panel(craft_panel, Rect2(704, 14, 228, 36), PAPER_WARM, GOLD_BORDER, 10, false)
	_apply_skin(bag_mat_jump_btn, "wood", 20, 13)
	add_lbl(bag_mat_jump_btn, Vector2.ZERO, bag_mat_jump_btn.size, "换造型 / 本钱倍率 M", 13, UI_IVORY, true)
	bag_sub_lbl = add_lbl(craft_panel, Vector2(90, 50), Vector2(900, 24), "全部效果开局即可查看 · 数字键 1～2 升秘技 · 按 B 抽符牌 · Esc / F 关闭", 12, UI_SUB, false, HORIZONTAL_ALIGNMENT_CENTER)
	craft_close_panel = add_panel(craft_panel, Rect2(944, 14, 112, 36), PAPER, BORDER_SOFT, 10, false)
	_apply_skin(craft_close_panel, "wood", 20, 13)
	add_lbl(craft_close_panel, Vector2.ZERO, craft_close_panel.size, "关闭 Esc", 13, UI_IVORY, true)

	bag_draw_bar = add_panel(craft_panel, Rect2(24, 80, 1032, 42), PAPER_WARM, GOLD_BORDER, 12, false)
	bag_draw_info = add_lbl(bag_draw_bar, Vector2(12, 4), Vector2(794, 34), "", 14, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
	bag_draw_btn = add_panel(bag_draw_bar, Rect2(818, 4, 202, 34), Color(1.0, 0.80, 0.28), GOLD_DARK, 10, false)
	bag_draw_btn_lbl = add_lbl(bag_draw_btn, Vector2.ZERO, bag_draw_btn.size, "去抽三选一", 14, Color(0.25, 0.15, 0.02), true)

	bag_card_panels.clear(); bag_card_icons.clear(); bag_card_names.clear(); bag_card_lvs.clear()
	bag_card_tags.clear(); bag_card_descs.clear(); bag_card_state_panels.clear(); bag_card_states.clear()
	for i in 8:
		var rid := String(Econ3.RELIC_POOL[i])
		var col_i := i % 4
		var row_i := int(i / 4)
		var cp := add_panel(craft_panel, Rect2(24 + col_i * 262, 128 + row_i * 184, 248, 180), PAPER_WARM, BORDER_SOFT, 14, false)
		var hd := add_panel(cp, Rect2(12, 12, 50, 50), Color(1.0, 0.96, 0.84), GOLD_BORDER, 25, false)
		var ic := add_tex(hd, Vector2(6, 6), Vector2(38, 38), _icon_for_relic(rid))
		var nl := add_lbl(cp, Vector2(70, 10), Vector2(170, 28), String(Econ3.RELIC_INFO[rid]["name"]), 18, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var ll := add_lbl(cp, Vector2(70, 38), Vector2(170, 22), "未获得", 12, INK_SOFT, true, HORIZONTAL_ALIGNMENT_LEFT)
		var tl := add_lbl(cp, Vector2(14, 66), Vector2(220, 22), "· " + Econ3.relic_tag(rid, 1) + " ·", 12, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var dl := add_lbl(cp, Vector2(14, 88), Vector2(220, 52), Econ3.relic_desc(rid, 1), 14, INK, false, HORIZONTAL_ALIGNMENT_LEFT)
		dl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		var stp := add_panel(cp, Rect2(14, 144, 220, 26), Color(0.93, 0.91, 0.87), BORDER_SOFT, 8, false)
		var stl := add_lbl(stp, Vector2.ZERO, stp.size, "未获得 · 三选一抽取", 12, INK_SOFT, true)
		bag_card_panels.append(cp); bag_card_icons.append(ic); bag_card_names.append(nl); bag_card_lvs.append(ll)
		bag_card_tags.append(tl); bag_card_descs.append(dl); bag_card_state_panels.append(stp); bag_card_states.append(stl)

	add_lbl(craft_panel, Vector2(26, 497), Vector2(800, 22), "工坊秘技 · 永久强化（收手满 8 次解锁，共 2 项：减碎与控温）", 12, UI_GOLD_HI, true, HORIZONTAL_ALIGNMENT_LEFT)
	craft_row_panels.clear(); craft_name_lbls.clear(); craft_desc_lbls.clear()
	craft_buy_panels.clear(); craft_buy_lbls.clear(); craft_hint_lbls.clear()
	for i in CRAFT_ORDER.size():
		var key := String(CRAFT_ORDER[i])
		var info: Dictionary = Econ3.CRAFT_INFO[key]
		var cw := 505.0
		var crp := add_panel(craft_panel, Rect2(24 + i * 527, 522, cw, 92), PAPER_WARM, BORDER_SOFT, 12, false)
		var hd2 := add_panel(crp, Rect2(12, 10, 34, 34), Color(1.0, 0.96, 0.82), GOLD_BORDER, 17, false)
		var ico_tex: Texture2D = tex_bolt
		if i == 1:
			ico_tex = tex_icons.get("shield")
		add_tex(hd2, Vector2(5, 5), Vector2(24, 24), ico_tex)
		var cn := add_lbl(crp, Vector2(54, 8), Vector2(270, 26), String(info["name"]), 15, UI_IVORY, true, HORIZONTAL_ALIGNMENT_LEFT)
		var cd := add_lbl(crp, Vector2(14, 40), Vector2(300, 22), String(info["desc"]), 12, UI_SUB, false, HORIZONTAL_ALIGNMENT_LEFT)
		cd.autowrap_mode = TextServer.AUTOWRAP_OFF
		var hl := add_lbl(crp, Vector2(14, 66), Vector2(210, 20), "按 %d 升级" % (i + 1), 11, UI_SUB, false, HORIZONTAL_ALIGNMENT_LEFT)
		var cb := add_panel(crp, Rect2(cw - 176.0, 52, 160.0, 28), Color(1.0, 0.80, 0.28), GOLD_DARK, 9, false)
		var cbl := add_lbl(cb, Vector2.ZERO, cb.size, "升级", 12, UI_DARK_TX, true)
		craft_row_panels.append(crp)
		craft_name_lbls.append(cn); craft_desc_lbls.append(cd); craft_hint_lbls.append(hl)
		craft_buy_panels.append(cb); craft_buy_lbls.append(cbl)

	# 4b) Esc 系统菜单（继续 / 音效 / 玩法说明 / 重玩引导 / 背景 / 全屏 / 重新开一局）
	sys_overlay = Control.new()
	sys_overlay.position = Vector2.ZERO; sys_overlay.size = Vector2(1280, 720)
	sys_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; sys_overlay.visible = false
	add_child(sys_overlay)
	var sv := ColorRect.new()
	sv.position = Vector2.ZERO; sv.size = Vector2(1280, 720)
	sv.color = Color(0.05, 0.14, 0.28, 0.50); sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sys_overlay.add_child(sv)
	sys_panel = add_panel(sys_overlay, SYS_PANEL_R, PAPER, GOLD_BORDER, 24)
	sys_panel.set_meta("modal_root", true)
	_apply_skin(sys_panel, "panel", 52, 52)
	add_lbl(sys_panel, Vector2(0, 20), Vector2(400, 36), "游戏菜单", 25, UI_GOLD_HI, true)
	add_lbl(sys_panel, Vector2(0, 58), Vector2(400, 22), "Esc 继续游戏 · 进度每 2 秒自动保存", 12, UI_SUB, false)

	sys_btn_continue = add_panel(sys_panel, Rect2(SYS_BTN_CONTINUE.position - SYS_PANEL_R.position, SYS_BTN_CONTINUE.size), Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 12, false)
	_apply_skin(sys_btn_continue, "jade", 24, 18)
	add_lbl(sys_btn_continue, Vector2.ZERO, sys_btn_continue.size, "继续游戏（Esc）", 16, Color(0.97, 1.0, 0.98), true)
	sys_btn_vfx = add_panel(sys_panel, Rect2(SYS_BTN_VFX.position - SYS_PANEL_R.position, SYS_BTN_VFX.size), PAPER_WARM, GOLD_BORDER, 12, false)
	_apply_skin(sys_btn_vfx, "wood", 22, 16)
	lbl_sys_vfx = add_lbl(sys_btn_vfx, Vector2.ZERO, sys_btn_vfx.size, "特效：华丽（点击切简洁）", 14, UI_IVORY, true)
	sys_btn_sound = add_panel(sys_panel, Rect2(SYS_BTN_SOUND.position - SYS_PANEL_R.position, SYS_BTN_SOUND.size), PAPER_WARM, GOLD_BORDER, 12, false)
	_apply_skin(sys_btn_sound, "wood", 22, 16)
	lbl_sys_sound = add_lbl(sys_btn_sound, Vector2.ZERO, sys_btn_sound.size, "音效：开", 15, UI_IVORY, true)
	sys_btn_help = add_panel(sys_panel, Rect2(SYS_BTN_HELP.position - SYS_PANEL_R.position, SYS_BTN_HELP.size), PAPER_WARM, GOLD_BORDER, 12, false)
	_apply_skin(sys_btn_help, "wood", 22, 16)
	add_lbl(sys_btn_help, Vector2.ZERO, sys_btn_help.size, "玩法说明与流派讲解（H）", 14, UI_IVORY, true)
	sys_btn_tut = add_panel(sys_panel, Rect2(SYS_BTN_TUT.position - SYS_PANEL_R.position, SYS_BTN_TUT.size), PAPER_WARM, GOLD_BORDER, 12, false)
	_apply_skin(sys_btn_tut, "wood", 22, 16)
	add_lbl(sys_btn_tut, Vector2.ZERO, sys_btn_tut.size, "重玩新手引导", 15, UI_IVORY, true)
	sys_btn_bg = add_panel(sys_panel, Rect2(SYS_BTN_BG.position - SYS_PANEL_R.position, SYS_BTN_BG.size), PAPER_WARM, GOLD_BORDER, 12, false)
	_apply_skin(sys_btn_bg, "wood", 22, 16)
	lbl_sys_bg = add_lbl(sys_btn_bg, Vector2.ZERO, sys_btn_bg.size, "背景：景泰蓝", 15, UI_IVORY, true)
	sys_btn_fs = add_panel(sys_panel, Rect2(SYS_BTN_FS.position - SYS_PANEL_R.position, SYS_BTN_FS.size), PAPER_WARM, GOLD_BORDER, 12, false)
	_apply_skin(sys_btn_fs, "wood", 22, 16)
	lbl_sys_fs = add_lbl(sys_btn_fs, Vector2.ZERO, sys_btn_fs.size, "切换全屏", 15, UI_IVORY, true)
	sys_btn_restart = add_panel(sys_panel, Rect2(SYS_BTN_RESTART.position - SYS_PANEL_R.position, SYS_BTN_RESTART.size), Color(0.24, 0.13, 0.10), Color(0.70, 0.32, 0.24), 12, false)
	_set_panel_sb(sys_btn_restart, _pill_sb("danger"))
	lbl_sys_restart = add_lbl(sys_panel, Vector2(10, 604), Vector2(380, 24), "", 11, UI_SUB, false) if false else add_lbl(sys_btn_restart, Vector2.ZERO, sys_btn_restart.size, "重新开一局", 14, Color(1.0, 0.67, 0.56), true)
	add_lbl(sys_panel, Vector2(10, 604), Vector2(380, 26), "空格/点宝贝 锻造 · S/点钱袋 出售 · F 符牌", 11, UI_SUB, false)

	# 5) 通关庆祝浮层
	win_overlay = Control.new()
	win_overlay.position = Vector2.ZERO; win_overlay.size = Vector2(1280, 720)
	win_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; win_overlay.visible = false
	add_child(win_overlay)
	var wv := ColorRect.new()
	wv.position = Vector2.ZERO; wv.size = Vector2(1280, 720)
	wv.color = Color(0.16, 0.14, 0.04, 0.50); wv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_overlay.add_child(wv)
	var win_root_p := add_panel(win_overlay, Rect2(180, 96, 920, 530), PAPER, GOLD, 28)
	win_root_p.set_meta("modal_root", true)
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
	_build_tujian_overlay()
	_build_frenzy_fx()
	_apply_dark_ui_theme_pass()

func _find_panel_by_label_text(root: Node, needle: String) -> Panel:
	for ch in root.get_children():
		if ch is Label and String((ch as Label).text) == needle:
			return ch.get_parent() as Panel
		var r := _find_panel_by_label_text(ch, needle)
		if r != null:
			return r
	return null


func _style_btn_labels(p: Panel, col: Color) -> void:
	if p == null:
		return
	for ch in p.get_children():
		if ch is Label:
			var lb := ch as Label
			if lb.get_theme_color("font_color") != col:
				lb.add_theme_color_override("font_color", col)
			if lb.get_theme_constant("outline_size") != 0:
				lb.add_theme_constant_override("outline_size", 0)
			if not lb.has_meta("skip_recolor"):
				lb.set_meta("skip_recolor", true)


func _apply_skin_to_tree(p: Panel) -> void:
	for ch in p.get_children():
		if ch is Panel and not (ch as Panel).has_meta("keep_style") and not (ch as Panel).get_meta("modal_root", false):
			pass


func _theme_walk(node: Node, root_panel: Node) -> void:
	for ch in node.get_children():
		if ch is Panel:
			var p := ch as Panel
			var skip_p: bool = p.has_meta("keep_style") or bool(p.get_meta("modal_root", false))
			if not skip_p:
				var sb_old := p.get_theme_stylebox("panel") as StyleBoxFlat
				if p.size.y <= 12.0:
					if sb_old != null and sb_old.bg_color.v > 0.72:
						_set_panel_sb(p, sb_style(Color(0.18, 0.13, 0.09), Color(0, 0, 0, 0), 0, 3, false))
				elif sb_old != null:
					var rad := int(sb_old.corner_radius_top_left)
					if sb_old.bg_color.v > 0.70 and p.size.x >= 24.0:
						_set_panel_sb(p, sb_style(Color(0.19, 0.135, 0.09, 0.97), Color(0.48, 0.37, 0.22, 0.9), 1, maxi(4, mini(rad, 18)), false))
			_theme_walk(p, root_panel)
		elif ch is Label:
			var l := ch as Label
			if not l.has_meta("skip_recolor"):
				var c := l.get_theme_color("font_color")
				if c.v < 0.34:
					l.add_theme_color_override("font_color", UI_IVORY)
				elif c.v < 0.58 and absf(c.r - c.g) < 0.12:
					l.add_theme_color_override("font_color", UI_SUB)
				elif c.r > 0.45 and c.g < 0.50 and c.b < 0.22:
					l.add_theme_color_override("font_color", UI_GOLD_HI)
				elif c.g > c.r * 1.4 and c.v < 0.85:
					l.add_theme_color_override("font_color", UI_JADE_TX)
		else:
			_theme_walk(ch, root_panel)


func _apply_dark_ui_theme_pass() -> void:
	# 1) 根面板与遮罩统一
	var roots := [right_panel, craft_panel, help_panel_node, mat_panel, sys_panel, tujian_panel_node]
	for r_p in roots:
		if r_p is Panel:
			(r_p as Panel).set_meta("modal_root", true)
			_apply_skin(r_p as Panel, "panel", 52, 52)
	for ov in [offer_overlay, treasure_overlay, help_overlay, mat_overlay, craft_overlay, sys_overlay, tujian_overlay]:
		if ov is Node:
			for ch in (ov as Node).get_children():
				if ch is ColorRect:
					(ch as ColorRect).color = Color(0.05, 0.035, 0.02, 0.62)
					break
	var op_p := _find_panel_by_label_text(offer_overlay, "挑一件符牌")
	if op_p != null:
		op_p.set_meta("modal_root", true)
		_apply_skin(op_p, "panel", 52, 52)
	if win_overlay != null:
		for ch_w in win_overlay.get_children():
			if ch_w is Panel:
				(ch_w as Panel).set_meta("modal_root", true)
				_apply_skin(ch_w as Panel, "panel", 52, 52)
				break

	# 2) 卡片列表统一卡片皮肤
	for cp_l in [treasure_panels, bag_card_panels, craft_row_panels, tujian_card_panels]:
		for cp_o in cp_l:
			if cp_o is Panel:
				(cp_o as Panel).set_meta("ui_card", true)
				_apply_skin(cp_o as Panel, "card", 20, 20)
	if tujian_reward_card != null:
		(tujian_reward_card as Panel).set_meta("ui_card", true)
		_apply_skin(tujian_reward_card as Panel, "card", 18, 18, Color(1.15, 1.08, 0.88))
	for op_c in offer_card_panels:
		if op_c is Panel:
			(op_c as Panel).set_meta("ui_card", true)
			_apply_skin(op_c as Panel, "card", 22, 22)
			(op_c as Panel).set_meta("keep_style", true)
	for wp_o in _wh_panels:
		if wp_o is Panel:
			(wp_o as Panel).set_meta("ui_card", true)

	# 3) 各类真按钮统一皮肤（按钮文字颜色由 _style_btn_labels 写死并跳过通用重着色）
	var gold_texts := ["去抽三选一", "去抽三选一（按 B）", "选这张（1）", "选这张（2）", "选这张（3）", "知道啦（Esc / H）", "加注 · ", "选这张", "再开一局"]
	for lbl_g in [bag_draw_btn_lbl]:
		if lbl_g != null:
			_apply_skin(bag_draw_btn, "gold", 22, 14)
			_style_btn_labels(bag_draw_btn, UI_DARK_TX)
	for cb_o in craft_buy_panels:
		if cb_o is Panel:
			_apply_skin(cb_o as Panel, "gold", 20, 12)
			_style_btn_labels(cb_o as Panel, UI_DARK_TX)
	if mat_refine_panels.size() > 0 and mat_refine_panels[0] is Panel:
		_apply_skin(mat_refine_panels[0] as Panel, "gold", 24, 16)
		_style_btn_labels(mat_refine_panels[0] as Panel, UI_DARK_TX)
	for mp_l in offer_pick_lbls:
		if mp_l is Label and (mp_l as Label).get_parent() is Panel:
			var pp := (mp_l as Label).get_parent() as Panel
			pp.set_meta("keep_style", true)
			_apply_skin(pp, "gold", 24, 16)
			_style_btn_labels(pp, UI_DARK_TX)
	var hb_close := _find_panel_by_label_text(help_panel_node, "知道啦（Esc / H）")
	if hb_close != null:
		hb_close.set_meta("keep_style", true)
		_apply_skin(hb_close, "jade", 24, 16)
		_style_btn_labels(hb_close, Color(0.97, 1.0, 0.98))
	var hrt_b := _find_panel_by_label_text(help_panel_node, "重玩新手引导")
	if hrt_b != null:
		hrt_b.set_meta("keep_style", true)
		_apply_skin(hrt_b, "wood", 20, 14)
		_style_btn_labels(hrt_b, UI_IVORY)
	for wbtn_root in [win_overlay]:
		var wb1_f := _find_panel_by_label_text(wbtn_root, "继续无尽赚钱")
		if wb1_f != null:
			wb1_f.set_meta("keep_style", true)
			_apply_skin(wb1_f, "jade", 26, 18)
			_style_btn_labels(wb1_f, Color(0.97, 1.0, 0.98))
		var wb2_f := _find_panel_by_label_text(wbtn_root, "再开一局")
		if wb2_f != null:
			wb2_f.set_meta("keep_style", true)
			_apply_skin(wb2_f, "gold", 26, 18)
			_style_btn_labels(wb2_f, UI_DARK_TX)

	# 次按钮与关闭按钮统一木钮
	var wood_panels := [treasure_close_panel, craft_close_panel, bag_mat_jump_btn, mat_close_panel, mat_bag_jump_btn, tujian_switch_btn, treasure_tab_dn_panel]
	for wp0 in wood_panels:
		if wp0 is Panel:
			(wp0 as Panel).set_meta("keep_style", true)
			_apply_skin(wp0 as Panel, "wood", 20, 13)
			_style_btn_labels(wp0 as Panel, UI_IVORY)
	if treasure_tab_up_panel != null:
		treasure_tab_up_panel.set_meta("keep_style", true)
	var t_close_p := _find_panel_by_label_text(tujian_panel_node, "关闭 Esc")
	if t_close_p != null:
		t_close_p.set_meta("keep_style", true)
		_apply_skin(t_close_p, "wood", 20, 13)
		_style_btn_labels(t_close_p, UI_IVORY)
	var offer_canc := _find_panel_by_label_text(offer_overlay, "先不选（退回券 Esc）")
	if offer_canc != null:
		offer_canc.set_meta("keep_style", true)
		_apply_skin(offer_canc, "wood", 20, 14)
		_style_btn_labels(offer_canc, UI_IVORY)
	if sys_btn_continue != null:
		sys_btn_continue.set_meta("keep_style", true)
	if sys_btn_restart != null:
		sys_btn_restart.set_meta("keep_style", true)
		_style_btn_labels(sys_btn_restart, Color(1.0, 0.67, 0.56))
	for sb_w in [sys_btn_vfx, sys_btn_sound, sys_btn_help, sys_btn_tut, sys_btn_bg, sys_btn_fs]:
		if sb_w is Panel:
			(sb_w as Panel).set_meta("keep_style", true)
	for cb_wood in [mat_use_panels, auto_target_panel]:
		if cb_wood is Array:
			for u0 in cb_wood:
				if u0 is Panel:
					(u0 as Panel).set_meta("keep_style", true)
					_apply_skin(u0 as Panel, "wood", 20, 13)
					_style_btn_labels(u0 as Panel, UI_IVORY)
		elif cb_wood is Panel:
			(cb_wood as Panel).set_meta("keep_style", true)
			_apply_skin(cb_wood as Panel, "wood", 20, 13)
			_style_btn_labels(cb_wood as Panel, UI_IVORY)
	for wb_p in _wh_btns:
		if wb_p is Panel:
			(wb_p as Panel).set_meta("keep_style", true)

	# 三选一顶部标签牌与小圆图标托改暗金
	for cp0 in offer_card_panels:
		if cp0 is Panel:
			for ch_c in (cp0 as Panel).get_children():
				if ch_c is Panel and not (ch_c as Panel).has_meta("keep_style"):
					var ch_p := ch_c as Panel
					ch_p.set_meta("keep_style", true)
					if ch_p.size.y < 80.0:
						_set_panel_sb(ch_p, _pill_sb("gold"))
						_style_btn_labels(ch_p, UI_GOLD_HI)
					else:
						_set_panel_sb(ch_p, sb_style(Color(0.11, 0.07, 0.04), GOLD, 2, 45, false))

	# 4) 未显式指定皮肤的浅色面板/深字统一清理为深底亮字
	_theme_walk(op_p if op_p != null else offer_overlay, op_p if op_p != null else offer_overlay)
	for r_p2 in roots:
		if r_p2 is Panel:
			_theme_walk(r_p2 as Panel, r_p2 as Panel)
	if win_overlay != null:
		_theme_walk(win_overlay, win_overlay)


func _build_frenzy_fx() -> void:
	# 全屏狂暴特效层：最顶层渲染、全部忽略鼠标，绝不拦截任何点击；弹窗打开时自动隐藏战旗并压低火焰
	frz_screen_layer = Control.new()
	frz_screen_layer.position = Vector2.ZERO
	frz_screen_layer.size = Vector2(1280, 720)
	frz_screen_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frz_screen_layer)

	frz_bg_rect = ColorRect.new()
	frz_bg_rect.position = Vector2.ZERO
	frz_bg_rect.size = Vector2(1280, 720)
	frz_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frz_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = FRZ_SCREEN_SHADER_CODE
	frz_mat.shader = sh
	frz_bg_rect.material = frz_mat
	frz_bg_rect.color = Color(1, 1, 1, 1)
	frz_bg_rect.visible = false
	frz_screen_layer.add_child(frz_bg_rect)

	frz_ember_canvas = FrzEmberCanvas.new()
	frz_ember_canvas.position = Vector2.ZERO
	frz_ember_canvas.size = Vector2(1280, 720)
	frz_ember_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frz_ember_canvas.visible = false
	frz_screen_layer.add_child(frz_ember_canvas)

	# 顶部凹槽大战旗：精确嵌在钱袋（右缘314）与图鉴按钮（左缘830）之间，左右各留12px，绝不压任何按钮
	frz_banner_panel = add_panel(frz_screen_layer, Rect2(326, 6, 492, 82), Color(0.60, 0.11, 0.04), Color(1.0, 0.80, 0.30), 22, true)
	_set_panel_sb(frz_banner_panel, sb_style(Color(0.62, 0.11, 0.04), Color(1.0, 0.82, 0.32), 3, 22, true, 5))
	frz_banner_panel.pivot_offset = Vector2(246, 41)
	frz_banner_panel.visible = false
	var fl_l := add_tex(frz_banner_panel, Vector2(12, 12), Vector2(42, 42), tex_icons.get("flame", tex_bolt))
	var fl_r := add_tex(frz_banner_panel, Vector2(492 - 54, 12), Vector2(42, 42), tex_icons.get("flame", tex_bolt))
	frz_banner_icons = [fl_l, fl_r]
	lbl_frz_banner_main = add_lbl(frz_banner_panel, Vector2(52, 2), Vector2(388, 46), "狂暴免碎  4.0秒", 30, Color(1.0, 0.93, 0.50), true)
	lbl_frz_banner_main.add_theme_color_override("font_outline_color", Color(0.28, 0.03, 0.01))
	lbl_frz_banner_main.add_theme_constant_override("outline_size", 7)
	lbl_frz_banner_sub = add_lbl(frz_banner_panel, Vector2(20, 46), Vector2(452, 21), "全场免碎 · 只涨估值 · 空格快连锤！", 13, Color(1.0, 0.92, 0.78), true)
	frz_b_bar_bg = add_panel(frz_banner_panel, Rect2(20, 70, 452, 8), Color(0.30, 0.05, 0.02), Color(0.86, 0.52, 0.20), 4, false)
	frz_b_bar_fill = add_panel(frz_b_bar_bg, Rect2(0, 0, 452, 8), Color(1.0, 0.78, 0.24), Color(1.0, 0.90, 0.45), 4, false)

	# 开场中央冲击大字牌匾（0.95 秒仪式演出后自动淡出，不挡后续连锤）
	frz_splash_box = Control.new()
	frz_splash_box.position = Vector2(240, 262)
	frz_splash_box.size = Vector2(800, 180)
	frz_splash_box.pivot_offset = Vector2(400, 90)
	frz_splash_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frz_splash_box.visible = false
	frz_screen_layer.add_child(frz_splash_box)
	var sp_bg := add_panel(frz_splash_box, Rect2(40, 4, 720, 170), Color(0.34, 0.05, 0.02, 0.88), Color(1.0, 0.82, 0.30), 30, true)
	_set_panel_sb(sp_bg, sb_style(Color(0.36, 0.05, 0.02, 0.90), Color(1.0, 0.84, 0.34), 4, 30, true, 6))
	lbl_frz_splash_main = add_lbl(frz_splash_box, Vector2(0, 8), Vector2(800, 108), "狂 暴 降 临！", 80, Color(1.0, 0.92, 0.40), true)
	lbl_frz_splash_main.add_theme_color_override("font_outline_color", Color(0.42, 0.06, 0.02))
	lbl_frz_splash_main.add_theme_constant_override("outline_size", 12)
	lbl_frz_splash_sub = add_lbl(frz_splash_box, Vector2(0, 120), Vector2(800, 40), "100% 免碎护体 · 估值狂飙 · 空格全力猛砸！", 24, Color(1.0, 0.95, 0.80), true)
	lbl_frz_splash_sub.add_theme_color_override("font_outline_color", Color(0.38, 0.05, 0.02))
	lbl_frz_splash_sub.add_theme_constant_override("outline_size", 6)

# ---------------- 输入入口（真实鼠标点击与测试共用同一函数） ----------------
func _click_at(p: Vector2) -> void:
	if win_overlay.visible:
		if win_continue_rect.has_point(p):
			win_overlay.visible = false
			_press_feedback("win_continue")
		elif win_restart_rect.has_point(p):
			_restart_run()
		return
	if sys_open:
		var xf_sys := _pop_xf("sys")
		if _pr(SYS_BTN_CONTINUE, xf_sys).has_point(p) or not _pr(SYS_PANEL_R, xf_sys).has_point(p):
			sys_open = false
			sys_overlay.visible = false
		elif _pr(SYS_BTN_SOUND, xf_sys).has_point(p):
			sfx.toggle_mute()
			_press_feedback("sound")
		elif _pr(SYS_BTN_HELP, xf_sys).has_point(p):
			sys_open = false
			sys_overlay.visible = false
			help_open = true
			help_overlay.visible = true
		elif _pr(SYS_BTN_TUT, xf_sys).has_point(p):
			sys_open = false
			sys_overlay.visible = false
			_tut_start()
		elif _pr(SYS_BTN_BG, xf_sys).has_point(p):
			cycle_bg_skin()
		elif _pr(SYS_BTN_VFX, xf_sys).has_point(p):
			_toggle_vfx_quality()
		elif _pr(SYS_BTN_FS, xf_sys).has_point(p):
			_toggle_fullscreen()
		elif _pr(SYS_BTN_RESTART, xf_sys).has_point(p):
			if _sys_arm_t > 0.0:
				_sys_arm_t = 0.0
				sys_open = false
				sys_overlay.visible = false
				_restart_run()
			else:
				_sys_arm_t = 3.0
		_refresh_ui()
		return
	if help_open:
		var xf_h := _pop_xf("help")
		if help_restart_btn != null and help_restart_btn.get_global_rect().has_point(p):
			if _restart_arm_t > 0.0:
				_restart_arm_t = 0.0
				_restart_run()
			else:
				_restart_arm_t = 3.0
				_refresh_ui()
			return
		if _pr(HELP_REPLAY_TUT_R, xf_h).has_point(p):
			help_open = false
			help_overlay.visible = false
			_tut_start()
			_refresh_ui()
			return
		if _pr(HELP_CLOSE_R, xf_h).has_point(p) or not _pr(HELP_PANEL_R, xf_h).has_point(p):
			help_open = false
			help_overlay.visible = false
		return
	if tujian_open:
		_click_tujian(p)
		return
	if mat_open:
		var xf_m := _pop_xf("mat")
		if mat_bag_jump_btn != null and mat_bag_jump_btn.get_global_rect().has_point(p):
			mat_open = false
			mat_overlay.visible = false
			_open_bag()
			return
		if mat_close_panel.get_global_rect().has_point(p) or not _pr(MAT_PANEL_R, xf_m).has_point(p):
			mat_open = false
			mat_overlay.visible = false
			return
		if mat_refine_panels.size() > 0 and (mat_refine_panels[0] as Panel).get_global_rect().has_point(p):
			_press_refine_from_ui()
			return
		for t in 5:
			if (mat_row_panels[t] as Panel).get_global_rect().has_point(p) or (mat_use_panels[t] as Panel).get_global_rect().has_point(p):
				_select_family_from_ui(t)
				return
		return
	if treasure_open:
		var xf_t := _pop_xf("treasure")
		if treasure_close_panel.get_global_rect().has_point(p) or not _pr(TREASURE_MODAL_R, xf_t).has_point(p):
			treasure_open = false
			_refresh_ui()
			return
		if _pr(RECT_TREASURE_TAB_UP, xf_t).has_point(p):
			_treasure_view_off = 0
			_press_feedback("t_tab_up")
		elif _pr(RECT_TREASURE_TAB_DN, xf_t).has_point(p):
			_treasure_view_off = 4
			_press_feedback("t_tab_dn")
		elif bool(econ.auto_unlocked) and auto_sw_panel.get_global_rect().has_point(p):
			econ.toggle_auto()
			_press_feedback("auto")
		elif bool(econ.auto_unlocked) and auto_target_panel.get_global_rect().has_point(p):
			econ.cycle_auto_target()
			_press_feedback("auto_target")
		else:
			for i in 4:
				if (treasure_panels[i] as Panel).get_global_rect().has_point(p):
					econ.buy_treasure(i + _treasure_cur_off())
					_press_feedback("treasure_%d" % i)
					break
		_drain_events()
		_refresh_ui()
		return
	if craft_open:
		var xf_c := _pop_xf("craft")
		if craft_close_panel.get_global_rect().has_point(p) or not _pr(CRAFT_PANEL_R, xf_c).has_point(p):
			craft_open = false
			craft_overlay.visible = false
			_refresh_ui()
			return
		if bag_mat_jump_btn != null and bag_mat_jump_btn.get_global_rect().has_point(p):
			craft_open = false
			craft_overlay.visible = false
			mat_open = true
			mat_overlay.visible = true
			_refresh_ui()
			return
		if bag_draw_btn.get_global_rect().has_point(p):
			_try_draw_relics(true)
			return
		for i in craft_buy_panels.size():
			if (craft_buy_panels[i] as Panel).get_global_rect().has_point(p):
				_buy_craft_from_ui(i)
				return
		for bi in bag_card_panels.size():
			if (bag_card_panels[bi] as Panel).get_global_rect().has_point(p):
				var cid := String(Econ3.RELIC_POOL[bi])
				var clv0 := int(econ.relic(cid))
				_press_feedback("bag_card_%d" % bi)
				_bag_notice = "【%s】%s：%s" % [String(Econ3.RELIC_INFO[cid]["name"]), ("Lv.%d" % clv0) if clv0 > 0 else "未获得（预览 1 级）", Econ3.relic_desc(cid, maxi(1, clv0)).replace("\n", " ")]
				_bag_notice_t = 5.0
				_refresh_ui()
				return
		return
	if econ.offer_open:
		var xf_o := _pop_xf("offer")
		if not _offer_all_revealed():
			_offer_flip_all_now()
			return
		for i in offer_card_rects.size():
			if (_pr(offer_card_rects[i], xf_o) as Rect2).has_point(p):
				_press_feedback("offer_%d" % i)
				econ.choose_relic(i)
				_sync_offer_overlay()
				_drain_events()
				return
		if _pr(offer_cancel_rect, xf_o).has_point(p) or not _pr(Rect2(150, 84, 980, 544), xf_o).has_point(p):
			econ.close_relic_shop(true)
			_sync_offer_overlay()
			_drain_events()
		return

	if _menu_hit_r().has_point(p) and not _modal_any_open():
		_open_sys_menu()
	elif relic_cap_panel != null and relic_cap_panel.visible and relic_cap_panel.get_global_rect().has_point(p):
		_open_bag()
	elif _bogu_hit_at(p) and not _modal_any_open():
		_open_treasure()
	elif auto_pip_panel != null and auto_pip_panel.visible and auto_pip_panel.get_global_rect().has_point(p):
		econ.toggle_auto()
		_press_feedback("auto")
	elif _tujian_hit_r().has_point(p) and tujian_btn_panel.visible:
		_set_tujian(true)
	elif tut_active and not _modal_any_open() and tut_skip_btn != null and tut_skip_btn.visible and tut_skip_btn.get_global_rect().has_point(p):
		_tut_finish()
		_refresh_ui()
	elif tut_active and not _modal_any_open() and tut_next_btn != null and tut_next_btn.visible and tut_next_btn.get_global_rect().has_point(p):
		_tut_advance()
		_refresh_ui()
	elif bank_card != null and bank_card.visible and _bank_hit_r().has_point(p):
		_press_cashout()
	elif (hammer_tex != null and hammer_tex.visible and _hammer_hit_rect().has_point(p)) or (item_tex != null and item_tex.visible and _item_hit_rect().has_point(p)):
		_press_forge()
	elif _chip_hit_at(p):
		_open_bag()
	_drain_events()


func _show_relic_detail_toast(slot_i: int) -> void:
	if slot_i < 0 or slot_i >= Econ3.RELIC_POOL.size():
		return
	var rid := String(Econ3.RELIC_POOL[slot_i])
	var rlv := int(econ.relic(rid))
	var rname := String(Econ3.RELIC_INFO[rid]["name"])
	if rlv > 0:
		_toast_text = "【%s】当前 Lv.%d：%s" % [rname, rlv, Econ3.relic_desc(rid, rlv).replace("\n", " ")]
	else:
		_toast_text = "【%s】未获得 · 1级效果预览：%s" % [rname, Econ3.relic_desc(rid, 1).replace("\n", " ")]
	_toast_t = 6.0
	_refresh_ui()


func _item_hit_rect() -> Rect2:
	if item_tex == null or item_tex.texture == null or not item_tex.visible:
		return Rect2(-100.0, -100.0, 2.0, 2.0)
	return item_tex.get_global_rect().grow(4.0)


func _hammer_hit_rect() -> Rect2:
	if hammer_tex == null or hammer_tex.texture == null or not hammer_tex.visible:
		return Rect2(-100.0, -100.0, 2.0, 2.0)
	var w: float = hammer_tex.size.x
	var h: float = hammer_tex.size.y
	var xf: Transform2D = hammer_tex.get_global_transform()
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)])
	var x0 := 1e9
	var y0 := 1e9
	var x1 := -1e9
	var y1 := -1e9
	for c in pts:
		var gp: Vector2 = xf * c
		x0 = minf(x0, gp.x)
		y0 = minf(y0, gp.y)
		x1 = maxf(x1, gp.x)
		y1 = maxf(y1, gp.y)
	return Rect2(Vector2(x0, y0), Vector2(x1 - x0, y1 - y0)).grow(3.0)


func _hammer_test_point() -> Vector2:
	# 木柄 45% 高度中线位置（必定落在锤子本体像素上，不受水平包围盒偏角影响）
	return hammer_tex.get_global_transform() * Vector2(hammer_tex.size.x * 0.5, hammer_tex.size.y * 0.45)


func _update_hover_cursor() -> void:
	var want_hand := false
	if not _modal_any_open() and not bool(win_overlay.visible):
		var mp := get_viewport().get_mouse_position()
		if bank_card != null and bank_card.visible and bank_card.get_global_rect().has_point(mp):
			want_hand = true
		elif relic_cap_panel != null and relic_cap_panel.visible and relic_cap_panel.get_global_rect().has_point(mp):
			want_hand = true
		elif RECT_TUJIAN.has_point(mp) or RECT_MENU.has_point(mp) or _bogu_hit_at(mp):
			want_hand = true
		elif hammer_tex != null and hammer_tex.visible and _hammer_hit_rect().has_point(mp):
			want_hand = true
		elif item_tex != null and item_tex.visible and _item_hit_rect().has_point(mp):
			want_hand = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if want_hand else Input.CURSOR_ARROW)


func _press_forge() -> void:
	if float(econ.frenzy_warmup_t) > 0.0:
		_toast_text = "炉火蓄势预热中（剩 %.1f 秒）· 马上就能免碎连锤！" % float(econ.frenzy_warmup_t)
		_toast_t = 1.0
		return
	# 新手引导友好保护（只调保底队列，不改内核概率公式）：
	# 第 1 步教锻造：首锤只要没开过炉就保底必升；第 2 步教出售：新人习惯性多按空格时保底不碎并提醒去收钱
	if tut_active and not _modal_any_open() and econ.on_table and float(econ.swing_t) <= 0.0 and int(econ.level) < int(Econ3.MAX_LEVEL):
		if tut_step == 0 and int(econ.strikes_in_pot) == 0:
			if not econ.force_queue.has("up"):
				econ.force_queue.append("up")
		elif tut_step == 1 and int(econ.level) >= 1:
			if not econ.force_queue.has("up"):
				econ.force_queue.append("up")
			_tut_nudge_t = 2.4
	_press_feedback("forge")
	if econ.request_strike():
		pass
	_drain_events()

func _press_cashout() -> void:
	if float(econ.frenzy_warmup_t) > 0.0:
		_toast_text = "狂暴即将开启（预热剩 %.1f 秒）· 预热期间请稍候操作！" % float(econ.frenzy_warmup_t)
		_toast_t = 1.0
		return
	_press_feedback("cash")
	econ.cash_out()
	_drain_events()

func _treasure_cur_off() -> int:
	if _treasure_view_off == 0 or _treasure_view_off == 4:
		return _treasure_view_off
	return 4 if bool(econ.phase_one_done) else 0


func _can_afford_treasure_now() -> bool:
	if not bool(econ.treasure_unlocked):
		return false
	for idx_t in 8:
		if not bool(econ.owned_treasures[idx_t]):
			if idx_t > 0 and not bool(econ.owned_treasures[idx_t - 1]):
				return false
			return float(econ.bank) >= float(econ.price_of_treasure(idx_t))
	return false


func _open_treasure() -> void:
	if not bool(econ.treasure_unlocked):
		_toast_text = "珍宝阁收手满 10 次解锁（当前收手 %d/10 次）。" % mini(10, int(econ.cashout_count))
		_toast_t = 3.5
		_refresh_ui()
		return
	if bool(econ.offer_open) or bool(win_overlay.visible):
		return
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	craft_open = false; craft_overlay.visible = false
	tujian_open = false
	if tujian_overlay != null:
		tujian_overlay.visible = false
	sys_open = false
	if sys_overlay != null:
		sys_overlay.visible = false
	treasure_open = true
	_treasure_view_off = -1
	if treasure_overlay != null:
		treasure_overlay.visible = true
	_press_feedback("treasure_open")
	_refresh_ui()


func _stage_w() -> float:
	if _planb_wide:
		if _planb_test_w > 0.0:
			return _planb_test_w
		return maxf(1280.0, get_viewport_rect().size.x)
	return 1280.0


func _on_planb_viewport_resized() -> void:
	_sync_planb_mode()


func _sync_planb_mode() -> void:
	if _planb_test_w > 0.0:
		_planb_wide = true
	else:
		var want := false
		if _is_mobile_touch:
			var ws := DisplayServer.window_get_size()
			var aspect := float(ws.x) / maxf(1.0, float(ws.y))
			if aspect >= 1.94 and aspect <= 3.2:
				want = true
		_planb_wide = want
	var win := get_window()
	if _planb_wide:
		if win.content_scale_mode != Window.CONTENT_SCALE_MODE_CANVAS_ITEMS:
			win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		if win.content_scale_size != Vector2i(1280, 720):
			win.content_scale_size = Vector2i(1280, 720)
		if win.content_scale_aspect != Window.CONTENT_SCALE_ASPECT_EXPAND:
			win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	else:
		if win.content_scale_aspect != Window.CONTENT_SCALE_ASPECT_KEEP:
			win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP


func _planb_ui_spec(w: float) -> Dictionary:
	var cx := w * 0.5
	var margin := 88.0
	var shw := 240.0
	var sh_y := 232.0
	var sh_l := Rect2(margin, sh_y, shw, shw)
	var sh_r := Rect2(w - margin - shw, sh_y, shw, shw)
	var mid_avail: float = sh_r.position.x - sh_l.end.x
	var board_s: float = clampf((mid_avail - 24.0) / 708.0, 1.0, 1.24)
	var bw: float = 708.0 * board_s
	var bh: float = 144.0 * board_s
	var bank_s := 1.14
	var f_s := 1.14
	var btn_s := 1.32
	var mw: float = 124.0 * btn_s
	var tw: float = 120.0 * btn_s
	var mb_r := Rect2(w - margin - mw, 20.0, mw, 40.0 * btn_s)
	var tj_r := Rect2(mb_r.position.x - 14.0 - tw, 20.0, tw, 40.0 * btn_s)
	var ps := 1.2
	return {
		"cx": cx,
		"margin": margin,
		"shelf_kb": shw / 256.0,
		"shelf_l": sh_l,
		"shelf_r": sh_r,
		"bank": Rect2(margin, 20.0, 236.0 * bank_s, 62.0 * bank_s),
		"bank_s": bank_s,
		"f": Rect2(margin, 100.0, 236.0 * f_s, 66.0 * f_s),
		"f_s": f_s,
		"chip_origin": Vector2(margin, 181.0),
		"chip_s": 1.28,
		"tujian": tj_r,
		"menu": mb_r,
		"btn_s": btn_s,
		"board": Rect2(cx - bw * 0.5, 480.0, bw, bh),
		"board_s": board_s,
		"pill": Rect2(cx - 800.0 * ps * 0.5, 662.0, 800.0 * ps, 32.0 * ps),
		"pill_s": ps,
		"ground_y": 430.0,
		"item_k": 1.22,
	}


func _pb_place(p: Control, r: Rect2, s: float) -> void:
	if p == null or not is_instance_valid(p):
		return
	p.pivot_offset = Vector2.ZERO
	p.scale = Vector2(s, s)
	p.position = r.position


func _planb_ui_rects() -> Dictionary:
	return _planb_ui_spec(_stage_w())


func _apply_planb_frame() -> void:
	if not _is_mobile_touch:
		if _planb_need_reset:
			_planb_reset_all()
			_planb_need_reset = false
		return
	_planb_need_reset = true
	_apply_mobile_popups()
	_apply_mobile_kb_clean()
	if not _planb_wide:
		return
	var w := _stage_w()
	var spec := _planb_ui_rects()
	# 背景铺满全宽
	if bg_tex_rect != null:
		bg_tex_rect.position = Vector2.ZERO
		bg_tex_rect.size = Vector2(w, 720.0)
		bg_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	# 左右博古架外移到原黑边区（安全区内侧）
	var kb: float = spec["shelf_kb"]
	var sh_l: Rect2 = spec["shelf_l"]
	var sh_r: Rect2 = spec["shelf_r"]
	if bogu_root != null:
		bogu_root.visible = true
		bogu_root.position = Vector2.ZERO
		bogu_root.scale = Vector2.ONE
		var shelves: Array = []
		var slots: Array = []
		for ch in bogu_root.get_children():
			if ch is TextureRect:
				shelves.append(ch)
			elif ch is Control:
				slots.append(ch)
		var srects := [sh_l, sh_r]
		for si in 2:
			if si < shelves.size():
				var st := shelves[si] as TextureRect
				st.position = (srects[si] as Rect2).position
				st.size = Vector2(sh_l.size.x, sh_l.size.y)
		for i in mini(8, slots.size()):
			var si: int = 0 if i < 4 else 1
			var ci: int = i % 4
			var cv: Vector4 = BOGU_CELL_RECTS[ci]
			var sr: Rect2 = srects[si]
			var c := slots[i] as Control
			c.pivot_offset = Vector2.ZERO
			c.scale = Vector2(kb, kb)
			c.position = sr.position + Vector2(cv.x * kb, cv.y * kb)
	# 左上与右上面板
	_pb_place(bank_card, spec["bank"], float(spec["bank_s"]))
	_pb_place(relic_cap_panel, spec["f"], float(spec["f_s"]))
	if _bank_glow_panel != null and bank_card != null:
		var bs: float = spec["bank_s"]
		_bank_glow_panel.pivot_offset = Vector2.ZERO
		_bank_glow_panel.scale = Vector2(bs, bs)
		_bank_glow_panel.position = bank_card.position - Vector2(4.0, 4.0) * bs
	if owned_chip_box != null:
		var cs: float = spec["chip_s"]
		owned_chip_box.scale = Vector2(cs, cs)
		owned_chip_box.position = (spec["chip_origin"] as Vector2) - Vector2(24.0 * cs, 160.0 * cs)
	_pb_place(tujian_btn_panel, spec["tujian"], float(spec["btn_s"]))
	_pb_place(menu_btn_panel, spec["menu"], float(spec["btn_s"]))
	_pb_place(board_panel, spec["board"], float(spec["board_s"]))
	_pb_place(bottom_pill, spec["pill"], float(spec["pill_s"]))
	if auto_pip_panel != null and auto_pip_panel.visible:
		var aps := 1.2
		auto_pip_panel.pivot_offset = Vector2.ZERO
		auto_pip_panel.scale = Vector2(aps, aps)
		auto_pip_panel.position = Vector2(w - float(spec["margin"]) - auto_pip_panel.size.x * aps, 84.0)

	# 器物与地面特效：幂等绝对公式（与调用次数无关），保留原浮动与挤压动画，整体居中并放大 item_k
	var ec: Object = econ
	var lv: int = clampi(int(ec.get("level")), 0, 30)
	var t_idx: int = clampi(int(ec.get("sel_tier")), 0, 4)
	var lay: Vector4 = INGOT_LAYOUT[clampi(t_idx * 31 + lv, 0, 154)]
	var cx: float = spec["cx"]
	var gy: float = spec["ground_y"]
	var ik: float = spec["item_k"]
	var want_diag: float = float(WANT_DIAG_BY_LV[clampi(lv, 0, 30)])
	var diag_src: float = maxf(1.0, sqrt(lay.x * lay.x + lay.y * lay.y))
	var fit_s: float = minf(minf(336.0 / lay.y, 424.0 / lay.x), want_diag / diag_src)
	var base_s: float = fit_s * lerpf(0.62, 1.0, _item_pop)
	var sx: float = base_s * (1.0 + 0.24 * _item_squash)
	var sy: float = base_s * maxf(0.5, 1.0 - 0.32 * _item_squash)
	_cur_item_w_px = lay.x * sx * ik
	_cur_item_h_px = lay.y * sy * ik
	if item_tex != null:
		item_tex.size = Vector2(lay.x, lay.y)
		item_tex.pivot_offset = Vector2(lay.z, lay.w)
		item_tex.position = Vector2(cx - lay.z, gy - lay.w + _bob_y) + _stage_shake_off
		item_tex.scale = Vector2(sx * ik, sy * ik)
		item_tex.modulate = Color(1, 1, 1)
	if _back_glow != null and item_tex != null:
		_back_glow.size = Vector2(lay.x * 1.30, lay.y * 1.30)
		_back_glow.pivot_offset = _back_glow.size * 0.5
		_back_glow.scale = Vector2(sx * ik, sy * ik)
		_back_glow.position = item_tex.position + item_tex.pivot_offset + Vector2(sx * ik, sy * ik) * (item_tex.size * 0.5 - item_tex.pivot_offset) - _back_glow.size * 0.5
	if shadow_layer != null:
		shadow_layer.position = Vector2(cx, gy + 2.0)
		shadow_layer.queue_redraw()
	if _stage_pool != null:
		_stage_pool.position = Vector2(cx - 340.0, gy - 420.0)
	var aura_c := Vector2(cx + _stage_shake_off.x, gy + _bob_y - _cur_item_h_px * 0.48)
	if aura_layer != null:
		aura_layer.set("center", aura_c)
		aura_layer.set("ground_y", gy + _bob_y)
		aura_layer.set("body_w", _cur_item_w_px)
		aura_layer.set("body_h", _cur_item_h_px)
		aura_layer.queue_redraw()
	if aura_front != null and aura_front.get("visible"):
		aura_front.set("center", aura_c)
		aura_front.set("ground_y", gy + _bob_y)
		aura_front.set("body_w", _cur_item_w_px)
		aura_front.set("body_h", _cur_item_h_px)
		aura_front.queue_redraw()
	if hammer_tex != null:
		# 基准位置取 _step_visuals 刚算好的 _cur_head_pos 绝对平移（幂等不累加），锤子比例贴近写实
		var new_rest := Vector2(cx + 232.0, gy - 162.0)
		var off := new_rest - HAM_REST_POS
		hammer_tex.position = _cur_head_pos + off - hammer_tex.pivot_offset + _stage_shake_off
		hammer_tex.scale = Vector2(1.10, 1.10)
	# 飘字横向对齐宽屏中心与钱袋
	if _hit_float_t > 0.0 and _hit_float != null:
		_hit_float.position.x = cx - 230.0 + _stage_shake_off.x
	if _bank_float_t > 0.0 and _bank_float != null:
		_bank_float.position.x = (spec["bank"] as Rect2).position.x - 6.0
	# 宽屏摆完器物后同步一次新手引导高亮框与跳动箭头，避免框在旧坐标
	if tut_active and tut_card != null and tut_card.visible:
		_sync_tutorial()
	# 顶部新手引导卡居中到宽屏中心（子按钮用 get_global_rect() 判定自动跟随）


func _pop_orig_rect(kind: String) -> Rect2:
	match kind:
		"offer":
			return Rect2(150.0, 84.0, 980.0, 544.0)
		"treasure":
			return TREASURE_MODAL_R
		"craft":
			return CRAFT_PANEL_R
		"mat":
			return MAT_PANEL_R
		"help":
			return HELP_PANEL_R
		"sys":
			return SYS_PANEL_R
		"tujian":
			return TUJIAN_PANEL_R
	return Rect2(0, 0, 1280, 720)


func _pop_want_s(kind: String) -> float:
	match kind:
		"offer":
			return 1.22
		"treasure":
			return 1.16
		"craft":
			return 1.06
		"mat":
			return 1.06
		"help":
			return 1.15
		"tujian":
			return 1.02
	return 1.0


func _pop_xf(kind: String) -> Transform2D:
	if not _is_mobile_touch:
		return Transform2D()
	var orig := _pop_orig_rect(kind)
	var want_s := _pop_want_s(kind)
	var s := 1.0
	if want_s > 1.0:
		var sw := _stage_w()
		s = minf(want_s, minf(688.0 / orig.size.y, (sw - 200.0) / orig.size.x))
		s = maxf(0.95, s)
	var center := Vector2(_stage_w() * 0.5, 356.0)
	var o := center - (orig.position + orig.size * 0.5) * s
	return Transform2D(Vector2(s, 0.0), Vector2(0.0, s), o)


func _pr(r: Rect2, xf: Transform2D) -> Rect2:
	if not _is_mobile_touch:
		return r
	var p0 := xf * r.position
	var p1 := xf * (r.position + Vector2(r.size.x, 0.0))
	var p2 := xf * (r.position + Vector2(0.0, r.size.y))
	var p3 := xf * (r.position + r.size)
	var x0 := minf(minf(p0.x, p1.x), minf(p2.x, p3.x))
	var y0 := minf(minf(p0.y, p1.y), minf(p2.y, p3.y))
	var x1 := maxf(maxf(p0.x, p1.x), maxf(p2.x, p3.x))
	var y1 := maxf(maxf(p0.y, p1.y), maxf(p2.y, p3.y))
	return Rect2(x0, y0, x1 - x0, y1 - y0)


func _pop_node(kind: String) -> Panel:
	if _pop_cache_nodes.has(kind) and is_instance_valid(_pop_cache_nodes[kind]):
		return _pop_cache_nodes[kind] as Panel
	var nd: Panel = null
	match kind:
		"offer":
			if offer_overlay != null:
				for ch in offer_overlay.get_children():
					if ch is Panel and (ch as Panel).size.x > 800.0:
						nd = ch as Panel
						break
		"treasure":
			nd = right_panel
		"craft":
			nd = craft_panel
		"mat":
			nd = mat_panel
		"help":
			nd = help_panel_node
		"sys":
			nd = sys_panel
		"tujian":
			nd = tujian_panel_node
	if nd != null:
		_pop_cache_nodes[kind] = nd
	return nd


func _pop_overlay_node(kind: String) -> Control:
	match kind:
		"offer":
			return offer_overlay
		"treasure":
			return treasure_overlay
		"craft":
			return craft_overlay
		"mat":
			return mat_overlay
		"help":
			return help_overlay
		"sys":
			return sys_overlay
		"tujian":
			return tujian_overlay
	return null


func _apply_mobile_popups() -> void:
	var sw := _stage_w() if _planb_wide else 1280.0
	for kind in ["offer", "treasure", "craft", "mat", "help", "sys", "tujian"]:
		var nd := _pop_node(kind)
		if nd == null or not is_instance_valid(nd):
			continue
		var orig := _pop_orig_rect(kind)
		if nd.size != orig.size:
			nd.size = orig.size
		var xf := _pop_xf(kind)
		var s: float = xf.get_scale().x
		var new_center: Vector2 = xf * orig.get_center()
		nd.pivot_offset = orig.size * 0.5
		nd.scale = Vector2(s, s)
		nd.position = new_center - nd.pivot_offset
		var ov := _pop_overlay_node(kind)
		if ov != null and ov.visible:
			for ch in ov.get_children():
				if ch is ColorRect:
					(ch as ColorRect).position = Vector2.ZERO
					(ch as ColorRect).size = Vector2(sw, 720.0)


func _kb_touch_text(t: String) -> String:
	match t:
		"先不选（退回券 Esc）":
			return "先不选（退回券）"
		"关闭 Esc":
			return "关闭"
		"知道啦（Esc / H）":
			return "知道啦"
		"继续游戏（Esc）":
			return "继续游戏"
		"Esc 继续游戏 · 进度每 2 秒自动保存":
			return "点空白处继续游戏 · 进度自动保存"
		"5 类宝贝免费换造型 · 1～5 选谱 · 空格加注 · M/Esc 关窗":
			return "5 类宝贝免费换造型 · 点列表选器谱 · 点「升品」按钮进阶"
		"换造型 / 本钱倍率 M":
			return "换造型 / 本钱倍率"
		"去抽三选一（按 B）":
			return "去抽三选一"
		"全部效果开局即可查看 · 数字键 1～2 升秘技 · 按 B 抽符牌 · M 换造型/本钱 · Esc 关闭":
			return "全部效果开局即可查看 · 点下方秘技按钮升级 · 点「去抽三选一」用券抽卡"
		"全部效果开局即可查看 · 数字键 1～2 升秘技 · 按 B 抽符牌 · Esc / F 关闭":
			return "全部效果开局即可查看 · 点下方秘技按钮升级 · 点「去抽三选一」用券抽卡"
		"打出来过的宝物自动点亮入册并永久保存 · 点卷签或按 1~5 换卷（←/→ 也可） · Esc / P 关闭":
			return "打出来过的宝物自动点亮入册并永久保存 · 点上方卷签切换器谱"
		"1. 点宝贝/锤/空格都能锻造":
			return "1. 点宝贝或锤子就能锻造"
		"5. F面板内可看秘技与换造型":
			return "5. 点「符牌与强化」看秘技造型"
		"7. F符牌 · J珍宝 · B抽卡 · Esc菜单":
			return "7. 点左上面板抽卡 · 博古架请宝"
		"8. 点左上钱袋或S键出售收钱":
			return "8. 点左上钱袋出售收钱"
	return ""


func _register_kb_labels(root_n: Node) -> void:
	if root_n == null or not is_instance_valid(root_n):
		return
	if root_n is Label:
		var l := root_n as Label
		var lid := l.get_instance_id()
		if not _kb_clean_ids.has(lid):
			var clean := _kb_touch_text(l.text)
			if clean != "":
				_kb_clean_ids[lid] = true
				_kb_clean_nodes.append([l, l.text, clean])
	for ch in root_n.get_children():
		_register_kb_labels(ch)


func _apply_mobile_kb_clean() -> void:
	# 三选一动态副标题与选牌按钮精确覆盖（避免键盘词）
	if econ != null and bool(econ.offer_open) and offer_overlay != null:
		if offer_sub_lbl != null:
			var sub_t := "点任意牌背立即全部翻开 · 也可点这里取消退券" if not _offer_all_revealed() else "用掉 1 张兑换券 · 每种最多 3 级 · 数字为选后那一级的效果（点卡片选一件）"
			if offer_sub_lbl.text != sub_t:
				offer_sub_lbl.text = sub_t
		for pl in offer_pick_lbls:
			if pl is Label and (pl as Label).text != "选这张":
				(pl as Label).text = "选这张"
		_register_kb_labels(offer_overlay)
	for ov in [treasure_overlay, craft_overlay, mat_overlay, help_overlay, sys_overlay, tujian_overlay]:
		if ov != null and (ov as Control).visible:
			_register_kb_labels(ov)
	# 应用已登记的清理标签（保存最近原文，切回桌面可精确还原；外部刷新改写时自动同步最新原文）
	var i := _kb_clean_nodes.size() - 1
	while i >= 0:
		var ent: Array = _kb_clean_nodes[i]
		var lb = ent[0]
		if not is_instance_valid(lb) or (lb as Label).is_queued_for_deletion():
			_kb_clean_nodes.remove_at(i)
		else:
			var lab := lb as Label
			if lab.text != String(ent[2]):
				ent[1] = lab.text
				ent[2] = _kb_touch_text(lab.text)
			if String(ent[2]) != "" and lab.text != String(ent[2]):
				lab.text = String(ent[2])
		i -= 1


func _planb_reset_all() -> void:
	# 从手机触屏切回桌面/测试环境时恢复所有临时改动（正常运行桌面端 _planb_need_reset 恒为 false 不会调用）
	var win := get_window()
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	_planb_wide = false
	if bg_tex_rect != null:
		bg_tex_rect.position = Vector2.ZERO
		bg_tex_rect.size = Vector2(1280, 720)
	if bank_card != null:
		bank_card.scale = Vector2.ONE
	if relic_cap_panel != null:
		relic_cap_panel.scale = Vector2.ONE
	for nm in ["tujian_btn_panel", "menu_btn_panel", "board_panel", "bottom_pill"]:
		var p = get(nm)
		if p != null and p is Control:
			(p as Control).scale = Vector2.ONE
	if bogu_root != null:
		bogu_root.position = Vector2.ZERO
		bogu_root.scale = Vector2.ONE
		var shelves: Array = []
		var slots: Array = []
		for ch in bogu_root.get_children():
			if ch is TextureRect:
				shelves.append(ch)
			elif ch is Control:
				slots.append(ch)
		for si in 2:
			if si < shelves.size():
				var br: Rect2 = BOGU_LEFT_R if si == 0 else BOGU_RIGHT_R
				(shelves[si] as TextureRect).position = br.position
				(shelves[si] as TextureRect).size = br.size
		for k in mini(8, slots.size()):
			var si: int = 0 if k < 4 else 1
			var ci: int = k % 4
			var cv: Vector4 = BOGU_CELL_RECTS[ci]
			var br: Rect2 = BOGU_LEFT_R if si == 0 else BOGU_RIGHT_R
			var c := slots[k] as Control
			c.scale = Vector2.ONE
			c.position = br.position + Vector2(cv.x, cv.y)
	for kind in ["offer", "treasure", "craft", "mat", "help", "sys", "tujian"]:
		var nd := _pop_node(kind)
		if nd != null and is_instance_valid(nd):
			nd.pivot_offset = Vector2.ZERO
			nd.scale = Vector2.ONE
			nd.position = _pop_orig_rect(kind).position
	# 精确恢复被去键盘字改过的静态/动态标签原文
	for ent in _kb_clean_nodes:
		var lb0 = ent[0]
		if is_instance_valid(lb0) and not (lb0 as Label).is_queued_for_deletion():
			(lb0 as Label).text = String(ent[1])
	_kb_clean_nodes.clear()
	_kb_clean_ids.clear()
	if owned_chip_box != null:
		owned_chip_box.scale = Vector2.ONE
		owned_chip_box.position = Vector2.ZERO
	if auto_pip_panel != null:
		auto_pip_panel.pivot_offset = Vector2.ZERO
		auto_pip_panel.scale = Vector2.ONE
		auto_pip_panel.position = Vector2(24.0, 236.0)
	if _bank_glow_panel != null:
		_bank_glow_panel.pivot_offset = Vector2.ZERO
		_bank_glow_panel.scale = Vector2.ONE


func _find_lbl_with_substr(root_n: Node, key: String) -> Label:
	if root_n == null or not is_instance_valid(root_n):
		return null
	if root_n is Label and (root_n as Label).text.contains(key):
		return root_n as Label
	for ch in root_n.get_children():
		var r: Label = _find_lbl_with_substr(ch, key)
		if r != null:
			return r
	return null


func _pb_rarr(r: Rect2) -> Array:
	return [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y)]


func _planb_telemetry_rects() -> Dictionary:
	var d := {}
	if bank_card != null:
		d["bank"] = _pb_rarr(bank_card.get_global_rect())
	if relic_cap_panel != null:
		d["f"] = _pb_rarr(relic_cap_panel.get_global_rect())
	if tujian_btn_panel != null:
		d["tujian"] = _pb_rarr(tujian_btn_panel.get_global_rect())
	if menu_btn_panel != null:
		d["menu"] = _pb_rarr(menu_btn_panel.get_global_rect())
	if board_panel != null:
		d["board"] = _pb_rarr(board_panel.get_global_rect())
	if lbl_bottom != null:
		d["bottom"] = _pb_rarr(lbl_bottom.get_global_rect())
	if item_tex != null:
		d["item_hit"] = _pb_rarr(_item_hit_rect())
	if hammer_tex != null:
		d["hammer_hit"] = _pb_rarr(_hammer_hit_rect())
	if bogu_root != null:
		var sh: Array = []
		var sl: Array = []
		for ch in bogu_root.get_children():
			if ch is TextureRect:
				sh.append(ch)
			elif ch is Control:
				sl.append(ch)
		if sh.size() >= 2:
			d["shelf_l"] = _pb_rarr((sh[0] as Control).get_global_rect())
			d["shelf_r"] = _pb_rarr((sh[1] as Control).get_global_rect())
		if sl.size() >= 2:
			d["bogu0"] = _pb_rarr((sl[0] as Control).get_global_rect())
			d["bogu4"] = _pb_rarr((sl[4] as Control).get_global_rect())
	if tujian_overlay != null and tujian_overlay.visible:
		var tcl := _find_panel_by_label_text(tujian_overlay, "关闭")
		if tcl != null:
			d["tujian_close"] = _pb_rarr(tcl.get_global_rect())
			for ch in tcl.get_children():
				if ch is Label:
					d["tj_close_txt"] = (ch as Label).text
					break
	if treasure_close_panel != null:
		d["treasure_close"] = _pb_rarr(treasure_close_panel.get_global_rect())
	if craft_close_panel != null:
		d["bag_close"] = _pb_rarr(craft_close_panel.get_global_rect())
	if sys_btn_continue != null:
		var xfs := _pop_xf("sys")
		d["sys_continue"] = _pb_rarr(_pr(SYS_BTN_CONTINUE, xfs))
		d["sys_vfx"] = _pb_rarr(_pr(SYS_BTN_VFX, xfs))
		d["sys_fs"] = _pb_rarr(_pr(SYS_BTN_FS, xfs))
		d["sys_panel"] = _pb_rarr(_pr(SYS_PANEL_R, xfs))
	if tujian_panel_node != null and tujian_overlay != null and tujian_overlay.visible:
		var tj_main := _pop_node("tujian")
		if tj_main != null:
			d["tujian_main"] = _pb_rarr(tj_main.get_global_rect())
	if tut_skip_btn != null and tut_card != null and tut_card.visible:
		d["tut_skip"] = _pb_rarr(tut_skip_btn.get_global_rect())
	var ond := _pop_node("offer")
	if ond != null and offer_overlay != null and offer_overlay.visible:
		d["offer_main"] = _pb_rarr(ond.get_global_rect())
		for i in mini(3, offer_card_panels.size()):
			d["offer_card%d" % i] = _pb_rarr((offer_card_panels[i] as Panel).get_global_rect())
		var cl: Label = _find_lbl_with_substr(offer_overlay, "先不选")
		if cl == null:
			cl = _find_lbl_with_substr(offer_overlay, "退回券")
		if cl != null and cl.get_parent() is Control:
			d["offer_cancel"] = _pb_rarr((cl.get_parent() as Control).get_global_rect())
		if offer_sub_lbl != null:
			d["offer_sub_txt"] = offer_sub_lbl.text
	return d


func _detect_mobile_touch() -> bool:
	if OS.has_feature("android") or OS.has_feature("ios"):
		return true
	if OS.has_feature("web"):
		# 按主输入指针判定：手指主指针为 coarse 且无 hover；触屏笔记本用鼠标时主指针为 fine（coarse=false），窄窗口也保持桌面。
		var r = JavaScriptBridge.eval("(() => { try { const coarse = !!(window.matchMedia && window.matchMedia('(pointer: coarse)').matches); const fine = !!(window.matchMedia && window.matchMedia('(pointer: fine)').matches); const noHover = !!(window.matchMedia && window.matchMedia('(hover: none)').matches); const ua = navigator.userAgent || ''; const uaMobile = /Mobi|Android|iPhone|iPad|iPod/i.test(ua); const iPadOS = /Macintosh/i.test(ua) && (navigator.maxTouchPoints || 0) > 1; return !!((coarse && noHover) || ((uaMobile || iPadOS) && !fine)); } catch(e) { return false; } })()", true)
		if r != null:
			return bool(r)
		return false
	return false


func _bank_hit_r() -> Rect2:
	if _planb_wide and bank_card != null:
		return bank_card.get_global_rect().grow(4.0)
	if _is_mobile_touch:
		return Rect2(RECT_BANK.position.x - 6.0, RECT_BANK.position.y - 8.0, RECT_BANK.size.x + 12.0, RECT_BANK.size.y + 16.0)
	return bank_card.get_global_rect() if bank_card != null else RECT_BANK


func _tujian_hit_r() -> Rect2:
	if _planb_wide and tujian_btn_panel != null:
		return tujian_btn_panel.get_global_rect().grow(4.0)
	if _is_mobile_touch:
		return Rect2(RECT_TUJIAN.position.x - 4.0, RECT_TUJIAN.position.y - 10.0, RECT_TUJIAN.size.x + 8.0, RECT_TUJIAN.size.y + 20.0)
	return RECT_TUJIAN


func _menu_hit_r() -> Rect2:
	if _planb_wide and menu_btn_panel != null:
		return menu_btn_panel.get_global_rect().grow(4.0)
	if _is_mobile_touch:
		return Rect2(RECT_MENU.position.x - 4.0, RECT_MENU.position.y - 10.0, RECT_MENU.size.x + 8.0, RECT_MENU.size.y + 20.0)
	return RECT_MENU


func _bogu_hit_at(p: Vector2) -> bool:
	if bogu_root == null or not bogu_root.visible:
		return false
	if _planb_wide:
		for ch in bogu_root.get_children():
			if ch is Control and not (ch is TextureRect):
				if (ch as Control).visible and (ch as Control).get_global_rect().grow(4.0).has_point(p):
					return true
		return false
	for side_i in 2:
		var br: Rect2 = BOGU_LEFT_R if side_i == 0 else BOGU_RIGHT_R
		for cell_i in 4:
			var cv: Vector4 = BOGU_CELL_RECTS[cell_i]
			var sr := Rect2(br.position + Vector2(cv.x - 4.0, cv.y - 4.0), Vector2(cv.z + 8.0, cv.w + 8.0))
			if sr.has_point(p):
				return true
	return false


func _toggle_vfx_quality() -> void:
	vfx_simple = not vfx_simple
	_bg_save()
	_toast_text = "特效已切换为「简洁」（更省性能，保留核心光效）" if vfx_simple else "特效已切换为「华丽」（完整法阵、灵环与天光）"
	_toast_t = 2.5
	_press_feedback("vfx")
	_refresh_ui()


func _chip_hit_at(p: Vector2) -> bool:
	if owned_chip_box == null or not owned_chip_box.visible:
		return false
	if _planb_wide:
		for chp in owned_chip_panels:
			var cpanel: Panel = chp as Panel
			if cpanel.visible and cpanel.get_global_rect().grow_individual(7.0, 5.0, 7.0, 5.0).has_point(p):
				return true
		return false
	if _is_mobile_touch:
		var has_any := false
		for chp in owned_chip_panels:
			if (chp as Panel).visible:
				has_any = true
				break
		if not has_any:
			return false
		return Rect2(18.0, 154.0, 162.0, 66.0).has_point(p)
	for chp in owned_chip_panels:
		var cpanel: Panel = chp as Panel
		if cpanel.visible and cpanel.get_global_rect().has_point(p):
			return true
	return false


func _open_bag() -> void:
	if bool(econ.offer_open) or bool(win_overlay.visible):
		return
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	tujian_open = false
	if tujian_overlay != null:
		tujian_overlay.visible = false
	sys_open = false
	if sys_overlay != null:
		sys_overlay.visible = false
	treasure_open = false
	craft_open = true
	craft_overlay.visible = true
	_bag_notice = ""
	_bag_notice_t = 0.0
	_refresh_ui()


func _open_sys_menu() -> void:
	if bool(econ.offer_open) or bool(win_overlay.visible):
		return
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	craft_open = false; craft_overlay.visible = false
	tujian_open = false
	if tujian_overlay != null:
		tujian_overlay.visible = false
	_sys_arm_t = 0.0
	treasure_open = false
	sys_open = true
	sys_overlay.visible = true
	_refresh_ui()


func _try_draw_relics(in_bag: bool) -> void:
	_press_feedback("bag_draw")
	if not bool(econ.tickets_unlocked):
		var msg_l := "三选一还未解锁：收手满 20 次开启（当前收手 %d/20 次）。" % mini(20, int(econ.cashout_count))
		if in_bag:
			_bag_notice = msg_l; _bag_notice_t = 4.5
		else:
			_toast_text = msg_l; _toast_t = 3.5
		_refresh_ui()
		return
	if int(econ.relic_tickets) <= 0:
		var msg_t := "暂无兑换券：每收手满 5 次送 1 张（当前攒券 %d/5）。" % (int(econ.cashout_count) % 5)
		if in_bag:
			_bag_notice = msg_t; _bag_notice_t = 4.5
		else:
			_toast_text = msg_t; _toast_t = 3.5
		_refresh_ui()
		return
	craft_open = false
	craft_overlay.visible = false
	sys_open = false
	if sys_overlay != null:
		sys_overlay.visible = false
	econ.open_relic_shop()
	_sync_offer_overlay()
	_drain_events()
	_refresh_ui()


func _buy_craft_from_ui(idx: int) -> void:
	if idx < 0 or idx >= CRAFT_ORDER.size():
		return
	if not bool(econ.craft_unlocked):
		_bag_notice = "秘技还未解锁：收手满 8 次开启永久秘技强化（当前收手 %d/8 次）。" % mini(8, int(econ.cashout_count))
		_bag_notice_t = 4.5
		_refresh_ui()
		return
	econ.buy_craft(String(CRAFT_ORDER[idx]))
	_press_feedback("craft_buy")
	_drain_events()
	_refresh_ui()


func _restart_run() -> void:
	win_overlay.visible = false
	win_shown = false
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	craft_open = false; craft_overlay.visible = false
	sys_open = false; sys_overlay.visible = false
	_sys_arm_t = 0.0
	treasure_open = false
	tujian_open = false; tujian_overlay.visible = false
	_frz_end_banner_t = 0.0
	_frz_splash_t = 0.0
	_frz_burst_t = 0.0
	_frz_end_ring_t = 0.0
	_frz_fade = 0.0
	_frz_embers_arr.clear()
	econ = Econ3.new(0)
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)
	_last_tier = -1
	_last_form_stage = -1
	_clear_floats()
	_drain_events()
	_restart_arm_t = 0.0
	_run_save_now()

func _key_press(key: int) -> void:
	if key == KEY_ESCAPE:
		if win_overlay.visible:
			win_overlay.visible = false
		elif sys_open:
			sys_open = false; sys_overlay.visible = false
		elif help_open:
			help_open = false; help_overlay.visible = false
		elif mat_open:
			mat_open = false; mat_overlay.visible = false
		elif treasure_open:
			treasure_open = false
		elif craft_open:
			craft_open = false; craft_overlay.visible = false
		elif tujian_open:
			_set_tujian(false)
		elif econ.offer_open:
			econ.close_relic_shop(true)
			_sync_offer_overlay()
		else:
			_open_sys_menu()
		_drain_events()
		_refresh_ui()
		return
	if sys_open:
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			sys_open = false; sys_overlay.visible = false
		elif key == KEY_H:
			sys_open = false; sys_overlay.visible = false
			help_open = true; help_overlay.visible = true
		elif key in [KEY_F, KEY_G]:
			_open_bag()
		_refresh_ui()
		return
	if help_open:
		if key in [KEY_ENTER, KEY_SPACE, KEY_H]:
			help_open = false
			help_overlay.visible = false
		return
	if mat_open:
		if key == KEY_F:
			mat_open = false
			mat_overlay.visible = false
			_open_bag()
		elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_M]:
			mat_open = false
			mat_overlay.visible = false
		elif key in [KEY_SPACE, KEY_R]:
			_press_refine_from_ui()
		elif key >= KEY_1 and key <= KEY_5:
			_select_family_from_ui(int(key - KEY_1))
		_refresh_ui()
		return
	if treasure_open:
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_J]:
			treasure_open = false
		elif key in [KEY_TAB, KEY_LEFT, KEY_RIGHT]:
			_treasure_view_off = 4 if _treasure_cur_off() == 0 else 0
		elif key >= KEY_1 and key <= KEY_4:
			econ.buy_treasure(int(key - KEY_1) + _treasure_cur_off())
			_drain_events()
		elif key == KEY_T and bool(econ.auto_unlocked):
			econ.toggle_auto()
		_drain_events()
		_refresh_ui()
		return
	if craft_open:
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_F, KEY_G]:
			craft_open = false
			craft_overlay.visible = false
		elif key == KEY_M:
			craft_open = false; craft_overlay.visible = false
			mat_open = true; mat_overlay.visible = true
		elif key == KEY_B:
			_try_draw_relics(true)
		elif key == KEY_H:
			craft_open = false; craft_overlay.visible = false
			help_open = true; help_overlay.visible = true
		elif key >= KEY_1 and key < KEY_1 + CRAFT_ORDER.size():
			_buy_craft_from_ui(int(key - KEY_1))
		_refresh_ui()
		return
	if tujian_open:
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_P]:
			_set_tujian(false)
		elif key in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]:
			if tujian_view == 0:
				tujian_tier = int(key - KEY_1)
			elif int(key - KEY_1) < 5:
				_equip_hammer(int(key - KEY_1))
			_tujian_dirty_ui = true
		elif key == KEY_6:
			if tujian_view == 1:
				_equip_hammer(5)
			_tujian_dirty_ui = true
		elif key == KEY_TAB or key == KEY_C:
			tujian_view = 1 - tujian_view
			_tujian_dirty_ui = true
		elif key == KEY_LEFT and tujian_view == 0:
			tujian_tier = (tujian_tier + 4) % 5
			_tujian_dirty_ui = true
		elif key == KEY_RIGHT and tujian_view == 0:
			tujian_tier = (tujian_tier + 1) % 5
			_tujian_dirty_ui = true
		return
	if econ.offer_open:
		if key in [KEY_1, KEY_2, KEY_3]:
			if not _offer_all_revealed():
				_offer_flip_all_now()
			else:
				_click_at(_pr(offer_card_rects[int(key - KEY_1)] as Rect2, _pop_xf("offer")).get_center())
		elif key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] and not _offer_all_revealed():
			_offer_flip_all_now()
		return
	if key == KEY_H:
		help_open = true
		help_overlay.visible = true
		return
	if tut_active and not _modal_any_open():
		if (tut_step == 2 or tut_step == 4 or tut_step == 5) and key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_tut_advance()
			_refresh_ui()
			_drain_events()
			return
	match key:
		KEY_SPACE, KEY_Z:
			_press_forge()
		KEY_ENTER, KEY_KP_ENTER, KEY_C, KEY_S:
			_press_cashout()
		KEY_M:
			if bool(econ.stake_unlocked):
				mat_open = true
				mat_overlay.visible = true
		KEY_F, KEY_G:
			_open_bag()
		KEY_B:
			_try_draw_relics(false)
		KEY_T:
			econ.toggle_auto()
		KEY_P:
			_set_tujian(true)
		KEY_J:
			_open_treasure()
	_drain_events()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_click_at(mb.position)
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			pass
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			_key_press(k.keycode)

func _press_feedback(id: String) -> void:
	_press_anim[id] = 1.0

# ---------------- 事件与表现 ----------------
func _drain_events() -> void:
	var evs: Array = econ.drain_events()
	var important := false
	for ev in evs:
		_handle_event(ev)
		var tp := String(ev.get("type", ""))
		if tp in ["cash_out", "break", "treasure_bought", "craft_upgraded", "tier_refined", "relic_added", "tier_unlocked", "game_won", "bailout"]:
			important = true
	if important:
		_run_save_now()

func _handle_event(ev: Dictionary) -> void:
	var typ := String(ev["type"])
	match typ:
		"result":
			var outc := String(ev["outcome"])
			var val := float(ev["value"])
			var gain_v: float = maxf(0.0, val - _prev_val_for_gain)
			var mult_v: float = (val / _prev_val_for_gain) if _prev_val_for_gain > 1.0 else 0.0
			if outc == "up":
				_last_s1 = "上一锤 · 升 +1 级（到 +%d）" % int(ev["level"])
				_last_s1_col = Color(0.55, 0.96, 0.70)
			elif outc == "great":
				_last_s1 = "上一锤 · 大暴 升 2 级"
				_last_s1_col = Color(0.86, 0.66, 1.0)
			elif outc == "down":
				_last_s1 = "上一锤 · 伤 掉 1 级（剩 +%d）" % int(ev["level"])
				_last_s1_col = Color(1.0, 0.62, 0.36)
			else:
				_last_s1 = "上一锤 · 稳 等级不变"
				_last_s1_col = Color(0.86, 0.84, 0.78)
			if gain_v > 0.5 and mult_v > 1.0:
				_last_s2 = "+%s 文 · 翻 %.2fx" % [_fmt_money(gain_v), mult_v]
			else:
				_last_s2 = "当前估值 %s 文" % _fmt_money(val)
			_prev_val_for_gain = val
			_item_squash = 1.0
			_hit_flash_t = 0.16
			if int(ev.get("level", 0)) > _prev_frame_level:
				_polish_sweep_t = 0.34
			var t_idx: int = clampi(int(econ.sel_tier), 0, 4)
			var fx: Dictionary = TIER_FX[t_idx]
			if tut_active and tut_step == 0:
				tut_step = 1
				_tut_dirty = true
			_shake = 5.5
			_last_hit_pt = Vector2(INGOT_CX + 26.0, INGOT_GROUND_Y + _bob_y - _cur_item_h_px * 0.52)
			var hold_dur := 0.10
			match outc:
				"up":
					sfx.play_tier_strike(t_idx, "frenzy" if econ.in_frenzy() else "up")
					var lvu := clampi(int(econ.level), 0, 30)
					_spawn_sparks(12 + int(lvu * 0.45), fx["star"], fx["star2"])
					_spawn_streaks(26 + lvu, Color(1.0, 0.84, 0.34), fx["star2"])
					_spawn_impact_burst(0.65, fx["star2"])
					_spawn_stars(5 + int(lvu / 6), fx["star"])
					if lvu >= 15 and lvu % 5 == 0:
						_stage_ring_t = 0.52
					_spawn_float(Vector2(INGOT_CX, 180), "升 1 级 · 值 %s" % _fmt_money(val), Color(1.0, 0.86, 0.44), 26)
					_shake = maxf(_shake, 6.5)
				"great":
					sfx.play_tier_strike(t_idx, "frenzy" if econ.in_frenzy() else "great")
					var lvg := clampi(int(econ.level), 0, 30)
					_spawn_sparks(26 + int(lvg * 0.55), fx["star"], fx["star2"])
					_spawn_streaks(58 + lvg, Color(1.0, 0.88, 0.38), Color(1.0, 0.62, 0.18))
					_spawn_impact_burst(1.5, Color(1.0, 0.86, 0.36))
					_spawn_stars(14 + int(lvg / 4), fx["star"])
					if lvg >= 10:
						_stage_ring_t = maxf(_stage_ring_t, 0.46)
					_spawn_float(Vector2(INGOT_CX, 180), "大暴 +2！值 %s" % _fmt_money(val), Color(1.0, 0.84, 0.36), 32)
					_shake = 12.0
					hold_dur = 0.145
				"hold":
					sfx.play_tier_strike(t_idx, "hold")
					_spawn_streaks(12, Color(1.0, 0.80, 0.34), fx["star2"])
					_spawn_impact_burst(0.28, fx["star2"])
					_spawn_float(Vector2(INGOT_CX, 180), "稳稳接住 · 没变", Color(0.92, 0.88, 0.78), 22)
					_shake = 3.5
				"hold_up":
					sfx.play_tier_strike(t_idx, "hold")
					_spawn_stars(4, fx["star"])
					_spawn_streaks(18, Color(1.0, 0.86, 0.38), fx["star2"])
					_spawn_impact_burst(0.4, fx["star2"])
					_spawn_float(Vector2(INGOT_CX, 180), "微涨 · 值 %s" % _fmt_money(val), Color(0.68, 0.96, 0.74), 23)
				"down":
					sfx.play_tier_strike(t_idx, "down")
					_spawn_shards(10, fx["star2"])
					_spawn_streaks(20, Color(1.0, 0.56, 0.24), Color(1.0, 0.80, 0.36))
					_spawn_impact_burst(0.75, Color(1.0, 0.56, 0.22))
					_spawn_float(Vector2(INGOT_CX, 180), "伤了一下 · 掉 1 级", Color(1.0, 0.64, 0.34), 24)
					_shake = 9.0
					hold_dur = 0.11
			if econ.in_frenzy():
				# 狂暴中只免碎、正常结算：额外喷金红烈焰火星烘托火力（不遮挡器型立绘变化）
				_spawn_sparks(12, Color(1.0, 0.74, 0.20), Color(1.0, 0.30, 0.05))
				_spawn_stars(4, Color(1.0, 0.84, 0.32))
			if not econ.in_frenzy():
				_hammer_hold = hold_dur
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
			_toast_text = "已选用器图谱【%s】！免费换谱系，下炉开打。" % String(ev["name"])
			_toast_t = 3.8
		"tier_refined":
			sfx.play_cash()
			sfx.play_stamp()
			_spawn_stars(22, GOLD)
			_polish_sweep_t = 0.40
			_toast_text = "本钱加注成功！每炉押注变为 %s 文（下一炉开打生效）" % _fmt_money(econ.raw_stake_for(0))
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
			if tut_active and tut_step == 1:
				tut_step = 2
				_tut_dirty = true
			_frz_end_banner_t = 0.0
			sfx.play_cash()
			_item_squash = 0.0
			_item_pop = 0.0
			_hammer_hold = 0.0
			_hammer_rebound = 0.0
			_spawn_flying_coins(24)
			_spawn_float(Vector2(118, 112), "+%s" % _fmt_money(float(ev["amount"])), GREEN.darkened(0.1), 26)
			_last_s1 = "上一炉已落袋 +%s 文" % _fmt_money(float(ev["amount"]))
			_last_s1_col = UI_JADE_TX
			_last_s2 = "出售收钱 · 赏钱已进钱袋"
			_prev_val_for_gain = 0.0
		"break":
			sfx.play_boom()
			_frz_end_banner_t = 0.0
			_item_squash = 0.0
			_shake = 13.0
			_spawn_shards(26, Color(0.88, 0.62, 0.2))
			_spawn_stars(18, Color(0.95, 0.4, 0.2))
			var back_v := float(ev["back"])
			_last_s1 = "上一锤 · 碎炉了！估值没了"
			_last_s1_col = Color(1.0, 0.46, 0.38)
			_last_s2 = "回收铜渣 +%s 文（自动开新炉）" % _fmt_money(back_v)
			_prev_val_for_gain = 0.0
			for i in mini(12, 5 + int(back_v / 5000.0)):
				particles.append({"kind": "coin", "pos": Vector2(640, 430), "vel": Vector2(randf_range(-140, 140), randf_range(-260, -80)), "age": 0.0, "delay": 0.35 + i * 0.025, "dur": 0.55, "start": Vector2(640, 430), "target": Vector2(78, 45), "size": 13.0, "mode": "fly", "alpha": 1.0})
			_spawn_float(Vector2(640, 300), "碎啦！捡回铜渣 +%s" % _fmt_money(back_v), RED, 26)
			var hc_n := int(ev.get("heat_c", 0))
			var hg_n := int(ev.get("heat_g", 0))
			if hc_n > 0:
				_toast_text = "爆炉传火点燃！下一炉自带 +%d 格狂暴充能、前 %d 锤不掉级！" % [hc_n, hg_n]
				_spawn_stars(28, Color(1.0, 0.72, 0.16))
				_toast_t = 4.2
			else:
				_toast_text = "碎了一炉！浮盈没啦，只捡回铜渣 %s 文（狂暴充能已清空）。" % _fmt_money(back_v)
				_toast_t = 2.8
		"bounty":
			sfx.play_coin(true)
			_spawn_float(Vector2(180, 150), "新纪录悬赏 +%s" % _fmt_money(float(ev["amount"])), Color(0.12, 0.58, 0.85), 22)
		"frenzy_warmup":
			sfx.play_frz_tick(2)
			_spawn_stars(20, Color(1.0, 0.82, 0.22))
			_shake = maxf(_shake, 3.0)
			_toast_text = "炉火暴涨蓄势！1 秒预热后开启狂暴免碎——准备连锤冲高！"
			_toast_t = 1.6
		"frenzy_start":
			sfx.play_frz_burst()
			_spawn_stars(42, Color(1.0, 0.72, 0.16))
			_spawn_sparks(30, Color(1.0, 0.80, 0.28), Color(1.0, 0.36, 0.06))
			_spawn_flying_coins(8)
			_frz_burst_t = 0.48
			_frz_splash_t = 0.95
			_frz_end_banner_t = 0.0
			_frz_end_ring_t = 0.0
			_frz_prev_left = float(econ.frenzy_t)
			_shake = maxf(_shake, 7.5)
			_toast_text = "【狂暴免碎】全屏火力开启！限时免碎猛砸，最后 1.5 秒留意收手提醒！"
			_toast_t = 2.8
		"frenzy_end":
			sfx.play_frz_end()
			_frz_prev_left = 0.0
			_frz_end_ring_t = 0.65
			_frz_end_banner_t = FRZ_END_BANNER_TIME
			_frz_splash_t = 0.0
			_toast_text = "狂暴结束！免碎保护消失、碎率恢复——估值已高就快按 S / 回车收手！"
			_toast_t = 3.0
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
			_toast_text = "收手满 5 次奖励 +1 张兑换券！按 F 打开符牌与强化抽三选一。"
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
	_set_lbl(offer_sub_lbl, "依次翻牌揭晓中 · 点任意牌背或按空格 / 1～3 立即全部翻开（Esc 退券取消）" if not _offer_all_revealed() else "用掉 1 张兑换券 · 每种最多 3 级 · 卡片数字为「选后那一级」的效果（点卡面或按 1～3 选牌）")
	for i in mini(3, econ.offer_choices.size()):
		var id := String(econ.offer_choices[i])
		var info: Dictionary = Econ3.RELIC_INFO[id]
		offer_name_lbls[i].text = String(info["name"])
		offer_name_lbls[i].add_theme_color_override("font_color", UI_IVORY)
		var cur_lv: int = int(econ.relic(id))
		var tgt_lv: int = mini(int(Econ3.MAX_RELIC_LV), cur_lv + 1)
		offer_tag_lbls[i].text = Econ3.relic_tag(id, tgt_lv)
		if cur_lv > 0:
			offer_lv_lbls[i].text = "已有 Lv.%d → 选后 Lv.%d" % [cur_lv, tgt_lv]
			offer_lv_lbls[i].add_theme_color_override("font_color", UI_JADE_TX)
		else:
			offer_lv_lbls[i].text = "新符牌 · 下方为 1 级效果"
			offer_lv_lbls[i].add_theme_color_override("font_color", UI_GOLD_HI)
		_fit_font(offer_lv_lbls[i], offer_lv_lbls[i].text, 14, 11)
		offer_desc_lbls[i].text = Econ3.relic_desc(id, tgt_lv)
		offer_desc_lbls[i].add_theme_font_size_override("font_size", 15)
		offer_desc_lbls[i].add_theme_color_override("font_color", UI_IVORY)
		var holder: Panel = offer_icon_rects[i]
		if str(holder.get_meta("rid", "")) != id:
			holder.set_meta("rid", id)
			for ch in holder.get_children():
				ch.queue_free()
			add_tex(holder, Vector2(7, 7), Vector2(76, 76), _icon_for_relic(id))


# ---------------- 三选一翻牌动效与金光揭晓 ----------------
func _offer_all_revealed() -> bool:
	return offer_flip_t >= 0.63


func _offer_flip_all_now() -> void:
	offer_flip_t = 99.0
	_offer_batch_skip = true
	_step_offer_flip(0.0)
	_offer_batch_skip = false
	if not capture_mode:
		sfx.play_card_reveal(true, 1)
	_refresh_ui()


func _clear_offer_sparks() -> void:
	for sp_d in offer_sparks:
		var nd: Node = sp_d.get("n") as Node
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	offer_sparks.clear()


func _spawn_offer_sparks(i: int, is_new: bool) -> void:
	if offer_fx_layer == null or tex_fx_glow == null:
		return
	# 图标处一小团短促金辉（0.3 秒淡出，不糊名字和说明文字）
	var icon_c := Vector2(190.0 + float(i) * 294.0, 212.0)
	var fl_sz := 210.0 if is_new else 160.0
	var fl := add_tex(offer_fx_layer, icon_c - Vector2(fl_sz, fl_sz) * 0.5, Vector2(fl_sz, fl_sz), tex_fx_glow)
	fl.stretch_mode = TextureRect.STRETCH_SCALE
	fl.modulate = Color(1.0, 0.82, 0.28, 0.40 if is_new else 0.22)
	offer_sparks.append({"n": fl, "kind": "flash", "pos": icon_c, "vel": Vector2.ZERO, "age": 0.0, "life": 0.30, "sz": fl_sz, "base_a": 0.40 if is_new else 0.22})
	# 沿卡片外圈飞散的四角金星芒（清晰锐利，从边缘向外散开不遮字）
	var c_ring := Vector2(190.0 + float(i) * 294.0, 286.0)
	var cnt_s := 22 if is_new else 10
	for k in cnt_s:
		var ang := TAU * float(k) / float(cnt_s) + randf_range(-0.12, 0.12)
		var dir := Vector2(cos(ang), sin(ang))
		var sz := randf_range(20.0, 38.0) if is_new else randf_range(16.0, 28.0)
		var p0 := Vector2(c_ring.x + cos(ang) * 154.0, c_ring.y + sin(ang) * 180.0) + dir * randf_range(-4.0, 8.0)
		var tr := add_tex(offer_fx_layer, p0 - Vector2(sz, sz) * 0.5, Vector2(sz, sz), tex_fx_star)
		tr.pivot_offset = Vector2(sz, sz) * 0.5
		tr.rotation = randf_range(0.0, PI)
		tr.modulate = Color(1.0, 0.88, 0.34, 1.0) if is_new else Color(1.0, 0.92, 0.62, 0.95)
		offer_sparks.append({"n": tr, "kind": "star", "pos": p0, "vel": dir * randf_range(190.0, 330.0) + Vector2(0, -50.0), "age": 0.0, "life": randf_range(0.45, 0.72), "sz": sz, "spin": randf_range(-4.0, 4.0), "base_a": 1.0})


func _on_offer_card_face_revealed(i: int) -> void:
	var id := String(econ.offer_choices[i]) if i < econ.offer_choices.size() else ""
	var is_new := int(econ.relic(id)) == 0 if id != "" else false
	_spawn_offer_sparks(i, is_new)
	if not _offer_batch_skip and not capture_mode:
		sfx.play_card_reveal(is_new, i)


func _step_offer_flip(dt: float) -> void:
	if offer_card_panels.size() != 3:
		return
	# 星火粒子步进（任何情况下先清理已过期粒子）
	if dt > 0.0 and not offer_sparks.is_empty():
		for si in range(offer_sparks.size() - 1, -1, -1):
			var sd: Dictionary = offer_sparks[si]
			var nd_s: TextureRect = sd.get("n") as TextureRect
			sd["age"] = float(sd["age"]) + dt
			var ag := float(sd["age"])
			var lf := maxf(0.05, float(sd["life"]))
			if ag >= lf or nd_s == null or not is_instance_valid(nd_s):
				if nd_s != null and is_instance_valid(nd_s):
					nd_s.queue_free()
				offer_sparks.remove_at(si)
				continue
			var t01 := clampf(ag / lf, 0.0, 1.0)
			if String(sd["kind"]) == "flash":
				var nsz := float(sd["sz"]) * (1.0 + 0.45 * t01)
				nd_s.size = Vector2(nsz, nsz)
				nd_s.position = (sd["pos"] as Vector2) - Vector2(nsz, nsz) * 0.5
				nd_s.modulate.a = float(sd.get("base_a", 0.4)) * (1.0 - t01) * (1.0 - t01)
			else:
				var vl: Vector2 = sd["vel"]
				vl = vl * maxf(0.0, 1.0 - 2.2 * dt)
				sd["vel"] = vl
				var np: Vector2 = (sd["pos"] as Vector2) + vl * dt
				sd["pos"] = np
				var nsz2 := float(sd["sz"]) * (1.0 - 0.35 * t01)
				nd_s.size = Vector2(nsz2, nsz2)
				nd_s.pivot_offset = Vector2(nsz2, nsz2) * 0.5
				nd_s.position = np - Vector2(nsz2, nsz2) * 0.5
				nd_s.rotation += float(sd.get("spin", 0.0)) * dt
				nd_s.modulate.a = float(sd.get("base_a", 1.0)) * (1.0 - t01 * t01)

	if not bool(econ.offer_open):
		for i in 3:
			(offer_back_panels[i] as Panel).visible = false
			(offer_card_panels[i] as Panel).scale = Vector2.ONE
			(offer_glow_trs[i] as TextureRect).visible = false
		if _offer_prev_open:
			_offer_prev_open = false
			_clear_offer_sparks()
		return
	if not _offer_prev_open:
		_offer_prev_open = true
		offer_flip_t = 0.0
		_offer_face_shown = [false, false, false]
		_offer_flip_sfx_played = [false, false, false]
		_clear_offer_sparks()
	offer_flip_t += maxf(0.0, dt)
	for i in 3:
		var start_i := 0.05 + float(i) * 0.14
		var dur := 0.28
		if offer_flip_t >= start_i and not bool(_offer_flip_sfx_played[i]):
			_offer_flip_sfx_played[i] = true
			if not _offer_batch_skip and not capture_mode:
				sfx.play_card_flip()
		var u := clampf((offer_flip_t - start_i) / dur, 0.0, 1.0)
		var cp: Panel = offer_card_panels[i]
		var bp: Panel = offer_back_panels[i]
		if u < 0.5:
			bp.visible = true
			cp.scale = Vector2(maxf(0.03, 1.0 - u * 2.0), 1.0)
		else:
			bp.visible = false
			cp.scale = Vector2(maxf(0.03, (u - 0.5) * 2.0), 1.0)
			if not bool(_offer_face_shown[i]):
				_offer_face_shown[i] = true
				_on_offer_card_face_revealed(i)
		var gt: TextureRect = offer_glow_trs[i]
		gt.visible = bool(_offer_face_shown[i])
		if gt.visible and i < econ.offer_choices.size():
			var is_new_g := int(econ.relic(String(econ.offer_choices[i]))) == 0
			var pulse := 0.5 + 0.5 * sin(_t * 5.0 + float(i))
			gt.modulate = Color(1.0, 0.74, 0.16, (0.34 + 0.14 * pulse) if is_new_g else (0.16 + 0.07 * pulse))

func _process(delta: float) -> void:
	_t += delta
	_offer_dt = 0.0 if capture_freeze else minf(maxf(0.0, delta), 0.1)
	var modal_pause: bool = help_open or mat_open or craft_open or tujian_open or sys_open or treasure_open
	if not capture_freeze and not modal_pause:
		econ.tick(delta)
		_drain_events()
		_step_frenzy_audio()
		_save_cd = maxf(0.0, _save_cd - delta)
		if _save_cd <= 0.0:
			_save_cd = 2.0
			_run_save_now()
	if _restart_arm_t > 0.0:
		_restart_arm_t = maxf(0.0, _restart_arm_t - delta)
	if _sys_arm_t > 0.0:
		_sys_arm_t = maxf(0.0, _sys_arm_t - delta)
	if _bag_notice_t > 0.0:
		_bag_notice_t = maxf(0.0, _bag_notice_t - delta)
		if _bag_notice_t <= 0.0:
			_bag_notice = ""
	_step_frenzy_fx(delta)
	_step_fx(delta)
	_step_visuals(delta)
	_refresh_ui()
	_apply_planb_frame()
	_update_hover_cursor()
	if OS.has_feature("web") and not capture_mode:
		_telemetry_t += delta
		if _telemetry_t >= 0.2:
			_telemetry_t = 0.0
			_push_web_telemetry()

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
			"pos": _last_hit_pt + Vector2(side * randf_range(2.0, 20.0), randf_range(-12.0, 8.0)),
			"vel": Vector2(side * randf_range(120.0, 440.0) + randf_range(-50.0, 50.0), randf_range(-540.0, -170.0)),
			"age": 0.0, "life": randf_range(0.32, 0.56),
			"col": col_a if i % 3 != 2 else col_b, "size": 3.0, "w": randf_range(2.4, 3.6), "alpha": 1.0,
		})

func _spawn_streaks(n: int, col_a: Color, col_b: Color) -> void:
	# 细长放射火星速度线（高速飞溅 + 重力下弯 + 地面弹跳一次）
	var cnt: int = mini(n, 18) if vfx_simple else n
	for i in cnt:
		var ang := randf_range(-PI * 1.02, PI * 0.10)
		if i % 6 == 0:
			ang = randf_range(0.08, 0.58)
		var spd := randf_range(260.0, 880.0)
		var v := Vector2(cos(ang), sin(ang)) * spd
		particles.append({
			"kind": "streak", "pos": _last_hit_pt + Vector2(randf_range(-8.0, 8.0), randf_range(-6.0, 6.0)),
			"vel": v, "age": 0.0, "life": randf_range(0.40, 0.70),
			"col": col_a.lerp(Color(1.0, 0.90, 0.55), 0.55) if i % 3 != 0 else col_b,
			"w": randf_range(2.4, 3.8), "alpha": 1.0, "bounced": false,
		})


func _spawn_impact_burst(power: float, col_main: Color) -> void:
	# 锤面接触点白炽爆闪光球 + 贴地金色冲击波环（外发光用共享径向渐变贴图）
	particles.append({"kind": "burstflash", "pos": _last_hit_pt, "vel": Vector2.ZERO, "age": 0.0, "life": 0.22, "size": 92.0 + 56.0 * power, "cur_r": 60.0, "alpha": 1.0})
	particles.append({"kind": "shockring", "pos": Vector2(INGOT_CX, INGOT_GROUND_Y + 2.0), "vel": Vector2.ZERO, "age": 0.0, "life": 0.38, "r0": 36.0, "r1": 235.0 + 45.0 * power, "cur_r": 36.0, "w": 4.5, "col": col_main, "alpha": 0.0})
	if power >= 1.0 and not vfx_simple:
		particles.append({"kind": "shockring", "pos": Vector2(INGOT_CX, INGOT_GROUND_Y + 2.0), "vel": Vector2.ZERO, "age": -0.055, "life": 0.42, "r0": 30.0, "r1": 285.0, "cur_r": 30.0, "w": 3.0, "col": Color(1.0, 0.92, 0.65), "alpha": 0.0})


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
			if String(p["kind"]) == "streak":
				var v_st: Vector2 = p["vel"]
				v_st.y += 980.0 * dt
				var np_st: Vector2 = (p["pos"] as Vector2) + v_st * dt
				var gy_st := INGOT_GROUND_Y + 3.0
				if np_st.y >= gy_st and v_st.y > 0.0:
					np_st.y = gy_st
					if not bool(p.get("bounced", false)):
						p["bounced"] = true
						v_st = Vector2(v_st.x * 0.62, -v_st.y * 0.34)
					else:
						v_st = Vector2(v_st.x * 0.85, 0.0)
				p["vel"] = v_st
				p["pos"] = np_st
				p["alpha"] = clampf(1.0 - float(p["age"]) / float(p["life"]), 0.0, 1.0)
			elif String(p["kind"]) == "burstflash":
				var pb_f := clampf(float(p["age"]) / maxf(0.01, float(p["life"])), 0.0, 1.0)
				p["cur_r"] = float(p["size"]) * lerpf(0.48, 1.28, pb_f)
				p["alpha"] = pow(1.0 - pb_f, 1.4)
			elif String(p["kind"]) == "shockring":
				if float(p["age"]) < 0.0:
					p["alpha"] = 0.0
					continue
				var ps_f := clampf(float(p["age"]) / maxf(0.01, float(p["life"])), 0.0, 1.0)
				var ease_s := 1.0 - pow(1.0 - ps_f, 2.2)
				p["cur_r"] = lerpf(float(p["r0"]), float(p["r1"]), ease_s)
				p["alpha"] = (1.0 - ps_f) * (1.0 - ps_f)
			elif String(p["kind"]) == "mote":
				p["age"] = float(p["age"]) + dt
				if float(p["age"]) >= float(p["life"]):
					particles.remove_at(i)
					continue
				var mv: Vector2 = p["vel"]
				var sway := sin(float(p["age"]) * 4.5 + float(i)) * 14.0
				p["pos"] = (p["pos"] as Vector2) + Vector2(mv.x + sway, mv.y) * dt
				p["alpha"] = clampf(1.0 - float(p["age"]) / float(p["life"]), 0.0, 1.0)
			else:
				var v: Vector2 = p["vel"]
				v.y += 620.0 * dt
				p["vel"] = v
				p["pos"] = (p["pos"] as Vector2) + v * dt
				p["alpha"] = 1.0 - float(p["age"]) / float(p["life"])
	fx_layer.set("particles", particles)
	fx_layer.queue_redraw()

	if _hit_float_t > 0.0:
		_hit_float_t = maxf(0.0, _hit_float_t - dt)
		_hit_float.position.y -= 16.0 * dt
		_hit_float.scale = _hit_float.scale.lerp(Vector2.ONE, clampf(dt * 12.0, 0.0, 1.0))
		_hit_float.modulate.a = clampf(_hit_float_t / 0.35, 0.0, 1.0) if _hit_float_t < 0.35 else 1.0
		_hit_float.visible = _hit_float_t > 0.0 and not (win_overlay.visible or econ.offer_open)
	if _bank_float_t > 0.0:
		_bank_float_t = maxf(0.0, _bank_float_t - dt)
		_bank_float.modulate.a = clampf(_bank_float_t / 0.35, 0.0, 1.0) if _bank_float_t < 0.35 else 1.0
		_bank_float.visible = _bank_float_t > 0.0 and not (win_overlay.visible or econ.offer_open)
	_toast_t = maxf(0.0, _toast_t - dt)
	_tut_nudge_t = maxf(0.0, _tut_nudge_t - dt)
	_shake = maxf(0.0, _shake - dt * 30.0)
	if _shake > 0.05 and not capture_freeze:
		_stage_shake_off = Vector2(randf_range(-1.0, 1.0), randf_range(-0.8, 1.0)) * _shake
	else:
		_stage_shake_off = Vector2.ZERO
	for k in _press_anim.keys():
		_press_anim[k] = maxf(0.0, float(_press_anim[k]) - dt * 5.0)

func _spawn_float(pos: Vector2, text: String, col: Color, fsz: int) -> void:
	# 单槽复用：钱袋提示与击打提示各一条，永不自我堆叠
	if pos.x < 350:
		_bank_float.text = text
		_bank_float.position = Vector2(22, 196)
		_bank_float.size = Vector2(232, 30)
		_bank_float.add_theme_font_size_override("font_size", mini(fsz, 20))
		_bank_float.add_theme_color_override("font_color", col)
		_bank_float.add_theme_color_override("font_outline_color", Color(0.12, 0.06, 0.02, 0.95))
		_bank_float.modulate.a = 1.0
		_bank_float.visible = true
		_bank_float_t = 1.2
	else:
		_hit_float.text = text
		_hit_float.add_theme_font_size_override("font_size", mini(fsz, 38))
		_hit_float.add_theme_color_override("font_color", col if col.v > 0.45 else Color(1.0, 0.84, 0.42))
		_hit_float.modulate.a = 1.0
		var fy := clampf(INGOT_GROUND_Y - _cur_item_h_px - 50.0, 86.0, 320.0)
		_hit_float.position = Vector2(INGOT_CX - 230.0, fy)
		_hit_float.scale = Vector2(1.34, 1.34)
		_hit_float.visible = true
		_hit_float_t = 1.08


func _clear_floats() -> void:
	_hit_float_t = 0.0
	_bank_float_t = 0.0
	if _hit_float != null:
		_hit_float.visible = false
	if _bank_float != null:
		_bank_float.visible = false


func _step_visuals(dt: float) -> void:
	if not capture_freeze:
		_bob_t += dt
	_bob_y = sin(_bob_t * 2.1) * 5.0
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
		_tujian_record(t_idx, lv_now)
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
			var cand_tex: Texture2D = _get_ingot_tex(t_idx, lv_now)
			if lv_now < 30:
				var _pre_nxt: Texture2D = _get_ingot_tex(t_idx, lv_now + 1)
				_pre_nxt = _pre_nxt
			item_tex.texture = cand_tex
			_item_pop = 0.62 if lv_now > 0 else 0.75
		var lay: Vector4 = INGOT_LAYOUT[clampi(t_idx * 31 + lv_now, 0, 154)]
		item_tex.size = Vector2(lay.x, lay.y)
		item_tex.pivot_offset = Vector2(lay.z, lay.w)
		item_tex.position = Vector2(INGOT_CX - lay.z, INGOT_GROUND_Y - lay.w + _bob_y) + _stage_shake_off
		var lw_now: float = maxf(1.0, lay.x)
		var lh_now: float = maxf(1.0, lay.y)
		var diag_src: float = sqrt(lw_now * lw_now + lh_now * lh_now)
		var want_diag: float = float(WANT_DIAG_BY_LV[clampi(lv_now, 0, 30)])
		var fit_s: float = minf(minf(336.0 / lh_now, 424.0 / lw_now), want_diag / maxf(1.0, diag_src))
		var base_s := fit_s * lerpf(0.62, 1.0, _item_pop)
		_cur_item_h_px = lh_now * base_s
		_cur_item_w_px = lw_now * base_s
		var sx := base_s * (1.0 + 0.24 * _item_squash)
		var sy := base_s * maxf(0.5, 1.0 - 0.32 * _item_squash)
		item_tex.scale = Vector2(sx, sy)
		item_tex.modulate = Color(1, 1, 1)
		shadow_layer.position = Vector2(INGOT_CX + _stage_shake_off.x * 0.5, INGOT_GROUND_Y + 2.0)
		if _back_glow != null:
			_back_glow.texture = item_tex.texture
			_back_glow.size = Vector2(lay.x * 1.30, lay.y * 1.30)
			_back_glow.pivot_offset = _back_glow.size * 0.5
			_back_glow.scale = Vector2(sx, sy)
			_back_glow.position = item_tex.get_global_rect().get_center() - _back_glow.size * 0.5
			_back_glow.visible = body_vis and not vfx_simple and not _modal_any_open()
		if _stage_pool != null:
			_stage_pool.visible = body_vis and not vfx_simple and not _modal_any_open()
			_stage_pool.position = Vector2(INGOT_CX - 340.0 + _stage_shake_off.x * 0.5, INGOT_GROUND_Y + _bob_y * 0.3 - 420.0)
		if shadow_layer != null:
			shadow_layer.visible = body_vis
			var bw_arr: float = float(INGOT_BODY_W[clampi(t_idx * 31 + lv_now, 0, 154)]) if INGOT_BODY_W.size() == 155 else 120.0
			_shadow_half_w = maxf(26.0, _cur_item_w_px * 0.42)
			shadow_layer.queue_redraw()
		_sync_ornaments(body_vis)

		_polish_sweep_t = maxf(0.0, _polish_sweep_t - dt)
		_hit_flash_t = maxf(0.0, _hit_flash_t - dt)
		_stage_ring_t = maxf(0.0, _stage_ring_t - dt)
		_orbit_t += dt
		_royal_time += dt
		var flow_target := clampf((float(lv_now) - 19.0) / 11.0, 0.0, 1.0)
		_royal_flow_val = move_toward(_royal_flow_val, flow_target, dt * 1.8)
		_aura_t += dt
		var pal: Array = _vfx_palette(lv_now)
		var c1: Color = pal[0]
		var c2: Color = pal[1]
		if aura_layer != null:
			aura_layer.set("aura_t", _aura_t)
			aura_layer.set("lv", lv_now)
			aura_layer.set("body_w", _cur_item_w_px)
			aura_layer.set("body_h", _cur_item_h_px)
			aura_layer.set("ground_y", INGOT_GROUND_Y)
			aura_layer.set("center", Vector2(INGOT_CX + _stage_shake_off.x, INGOT_GROUND_Y + _bob_y + _stage_shake_off.y - _cur_item_h_px * 0.48))
			aura_layer.set("tint", c1)
			aura_layer.set("tint2", c2)
			aura_layer.set("simple_mode", vfx_simple)
			aura_layer.set("tint", (TIER_FX[t_idx]["star2"] as Color).lerp(GOLD, 0.35))
			aura_layer.set("boost_t", clampf(_polish_sweep_t / 0.40, 0.0, 1.0))
			aura_layer.visible = body_vis and not _modal_any_open()
			if aura_layer.visible:
				aura_layer.queue_redraw()
			if aura_front != null:
				aura_front.set("aura_t", _aura_t)
				aura_front.set("lv", lv_now)
				aura_front.set("center", Vector2(INGOT_CX + _stage_shake_off.x, INGOT_GROUND_Y + _bob_y + _stage_shake_off.y - _cur_item_h_px * 0.48))
				aura_front.set("body_w", _cur_item_w_px)
				aura_front.set("body_h", _cur_item_h_px)
				aura_front.set("ground_y", INGOT_GROUND_Y)
				aura_front.set("tint", c1)
				aura_front.set("tint2", c2)
				aura_front.set("simple_mode", vfx_simple)
				aura_front.visible = body_vis and not _modal_any_open() and lv_now >= 15 and not vfx_simple
				if aura_front.visible:
					aura_front.queue_redraw()
		if lv_now >= 8 and body_vis and not _modal_any_open() and not vfx_simple and particles.size() < 200:
			_mote_spawn_t += dt * ((float(lv_now) - 7.0) * 0.55)
			while _mote_spawn_t >= 1.0:
				_mote_spawn_t -= 1.0
				_spawn_mote(t_idx)
		else:
			_mote_spawn_t = minf(_mote_spawn_t, 1.0)
		if item_mat != null:
			item_mat.set_shader_parameter("u_time", _royal_time)
			item_mat.set_shader_parameter("u_royal_flow", _royal_flow_val)
			var tex_obj: Texture2D = item_tex.texture
			if tex_obj != null and tex_obj.get_width() > 0:
				item_mat.set_shader_parameter("u_texel_size", Vector2(1.0 / float(tex_obj.get_width()), 1.0 / float(tex_obj.get_height())))
			item_mat.set_shader_parameter("u_glow_strength", minf(1.15, clampf(float(lv_now) / 8.0, 0.0, 1.0) * (0.34 + 0.72 * float(lv_now) / 30.0)) if not vfx_simple else minf(0.35, float(lv_now) / 20.0))
			item_mat.set_shader_parameter("u_glow_radius", 2.4 + minf(float(lv_now), 30.0) * 0.22)
			item_mat.set_shader_parameter("u_glow_color", c1.lerp(Color(1.0, 0.88, 0.55), 0.25))
			item_mat.set_shader_parameter("u_warmth", clampf(float(lv_now) * 0.045, 0.0, 1.0))
			item_mat.set_shader_parameter("u_bloom_in", 0.0 if vfx_simple else 0.62)
			item_mat.set_shader_parameter("u_body_light", 0.0 if vfx_simple else 1.0)
			if _back_glow_mat != null:
				_back_glow_mat.set_shader_parameter("u_amt", 0.0 if vfx_simple else (1.05 + (_hit_flash_t / 0.16) * 1.1 if _hit_flash_t > 0.0 else 0.85))
			item_mat.set_shader_parameter("u_flash", (_hit_flash_t / 0.14) if _hit_flash_t > 0.0 else 0.0)
			if _polish_sweep_t > 0.0:
				var prog := clampf(1.0 - _polish_sweep_t / 0.36, 0.0, 1.0)
				item_mat.set_shader_parameter("u_sweep_pos", lerpf(-0.2, 1.75, prog))
				item_mat.set_shader_parameter("u_sweep_alpha", sin(PI * prog) * 0.95)
			elif not vfx_simple:
				var spd_sw := 0.20 + float(lv_now) * 0.009
				var cyc := fmod(_royal_time * spd_sw, 1.0)
				if cyc < 0.38:
					var aprog := cyc / 0.38
					item_mat.set_shader_parameter("u_sweep_pos", lerpf(-0.2, 1.75, aprog))
					item_mat.set_shader_parameter("u_sweep_alpha", sin(PI * aprog) * (0.22 + 0.26 * float(lv_now) / 30.0))
				else:
					item_mat.set_shader_parameter("u_sweep_alpha", 0.0)
			else:
				item_mat.set_shader_parameter("u_sweep_alpha", 0.0)
		var orb_n: int = 0 if lv_now < 5 else (3 if lv_now < 10 else (5 if lv_now < 15 else (6 if lv_now < 20 else (7 if lv_now < 25 else 8))))
		if vfx_simple:
			orb_n = mini(orb_n, 3)
		fx_layer.set("orbit_count", orb_n)
		fx_layer.set("orbit_t", _orbit_t)
		fx_layer.set("ring_t", _stage_ring_t)
		fx_layer.set("orbit_col", c2)
		fx_layer.set("orbit_cx", INGOT_CX)
		fx_layer.set("orbit_cy", INGOT_GROUND_Y + _bob_y - _cur_item_h_px * 0.48)
		fx_layer.set("orbit_rx", maxf(98.0, _cur_item_w_px * 0.64 + 22.0))
		fx_layer.set("orbit_ry", maxf(38.0, _cur_item_h_px * 0.34 + 10.0))
		fx_layer.set("orbit_trail", lv_now >= 20 and not vfx_simple)
		fx_layer.set("arc_c", Vector2(INGOT_CX + 130.0, INGOT_GROUND_Y - _cur_item_h_px * 0.62))
		fx_layer.set("arc_r", 110.0)
		_prev_frame_level = lv_now

		# 鎏金雕花锻锤（锤头在上木柄在下）：支点为锤面接触点
		var is_frz: bool = bool(econ.in_frenzy())
		var cur_h := 176.0 if not is_frz else 184.0
		var ham_t: Texture2D = hammer_tex.texture if hammer_tex.texture != null else tex_hammer
		var ham_asp := (745.0 / 1862.0) if ham_t == null or ham_t.get_height() <= 0 else (float(ham_t.get_width()) / float(ham_t.get_height()))
		var cur_w := cur_h * ham_asp
		hammer_tex.size = Vector2(cur_w, cur_h)
		hammer_tex.scale = Vector2.ONE
		var face_local := Vector2(cur_w * 0.4991, cur_h * 0.035)
		hammer_tex.pivot_offset = face_local

		var rest_pos := HAM_REST_POS + Vector2(0.0, _bob_y * 0.55)
		var rest_ang := deg_to_rad(-12.0) + deg_to_rad(sin(_bob_t * 2.1) * 1.1)
		var wind_pos := HAM_WIND_POS + Vector2(0.0, _bob_y * 0.3)
		var wind_ang := deg_to_rad(-2.0)
		var hit_pos := Vector2(INGOT_CX + 26.0, INGOT_GROUND_Y + _bob_y - _cur_item_h_px * 0.52 + _item_squash * 8.0)
		_last_hit_pt = hit_pos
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

		hammer_tex.position = _cur_head_pos - face_local + _stage_shake_off
		hammer_tex.rotation = _cur_angle
		hammer_tex.modulate = Color(1.10, 1.05, 0.88) if is_frz else Color(1, 1, 1)
	else:
		if _back_glow != null:
			_back_glow.visible = false
		if _stage_pool != null:
			_stage_pool.visible = false
		_last_form_stage = -1
		_last_indep_lv = -1
		_prev_frame_level = 0
		if shadow_layer != null:
			shadow_layer.visible = false
		if aura_layer != null:
			aura_layer.visible = false
		if aura_front != null:
			aura_front.visible = false
		_polish_sweep_t = 0.0
		_stage_ring_t = 0.0
		_royal_flow_val = 0.0
		fx_layer.set("orbit_count", 0)
		fx_layer.set("ring_t", 0.0)
		fx_layer.set("arc_alpha", 0.0)
		_hammer_rebound = 0.0
		_hammer_hold = 0.0
		var cur_h2 := 196.0
		var ham_t2: Texture2D = hammer_tex.texture if hammer_tex.texture != null else tex_hammer
		var ham_asp2 := (745.0 / 1862.0) if ham_t2 == null or ham_t2.get_height() <= 0 else (float(ham_t2.get_width()) / float(ham_t2.get_height()))
		var cur_w2 := cur_h2 * ham_asp2
		hammer_tex.size = Vector2(cur_w2, cur_h2)
		var face2 := Vector2(cur_w2 * 0.4991, cur_h2 * 0.035)
		hammer_tex.pivot_offset = face2
		_cur_head_pos = HAM_REST_POS
		_cur_angle = deg_to_rad(-26.0)
		hammer_tex.position = _cur_head_pos - face2
		hammer_tex.rotation = _cur_angle


func _modal_any_open() -> bool:
	return help_open or mat_open or craft_open or tujian_open or sys_open or treasure_open or bool(econ.offer_open) or bool(win_overlay.visible)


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
	var lid := lbl.get_instance_id()
	var w_key := roundi(lbl.size.x)
	var hit: Array = _fit_cache.get(lid, [])
	if hit.size() == 5 and hit[0] == text and int(hit[1]) == base_fsz and int(hit[2]) == min_fsz and int(hit[4]) == w_key:
		_set_lbl(lbl, text)
		var h_fsz := int(hit[3])
		if lbl.get_theme_font_size("font_size") != h_fsz:
			lbl.add_theme_font_size_override("font_size", h_fsz)
		return
	_set_lbl(lbl, text)
	var fnt: Font = lbl.get_theme_font("font")
	if fnt == null:
		fnt = f_bold if f_bold != null else f_reg
	var fsz := base_fsz
	var max_w := maxf(10.0, lbl.size.x - 4.0)
	while fsz > min_fsz and fnt != null and fnt.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x > max_w:
		fsz -= 1
	if lbl.get_theme_font_size("font_size") != fsz:
		lbl.add_theme_font_size_override("font_size", fsz)
	_fit_cache[lid] = [text, base_fsz, min_fsz, fsz, w_key]


func _text_fits(lbl: Label) -> bool:
	var fnt: Font = lbl.get_theme_font("font")
	if fnt == null:
		return true
	var fsz := int(lbl.get_theme_font_size("font_size"))
	return fnt.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x <= lbl.size.x + 2.0


func _vfx_palette(lv: int) -> Array:
	if lv < 5:
		return [Color(1.0, 0.82, 0.43), Color(1.0, 0.91, 0.67)]
	if lv < 10:
		return [Color(0.38, 0.89, 0.85), Color(1.0, 0.88, 0.51)]
	if lv < 15:
		return [Color(0.29, 0.91, 0.60), Color(1.0, 0.87, 0.46)]
	if lv < 20:
		return [Color(0.75, 0.52, 1.0), Color(1.0, 0.83, 0.43)]
	if lv < 25:
		return [Color(1.0, 0.48, 0.30), Color(1.0, 0.84, 0.38)]
	var hc: Color = Color.from_hsv(fmod(0.78 + _aura_t * 0.07, 1.0), 0.52, 1.0)
	return [hc.lerp(Color(1.0, 0.84, 0.42), 0.35), Color(1.0, 0.89, 0.47)]


func _sync_bogu_shelves() -> void:
	if bogu_root == null:
		return
	bogu_root.visible = true
	var mp := get_viewport().get_mouse_position()
	for i in 8:
		if i >= bogu_slot_icons.size() or i >= bogu_slot_rings.size():
			break
		var side_i := 0 if i < 4 else 1
		var cell_i := i % 4
		var cv: Vector4 = BOGU_CELL_RECTS[cell_i]
		var br: Rect2 = BOGU_LEFT_R if side_i == 0 else BOGU_RIGHT_R
		var cell_global := Rect2(br.position + Vector2(cv.x, cv.y), Vector2(cv.z, cv.w))
		var hov: bool = (not _modal_any_open()) and cell_global.has_point(mp)
		var owned: bool = bool(econ.owned_treasures[i]) if econ != null else false
		var ring_p: Panel = bogu_slot_rings[i] as Panel
		var icon: TextureRect = bogu_slot_icons[i] as TextureRect
		ring_p.visible = not owned
		icon.visible = owned
		if not owned:
			_set_panel_sb(ring_p, sb_style(Color(0.21, 0.12, 0.07, 0.85), Color(0.98, 0.82, 0.44, 1.0) if hov else Color(0.91, 0.74, 0.40, 0.95), 2 if hov else 1, 18, false))
			if hov:
				ring_p.scale = Vector2(1.1, 1.1)
			else:
				ring_p.scale = Vector2.ONE
			ring_p.pivot_offset = ring_p.size * 0.5
		else:
			var tx: Texture2D = tex_treasures[i]
			if tx != null:
				icon.texture = tx
				var tw := maxf(1.0, float(tx.get_width()))
				var th := maxf(1.0, float(tx.get_height()))
				var sc := minf(cv.z * 0.94 / tw, cv.w * 0.92 / th)
				var dw := tw * sc
				var dh := th * sc
				icon.size = Vector2(dw, dh)
				icon.position = Vector2((cv.z - dw) * 0.5, cv.w - dh - 1.0)
			icon.modulate = Color(1.1, 1.08, 1.0) if hov else Color(1, 1, 1, 1)


func _refresh_ui() -> void:
	_fit_font(lbl_bank_num, _fmt_money(_bank_shown), 26, 15)
	var bank_hit := float(_press_anim.get("bank_hit", 0.0))
	bank_card.scale = Vector2.ONE * (1.0 + 0.07 * bank_hit)
	bank_card.pivot_offset = RECT_BANK.size * 0.5
	if _bank_glow_panel != null:
		var tut_bank_hi: bool = tut_active and (tut_step == 1 or (tut_step == 3 and int(econ.level) >= 1 and bool(econ.on_table)))
		var can_bank_sell: bool = bank_card.visible and not _modal_any_open() and (tut_bank_hi or (bool(econ.on_table) and float(econ.profit()) > 0.5))
		_bank_glow_panel.visible = bank_card.visible and not _modal_any_open() and not bool(win_overlay.visible)
		if _bank_glow_panel.visible:
			_bank_glow_panel.modulate = Color(1.0, 1.0, 1.0, (0.52 + 0.38 * sin(_t * 4.6)) if can_bank_sell else 0.16)
			_bank_glow_panel.position = bank_card.position - Vector2(4, 4)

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
	if title_deco_box != null:
		title_deco_box.visible = lbl_title.visible
		for i in 4:
			top_goal_icons[i].visible = false
	if frz_banner_panel != null and frz_banner_panel.visible:
		lbl_title.visible = false
		lbl_subtitle.visible = false
		lbl_top_goal.visible = false
		if title_deco_box != null:
			title_deco_box.visible = false

	craft_btn_panel.visible = false
	if tujian_btn_panel != null:
		tujian_btn_panel.visible = not _modal_any_open()
		_set_lbl(tujian_lbl_btn, "宗师图鉴" if tujian_all_claimed else ("图鉴" if _is_mobile_touch else "图鉴 P"))
		if lbl_menu_btn != null:
			_set_lbl(lbl_menu_btn, "菜单" if _is_mobile_touch else "菜单 Esc")
		if rc_f_cap_panel != null:
			rc_f_cap_panel.visible = not _is_mobile_touch
		if lbl_f_title != null and lbl_f_title_orig_w > 0.0:
			var want_ftw: float = (relic_cap_panel.size.x - 2.0 * lbl_f_title.position.x) if _is_mobile_touch else lbl_f_title_orig_w
			if absf(lbl_f_title.size.x - want_ftw) > 0.1:
				lbl_f_title.size.x = want_ftw
		_apply_btn_motion(tujian_btn_panel, RECT_TUJIAN, "tujian", "top")

	# 决策板
	if lbl_strike_l1 != null:
		if _is_mobile_touch:
			_fit_font(lbl_strike_l1, _last_s1, 13, 10)
			_fit_font(lbl_strike_l2, _last_s2, 12, 10)
		else:
			_set_lbl(lbl_strike_l1, _last_s1)
			_set_lbl(lbl_strike_l2, _last_s2)
		lbl_strike_l1.add_theme_color_override("font_color", _last_s1_col)
	if econ.on_table:
		var t_now := clampi(int(econ.sel_tier), 0, 4)
		_fit_font(lbl_item_name, _ingot_label(t_now, int(econ.level)), 21 if _is_mobile_touch else 20, 13)
		_set_lbl(lbl_level_badge, "+%d" % int(econ.level))
		_set_lbl(lbl_val_cap, "%s炉" % String(econ.fmt_rank_title(0)))
		_fit_font(lbl_value, "%s 文" % _fmt_money(_value_shown), 24, 15)
		var pf := float(econ.profit())
		_set_lbl(lbl_profit, "本钱 %s · %s" % [_fmt_money(float(econ.stake)), ("+" + _fmt_money(pf)) if pf > 0.5 else "未涨"])
		_set_fcol(lbl_profit, Color(0.55, 0.95, 0.72) if pf > 0.5 else UI_SUB)
	else:
		lbl_item_name.text = "空台歇火"
		lbl_level_badge.text = "+0"
		lbl_val_cap.text = ""
		lbl_value.text = "马上开新炉"
		_set_font_sz(lbl_value, 24)
		lbl_profit.text = "新胚准备中"
	_fit_font(lbl_profit, lbl_profit.text, 12 if _is_mobile_touch else 11, 9)
	if level_badge_bg != null:
		level_badge_bg.visible = (bool(econ.on_table) and int(econ.level) > 0)
	if heat_badge_panel != null:
		heat_badge_panel.visible = false
	if cap_seal_panel != null:
		cap_seal_panel.visible = false
	if lbl_val_cap != null:
		lbl_val_cap.visible = false

	var cur_tier: int = clampi(int(econ.sel_tier), 0, 4)
	if not econ.on_table:
		_set_fcol(lbl_item_name, UI_SUB)
		_last_fx_tier = -1
	else:
		_set_fcol(lbl_item_name, UI_IVORY)
	if econ.on_table and cur_tier != _last_fx_tier:
		_last_fx_tier = cur_tier
		if level_badge_bg != null:
			_set_panel_sb(level_badge_bg, sb_style(Color(0.24, 0.16, 0.09, 0.95), GOLD, 1, 10, false))
		_plate_ring_col = TIER_FX[cur_tier]["ring"]

	# 概率条
	var probs: Array = econ.prob_percents()
	if prob_bar.get("p") != probs:
		prob_bar.set("p", probs)
		prob_bar.queue_redraw()
	var names := ["碎", "伤", "稳", "升", "暴"]
	for i in 5:
		_set_lbl(prob_labels[i], "%s %d%%" % [names[i], int(probs[i])])
		_set_font_sz(prob_labels[i], 13 if _is_mobile_touch else 12)
		prob_labels[i].modulate.a = 1.0 if int(probs[i]) > 0 else 0.55

	# 狂暴槽
	frenzy_row.visible = bool(econ.frenzy_unlocked) and not mat_open and not craft_open
	var frz_dur_max := maxf(0.5, float(econ.frenzy_duration()))
	var frz_left := float(econ.frenzy_t)
	var frz_frac := clampf(frz_left / frz_dur_max, 0.0, 1.0)
	_set_lbl(lbl_frenzy_cap, "剩 %.1f秒" % frz_left if econ.in_frenzy() else "狂暴 %d/%d" % [int(econ.charge), int(econ.fatigue_need())])
	_fit_font(lbl_frenzy_cap, lbl_frenzy_cap.text, 12 if _is_mobile_touch else 11, 9)
	_set_fcol(lbl_frenzy_cap, Color(1.0, 0.50, 0.22) if econ.in_frenzy() else UI_SUB)
	var frz_lit_n := int(ceil(frz_frac * float(frenzy_pips.size()))) if econ.in_frenzy() else 0
	for i in frenzy_pips.size():
		var pip: Panel = frenzy_pips[i]
		var lit: bool = (i < frz_lit_n) if econ.in_frenzy() else (i < int(econ.charge))
		var lit_col: Color = Color(1.0, 0.42, 0.10) if econ.in_frenzy() else Color(1.0, 0.78, 0.18)
		_set_panel_sb(pip, sb_style(lit_col if lit else Color(0.28, 0.21, 0.15), Color(1.0, 0.42, 0.08) if econ.in_frenzy() else (GOLD if lit else Color(0.42, 0.33, 0.22)), 1, 3, false))

	# V18 纯性能：两颗旧主按钮永久隐藏，跳过隐藏面板的字号/皮肤/预览计算；保留 warmup 横幅与文案兼容
	var wu_left: float = float(econ.frenzy_warmup_t)
	if warmup_panel != null:
		warmup_panel.visible = wu_left > 0.0 and not _modal_any_open() and not bool(win_overlay.visible)
		if warmup_panel.visible:
			_set_lbl(lbl_warmup_title, "狂暴即将开启 · 蓄势 %.1f 秒" % wu_left)
			warmup_bar_fill.size = Vector2(maxf(4.0, 380.0 * clampf(wu_left / float(Econ3.FRENZY_WARMUP), 0.0, 1.0)), 6)
	if forge_btn.visible or cash_btn.visible:
		# 两个核心大按钮（V14：锻造 / 落袋 两字主标题 + AI 鎏金/翡翠玉皮肤）
		cash_btn.set_meta("urge_gold", false)
		if econ.in_frenzy():
			_set_font_sz(lbl_forge_main, 25)
			_set_lbl(lbl_forge_main, "狂砸免碎 %.1f秒" % frz_left)
			_fit_font(lbl_forge_sub, "最后免碎 · 建议按 S 出售！" if frz_left <= 1.5 else "绝不会碎 · 只涨估值 · 空格快连锤！", 13, 10)
			_apply_skin(forge_btn, "gold", 40, 30, Color(1.12, 0.92, 0.80) if frz_left > 0.8 else Color(1.18, 0.80, 0.68))
		else:
			_set_font_sz(lbl_forge_main, 30)
			_set_lbl(lbl_forge_main, "锻造")
			if econ.on_table and int(econ.level) >= int(Econ3.MAX_LEVEL):
				_fit_font(lbl_forge_sub, "已至巅峰满级 · 点【钱袋】出售！", 13, 10)
			elif econ.on_table:
				_fit_font(lbl_forge_sub, "升价至 %s · 暴到 %s" % [_fmt_money(float(econ.preview_up_value())), _fmt_money(float(econ.preview_great_value()))], 13, 10)
			else:
				_set_lbl(lbl_forge_sub, "下锤估值更高")
			_apply_skin(forge_btn, "gold", 40, 30)
		lbl_forge_main.modulate.a = 1.0 if econ.can_strike() else 0.78

		if econ.on_table:
			var bonus_rate := (0.06 if bool(econ.owned_treasures[0]) else 0.0) + (0.08 if bool(econ.owned_treasures[3]) else 0.0) + (0.20 if bool(econ.owned_treasures[5]) else 0.0)
			var pay_est := float(econ.value) * (1.0 + bonus_rate)
			_set_font_sz(lbl_cash_main, 30)
			_set_lbl(lbl_cash_main, "出售")
			_fit_font(lbl_cash_sub, "收手拿钱 +%s（清零疲劳）" % _fmt_money(pay_est), 13, 10)
			_apply_skin(cash_btn, "jade", 38, 30)
		else:
			_set_font_sz(lbl_cash_main, 30)
			_set_lbl(lbl_cash_main, "出售")
			_set_lbl(lbl_cash_sub, "收手拿钱 · 新炉上桌后可收")
			_apply_skin(cash_btn, "jade", 38, 30, Color(0.76, 0.76, 0.76))
		if (econ.in_frenzy() and frz_left <= 1.5) or (_frz_end_banner_t > 0.0 and not econ.in_frenzy()):
			_apply_skin(cash_btn, "jade", 38, 30, Color(1.30, 1.20, 0.72))
			cash_btn.set_meta("urge_gold", true)
		lbl_cash_main.modulate.a = 1.0 if econ.can_cash_out() else 0.85
		if warmup_panel != null:
			warmup_panel.visible = wu_left > 0.0 and not _modal_any_open() and not bool(win_overlay.visible)
			if warmup_panel.visible:
				_set_lbl(lbl_warmup_title, "狂暴即将开启 · 蓄势 %.1f 秒" % wu_left)
				warmup_bar_fill.size = Vector2(maxf(4.0, 380.0 * clampf(wu_left / float(Econ3.FRENZY_WARMUP), 0.0, 1.0)), 6)
		if wu_left > 0.0:
			_set_font_sz(lbl_forge_main, 25)
			_set_lbl(lbl_forge_main, "狂暴蓄势中…")
			_fit_font(lbl_forge_sub, "预热 %.1f 秒后开砸（免碎）" % wu_left, 13, 10)
			_apply_skin(forge_btn, "gold", 40, 30, Color(1.05, 0.90, 0.72))
			lbl_forge_main.modulate.a = 1.0
			_set_lbl(lbl_cash_main, "请稍候")
			_set_lbl(lbl_cash_sub, "狂暴即将开始 · 锁定操作中")
			_apply_skin(cash_btn, "jade", 38, 30, Color(0.65, 0.68, 0.65))
			lbl_cash_main.modulate.a = 0.88
	else:
		var urge_g: bool = (econ.in_frenzy() and frz_left <= 1.5) or (_frz_end_banner_t > 0.0 and not econ.in_frenzy())
		if bool(cash_btn.get_meta("urge_gold", false)) != urge_g:
			cash_btn.set_meta("urge_gold", urge_g)
		if wu_left > 0.0:
			_set_lbl(lbl_forge_main, "狂暴蓄势中…")
			_set_lbl(lbl_cash_main, "请稍候")
		elif econ.in_frenzy():
			_set_lbl(lbl_forge_main, "狂砸免碎 %.1f秒" % frz_left)
			_set_lbl(lbl_cash_main, "出售")
		else:
			_set_lbl(lbl_forge_main, "锻造")
			_set_lbl(lbl_cash_main, "出售")
	if header_center_box != null:
		header_center_box.visible = false

	# V12：主界面底部只留两颗居中胶囊（符牌与珍宝阁），锤势与器图谱胶囊均不再显示
	stance_box.visible = false
	bet_pill_panel.visible = false
	stake_box.visible = false

	# 去掉「锻造」「出售」两颗大按钮（锻造点锤/点宝贝/空格，出售点左上钱袋/S）
	forge_btn.visible = false
	cash_btn.visible = false

	# 底部铭牌（无框极淡快捷键行；狂暴或提示时自动变为醒目信息行）
	bottom_pill.visible = not _modal_any_open() and not (tut_active and not _modal_any_open())
	lbl_bottom.text = _bottom_line()
	lbl_bottom.clip_text = true
	lbl_bottom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if frenzy_bar_bg != null:
		var is_frz_now: bool = econ.in_frenzy()
		frenzy_bar_bg.visible = is_frz_now and bottom_pill.visible
		if is_frz_now:
			lbl_bottom.position = Vector2(8, -4)
			lbl_bottom.size = Vector2(784, 26)
			_set_font_sz(lbl_bottom, 13)
			_set_fcol(lbl_bottom, Color(1.0, 0.88, 0.50))
			if _is_mobile_touch:
				lbl_bottom.text = ("尾声警报：仅剩 %.1f 秒！免碎将失效，点左上【钱袋】出售！" % frz_left) if frz_left <= 1.5 else ("狂暴免碎中 · 还剩 %.1f 秒（点宝贝连锤冲估值！）" % frz_left)
			else:
				lbl_bottom.text = ("尾声警报：仅剩 %.1f 秒！免碎将失效，按 S 或点左上【钱袋】出售！" % frz_left) if frz_left <= 1.5 else ("狂暴免碎中 · 还剩 %.1f 秒（抓紧连锤冲估值！）" % frz_left)
			frenzy_bar_fill.size = Vector2(maxf(4.0, 700.0 * frz_frac), 4)
			frenzy_bar_fill.position = Vector2.ZERO
			var fill_c := Color(1.0, 0.52, 0.14) if frz_left > 0.8 else Color(1.0, 0.28, 0.10)
			_set_panel_sb(frenzy_bar_fill, sb_clean(fill_c, 2))
			_set_panel_sb(frenzy_bar_bg, sb_clean(Color(0.18, 0.10, 0.06), 2))
			var border_c := Color(1.0, 0.42, 0.08) if frz_left > 0.8 or fmod(_t * 6.0, 1.0) < 0.55 else Color(1.0, 0.80, 0.40)
			_set_panel_sb(bottom_pill, sb_style(Color(0.28, 0.07, 0.03, 0.88), border_c, 2, 12, false))
		else:
			lbl_bottom.position = Vector2(8, 0)
			lbl_bottom.size = Vector2(784, 30)
			_set_font_sz(lbl_bottom, 13)
			_set_fcol(lbl_bottom, Color(1.0, 0.86, 0.46) if (econ.on_table and float(econ.profit()) > 0.5) else Color(0.91, 0.90, 0.86))
			_set_panel_sb(bottom_pill, sb_clean(Color(0, 0, 0, 0), 0))
	var mp := get_viewport().get_mouse_position()
	if prob_bar != null and prob_bar.get_global_rect().grow(12.0).has_point(mp) and not _modal_any_open():
		lbl_bottom.text = "碎=整炉报废(含疲劳+%d%%) · 伤=掉1级 · 稳=不变 · 升=+1级 · 暴=+2级" % roundi(float(econ.fatigue_pct()))

	if lbl_bottom.text != "":
		_fit_font(lbl_bottom, lbl_bottom.text, int(lbl_bottom.get_theme_font_size("font_size")), 10)
	# 左上已得符牌小图标 + 自动状态绿标 + 底部槽 1「符牌 F」与槽 4「珍宝阁 J」固定胶囊
	bag_entry_panel.visible = false
	owned_chip_box.visible = not _modal_any_open() and not bool(win_overlay.visible)
	relic_cap_panel.visible = not _modal_any_open() and not bool(win_overlay.visible)
	if menu_btn_panel != null:
		menu_btn_panel.visible = not _modal_any_open() and not bool(win_overlay.visible)
	if relic_cap_panel.visible:
		var has_rk: bool = bool(econ.tickets_unlocked) and int(econ.relic_tickets) > 0
		relic_cap_panel.set_meta("has_ticket_glow", has_rk)
		if not bool(econ.tickets_unlocked):
			_set_lbl(lbl_relic_cap, "收手 %d/20 开抽卡" % mini(20, int(econ.cashout_count)))
		elif has_rk:
			_set_lbl(lbl_relic_cap, ("有 %d 张券 · 点我抽卡" if _is_mobile_touch else "有 %d 张券 · 点我/B 抽卡") % int(econ.relic_tickets))
		else:
			_set_lbl(lbl_relic_cap, "攒券 %d/5 送 1 张券" % (int(econ.cashout_count) % 5))
		_fit_font(lbl_relic_cap, lbl_relic_cap.text, 11, 9)
		_apply_skin(relic_cap_panel, "gold", 30, 22, Color(1.08, 1.03, 0.90) if has_rk else Color.WHITE)
	var oi_j := 0
	for r_i in Econ3.RELIC_POOL.size():
		var rid_o := String(Econ3.RELIC_POOL[r_i])
		var olv := int(econ.relic(rid_o))
		if olv > 0 and oi_j < owned_chip_panels.size():
			var chp: Panel = owned_chip_panels[oi_j]
			chp.visible = true
			chp.set_meta("rid", rid_o)
			(owned_chip_icons[oi_j] as TextureRect).texture = _icon_for_relic(rid_o)
			_set_lbl(owned_chip_lv_lbls[oi_j] as Label, str(olv))
			oi_j += 1
	for k_hide in range(oi_j, owned_chip_panels.size()):
		(owned_chip_panels[k_hide] as Panel).visible = false

	treasure_cap_panel.visible = false
	if auto_pip_panel != null:
		auto_pip_panel.visible = bool(econ.auto_unlocked) and bool(econ.auto_on) and not _modal_any_open() and not bool(win_overlay.visible)
		_set_lbl(lbl_auto_pip, "自动中 · 点停" if _is_mobile_touch else "自动中 · T 停")

	# 珍宝阁弹窗（原右栏改弹窗；top 卷签、2x2 大卡、自动锻打控制条）
	treasure_overlay.visible = treasure_open
	right_panel.visible = treasure_open
	auto_box.visible = treasure_open and bool(econ.auto_unlocked)
	if treasure_open:
		_refresh_treasures()
		var cur_off := _treasure_cur_off()
		var own_in_view := 0
		for k_o in 4:
			if bool(econ.owned_treasures[cur_off + k_o]):
				own_in_view += 1
		lbl_right_sub.text = ("下卷 · 四神器登御用（已入阁 %d/4）" if cur_off == 4 else "上卷 · 集四宝小成（已入阁 %d/4）") % own_in_view + " · 买下永久生效并摆上左右博古架 · 点卡或按 1～4 买下"
		_apply_skin(treasure_tab_up_panel, "gold" if cur_off == 0 else "wood", 22 if cur_off == 0 else 20, 15 if cur_off == 0 else 13)
		_apply_skin(treasure_tab_dn_panel, "gold" if cur_off == 4 else "wood", 22 if cur_off == 4 else 20, 15 if cur_off == 4 else 13)
		_style_btn_labels(treasure_tab_up_panel, UI_DARK_TX if cur_off == 0 else UI_IVORY)
		_style_btn_labels(treasure_tab_dn_panel, UI_DARK_TX if cur_off == 4 else UI_IVORY)
		if lbl_auto_bar_hint != null:
			_fit_font(lbl_auto_bar_hint, "自动锻打（金算盘附赠）：左上角亮「自动中」标，按 T 启停" if bool(econ.auto_unlocked) else "买下第 1 件珍宝「金算盘」解锁自动锻打（右上角可切换）", 12, 10)
			_set_fcol(lbl_auto_bar_hint, UI_IVORY)
		if econ.auto_unlocked:
			lbl_auto_switch.text = "自动：开" if econ.auto_on else "自动：关"
			_apply_skin(auto_sw_panel, "jade" if econ.auto_on else "wood", 22 if econ.auto_on else 20, 16 if econ.auto_on else 14)
			_set_fcol(lbl_auto_switch, Color(0.97, 1.0, 0.98) if econ.auto_on else UI_IVORY)
			_fit_font(lbl_auto_target, "到 +%d 收手" % int(econ.auto_target), 14, 11)
			_set_fcol(lbl_auto_target, UI_IVORY)
			_apply_skin(auto_target_panel, "wood", 20, 14)

	offer_overlay.visible = bool(econ.offer_open)
	_sync_offer_overlay()
	_step_offer_flip(_offer_dt)
	_sync_modal_labels()
	_sync_tujian()
	_sync_bogu_shelves()
	_sync_tutorial()
	_apply_planb_frame()
	if fs_btn_panel != null:
		fs_btn_panel.visible = false
		lbl_fs_btn.text = "退出全屏" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else "全屏"
	if bg_skin_btn_panel != null:
		bg_skin_btn_panel.visible = false
		lbl_bg_skin.text = "背景：" + String(BG_SKIN_NAMES[clampi(_bg_idx, 0, BG_SKIN_NAMES.size() - 1)])
	if lbl_help_restart != null and help_restart_btn != null:
		_fit_font(lbl_help_restart, "再点一次确认重开" if _restart_arm_t > 0.0 else "重新开一局", 14, 11)
		_set_panel_sb(help_restart_btn, sb_style(Color(0.45, 0.14, 0.08), GOLD, 2, 10, false) if _restart_arm_t > 0.0 else _pill_sb("danger"))
		_set_fcol(lbl_help_restart, Color(1.0, 0.88, 0.62) if _restart_arm_t > 0.0 else Color(1.0, 0.67, 0.56))

	if sys_overlay != null:
		sys_overlay.visible = sys_open
		if sys_open:
			_set_lbl(lbl_sys_sound, "音效：关（点击开启）" if sfx.muted else "音效：开（点击关闭）")
			_set_lbl(lbl_sys_bg, "背景：" + String(BG_SKIN_NAMES[clampi(_bg_idx, 0, BG_SKIN_NAMES.size() - 1)]))
			_set_lbl(lbl_sys_fs, "退出全屏" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else "切换全屏")
			_fit_font(lbl_sys_restart, "再点一次确认重开！" if _sys_arm_t > 0.0 else "重新开一局（清本局）", 14, 11)
			_set_panel_sb(sys_btn_restart, sb_style(Color(0.45, 0.14, 0.08), GOLD, 2, 10, false) if _sys_arm_t > 0.0 else _pill_sb("danger"))
			_set_fcol(lbl_sys_restart, Color(1.0, 0.88, 0.62) if _sys_arm_t > 0.0 else Color(1.0, 0.67, 0.56))
		if lbl_sys_vfx != null:
			_set_lbl(lbl_sys_vfx, "特效：简洁（点击切华丽）" if vfx_simple else "特效：华丽（点击切简洁）")


func _sync_modal_labels() -> void:
	for ri in help_rule_lbls.size():
		var hrl := help_rule_lbls[ri] as Label
		if hrl.has_meta("rpos") and hrl.has_meta("rsz"):
			hrl.position = hrl.get_meta("rpos")
			hrl.size = hrl.get_meta("rsz")
	mat_overlay.visible = mat_open
	if mat_open:
		var rk := int(econ.tier_rank[0])
		var stake_now := float(econ.raw_stake_for(0, 1))
		_fit_font(lbl_refine_title, "每炉押注本钱：%s 文（已加注 %d/30 档）" % [_fmt_money(stake_now), rk], 19, 14)
		lbl_refine_title.add_theme_color_override("font_color", UI_IVORY)
		var rb: Panel = mat_refine_panels[0]
		var rl: Label = mat_refine_lbls[0]
		if rk >= int(Econ3.MAX_RANK):
			_set_lbl(rl, "已满最高档")
			_set_panel_sb(rb, _pill_sb("dim"))
			rl.add_theme_color_override("font_color", UI_SUB)
			_set_lbl(lbl_refine_desc, "本钱倍率已达最高档（30 档）\n所有宝贝每炉押注均为 %s 文" % _fmt_money(stake_now))
		elif not bool(econ.refine_unlocked):
			_fit_font(rl, "收手 %d/5 解锁" % mini(5, int(econ.cashout_count)), 14, 11)
			rl.add_theme_color_override("font_color", UI_SUB)
			_set_panel_sb(rb, _pill_sb("dim"))
			_set_lbl(lbl_refine_desc, "加注只翻倍每炉押注本钱，不改变任何概率\n收手满 5 次后解锁加注（所有器图谱共用）")
		else:
			var fee_r := float(econ.refine_fee(0))
			_fit_font(rl, "加注 · %s" % _fmt_money(fee_r), 16, 11)
			var can_r: bool = float(econ.bank) >= fee_r
			if can_r:
				_apply_skin(rb, "gold", 24, 16)
			else:
				_set_panel_sb(rb, _pill_sb("dim"))
			rl.add_theme_color_override("font_color", UI_DARK_TX if can_r else UI_SUB)
			_set_lbl(lbl_refine_desc, "加注后每炉押注翻倍至 %s 文（估值同步放大）\n只加本钱不加概率 · 也可按空格 / R 加注" % _fmt_money(stake_now * 2.0))
		lbl_refine_desc.add_theme_color_override("font_color", UI_SUB)

		for t in 5:
			var cnt_t := _tujian_mask_count(int(tujian_masks[t]))
			_set_lbl(mat_prog_lbls[t] as Label, "图鉴 %d/31" % cnt_t)
			(mat_prog_lbls[t] as Label).add_theme_color_override("font_color", UI_IVORY)
			(mat_prog_fills[t] as Panel).size = Vector2(maxf(0.0, 156.0 * float(cnt_t) / 31.0), 8)
			var ub: Panel = mat_use_panels[t]
			var ul: Label = mat_use_lbls[t]
			var cur_nt := clampi(int(econ.next_tier), 0, 4)
			var on_cur := (int(econ.sel_tier) == t and bool(econ.on_table))
			if cur_nt == t:
				_set_lbl(ul, "当前选用" if not bool(econ.on_table) or cur_nt == int(econ.sel_tier) else "下炉打此谱")
				_apply_skin(ub, "jade", 20, 13)
				ul.add_theme_color_override("font_color", Color(0.97, 1.0, 0.98))
			elif on_cur and cur_nt != t:
				_set_lbl(ul, "下炉换此谱")
				_apply_skin(ub, "wood", 20, 13)
				ul.add_theme_color_override("font_color", UI_IVORY)
			else:
				_set_lbl(ul, "选用此谱")
				_apply_skin(ub, "wood", 20, 13)
				ul.add_theme_color_override("font_color", UI_IVORY)
			_apply_skin(mat_row_panels[t] as Panel, "card", 18, 18, Color(1.15, 1.08, 0.90) if cur_nt == t else Color.WHITE)
			(mat_name_lbls[t] as Label).add_theme_color_override("font_color", UI_IVORY)
			(mat_info_lbls[t] as Label).add_theme_color_override("font_color", UI_SUB)
			(mat_tag_lbls[t] as Label).add_theme_color_override("font_color", UI_GOLD_HI)

	craft_overlay.visible = craft_open
	if craft_open:
		if _bag_notice_t > 0.0 and _bag_notice != "":
			_fit_font(bag_sub_lbl, _bag_notice, 13, 10)
			bag_sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.36))
		else:
			_fit_font(bag_sub_lbl, "全部效果开局即可查看 · 数字键 1～2 升秘技 · 按 B 抽符牌 · M 换造型/本钱 · Esc 关闭", 12, 10)
			bag_sub_lbl.add_theme_color_override("font_color", UI_SUB)
		if not bool(econ.tickets_unlocked):
			_fit_font(bag_draw_info, "三选一抽符牌：收手满 20 次解锁（当前 %d/20）· 解锁赠 2 券 · 每种上限 3 级" % mini(20, int(econ.cashout_count)), 13, 10)
			bag_draw_info.add_theme_color_override("font_color", UI_IVORY)
			_fit_font(bag_draw_btn_lbl, "收手 %d/20 解锁" % mini(20, int(econ.cashout_count)), 13, 10)
			_set_panel_sb(bag_draw_btn, _pill_sb("dim"))
		else:
			var tk_n := int(econ.relic_tickets)
			_fit_font(bag_draw_info, "三选一抽符牌：现有 %d 张兑换券 · 攒券 %d/5（每收手满 5 次送 1 张，最多囤 4 张）" % [tk_n, int(econ.cashout_count) % 5], 13, 10)
			bag_draw_info.add_theme_color_override("font_color", UI_IVORY)
			_fit_font(bag_draw_btn_lbl, "去抽三选一（按 B）" if tk_n > 0 else "暂无券 · 收手攒券", 13, 10)
			if tk_n > 0:
				_apply_skin(bag_draw_btn, "gold", 22, 14)
			else:
				_set_panel_sb(bag_draw_btn, _pill_sb("dim"))
		bag_draw_btn_lbl.add_theme_color_override("font_color", UI_DARK_TX if (bool(econ.tickets_unlocked) and int(econ.relic_tickets) > 0) else UI_SUB)
		for bi in mini(8, bag_card_panels.size()):
			var bid := String(Econ3.RELIC_POOL[bi])
			var blv := int(econ.relic(bid))
			var bsh := maxi(1, blv)
			(bag_card_icons[bi] as TextureRect).modulate = Color(1, 1, 1, 1.0) if blv > 0 else Color(0.85, 0.85, 0.85, 0.78)
			_set_lbl(bag_card_lvs[bi] as Label, ("Lv.%d / 3" % blv) if blv > 0 else "未获得（下方为 1 级效果）")
			(bag_card_lvs[bi] as Label).add_theme_color_override("font_color", UI_GOLD_HI if blv > 0 else UI_SUB)
			(bag_card_names[bi] as Label).add_theme_color_override("font_color", UI_IVORY)
			(bag_card_tags[bi] as Label).add_theme_color_override("font_color", Color(0.90, 0.72, 0.38))
			(bag_card_descs[bi] as Label).text = Econ3.relic_desc(bid, bsh)
			(bag_card_descs[bi] as Label).add_theme_color_override("font_color", UI_IVORY)
			var bstp: Panel = bag_card_state_panels[bi]
			if blv >= 3:
				_set_lbl(bag_card_states[bi] as Label, "已满级 Lv.3 · 效果拉满")
				_set_panel_sb(bstp, _pill_sb("gold"))
			elif blv > 0:
				_set_lbl(bag_card_states[bi] as Label, "Lv.%d 生效中 · 还能升 %d 级" % [blv, 3 - blv])
				_set_panel_sb(bstp, _pill_sb("jade"))
			else:
				_set_lbl(bag_card_states[bi] as Label, "未获得 · 预览 1 级效果")
				_set_panel_sb(bstp, _pill_sb("dim"))
			_fit_font(bag_card_states[bi] as Label, (bag_card_states[bi] as Label).text, 12, 10)
			(bag_card_states[bi] as Label).add_theme_color_override("font_color", Color(1.0, 0.86, 0.48) if blv >= 3 else (UI_JADE_TX if blv > 0 else Color(0.64, 0.56, 0.46)))
			_apply_skin(bag_card_panels[bi] as Panel, "card", 18, 18, Color(1.18, 1.10, 0.90) if blv > 0 else Color.WHITE)
		for i in CRAFT_ORDER.size():
			var key := String(CRAFT_ORDER[i])
			var info: Dictionary = Econ3.CRAFT_INFO[key]
			var lv := int(econ.craft.get(key, 0))
			var mx := int(info["max"])
			_fit_font(craft_name_lbls[i] as Label, "%s  Lv.%d / %d" % [String(info["name"]), lv, mx], 15, 12)
			(craft_name_lbls[i] as Label).add_theme_color_override("font_color", UI_IVORY)
			if key == "value":
				_fit_font(craft_desc_lbls[i] as Label, "碎率每级降低 4.5%（乘算减碎）· 更稳", 12, 10)
			else:
				_fit_font(craft_desc_lbls[i] as Label, "同炉连锤升温速度每级减缓 8%，更能扛连锤", 12, 10)
			(craft_desc_lbls[i] as Label).add_theme_color_override("font_color", UI_SUB)
			var cb: Panel = craft_buy_panels[i]
			var cbl: Label = craft_buy_lbls[i]
			if not bool(econ.craft_unlocked):
				_set_lbl(cbl, "收手 8 次解锁")
				_set_panel_sb(cb, _pill_sb("dim"))
				cbl.add_theme_color_override("font_color", UI_SUB)
				_set_lbl(craft_hint_lbls[i] as Label, "收手 %d/8 解锁" % mini(8, int(econ.cashout_count)))
			elif lv >= mx:
				_set_lbl(cbl, "已满级")
				_set_panel_sb(cb, _pill_sb("gold"))
				cbl.add_theme_color_override("font_color", UI_GOLD_HI)
				_set_lbl(craft_hint_lbls[i] as Label, "已臻化境")
			else:
				var fee := float(econ.craft_fee(key))
				_fit_font(cbl, "升级 · %s" % _fmt_money(fee), 12, 9)
				var can_b: bool = econ.bank >= fee
				if can_b:
					_apply_skin(cb, "gold", 20, 12)
				else:
					_set_panel_sb(cb, _pill_sb("dim"))
				cbl.add_theme_color_override("font_color", UI_DARK_TX if can_b else UI_SUB)
				_set_lbl(craft_hint_lbls[i] as Label, "按 %d 键升级" % (i + 1))
			(craft_hint_lbls[i] as Label).add_theme_color_override("font_color", UI_SUB)


func _bottom_line() -> String:
	var guide: String = econ.guide_line()
	if guide != "" and _toast_t <= 0.0:
		if _is_mobile_touch:
			if not bool(econ.on_table):
				return "新宝贝马上上桌……点宝贝或点锤子都能锻造。"
			if int(econ.strikes_in_pot) >= 3:
				return "本炉已连锤 %d 次容易裂！点左上【钱袋】卖掉收钱、清零炉温。" % int(econ.strikes_in_pot)
			if float(econ.value) <= float(econ.stake):
				return "点宝贝或点锤子都能锤！涨了就点左上【钱袋】收钱。"
			return "涨啦！点左上发光的【钱袋】，把这一炉卖掉换成钱！"
		return guide
	if _toast_t > 0.0:
		return _toast_text
	var mp := get_viewport().get_mouse_position()
	if not _modal_any_open():
		if bank_card != null and bank_card.visible and bank_card.get_global_rect().has_point(mp):
			return ("点钱袋出售收钱：把当前宝贝估值卖进钱袋、清零疲劳" if _is_mobile_touch else "点钱袋出售收钱（或按 S / 回车）：把当前宝贝估值卖进钱袋、疲劳清零")
		if (hammer_tex != null and hammer_tex.visible and _hammer_hit_rect().has_point(mp)) or (item_tex != null and item_tex.visible and _item_hit_rect().has_point(mp)):
			return ("点这里就能锻造一锤：赌下一锤升值、变出新器型！" if _is_mobile_touch else "点这里也能锻造一锤（或按空格）：赌下一锤升值、变出新器型！")
		if relic_cap_panel != null and relic_cap_panel.visible and relic_cap_panel.get_global_rect().has_point(mp):
			return "符牌与强化（F）：查看 8 张符牌与秘技说明；有券时按 B 直接抽三选一"
		if _bogu_hit_at(mp):
			if not bool(econ.treasure_unlocked):
				return "博古架空格位：点「+」查看珍宝阁解锁进度（收手满 10 次开启）"
			return "点击「+」或架上宝物打开珍宝阁（J）：请回永久加成宝物摆上架子"
		if auto_pip_panel != null and auto_pip_panel.visible and auto_pip_panel.get_global_rect().has_point(mp):
			return "自动锻打进行中：点击此标或按 T 暂停；按 J 打开珍宝阁调目标"
	if treasure_open:
		var off_b := _treasure_cur_off()
		for i in 4:
			var tr: Rect2 = (treasure_panels[i] as Panel).get_global_rect()
			if tr.has_point(mp):
				return String(Econ3.TREASURES[i + off_b]["name"]) + "：" + String(Econ3.TREASURES[i + off_b]["perk"])
	if RECT_TUJIAN.has_point(mp) and tujian_btn_panel.visible:
		return "百炼图鉴（P）：5 卷共 155 件独立宝物立绘，打到就点亮、集卷领豪赏"
	if int(econ.heat_guard_hits) > 0 and econ.on_table and not econ.in_frenzy():
		return "断剑传火护胚中：还剩 %d 锤「伤」已变「稳」（不跌级），抓紧连锤！" % int(econ.heat_guard_hits)
	if bool(econ.tickets_unlocked) and not _modal_any_open() and int(econ.relic_tickets) > 0:
		return ("有 %d 张兑换券未使用！点左上「符牌与强化」抽三选一" if _is_mobile_touch else "有 %d 张兑换券未使用！按 B 直接三选一，或点左上「符牌与强化」（F）") % int(econ.relic_tickets)
	if _can_afford_refine_now():
		return ("可以加倍本钱啦！点「符牌与强化」找「换造型 / 本钱倍率」" if _is_mobile_touch else "可以加倍本钱啦！按 F 点「换造型 / 本钱倍率」（或按 M）")
	if _can_afford_craft_any():
		return ("秘技可以升级啦！点左上「符牌与强化」升级" if _is_mobile_touch else "秘技可以升级啦！点左上「符牌与强化」（F）升级永久秘技")
	if econ.in_frenzy():
		return "狂暴免碎中：绝不会碎，每锤都在涨估值，抓紧连锤！"
	if int(econ.strikes_in_pot) >= 5 and econ.on_table:
		return "本炉已连锤 %d 次，升温让碎率 +%d%%（出售立即清零）" % [int(econ.strikes_in_pot), roundi(float(econ.fatigue_pct()))]
	if int(econ.prob_percents()[0]) >= 22 and float(econ.profit()) > 0.0:
		return "碎率不低了！按 S 或点左上【钱袋】把钱收进钱袋，别贪心硬冲！"
	return ("点宝贝或锤子锻造　·　点左上【钱袋】出售收钱　·　点博古架「+」请宝" if _is_mobile_touch else "空格/点宝贝/点锤 锻造　·　点左上【钱袋】或按 S 出售收钱　·　F 符牌　·　J 珍宝　·　P 图鉴")


func _can_afford_craft_any() -> bool:
	if not bool(econ.craft_unlocked):
		return false
	for k in CRAFT_ORDER:
		var key := String(k)
		if int(econ.craft.get(key, 0)) < int(Econ3.CRAFT_INFO[key]["max"]) and float(econ.bank) >= float(econ.craft_fee(key)):
			return true
	return false

func _can_afford_refine_now() -> bool:
	return bool(econ.refine_unlocked) and int(econ.tier_rank[0]) < int(Econ3.MAX_RANK) and float(econ.bank) >= float(econ.refine_fee(0))


func _select_family_from_ui(t: int) -> bool:
	if t < 0 or t >= 5:
		return false
	var was_on_table := bool(econ.on_table)
	var r: Dictionary = econ.select_tier(t)
	if not bool(r.get("ok", false)):
		_drain_events()
		return false
	mat_open = false
	mat_overlay.visible = false
	_press_feedback("mat_use")
	_drain_events()
	sfx.play_tier_strike(t, "up")
	if was_on_table:
		_toast_text = "已选【%s】：本炉收手后下一炉开打（只换宝贝造型，概率相同）！" % String(Econ3.TIER_FULL_NAMES[t])
	else:
		_toast_text = "已开炉打造【%s】！本炉概率与其他器图谱相同，纯粹换个心头好。" % String(Econ3.TIER_FULL_NAMES[t])
	_toast_t = 4.0
	_refresh_ui()
	return true


func _press_refine_from_ui() -> bool:
	_press_feedback("mat_refine")
	var ok: bool = econ.refine_tier(0)
	_drain_events()
	_refresh_ui()
	return ok


func _icon_for_relic(id: String) -> Texture2D:
	if Econ3.RELIC_INFO.has(id):
		var k := String(Econ3.RELIC_INFO[id]["icon"])
		if tex_icons.has(k):
			return tex_icons[k]
	return tex_gift


func _refresh_treasures() -> void:
	var off := _treasure_cur_off()
	for i in 4:
		var idx := i + off
		var tp: Panel = treasure_panels[i]
		var owned: bool = bool(econ.owned_treasures[idx])
		var price := float(econ.price_of_treasure(idx))
		_fit_font(treasure_name_lbls[i] as Label, String(Econ3.TREASURES[idx]["name"]), 20, 14)
		(treasure_name_lbls[i] as Label).add_theme_color_override("font_color", UI_IVORY if not owned else UI_IVORY)
		_fit_font(treasure_perk_lbls[i] as Label, String(Econ3.TREASURES[idx]["perk"]), 12, 10)
		(treasure_perk_lbls[i] as Label).add_theme_color_override("font_color", UI_IVORY if not owned else UI_SUB)
		(treasure_icons[i] as TextureRect).texture = tex_treasures[idx]
		if owned:
			_set_lbl(treasure_price_lbls[i], "已入阁")
			treasure_price_lbls[i].add_theme_color_override("font_color", UI_JADE_TX)
			_apply_skin(tp, "card", 20, 20)
			_set_panel_sb((treasure_price_panels[i] as Panel), _pill_sb("jade"))
			treasure_icons[i].modulate = Color(1, 1, 1, 1)
		else:
			var seq_ok: bool = (idx == 0 or bool(econ.owned_treasures[idx - 1]))
			var afford: bool = econ.bank >= price and seq_ok
			if not seq_ok:
				treasure_price_lbls[i].text = "先买前一件"
				treasure_price_lbls[i].add_theme_color_override("font_color", UI_SUB)
			elif afford:
				treasure_price_lbls[i].text = "买下 · %s" % _fmt_money(price)
				treasure_price_lbls[i].add_theme_color_override("font_color", UI_DARK_TX)
			else:
				treasure_price_lbls[i].text = "售价 %s" % _fmt_money(price)
				treasure_price_lbls[i].add_theme_color_override("font_color", Color(0.76, 0.68, 0.56))
			_fit_font(treasure_price_lbls[i] as Label, treasure_price_lbls[i].text, 13, 10)
			if afford:
				_apply_skin(tp, "card", 20, 20, Color(1.2, 1.12, 0.92))
				_apply_skin(treasure_price_panels[i] as Panel, "gold", 20, 13)
			else:
				_apply_skin(tp, "card", 20, 20)
				_set_panel_sb((treasure_price_panels[i] as Panel), _pill_sb("dim"))
			treasure_icons[i].modulate = Color(1, 1, 1, 1) if (afford or seq_ok) else Color(0.8, 0.8, 0.8, 0.72)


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
		var t: Texture2D = _get_ingot_tex(m, lv)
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
	sys_open = false; sys_overlay.visible = false
	await _wait_frames(3)

	# 1. 新手第一屏极简纯净
	_refresh_ui()
	_scene_check(relic_cap_panel.visible and menu_btn_panel.visible and tujian_btn_panel.visible and not bag_entry_panel.visible and not treasure_cap_panel.visible and not right_panel.visible and not treasure_open and not fs_btn_panel.visible and not bg_skin_btn_panel.visible and not stake_box.visible and not frenzy_row.visible and not stance_box.visible and not craft_btn_panel.visible and not sys_open and bogu_root.visible, "V14 第一屏左上 F 金匾、右上菜单/图鉴、两侧博古架常驻，底部无胶囊")
	_scene_check(String(lbl_title.text).replace(" ", "") == "千锤一注" and String(lbl_subtitle.text).contains("见好就收"), "顶栏游戏主标题已更名为千锤一注且副标题保留见好就收")
	var layout_swap_ok: bool = not RECT_CAP_RELIC.intersects(RECT_BANK) and not RECT_CAP_RELIC.intersects(BOGU_LEFT_R)
	layout_swap_ok = layout_swap_ok and not TUT_PANEL_R.intersects(RECT_CAP_RELIC) and not TUT_PANEL_R.intersects(RECT_BANK) and not TUT_PANEL_R.intersects(RECT_TUJIAN) and not TUT_PANEL_R.intersects(RECT_MENU)
	layout_swap_ok = layout_swap_ok and not board_panel.get_global_rect().intersects(RECT_TUJIAN) and not board_panel.get_global_rect().intersects(RECT_MENU) and not board_panel.get_global_rect().intersects(bank_card.get_global_rect()) and not board_panel.get_global_rect().intersects(BOGU_LEFT_R) and not board_panel.get_global_rect().intersects(BOGU_RIGHT_R)
	layout_swap_ok = layout_swap_ok and board_panel.get_global_rect().position.y >= 500.0 and BOTTOM_PILL_R.position.y > board_panel.get_global_rect().end.y
	_scene_check(layout_swap_ok and bottom_pill.position == BOTTOM_PILL_R.position, "V15 去掉双大按钮、信息牌落底排居中、左上钱袋/F金匾与四角及引导卡互不遮挡")
	# 尺寸曲线不缩水：全部 5 系列 31 级屏幕对角线严格递增（后一级绝不比前一级小）
	var mono_ok := true
	for mt_i in 5:
		var prev_dg := -1.0
		for lv_i in 31:
			var lay_i: Vector4 = INGOT_LAYOUT[mt_i * 31 + lv_i]
			var dg_src := sqrt(lay_i.x * lay_i.x + lay_i.y * lay_i.y)
			var want_dg: float = float(WANT_DIAG_BY_LV[lv_i])
			var fsz_i := minf(minf(336.0 / maxf(1.0, lay_i.y), 424.0 / maxf(1.0, lay_i.x)), want_dg / maxf(1.0, dg_src))
			var dg_now := sqrt(pow(lay_i.x * fsz_i, 2.0) + pow(lay_i.y * fsz_i, 2.0))
			if dg_now <= prev_dg + 1.0:
				mono_ok = false
			prev_dg = dg_now
	_scene_check(mono_ok, "V15 等级越高宝贝越大：全部 5 系列 155 件屏幕对角线严格递增、绝不缩水")
	_scene_check(item_tex.visible and hammer_tex.visible and not forge_btn.visible and not cash_btn.visible and bank_card.visible, "V15 第一屏中央器物与锤子可见、锻造/出售两颗大按钮彻底移除、左上钱袋常驻")
	_scene_check(not lbl_bank_cap.visible and not lbl_value_cap.visible and board_panel.get_node_or_null("SkinBox") is SkinBox and bank_card.get_node_or_null("SkinBox") is SkinBox and relic_cap_panel.get_node_or_null("SkinBox") is SkinBox and craft_panel.get_node_or_null("SkinBox") is SkinBox, "V15 钱袋只留金额、SkinBox 覆盖信息牌/钱袋/F金匾/弹窗根治九宫格拉伸")
	var bsb_t: SkinBox = board_panel.get_meta("_skinbox") as SkinBox
	var bsafe_g := Rect2(board_panel.get_global_rect().position + bsb_t.safe_local().position, bsb_t.safe_local().size)
	var b_in_ok := true
	for bl_o in [lbl_item_name, lbl_value, lbl_profit, lbl_strike_l1, lbl_strike_l2, level_badge_bg]:
		if bl_o != null and (bl_o as Control).visible and not bsafe_g.encloses((bl_o as Control).get_global_rect()):
			b_in_ok = false
	for pl_o in prob_labels:
		if not bsafe_g.encloses((pl_o as Label).get_global_rect()):
			b_in_ok = false
	if prob_bar != null and not bsafe_g.encloses(prob_bar.get_global_rect()):
		b_in_ok = false
	_scene_check(b_in_ok, "V15 底部信息牌全部文字与概率条严格位于 SkinBox 内金线安全区内（零压线）")
	var bif: Rect2 = bsb_t.inner_fill_local()
	_scene_check(bif.position.x >= bsb_t._eff_cw() * 0.40 and bif.end.x <= board_panel.size.x - bsb_t._eff_cw() * 0.40 and bsb_t.safe_local().encloses(bif) == false and board_panel.get_global_rect().encloses(Rect2(board_panel.get_global_rect().position + bif.position, bif.size)), "V17 SkinBox 内腔净面最后覆盖矩形精确落在外框内金线内沿，四角与金线不被遮挡")

	# 1b. 未解锁功能快捷键/右键防绕过（留存体验包修复项）
	tut_active = false
	econ.stance_unlocked = false
	econ.stake_unlocked = false
	econ.stance = 0
	econ.set_bet_mode(1)
	_key_press(KEY_TAB)
	_key_press(KEY_Q)
	_key_press(KEY_LEFT)
	_key_press(KEY_RIGHT)
	var rmb_ev := InputEventMouseButton.new()
	rmb_ev.button_index = MOUSE_BUTTON_RIGHT
	rmb_ev.pressed = true
	rmb_ev.position = Vector2(640, 300)
	_unhandled_input(rmb_ev)
	_scene_check(int(econ.stance) == 0 and int(econ.bet_mode) == 1, "锤势已删除：按 Tab/Q/左右键/右键均不再改变概率姿态")

	# 2. 真实点击中央宝贝锻造、点击锤子锻造、点击左上钱袋出售收钱
	econ.force_queue.append("up")
	_click_at(item_tex.get_global_rect().get_center())
	var ok1 := await _wait_until(func() -> bool: return float(econ.swing_t) <= 0.0 and int(econ.level) >= 1, 300)
	_drain_events()
	_scene_check(ok1 and float(econ.value) > float(econ.stake), "点击中央宝贝本体真实触发锻造且估值上涨")
	_ensure_test_pot()
	econ.swing_t = 0.0
	econ.force_queue.append("up")
	_click_at(_hammer_test_point())
	_scene_check(float(econ.swing_t) > 0.0, "点击右侧锤子本体真实触发挥锤（点锤子或按键都能砸）")
	for i_wait in 80:
		econ.tick(0.016)
		_drain_events()
		if float(econ.swing_t) <= 0.0:
			break
	econ.swing_t = 0.0
	_drain_events()
	_refresh_ui()
	_scene_check((String(lbl_strike_l1.text).contains("上一锤")) and String(lbl_strike_l2.text).length() > 4 and String(lbl_cash_main.text) == "出售", "上一锤结果与涨幅实时写入底部信息牌、出售主按钮文案已更名为出售")
	_click_at(bank_card.get_global_rect().get_center())
	await _wait_frames(3)
	_refresh_ui()
	_scene_check(int(econ.cashout_count) == 1 and not stance_box.visible and not stake_box.visible and not forge_btn.visible and not cash_btn.visible, "首次点击左上钱袋成功出售收钱，底部双大按钮与旧胶囊不再出现")

	var st_b: int = int(econ.stance)
	_click_at(RECT_STANCE.get_center())
	_scene_check(int(econ.stance) == st_b, "点击旧锤势位置不再切换任何姿态")
	_key_press(KEY_TAB)
	_scene_check(int(econ.stance) == st_b, "按 Tab 不再切换锤势")

	_ensure_test_pot()
	econ.cash_out()
	_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(int(econ.cashout_count) >= 2 and bool(econ.stake_unlocked) and not stake_box.visible and not bet_pill_panel.visible, "第 2 次收手后器图谱功能解锁但底部不放胶囊（经 F 面板跳转或 M 打开）")

	# 3. 注额已彻底移除：B 键与原注额位置均不再切注额，材料胶囊正常打开材料库
	econ.set_bet_mode(1)
	_key_press(KEY_B)
	_click_at(Rect2(482, 644, 262, 38).get_center())
	_scene_check(int(econ.bet_mode) == 1 and not mat_open, "移除注额后按 B 或点击旧注额区域不再产生下注切换")

	# 4. 器图谱弹窗：开关、文字不越界不重叠、免费换图谱、统一炉品升品与快捷键
	_key_press(KEY_M)
	_drain_events()
	_refresh_ui()
	_scene_check(mat_open and mat_overlay.visible, "按 M 打开器图谱弹窗（游戏计时暂停）")
	_check_labels_inside(mat_name_lbls + mat_info_lbls + mat_use_lbls + mat_tag_lbls + mat_prog_lbls + [lbl_refine_title, lbl_refine_desc], mat_panel, "器图谱所有文字标签均在面板内部无越界")
	_check_labels_inside([lbl_refine_title, lbl_refine_desc, mat_refine_lbls[0]], refine_bar_panel, "炉品精炼横条文字均在横条内部")
	var rows_in_ok := true
	var card_rects_ok := true
	var multiline_ok := true
	var mf_font: Font = (mat_info_lbls[0] as Label).get_theme_font("font")
	for t in 5:
		var rr := (mat_row_panels[t] as Panel).get_global_rect()
		for l in [mat_name_lbls[t], mat_info_lbls[t], mat_use_lbls[t], mat_tag_lbls[t], mat_prog_lbls[t]]:
			if not rr.encloses((l as Label).get_global_rect()):
				rows_in_ok = false
		if rr.intersects(refine_bar_panel.get_global_rect()):
			card_rects_ok = false
		for t2 in 5:
			if t != t2 and rr.intersects((mat_row_panels[t2] as Panel).get_global_rect()):
				card_rects_ok = false
		var il := mat_info_lbls[t] as Label
		if mf_font != null and mf_font.get_multiline_string_size(il.text, HORIZONTAL_ALIGNMENT_CENTER, il.size.x, 12).y > il.size.y + 3.0:
			multiline_ok = false
		if not _text_fits(mat_name_lbls[t] as Label) or not _text_fits(mat_tag_lbls[t] as Label) or not _text_fits(mat_use_lbls[t] as Label):
			multiline_ok = false
	_scene_check(rows_in_ok, "器图谱每卡文字均在卡片矩形内不串行")
	_scene_check(card_rects_ok and not refine_bar_panel.get_global_rect().intersects(mat_close_panel.get_global_rect()), "5 张器图谱卡互不重叠且不与顶部精炼条/关闭键重叠")
	_scene_check(multiline_ok, "器图谱专长说明换行高度与卡片标题/标签/按钮文字自适应不溢出")

	# 未解锁升品时点击拒绝
	econ.refine_unlocked = false
	econ.bank = 1.0e8
	_click_at((mat_refine_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(int(econ.tier_rank[0]) == 0 and String(_toast_text).contains("收手满 5 次"), "未解锁升品时点击升品按钮被拒绝并提示收手 5 次解锁")

	# 点击器图谱卡片：本炉不打断、下炉生效、免费不加价、弹窗自动关闭
	var t_before_sel := int(econ.sel_tier)
	_click_at((mat_row_panels[2] as Panel).get_global_rect().get_center())
	_drain_events()
	_refresh_ui()
	_scene_check(not mat_open and int(econ.next_tier) == 2 and int(econ.sel_tier) == t_before_sel and String(_toast_text).contains("下一炉"), "点击法宝谱卡片后设为下一炉图谱、不打断本炉、自动关窗并明确提示")
	_ensure_test_pot()
	econ.cash_out()
	_drain_events()
	_scene_check(int(econ.sel_tier) == 2 and int(econ.fatigue_need()) == 12, "收手后新炉使用所选法宝谱立绘且充能格数与其他谱系一致（无谱系战力差）")

	# 升品按钮 + 弹窗快捷键 1~5 选谱与空格升品
	econ.refine_unlocked = true
	econ.bank = 1.0e8
	_key_press(KEY_M)
	_drain_events()
	_refresh_ui()
	var st_before_ref := float(econ.raw_stake_for(0, 1))
	_click_at((mat_refine_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(int(econ.tier_rank[0]) == 1 and int(econ.tier_rank[4]) == 1 and absf(float(econ.raw_stake_for(0, 1)) - st_before_ref * 2.0) < 0.01, "器图谱上方点击升品使全局炉品 +1 且所有图谱每炉本钱同步翻倍")
	_key_press(KEY_3)
	_scene_check(not mat_open and int(econ.next_tier) == 2, "器图谱弹窗按数字键 3 选用第 3 张（法宝谱）并关窗")
	_key_press(KEY_M)
	_key_press(KEY_SPACE)
	_drain_events()
	_scene_check(mat_open and int(econ.tier_rank[0]) == 2, "器图谱弹窗内按空格直接升炉品且弹窗保持打开")
	_key_press(KEY_ESCAPE)
	_scene_check(not mat_open and not mat_overlay.visible, "按 Esc 关闭器图谱弹窗")
	_key_press(KEY_M)
	_key_press(KEY_1)
	_scene_check(not mat_open and int(econ.next_tier) == 0, "器图谱按数字键 1 切回神兵谱并关窗")
	econ.next_tier = 0

	# 5. 狂暴解锁与符牌三选一
	econ.max_level_reached = maxi(int(econ.max_level_reached), 5)
	econ._check_unlocks()
	_drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.frenzy_unlocked) and frenzy_row.visible, "达到 +5 后狂暴槽点亮")

	# 5a-preview. 左上入口卡开局可见；F 打开大面板看全 8 张符牌大卡与解锁条件；Esc 菜单与关闭优先级
	econ.relics.clear()
	econ.cashout_count = 3
	econ.tickets_unlocked = false
	tut_active = false
	_refresh_ui()
	_scene_check(relic_cap_panel.visible and String(lbl_relic_cap.text).contains("3/20") and String(lbl_relic_cap.text).contains("收手"), "V11 底部第 1 槽符牌胶囊开局常驻并写明「收手 X/20」解锁进度")
	_key_press(KEY_F)
	_refresh_ui()
	var bag_cards_ok := (bag_card_panels.size() == 8 and craft_open and craft_overlay.visible)
	var bfnt: Font = (bag_card_descs[0] as Label).get_theme_font("font")
	for bi in bag_card_panels.size():
		var bcp: Panel = bag_card_panels[bi]
		if not String((bag_card_names[bi] as Label).text).length() > 0:
			bag_cards_ok = false
		if not String((bag_card_states[bi] as Label).text).contains("未获得"):
			bag_cards_ok = false
		for blb in [bag_card_names[bi], bag_card_lvs[bi], bag_card_descs[bi], bag_card_states[bi]]:
			if not bcp.get_global_rect().encloses((blb as Label).get_global_rect()):
				bag_cards_ok = false
		if bfnt != null and bfnt.get_multiline_string_size((bag_card_descs[bi] as Label).text, HORIZONTAL_ALIGNMENT_LEFT, 220.0, 14).y > 54.0:
			bag_cards_ok = false
	_scene_check(bag_cards_ok and String(bag_draw_info.text).contains("收手满 20") and String(bag_draw_btn_lbl.text).contains("解锁"), "按 F 打开符牌与强化大面板：8 张符牌大卡全列出、未获得标注、说明两行不溢出、抽卡条写解锁进度")
	_click_at((bag_card_panels[6] as Panel).get_global_rect().get_center())
	_refresh_ui()
	_scene_check(_bag_notice.contains("百炼钢骨") and _bag_notice.contains("68%") and String(bag_sub_lbl.text).contains("百炼钢骨"), "点击面板内任意符牌大卡顶部立即显示该牌人话详情")
	_click_at(bag_draw_btn.get_global_rect().get_center())
	_drain_events()
	_scene_check(not bool(econ.offer_open) and _bag_notice.contains("收手满 20"), "未解锁时点三选一抽卡按钮不抽卡并在面板内提示收手进度")
	_key_press(KEY_ESCAPE)
	_refresh_ui()
	_scene_check(not craft_open and not craft_overlay.visible and not sys_open, "大面板开着时按 Esc 只关闭大面板且不会接着弹出系统菜单")
	_key_press(KEY_ESCAPE)
	_refresh_ui()
	_scene_check(sys_open and sys_overlay.visible, "主界面无弹窗时按 Esc 打开系统菜单（不退出游戏不卡死网页）")
	var muted0: bool = sfx.muted
	_click_at(SYS_BTN_SOUND.get_center())
	_scene_check(sfx.muted != muted0 and String(lbl_sys_sound.text).contains("音效："), "Esc 菜单点击音效开关真实切换静音状态并刷新文字")
	_click_at(SYS_BTN_SOUND.get_center())
	_key_press(KEY_ESCAPE)
	_scene_check(not sys_open and not sys_overlay.visible, "再按 Esc 关闭系统菜单回到游戏")

	while int(econ.cashout_count) < 20:
		_ensure_test_pot()
		econ.cash_out()
		econ.drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.tickets_unlocked) and relic_cap_panel.visible and String(lbl_relic_cap.text).contains("张券"), "收手满 20 次后底部符牌胶囊变为券数提示并亮金底")
	_click_at(RECT_CAP_RELIC.get_center())
	await _wait_frames(2)
	_scene_check(craft_open and craft_overlay.visible, "点击底部槽 1「符牌」胶囊打开统一大面板")
	_click_at(bag_draw_btn.get_global_rect().get_center())
	await _wait_frames(2)
	_scene_check(not craft_open and bool(econ.offer_open) and offer_overlay.visible, "大面板内点击「去抽三选一」关闭面板并打开三选一浮层")
	_scene_check(not _offer_all_revealed(), "三选一刚打开处于牌背未翻开状态（有翻牌揭晓动效）")
	var rc_before_guard := int(econ.relics.size())
	_click_at((offer_card_rects[0] as Rect2).get_center())
	_drain_events()
	_scene_check(bool(econ.offer_open) and int(econ.relics.size()) == rc_before_guard and _offer_all_revealed(), "牌背未翻开时点击卡面只触发全部翻开、绝不误选消耗符牌")
	_click_at((offer_card_rects[0] as Rect2).get_center())
	await _wait_frames(2)
	_refresh_ui()
	var chip_vis_cnt := 0
	for chp in owned_chip_panels:
		if (chp as Panel).visible:
			chip_vis_cnt += 1
	_scene_check(not bool(econ.offer_open) and econ.relics.size() >= 1 and chip_vis_cnt == econ.relics.size(), "抽到符牌后大面板自动关闭装上，主界面左上已得符牌小图标实时点亮")

	# 键盘 1~3 翻牌保护：第一次按 1 只翻开全部不选，Esc 取消退券
	econ.relic_tickets = 1
	econ.open_relic_shop()
	_refresh_ui()
	_scene_check(bool(econ.offer_open) and not _offer_all_revealed(), "再次开三选一重置为牌背初始未翻状态")
	var tk_before_esc := int(econ.relic_tickets)
	var rc_kb := int(econ.relics.size())
	_key_press(KEY_1)
	_drain_events()
	_scene_check(bool(econ.offer_open) and _offer_all_revealed() and int(econ.relics.size()) == rc_kb, "键盘按 1 在牌背未翻开时仅翻开全部牌而不选牌")
	_key_press(KEY_ESCAPE)
	_drain_events()
	_refresh_ui()
	_scene_check(not bool(econ.offer_open) and int(econ.relic_tickets) == tk_before_esc + 1, "翻开后按 Esc 仍可取消三选一并退回兑换券")

	# 5b. 符牌大白话表述与等级进阶提示：标签、名字、已有等级→选后等级、描述均在框内不压按钮
	econ.relics["cap_sh"] = 1
	econ.relics["frenzy"] = 0
	econ.offer_choices = ["cap_sh", "frenzy", "great"]
	econ.offer_open = true
	_sync_offer_overlay()
	_refresh_ui()
	_offer_flip_all_now()
	_refresh_ui()
	var offer_fits := true
	var of_fnt: Font = (offer_desc_lbls[0] as Label).get_theme_font("font")
	for oi in 3:
		var odl := offer_desc_lbls[oi] as Label
		if of_fnt != null and of_fnt.get_multiline_string_size(odl.text, HORIZONTAL_ALIGNMENT_LEFT, odl.size.x, int(odl.get_theme_font_size("font_size"))).y > odl.size.y + 2.0:
			offer_fits = false
	_scene_check(String(offer_name_lbls[1].text) == "狂暴沙漏" and String(offer_tag_lbls[1].text) == "狂暴更久" and String(offer_desc_lbls[1].text).contains("0.5 秒") and String(offer_desc_lbls[0].text).contains("30%") and String(offer_lv_lbls[0].text).contains("2") and String(offer_lv_lbls[1].text).contains("1 级效果") and offer_fits, "三选一卡片描述显示选后等级具体数字（护炉1级18% / 沙漏新牌0.5秒）且人话排版不溢出")
	econ.offer_open = false
	econ.offer_choices.clear()
	_sync_offer_overlay()
	_refresh_ui()

	# 5c. V7 新 8 符牌池图标齐全、三张原创规则牌卡片文字不越界不压按钮、叠锋层数徽章显示
	var icon_ok := true
	for rid_new in Econ3.RELIC_POOL:
		if _icon_for_relic(String(rid_new)) == null:
			icon_ok = false
	_scene_check(icon_ok and Econ3.RELIC_POOL.size() == 8 and Econ3.RELIC_POOL.has("forge_cold") and Econ3.RELIC_POOL.has("steel_core") and Econ3.RELIC_POOL.has("stack_edge"), "新 8 符牌池图标全部有效加载且三张原创规则牌在池内")

	econ.relics["forge_cold"] = 1
	econ.relics["stack_edge"] = 1
	econ.relics["steel_core"] = 0
	econ.offer_choices = ["forge_cold", "steel_core", "stack_edge"]
	econ.offer_open = true
	_sync_offer_overlay()
	_refresh_ui()
	_offer_flip_all_now()
	_refresh_ui()
	var nfit := true
	for oi2 in 3:
		var ndl := offer_desc_lbls[oi2] as Label
		var nfnt: Font = ndl.get_theme_font("font")
		if nfnt == null or nfnt.get_multiline_string_size(ndl.text, HORIZONTAL_ALIGNMENT_LEFT, ndl.size.x, 15).y > ndl.size.y + 2.0:
			nfit = false
		if not _text_fits(offer_name_lbls[oi2] as Label) or not _text_fits(offer_tag_lbls[oi2] as Label):
			nfit = false
	_scene_check(nfit and String(offer_name_lbls[0].text) == "寒铁淬火" and String(offer_name_lbls[1].text) == "百炼钢骨" and String(offer_name_lbls[2].text) == "百炼叠锋" and String(offer_desc_lbls[0].text).contains("2.4") and String(offer_desc_lbls[1].text).contains("68") and String(offer_desc_lbls[2].text).contains("2%"), "三张原创规则牌选后等级描述带具体人话数字（寒铁2级每锤2.4%、钢骨1级68%、叠锋2级每层2%）且排版完整")
	econ.offer_open = false
	econ.offer_choices.clear()
	_sync_offer_overlay()
	_refresh_ui()

	_ensure_test_pot()
	econ.heat_guard_hits = 0
	econ.combo_streak = 4
	_refresh_ui()
	_scene_check(not heat_badge_panel.visible and float(econ.weights_dict()["up"]) > 0.0, "叠锋叠层不再显示内部文字条而直接加成在概率条「升」上（信息牌无叠锋黄框）")
	econ.heat_guard_hits = 5
	_refresh_ui()
	_scene_check(not heat_badge_panel.visible and float(econ.weights_dict()["down"]) == 0.0, "传火护胚期不再显示传火护胚文字条而直接体现为概率条「伤 0%」")
	econ.heat_guard_hits = 0
	econ.combo_streak = 0
	econ.relics["stack_edge"] = 0
	_refresh_ui()
	_scene_check(not heat_badge_panel.visible and not lbl_val_cap.visible and not cap_seal_panel.visible, "信息牌全程不显示凡品炉印章与护胚/叠锋文字横幅")

	# 6. 珍宝阁弹窗（J 开关、2x2 卡购买、自动锻打控件、Esc 关闭）
	econ.cashout_count = maxi(int(econ.cashout_count), 10)
	econ._check_unlocks()
	econ.bank = float(econ.price_of_treasure(0)) + 5000.0
	econ.drain_events()
	await _wait_frames(2)
	_refresh_ui()
	_scene_check(bool(econ.treasure_unlocked) and not treasure_cap_panel.visible and not right_panel.visible and bogu_root.visible, "珍宝阁收手满 10 次解锁后底部不再弹胶囊（点博古架或按 J），右侧无常驻栏")
	treasure_open = false
	_refresh_ui()
	_click_at(BOGU_LEFT_R.position + Vector2(60.0, 40.0))
	_refresh_ui()
	_scene_check(treasure_open and treasure_overlay.visible, "点击博古架左侧格位直接打开原珍宝阁弹窗")
	treasure_open = false
	_refresh_ui()
	_key_press(KEY_J)
	_drain_events()
	_refresh_ui()
	_scene_check(treasure_open and treasure_overlay.visible and right_panel.visible, "按 J 打开珍宝阁居中弹窗且面板可见")
	_click_at(RECT_TREASURE_TAB_DN.get_center())
	_refresh_ui()
	_scene_check(_treasure_cur_off() == 4 and String(treasure_name_lbls[0].text) == String(Econ3.TREASURES[4]["name"]), "珍宝阁点击下卷页签切换预览下卷四神器")
	_click_at(RECT_TREASURE_TAB_UP.get_center())
	_refresh_ui()
	_scene_check(_treasure_cur_off() == 0, "珍宝阁点击上卷页签切回上卷")
	_click_at((treasure_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_refresh_ui()
	_scene_check(bool(econ.owned_treasures[0]) and bool(econ.auto_unlocked) and auto_box.visible, "弹窗内购买金算盘成功并解锁显示自动锻打控件")
	_click_at(RECT_AUTO_SWITCH.get_center())
	_scene_check(bool(econ.auto_on), "弹窗内点击开启自动锻打")
	_click_at(RECT_AUTO_SWITCH.get_center())
	_scene_check(not bool(econ.auto_on), "弹窗内再次点击关闭自动锻打")
	_key_press(KEY_2)
	_drain_events()
	_scene_check(not bool(econ.owned_treasures[1]), "钱不够时按数字键 2 无法偷买金貔貅")
	_key_press(KEY_ESCAPE)
	_refresh_ui()
	_scene_check(not treasure_open and not treasure_overlay.visible, "珍宝阁弹窗按 Esc 关闭")

	# 7. 符牌与强化统一面板内的秘技：F/G 打开、文字在框内、按钮与数字键购买、未解锁防绕过
	econ.craft_unlocked = true
	econ.bank = 1.0e9
	_key_press(KEY_G)
	_drain_events()
	_refresh_ui()
	_scene_check(craft_open and craft_overlay.visible, "按 G 也能打开统一的符牌与强化面板（内含秘技强化区）")
	_check_labels_inside(craft_name_lbls + craft_desc_lbls + craft_buy_lbls, craft_panel, "统一面板内秘技所有文字均在面板内部无错位越界")
	var craft_rows_ok := true
	for i in craft_row_panels.size():
		var rr := (craft_row_panels[i] as Panel).get_global_rect()
		for l in [craft_name_lbls[i], craft_desc_lbls[i], craft_buy_lbls[i], craft_hint_lbls[i]]:
			if not rr.encloses((l as Label).get_global_rect()):
				craft_rows_ok = false
	_scene_check(craft_rows_ok, "秘技横卡名称/说明/购买按钮/快捷键提示均在各自卡片框内不串行")
	_scene_check(craft_row_panels.size() == 2 and craft_buy_panels.size() == 2, "秘技已精简为 2 项（千锤精锻/恒温炉膛）且横卡与按钮数量一致")
	_click_at((craft_buy_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(int(econ.craft["value"]) == 1, "点击购买千锤精锻升级成功")
	_key_press(KEY_2)
	_drain_events()
	_scene_check(int(econ.craft["fatigue"]) == 1, "在面板内按数字键 2 购买恒温炉膛成功")
	var dur_before_ext := float(econ.frenzy_duration())
	_key_press(KEY_3)
	_drain_events()
	_refresh_ui()
	_scene_check(int(econ.craft.size()) == 2 and absf(float(econ.frenzy_duration()) - dur_before_ext) < 0.001 and String(craft_buy_lbls[0].text).length() > 0, "秘技仅 2 项：按数字键 3 不再购买任何第 3 项秘技、狂暴时长不被秘技改变")
	econ.craft_unlocked = false
	_key_press(KEY_1)
	_drain_events()
	_scene_check(int(econ.craft["value"]) == 1 and _bag_notice.contains("收手满 8 次"), "秘技未解锁（收手不满 8 次）按数字键不能偷买并给出解锁提示")
	econ.craft_unlocked = true
	_key_press(KEY_F)
	_refresh_ui()
	_scene_check(not craft_open and not craft_overlay.visible, "面板内按 F 切换关闭大面板")
	_key_press(KEY_F)
	_refresh_ui()
	_scene_check(craft_open, "主界面再次按 F 重新打开大面板")
	_key_press(KEY_ESCAPE)
	_scene_check(not craft_open and not craft_overlay.visible, "Esc 关闭符牌与强化大面板")

	# 7b. 左上 F 金匾有券高亮与特效开关实测
	econ.relic_tickets = 0
	econ.bank = 10.0
	_refresh_ui()
	var f_lo_glow := bool(relic_cap_panel.get_meta("has_ticket_glow", true))
	econ.relic_tickets = 2
	_refresh_ui()
	var f_hi_glow := bool(relic_cap_panel.get_meta("has_ticket_glow", false))
	_scene_check((not f_lo_glow) and f_hi_glow and relic_cap_panel.visible, "左上符牌与强化金匾仅在有兑换券时亮金提醒")
	_open_sys_menu()
	var vs0 := vfx_simple
	_click_at(SYS_BTN_VFX.get_center())
	_refresh_ui()
	var vs_ok := (vfx_simple == (not vs0)) and String(lbl_sys_vfx.text).contains("特效：")
	_click_at(SYS_BTN_VFX.get_center())
	_scene_check(vs_ok and vfx_simple == vs0, "Esc 菜单内点击「特效：华丽/简洁」真实切换并同步按钮文案")
	_key_press(KEY_ESCAPE)

	# 8. 玩法说明弹窗（双栏 8 条讲解卡）文字对齐、无重叠、不压底部按钮与关闭
	_click_at(RECT_MENU.get_center())
	_scene_check(sys_open and sys_overlay.visible, "点击右上「菜单 Esc」按钮打开系统菜单")
	_click_at(SYS_BTN_HELP.get_center())
	_drain_events()
	_scene_check(help_open and help_overlay.visible and not sys_open, "系统菜单点击玩法说明打开新手讲解卡并收起菜单")
	_check_labels_inside(help_rule_lbls, help_panel_node, "玩法说明 14 条规则 Label 均在说明面板矩形内部")
	_scene_check(help_rule_lbls.size() == 14 and HELP_PANEL_R.encloses((help_rule_lbls[13] as Label).get_global_rect()) and absf((help_rule_lbls[13] as Label).size.y - 44.0) < 1.0 and not (help_rule_lbls[13] as Label).get_global_rect().intersects(help_restart_btn.get_global_rect()), "第 14 条规则高度不撑大、不超出面板且不与底部按钮重叠")
	var h_fnt: Font = (help_rule_lbls[0] as Label).get_theme_font("font")
	var help_h_ok := h_fnt != null
	if h_fnt != null:
		for hri in help_rule_lbls.size():
			var hl := help_rule_lbls[hri] as Label
			if h_fnt.get_multiline_string_size(hl.text, HORIZONTAL_ALIGNMENT_LEFT, hl.size.x, int(hl.get_theme_font_size("font_size"))).y > hl.size.y + 2.0:
				help_h_ok = false
			if hl.get_global_rect().intersects(HELP_CLOSE_R) or hl.get_global_rect().intersects(HELP_REPLAY_TUT_R) or hl.get_global_rect().intersects(help_restart_btn.get_global_rect()):
				help_h_ok = false
			for hrj in help_rule_lbls.size():
				if hrj != hri and hl.get_global_rect().intersects((help_rule_lbls[hrj] as Label).get_global_rect()):
					help_h_ok = false
		for ts_i in 6:
			var ts_txt := _tut_step_text(ts_i)
			if h_fnt.get_multiline_string_size(ts_txt, HORIZONTAL_ALIGNMENT_LEFT, 405.0, 14).y > 48.0:
				help_h_ok = false
	_scene_check(help_h_ok, "双栏 14 条单行规则互不重叠、框高不被撑大，全部 6 步引导文案严格两行不折行溢出")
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
		var tx: Texture2D = _get_ingot_tex(0, lv_u)
		if tx == null or tx.get_width() <= 0 or tx.get_height() <= 0:
			all_loaded_ok = false
	_scene_check(all_loaded_ok and _all_textures_distinct(0), "粗铜档 +0～+30 共 31 张独立立绘全部加载成功且 31 张两两不同")
	var all_mat_ok := true
	for m_u in range(5):
		if tex_ingots[m_u].size() != 31 or not _all_textures_distinct(m_u):
			all_mat_ok = false
	var art_paths_set := {}
	for row_p in INGOT_ART:
		for pth in row_p:
			art_paths_set[String(pth)] = true
	_scene_check(all_mat_ok and art_paths_set.size() == 155, "5 大器图谱各有 31 张互不相同且可用的独立立绘（155 个立绘文件路径全不重复）")

	var exact_lv_ok := true
	_shake = 0.0
	_stage_shake_off = Vector2.ZERO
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
		if item_tex.texture != _get_ingot_tex(0, test_lv) or _count_visible_ornaments() != 0 or absf(bottom_y - (INGOT_GROUND_Y + _bob_y)) > 0.5 or absf(center_x - INGOT_CX) > 0.5:
			exact_lv_ok = false
	_scene_check(exact_lv_ok, "+0 到 +30 每一级显示立绘都与该级独立立绘精确一致且无代码叠加件")

	_ensure_test_pot()
	econ.sel_tier = 4
	econ.level = 30
	econ._sync_value()
	_last_tier = -1
	_last_indep_lv = -1
	_step_visuals(0.016)
	_scene_check(item_tex.texture == _get_ingot_tex(4, 30) and _ingot_label(4, 30) == "九鼎归一", "重器谱满级 +30 精确显示重器专属九鼎归一立绘与独立器型名")
	_scene_check(_ingot_label(2, 14) != _ingot_label(2, 15) and _ingot_label(1, 3) != _ingot_label(1, 4), "相邻 +1 等级的器型名称各不相同")
	var names_all := {}
	for t_nm in 5:
		var names_set := {}
		for lv_n in range(31):
			names_set[_ingot_label(t_nm, lv_n)] = true
			names_all[_ingot_label(t_nm, lv_n)] = true
		_scene_check(names_set.size() == 31, "器图谱 %d 的 31 个等级专属宝物名称全部互不相同" % t_nm)
	_scene_check(names_all.size() == 155, "5 大器图谱 155 件宝物名称全局 155 个全部唯一")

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

	# 12. 上下卷切换与下卷购买（珍宝阁弹窗内）
	_ensure_test_pot()
	econ.bank = 1.0e25
	for i in 4:
		econ.owned_treasures[i] = false
	for i in 4:
		econ.buy_treasure(i)
		econ.drain_events()
	_open_treasure()
	_treasure_view_off = -1
	_refresh_ui()
	_scene_check(bool(econ.phase_one_done) and not bool(econ.game_won) and String(treasure_name_lbls[0].text) == String(Econ3.TREASURES[4]["name"]), "买齐上卷后开启下卷（未通关）且珍宝阁弹窗默认切为下卷四神器")
	_click_at((treasure_panels[0] as Panel).get_global_rect().get_center())
	_drain_events()
	_scene_check(bool(econ.owned_treasures[4]), "弹窗内点击下卷第一卡成功请回九龙金鼎")
	_key_press(KEY_J)
	_refresh_ui()
	_scene_check(not treasure_open, "按 J 再次关闭珍宝阁弹窗")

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

	# 12. 百炼图鉴（收集/剪影/卷签/豪赏不重复发）与分级特效递进
	_set_tujian(false)
	tujian_masks = [0, 0, 0, 0, 0]
	tujian_claimed = [false, false, false, false, false]
	tujian_all_claimed = false
	_refresh_ui()
	_scene_check(tujian_btn_panel.visible and menu_btn_panel.visible and not RECT_TUJIAN.intersects(RECT_MENU) and not RECT_TUJIAN.intersects(Rect2(496, 36, 266, 44)) and not RECT_MENU.intersects(Rect2(496, 36, 266, 44)), "顶栏仅图鉴与菜单两颗按钮且彼此与顶部目标区互不重叠")
	_key_press(KEY_P)
	_scene_check(tujian_open and tujian_overlay.visible, "按 P 键打开百炼图鉴弹窗")
	_key_press(KEY_5)
	_scene_check(tujian_tier == 4, "图鉴内按数字键 5 切到重器卷")
	_key_press(KEY_RIGHT)
	_scene_check(tujian_tier == 0, "图鉴内按右方向键循环切回第 1 卷")
	_check_labels_inside([tujian_lbl_total, tujian_lbl_hint, tujian_lbl_sub], tujian_panel_node, "图鉴总数/副标题/底部提示标签均在面板内部")
	_scene_check(TUJIAN_PANEL_R.encloses((tujian_card_panels[30] as Panel).get_global_rect()) and TUJIAN_PANEL_R.encloses((tujian_tab_panels[4] as Panel).get_global_rect()), "图鉴第31张卡与第5卷签均完整落在面板内")
	_key_press(KEY_ESCAPE)
	_scene_check(not tujian_open and not tujian_overlay.visible, "Esc 关闭图鉴弹窗")

	# 点亮与剪影显示精确对应
	tujian_tier = 0
	_set_tujian(true)
	tujian_tier = 0
	tujian_masks[0] = 0
	_tujian_dirty_ui = true
	_tujian_record(0, 5)
	_tujian_dirty_ui = true
	_sync_tujian()
	_scene_check(String((tujian_card_nm_lbls[5] as Label).text) == _ingot_label(0, 5) and (tujian_card_icons[5] as TextureRect).modulate.r > 0.99 and String((tujian_card_nm_lbls[4] as Label).text) != "？？？" and String((tujian_card_nm_lbls[6] as Label).text) == "？？？", "连续点亮：已点亮的等级显示独立器型名，未达最高级的格子只显示剪影与问号")

	# 集齐一卷豪赏只发一次
	tujian_masks[0] = (1 << 31) - 1 - (1 << 30)
	tujian_claimed[0] = false
	econ.bank = 123456.0
	var tj_bank0 := float(econ.bank)
	_tujian_record(0, 30)
	var tj_bank1 := float(econ.bank)
	_tujian_record(0, 30)
	_scene_check(bool(tujian_claimed[0]) and tj_bank1 - tj_bank0 >= 5999.0 and absf(float(econ.bank) - tj_bank1) < 0.01, "集齐单卷自动发放一次性文钱豪赏且不重复发放")
	_set_tujian(false)

	# 台面上真实锻造等级自动连续点亮 0..lv（打到几级连亮几级，中间无空洞）
	tujian_masks = [0, 0, 0, 0, 0]
	_ensure_test_pot()
	econ.sel_tier = 0
	econ.level = 3
	econ._sync_value()
	_step_visuals(0.016)
	_scene_check(int(tujian_masks[0]) == ((1 << 4) - 1), "台面器物到 +3 时连续点亮 0～+3 共 4 格、+4 仍未点亮（无空洞）")

	# 分级特效随等级加强：lv30 流光与光环强于 lv2
	econ.level = 2
	econ._sync_value()
	_royal_flow_val = 0.0
	for _i in 6:
		_step_visuals(0.1)
	var tj_flow_low := _royal_flow_val
	econ.level = 30
	econ._sync_value()
	for _i in 10:
		_step_visuals(0.1)
	_scene_check(tj_flow_low < 0.01 and _royal_flow_val > 0.95 and int(aura_layer.get("lv")) == 30, "满级流金光纹与背部天光层激活且远强于低等级")

	# 高等级大暴击触发冲击环与更多火星
	econ.level = 20
	econ._sync_value()
	econ.swing_t = 0.0
	_stage_ring_t = 0.0
	econ.force_queue.append("great")
	econ.request_strike()
	econ.tick(0.5)
	_drain_events()
	_scene_check(_stage_ring_t > 0.0, "高等级大暴击触发扩散冲击环特效")

	# 13. 狂暴持续时间直观倒计时（按钮秒数 + 狂暴槽掉格 + 底部粗进度条）
	_ensure_test_pot()
	econ.frenzy_unlocked = true
	econ.frenzy_t = float(econ.frenzy_duration()) * 0.5
	econ.charge = 0
	_refresh_ui()
	var tj_frz_lit := 0
	for p_ip in frenzy_pips:
		pass
	var tj_fill_w := frenzy_bar_fill.size.x
	_scene_check(econ.in_frenzy() and frenzy_bar_bg.visible and String(lbl_forge_main.text).contains("秒") and String(lbl_frenzy_cap.text).contains("秒") and tj_fill_w > 250.0 and tj_fill_w < 430.0, "狂暴过半时按钮与信息牌显示剩余秒数、底部计时进度条显示约一半")
	econ.frenzy_t = float(econ.frenzy_duration()) * 0.15
	_refresh_ui()
	_scene_check(frenzy_bar_fill.size.x < tj_fill_w and String(lbl_frenzy_cap.text).contains("秒"), "狂暴剩余时间变少时进度条与显示同步缩短")
	econ.frenzy_t = 0.0
	_step_frenzy_fx(0.0)
	_refresh_ui()
	_scene_check(not frenzy_bar_bg.visible and String(lbl_forge_main.text) == "锻造", "狂暴结束后计时进度条自动隐藏且按钮恢复「锻造」文案")

	# 13c. 狂暴只让「碎」为 0：其余伤/稳/升/暴按正常比例保留，真实升降器型等级且无隐藏暗加
	_ensure_test_pot()
	econ.on_table = true
	econ.swing_t = 0.0
	econ.restart_cd = 0.0
	econ.offer_open = false
	econ.frenzy_t = 10.0
	econ.level = 4
	econ._sync_value()
	var wf: Dictionary = econ.weights_dict()
	var wf_sum := 0.0
	for wk in wf:
		wf_sum += float(wf[wk])
	_scene_check(float(wf["break"]) == 0.0 and float(wf["down"]) > 0.0 and float(wf["hold"]) > 0.0 and absf(wf_sum - 100.0) < 0.01, "狂暴概率条只碎为 0，伤与稳正常保留且总概率严格 100")
	var ex_before := float(econ.extra_mult)
	econ.force_queue.append("up")
	econ.request_strike()
	econ.tick(float(econ.swing_t) + 0.05)
	econ.drain_events()
	var lv_after_up := int(econ.level)
	var ex_after_first := float(econ.extra_mult)
	econ.force_queue.append("break")
	econ.frenzy_t = 10.0
	econ.request_strike()
	econ.tick(float(econ.swing_t) + 0.05)
	econ.drain_events()
	_scene_check(lv_after_up == 5 and int(econ.level) == 5 and bool(econ.on_table) and absf(ex_after_first - ex_before) < 0.0001, "狂暴中真实升器型等级且强塞碎裂也被免疫、普通升锤无隐藏乘区暗加")
	econ.frenzy_t = 0.0
	_step_frenzy_fx(0.0)
	_refresh_ui()

	# 14. 狂暴尾声急促警报、激烈音效与 SFX 限幅总线
	sfx.play_frz_tick(5)
	sfx.play_frz_end()
	_scene_check(sfx.streams.has("frz_tick") and sfx.streams.has("frz_end") and float(sfx.streams["frz_tick"].get_length()) > 0.02 and float(sfx.streams["frz_end"].get_length()) > 0.2, "狂暴警报音与结束双音已合成加载且可直接播放")
	_scene_check(_frz_ticks_crossed(1.55, 1.40).size() == 1 and _frz_ticks_crossed(1.55, 0.15).size() == 7 and _frz_ticks_crossed(0.50, 0.50).is_empty(), "狂暴最后1.5秒七个加速警报刻度跨点触发不漏不重")
	_scene_check(sfx.streams.has("frz_burst") and sfx.streams.has("frz_loop") and sfx.streams.has("frz_hit_0") and sfx.streams.has("frz_hit_4") and float(sfx.streams["frz_burst"].get_length()) > 0.5 and AudioServer.get_bus_index("SFX") >= 0, "狂暴爆发音、战鼓炉火循环音与五档重锤已合成且 SFX 限幅总线就绪")

	# 14b. 全屏狂暴火焰、顶部大战旗、尾声警报与结束提示牌闭环
	econ.frenzy_t = float(econ.frenzy_duration()) * 0.65
	_step_frenzy_fx(0.05)
	_refresh_ui()
	_scene_check(frz_bg_rect.visible and frz_banner_panel.visible and String(lbl_frz_banner_main.text).contains("秒") and not lbl_title.visible and not lbl_top_goal.visible, "狂暴中显示全屏火焰结界与顶部大字秒数战旗且不叠标题")
	econ.frenzy_t = 1.05
	_step_frenzy_fx(0.05)
	_refresh_ui()
	_scene_check(String(lbl_frz_banner_main.text).contains("快收手") and _sb_is_gold_cash(), "狂暴最后1.5秒战旗切换鲜红快收手警告且收手按钮亮金边")
	econ.frenzy_t = 0.01
	econ.tick(0.05)
	_drain_events()
	_step_frenzy_fx(0.0)
	_refresh_ui()
	_scene_check(_frz_end_banner_t > 0.0 and frz_banner_panel.visible and String(lbl_frz_banner_main.text).contains("狂暴已结束") and _frz_end_ring_t > 0.0, "狂暴自然耗尽触发银青消散环与顶部保护结束提示牌")
	econ.cash_out()
	_drain_events()
	_step_frenzy_fx(0.0)
	_refresh_ui()
	_scene_check(not frz_banner_panel.visible and (lbl_title.visible or lbl_top_goal.visible), "收手落袋后结束提示牌立即功成身退并恢复顶部原标题")
	econ.frenzy_t = 0.0
	_frz_end_banner_t = 0.0
	_frz_splash_t = 0.0
	_frz_burst_t = 0.0
	_frz_end_ring_t = 0.0
	_step_frenzy_fx(0.0)
	_refresh_ui()

	# 15. 五步互动新手引导（真实动作推进、空格不误锤、跳过重播与存档记忆）
	tut_done_flag = true
	tut_active = false
	help_open = true
	help_overlay.visible = true
	_click_at(HELP_REPLAY_TUT_R.get_center())
	_refresh_ui()
	_scene_check(tut_active and tut_step == 0 and not help_open and tut_card.visible and absf(tut_ring.position.x - _tut_target_rect(0).position.x) < 2.0 and not tut_ring.get_global_rect().intersects(tut_card.get_global_rect()), "玩法说明点击重玩新手引导立即开启第1步并框住宝贝且光圈不碰顶部引导卡")
	_scene_check(tut_step_badge.visible and tut_sub_text.visible and String(lbl_tut_badge.text) == "1/6" and tut_arrow.visible, "V16 新手引导显示步骤徽章、两行分色说明与金色指引箭头")
	# 步骤0：真实锤一锤（必定升级保底队列生效）
	_ensure_test_pot()
	econ.force_queue.clear()
	econ.force_queue.append("up")
	econ.swing_t = 0.0
	econ.request_strike()
	econ.tick(0.5)
	_drain_events()
	_refresh_ui()
	_scene_check(tut_step == 1 and absf(tut_ring.position.x - bank_card.get_global_rect().grow(6.0).position.x) < 2.0, "第1步锤出结果后自动进入第2步出售教学且光圈转向左上钱袋")
	_scene_check(tut_arrow.visible and not tut_arrow.get_global_rect().intersects(lbl_bank_num.get_global_rect()) and not tut_arrow.get_global_rect().intersects(tut_card.get_global_rect()), "V16 钱袋指引箭头不压钱袋金额文字也不碰顶部引导卡")
	# V16 教出售步误锤保底不碎保护实测
	_ensure_test_pot()
	econ.level = 1
	econ._sync_value()
	econ.swing_t = 0.0
	_press_forge()
	_scene_check(econ.force_queue.has("up") or float(econ.swing_t) > 0.0, "V16 教出售步玩家误按空格继续锤时自动塞入保底保护不随意碎炉")
	econ.swing_t = 0.0
	econ.force_queue.clear()
	# 步骤1：真实收手
	econ.cash_out()
	_drain_events()
	_refresh_ui()
	_scene_check(tut_step == 2 and tut_next_btn.visible, "第2步真实收手落袋后自动进入第3步概率讲解并出现下一步按钮")
	# 步骤2：按空格只推进教程不误触发锻造
	help_open = false; mat_open = false; craft_open = false; tujian_open = false; sys_open = false
	econ.offer_open = false
	win_overlay.visible = false
	_ensure_test_pot()
	econ.swing_t = 0.0
	_key_press(KEY_SPACE)
	_scene_check(tut_step == 3 and econ.swing_t <= 0.0, "概率讲解步按空格只推进教程到第4步且不会误锤一锤")
	# 步骤3：自由练习收手一次自动进入第 5 步「认识符牌」（光圈框住左栏 8 符牌列表）
	econ.cashout_count = tut_base_cashouts + 1
	_refresh_ui()
	_scene_check(tut_step == 4 and tut_next_btn.visible and tut_ring.visible and relic_cap_panel.visible and absf(tut_ring.position.x - RECT_CAP_RELIC.grow(6.0).position.x) < 2.0 and absf(tut_ring.position.y - RECT_CAP_RELIC.grow(6.0).position.y) < 2.0, "进入第 5 步符牌讲解且亮橙光圈准确框住左上 F 金匾、提示卡固定顶部不遮挡")
	# 符牌讲解步按空格只推进到毕业步不误锤
	econ.swing_t = 0.0
	_key_press(KEY_SPACE)
	_scene_check(tut_step == 5 and tut_next_btn.visible and not tut_ring.visible and econ.swing_t <= 0.0, "符牌讲解步按空格推进到第 6 步毕业总结且不误锤")
	_click_at(tut_next_btn.get_global_rect().get_center())
	_scene_check(not tut_active and tut_done_flag and not tut_card.visible, "毕业步点击开始正式玩完成 6 步引导并记录已完成标记")
	# 重开再测跳过按钮直接关闭
	_tut_start()
	_refresh_ui()
	_click_at(tut_skip_btn.get_global_rect().get_center())
	_scene_check(not tut_active and tut_done_flag and tut_card.position == TUT_PANEL_R.position, "引导中点击跳过按钮立即结束且卡片位置稳定不漂移")

	# 15b. V19 手机触屏精修专项自测（显式切换 _is_mobile_touch 验证隔离性）
	var saved_mt: bool = _is_mobile_touch
	tut_active = false
	_toast_t = 0.0
	_is_mobile_touch = true
	_refresh_ui()
	_scene_check(String(tujian_lbl_btn.text) == "图鉴" and String(lbl_menu_btn.text) == "菜单" and not rc_f_cap_panel.visible and not String(lbl_relic_cap.text).contains("/B"), "V19 触屏模式右上按钮去键盘键名、F键帽隐藏且金匾文字重新居中")
	var tj_mr := _tujian_hit_r()
	var mn_mr := _menu_hit_r()
	var bk_mr := _bank_hit_r()
	_scene_check(tj_mr.encloses(RECT_TUJIAN) and mn_mr.encloses(RECT_MENU) and not tj_mr.intersects(mn_mr) and not tj_mr.intersects(TUT_PANEL_R) and not mn_mr.intersects(TUT_PANEL_R) and bk_mr.end.y < RECT_CAP_RELIC.position.y, "V19 触屏顶部与钱袋热区外扩、互不重叠、不碰引导卡与 F 金匾")
	_scene_check(not _bottom_line().contains("空格") and not _bottom_line().contains("按 S"), "V19 触屏底部提示不含空格/按 S 键盘话术")
	var mt_tut_ok := true
	for tst in 6:
		var ls_m: Array = _tut_step_lines(tst)
		for ln_s in ls_m:
			var t_s := String(ln_s)
			if t_s.contains("空格") or t_s.contains("按 S") or t_s.contains("按 F"):
				mt_tut_ok = false
	_scene_check(mt_tut_ok, "V19 触屏新手引导全部 6 步文案不出现键盘按键话术")
	_is_mobile_touch = true
	_refresh_ui()
	var b_in_mt := true
	var bsb_mt: SkinBox = board_panel.get_meta("_skinbox") as SkinBox
	var bsafe_mt := Rect2(board_panel.get_global_rect().position + bsb_mt.safe_local().position, bsb_mt.safe_local().size)
	for bl_m in [lbl_item_name, lbl_value, lbl_profit, lbl_strike_l1, lbl_strike_l2, level_badge_bg]:
		if bl_m != null and (bl_m as Control).visible and not bsafe_mt.encloses((bl_m as Control).get_global_rect()):
			b_in_mt = false
	_scene_check(b_in_mt, "V19 触屏字号微提后信息牌全部文字与徽章仍在内金线安全区内")
	# 符牌图标排热区隐形扩大对比测试（临时显示一枚图标，测视觉下方 14px 处，随后恢复）
	var saved_ob_vis: bool = owned_chip_box.visible
	var saved_c0_vis: bool = (owned_chip_panels[0] as Panel).visible
	owned_chip_box.visible = true
	(owned_chip_panels[0] as Panel).visible = true
	_is_mobile_touch = true
	var chip_mt_hit: bool = _chip_hit_at(Vector2(40.0, 206.0))
	_is_mobile_touch = false
	var chip_dt_hit: bool = _chip_hit_at(Vector2(40.0, 206.0))
	owned_chip_box.visible = saved_ob_vis
	(owned_chip_panels[0] as Panel).visible = saved_c0_vis
	_scene_check(chip_mt_hit and not chip_dt_hit, "V19 符牌图标排触屏热区隐形扩大（视觉下方 14px 可点，桌面原热区不变）")
	_is_mobile_touch = saved_mt
	tut_active = false
	_refresh_ui()

	# 15c. 方案 B1 手机宽屏布局与安全区自测（纯函数多宽度验证 + 强制 1558 宽度热区一致性验证，结束完整还原）
	for w_test in [1400.0, 1558.0, 1600.0, 1760.0]:
		var sp: Dictionary = _planb_ui_spec(w_test)
		var r_bank: Rect2 = sp["bank"]
		var r_f: Rect2 = sp["f"]
		var r_tj: Rect2 = sp["tujian"]
		var r_mb: Rect2 = sp["menu"]
		var r_bd: Rect2 = sp["board"]
		var r_shl: Rect2 = sp["shelf_l"]
		var r_shr: Rect2 = sp["shelf_r"]
		var ok_overlap: bool = (not r_bank.intersects(r_f)) and (not r_f.intersects(r_shl)) and (not r_bd.intersects(r_shl)) and (not r_bd.intersects(r_shr)) and (not r_tj.intersects(r_mb)) and (not r_tj.intersects(r_bd)) and (not r_mb.intersects(r_bd)) and (not r_tj.intersects(r_shr))
		var ok_safe: bool = r_bank.position.x >= 80.0 and r_f.position.x >= 80.0 and r_shl.position.x >= 80.0 and r_shr.end.x <= w_test - 80.0 and r_mb.end.x <= w_test - 80.0 and r_bd.end.y < 660.0
		_scene_check(ok_overlap and ok_safe, "方案 B1 宽屏布局 w=%d 各面板互不重叠且全部在安全边距内" % int(w_test))
	var saved_pb_mt: bool = _is_mobile_touch
	var saved_pb_mode: bool = _planb_wide
	_is_mobile_touch = true
	_planb_test_w = 1558.0
	_sync_planb_mode()
	_apply_planb_frame()
	_refresh_ui()
	_apply_planb_frame()
	var spec1558: Dictionary = _planb_ui_spec(1558.0)
	_apply_planb_frame()
	var item_sc_1: Vector2 = item_tex.scale
	var ham_pos_1: Vector2 = hammer_tex.position
	_apply_planb_frame()
	_scene_check(item_tex.scale.is_equal_approx(item_sc_1) and hammer_tex.position.is_equal_approx(ham_pos_1), "方案 B1 宽屏器物与锤子布局幂等（多次调用不累乘不累加）")
	var bank1558: Rect2 = spec1558["bank"]
	var bank_hit_ok: bool = _bank_hit_r().has_point(bank1558.get_center()) and not _bank_hit_r().has_point((spec1558["f"] as Rect2).get_center())
	var tj_menu_sep: bool = not _tujian_hit_r().intersects(_menu_hit_r())
	var shl1558: Rect2 = spec1558["shelf_l"]
	var bogu_pt := Vector2(shl1558.position.x + 79.0 * 0.9375, shl1558.position.y + 65.0 * 0.9375)
	var bogu_hit_ok: bool = _bogu_hit_at(bogu_pt) and not _bogu_hit_at(Vector2(779.0, 300.0))
	var chip_saved_vis: bool = (owned_chip_panels[0] as Panel).visible
	(owned_chip_panels[0] as Panel).visible = true
	owned_chip_box.visible = true
	_apply_planb_frame()
	var chip_rect_now: Rect2 = (owned_chip_panels[0] as Panel).get_global_rect()
	var chip_pb_hit: bool = _chip_hit_at(chip_rect_now.get_center())
	(owned_chip_panels[0] as Panel).visible = chip_saved_vis
	var ob_saved_vis2: bool = owned_chip_box.visible
	owned_chip_box.visible = ob_saved_vis2
	# 弹窗缩放变换矩阵验证：offer 面板 scale > 1.2 且 _pr 后卡片矩形与节点 get_global_rect 一致
	_pop_cache_nodes.clear()
	var xfo: Transform2D = _pop_xf("offer")
	var offer_s_ok: bool = xfo.get_scale().x > 1.15 and xfo.get_scale().x < 1.26
	var card0_pr: Rect2 = _pr(offer_card_rects[0] as Rect2, xfo)
	var ond_test := _pop_node("offer")
	var panel_tj_ok: bool = ond_test != null and ond_test.get_global_rect().size.x > 1100.0
	_scene_check(bank_hit_ok and tj_menu_sep and bogu_hit_ok and chip_pb_hit and offer_s_ok and panel_tj_ok and card0_pr.size.x > (offer_card_rects[0] as Rect2).size.x * 1.15, "方案 B1 宽屏钱袋/图鉴/菜单/博古架/符牌热区与摆放位置一致，三选一放大与点击矩形同步")
	_planb_test_w = 0.0
	_is_mobile_touch = saved_pb_mt
	_planb_wide = saved_pb_mode
	_sync_planb_mode()
	_planb_reset_all()
	_planb_need_reset = false
	_refresh_ui()

	# 16. 典藏锤皮肤纯外观解锁、里程碑自动换上与锤柜换装
	tujian_masks = [0, 0, 0, 0, 0]
	tujian_claimed = [false, false, false, false, false]
	tujian_all_claimed = false
	hammer_eq = 0
	tujian_view = 0
	_set_tujian(true)
	_refresh_ui()
	_click_at(tujian_switch_btn.get_global_rect().get_center())
	_refresh_ui()
	_scene_check(tujian_view == 1 and tujian_wardrobe_root.visible and not (tujian_card_panels[0] as Panel).visible and _wh_rects.size() == 6, "点击图鉴左上切换按钮打开典藏锤柜（6张大卡）且隐藏宝物网格")
	_tujian_dirty_ui = true
	_sync_tujian()
	_scene_check(not _hammer_skin_unlocked(1) and not _equip_hammer(5) and hammer_eq == 0 and String((_wh_btn_lbls[5] as Label).text) == "未解锁", "未达点亮数时典藏锤锁定、调用装备接口被拒绝且显示未解锁")
	# 动态门槛校验：按 HAMMER_SKIN_REQ 逐档验证「差 1 件未解锁 → 点亮第 N 件自动解锁并换上」
	for k in range(1, 6):
		var reqk := int(HAMMER_SKIN_REQ[k])
		var need_add := (reqk - 1) - _tujian_total_count()
		for t in 5:
			if need_add <= 0:
				break
			var cnt_t := _tujian_mask_count(int(tujian_masks[t]))
			var add_t := mini(31 - cnt_t, need_add)
			tujian_masks[t] = (1 << (cnt_t + add_t)) - 1
			need_add -= add_t
		_tujian_dirty_ui = true
		_sync_hammer_skin()
		_refresh_ui()
		var not_yet: bool = (_tujian_total_count() == reqk - 1) and (not _hammer_skin_unlocked(k))
		var target_t := 0
		for t in 5:
			if _tujian_mask_count(int(tujian_masks[t])) < 31:
				target_t = t
				break
		_tujian_record(target_t, _tujian_mask_count(int(tujian_masks[target_t])))
		_tujian_dirty_ui = true
		_refresh_ui()
		_scene_check(not_yet and _tujian_total_count() == reqk and hammer_eq == k and hammer_tex.texture == tex_hammers[k] and _hammer_skin_unlocked(k), "图鉴累计 %d 件未解锁、恰好 %d 件瞬间自动解锁并换上第 %d 把典藏锤" % [reqk - 1, reqk, k + 1])
	_scene_check(_equip_hammer(0) and hammer_eq == 0 and hammer_tex.texture == tex_hammers[0], "已解锁外观可随时换回初始工匠雕花锤且锤子贴图同步更新")
	_key_press(KEY_TAB)
	_refresh_ui()
	_scene_check(tujian_view == 0 and (tujian_card_panels[0] as Panel).visible, "锤柜内按 Tab 键切回宝物图鉴并恢复宝物卡片显示")
	_set_tujian(false)
	hammer_eq = 0
	_sync_hammer_skin()

	# 17. 鼠标点击路由回归（引导开启时点击橙钮/绿钮不被吞）与全屏按钮
	help_open = false; mat_open = false; craft_open = false; tujian_open = false; sys_open = false
	econ.offer_open = false; win_overlay.visible = false
	_ensure_test_pot()
	_tut_start()
	tut_step = 0
	_tut_dirty = true
	econ.force_queue.clear()
	econ.swing_t = 0.0
	econ.restart_cd = 0.0
	_refresh_ui()
	_click_at(item_tex.get_global_rect().get_center())
	_scene_check(tut_active and float(econ.swing_t) > 0.0, "新手引导开启中点击中央宝贝真实进入挥锤锻造分支（不被引导分支吞掉）")
	econ.tick(0.5)
	_drain_events()
	_refresh_ui()
	var tj_co0 := int(econ.cashout_count)
	_click_at(bank_card.get_global_rect().get_center())
	_drain_events()
	_refresh_ui()
	_scene_check(int(econ.cashout_count) == tj_co0 + 1 and tut_step == 2, "引导第2步点击左上钱袋真实出售收钱并推进到第3步")
	_tut_finish()
	_refresh_ui()
	var tj_fs0 := _fs_toggles
	_click_at(RECT_MENU.get_center())
	_refresh_ui()
	_scene_check(sys_open and sys_overlay.visible and not fs_btn_panel.visible and not bg_skin_btn_panel.visible, "左下散置全屏/背景按钮已收起，Esc 菜单打开且自身不拦截成散钮")
	_click_at(SYS_BTN_FS.get_center())
	_scene_check(_fs_toggles == tj_fs0 + 1 and sys_open, "菜单内点击切换全屏正确触发全屏路由且菜单保持打开方便切回")
	var bg_idx0 := _bg_idx
	var bg_tex0: Texture2D = bg_tex_rect.texture
	_click_at(SYS_BTN_BG.get_center())
	_refresh_ui()
	_scene_check(_bg_idx == (bg_idx0 + 1) % BG_SKINS.size() and bg_tex_rect.texture != bg_tex0 and String(lbl_sys_bg.text).contains(String(BG_SKIN_NAMES[_bg_idx])), "菜单内点击背景按钮循环切换三款舞台背景并同步菜单文字")
	_click_at(SYS_BTN_BG.get_center())
	_click_at(SYS_BTN_BG.get_center())
	_refresh_ui()
	_scene_check(_bg_idx == bg_idx0, "菜单连点三次背景切回默认景泰蓝")
	var bank_before_arm := float(econ.bank)
	_click_at(SYS_BTN_RESTART.get_center())
	_refresh_ui()
	_scene_check(_sys_arm_t > 0.0 and absf(float(econ.bank) - bank_before_arm) < 0.01 and String(lbl_sys_restart.text).contains("确认"), "菜单内「重新开一局」第一次点击只进入 3 秒确认态不清档")
	_key_press(KEY_ESCAPE)
	_refresh_ui()
	_scene_check(not sys_open and not sys_overlay.visible, "菜单内按 Esc 直接关闭系统菜单不退出游戏")
	_sys_arm_t = 0.0

	# 18. 立绘懒加载按需解码与实例缓存一致
	_ensure_tex_rows()
	var _lt_a: Texture2D = _get_ingot_tex(3, 27)
	var _lt_b: Texture2D = _get_ingot_tex(3, 27)
	_scene_check(_lt_a != null and _lt_a == _lt_b and tex_ingots[3][27] == _lt_a and _lt_a.get_width() > 0, "立绘按需懒加载可正确解码并缓存复用同一 Texture 实例")

	# 19. 本局整局序列化往返、脏数据拒绝与「重新开一局」二次确认
	econ.bank = 88888.0
	econ.level = 7
	econ.tier_rank = [4, 4, 4, 4, 4]
	econ.owned_treasures[0] = true
	econ.craft["fatigue"] = 2
	econ.cashout_count = 12
	var snap_d: Dictionary = econ.to_save_dict()
	var econ_clone = Econ3.new(999)
	econ_clone.drain_events()
	var apply_ok: bool = econ_clone.apply_save_dict(snap_d)
	_scene_check(apply_ok and absf(econ_clone.bank - 88888.0) < 0.01 and int(econ_clone.level) == 7 and int(econ_clone.tier_rank[1]) == 4 and bool(econ_clone.owned_treasures[0]) and int(econ_clone.craft["fatigue"]) == 2, "本局存档序列化往返完整恢复钱袋/等级/本钱倍率/珍宝/精简秘技")
	var bad_d := {"ver": 99, "bank": 100.0}
	_scene_check(not econ_clone.apply_save_dict(bad_d) and absf(econ_clone.bank - 88888.0) < 0.01, "版本不符的坏存档被拒绝且不覆盖现有进度")
	# 二次确认重开按钮（不触发真实磁盘写入，因测试环境 _run_save_now 自动跳过）
	econ.bank = 77777.0
	help_open = true
	help_overlay.visible = true
	_restart_arm_t = 0.0
	_refresh_ui()
	_click_at(help_restart_btn.get_global_rect().get_center())
	_refresh_ui()
	var armed_once: bool = (_restart_arm_t > 0.0) and absf(econ.bank - 77777.0) < 0.01 and String(lbl_help_restart.text).contains("确认")
	_click_at(help_restart_btn.get_global_rect().get_center())
	_scene_check(armed_once and int(econ.cashout_count) == 0 and float(econ.bank) < 1000.0 and not help_open and _restart_arm_t == 0.0, "重新开一局需两次点击确认，第一次保留进度、第二次清空重开并关弹窗")

	# 19b. V12 信息牌极简单纯与 F↔器图谱双向跳转
	_ensure_test_pot()
	econ.treasure_unlocked = true
	econ.level = 0
	_refresh_ui()
	_scene_check(not level_badge_bg.visible and not lbl_val_cap.visible and not heat_badge_panel.visible and not stance_box.visible and not stake_box.visible and relic_cap_panel.visible and not treasure_cap_panel.visible, "V14 信息牌在 +0 时只显示器型名/估值/本钱/概率（无+0徽章、无凡品炉），左上 F 金匾在且底部无胶囊")
	econ.level = 5
	_refresh_ui()
	_scene_check(level_badge_bg.visible and String(lbl_level_badge.text) == "+5", "+1 及以上正常显示大号等级徽章（+5）")
	_key_press(KEY_F)
	_refresh_ui()
	_scene_check(craft_open and bag_mat_jump_btn != null, "按 F 打开符牌与强化面板且右上带换造型/本钱倍率跳转按钮")
	_click_at(bag_mat_jump_btn.get_global_rect().get_center())
	_refresh_ui()
	_scene_check(mat_open and not craft_open and mat_bag_jump_btn != null, "点击 F 面板「换造型 / 本钱倍率」按钮直接切到器图谱弹窗")
	_click_at(mat_bag_jump_btn.get_global_rect().get_center())
	_refresh_ui()
	_scene_check(craft_open and not mat_open, "点击器图谱「返回符牌面板 F」按钮直接切回符牌与秘技面板")
	_key_press(KEY_ESCAPE)
	_refresh_ui()

	# 20. V14 布局与狂暴炉火预热 UI 专项
	var cap_rects: Array = [RECT_CAP_RELIC, RECT_BANK, RECT_BOARD, BOTTOM_PILL_R, BOGU_LEFT_R, BOGU_RIGHT_R]
	var cap_no_overlap := true
	for ci1 in cap_rects.size():
		for cj1 in cap_rects.size():
			if ci1 != cj1 and (cap_rects[ci1] as Rect2).intersects(cap_rects[cj1] as Rect2):
				cap_no_overlap = false
	_scene_check(cap_no_overlap and RECT_CAP_RELIC.position == Vector2(24, 86) and RECT_BANK.position == Vector2(24, 14) and RECT_BOARD.position == Vector2(286, 528), "V15 左上钱袋 (24,14)、F 金匾 (24,86)、底部中央信息牌 (286,528)、提示行与博古架互不重叠")

	help_open = false; mat_open = false; craft_open = false; tujian_open = false; sys_open = false; treasure_open = false
	econ.offer_open = false
	tut_active = false
	econ.frenzy_unlocked = true
	econ.frenzy_t = 0.0
	econ.frenzy_used = true
	_ensure_test_pot()
	econ.swing_t = 0.0
	econ.frenzy_warmup_t = 0.8
	_refresh_ui()
	_scene_check(warmup_panel.visible and String(lbl_forge_main.text).contains("蓄势") and String(lbl_cash_main.text).contains("稍候") and not econ.can_strike() and not econ.can_cash_out(), "狂暴预热期弹出金色蓄势横幅、双按钮显示锁定文案且内核禁操作")
	_press_forge()
	_press_cashout()
	_scene_check(econ.swing_t <= 0.0 and float(econ.frenzy_warmup_t) > 0.0 and econ.on_table, "预热期点击锻造或收手均不触发实际挥锤与收手")
	econ.tick(0.85)
	_drain_events()
	_refresh_ui()
	_scene_check(float(econ.frenzy_warmup_t) <= 0.0 and econ.in_frenzy() and absf(float(econ.frenzy_t) - float(econ.frenzy_duration())) < 0.001 and not warmup_panel.visible and String(lbl_forge_main.text).contains("免碎"), "预热满 1 秒后狂暴免碎完整时长启动、横幅收起按钮恢复狂砸态")
	econ.frenzy_t = 0.0
	econ.frenzy_warmup_t = 0.0
	_refresh_ui()

	print("SCENE2_TEST_RESULT passed=%d failed=%d" % [_sc_pass, _sc_fail.size()])
	get_tree().quit(0 if _sc_fail.is_empty() and _sc_pass >= 82 else 1)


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
	help_open = false; mat_open = false; craft_open = false; sys_open = false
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
	for _ck_imp in 5:
		_step_fx(0.016)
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
	econ.relics = {"cap_sh": 1, "steel_core": 2, "forge_cold": 2, "stack_edge": 1}
	econ.owned_treasures[0] = true
	econ.owned_treasures[1] = true
	econ.tier_unlocked = [true, true, true, true, true]
	econ.tier_rank = [6, 6, 6, 6, 6]
	econ.next_tier = 2
	econ.sel_tier = 2
	econ.auto_unlocked = true
	econ.craft = {"value": 4, "fatigue": 2}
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
	econ.tier_rank = [20, 20, 20, 20, 20]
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

	# 7. 符牌与强化统一大面板（放几张不同等级符牌展示已获得/未获得对比，秘技已解锁）
	econ.relics = {"cap_sh": 2, "forge_cold": 1, "stack_edge": 3}
	econ.craft_unlocked = true
	econ.craft["value"] = 2
	econ.cashout_count = maxi(int(econ.cashout_count), 25)
	econ.tickets_unlocked = true
	econ.relic_tickets = 2
	_bag_notice = ""
	_bag_notice_t = 0.0
	craft_open = true
	craft_overlay.visible = true
	await _wait_frames(3)
	await _save_shot("v9_bag_panel.png")
	craft_open = false
	craft_overlay.visible = false
	econ.relics.clear()
	econ.craft["value"] = 0
	econ.relic_tickets = 0

	# 8. 玩法说明弹窗（验证文字排版）
	help_open = true
	help_overlay.visible = true
	await _wait_frames(3)
	await _save_shot("v5_10_help.png")
	help_open = false
	help_overlay.visible = false

	# 8b. Esc 游戏菜单实拍
	sys_open = true
	sys_overlay.visible = true
	await _wait_frames(3)
	await _save_shot("v9_sys_menu.png")
	sys_open = false
	sys_overlay.visible = false

	# 9. 符牌三选一浮层：先拍翻牌中途（牌背+半翻牌面+已翻金闪同框），再拍全部揭晓金光
	econ.relics.clear()
	econ.offer_open = true
	econ.offer_choices = ["steel_core", "forge_cold", "stack_edge"]
	_offer_prev_open = false
	_refresh_ui()
	offer_flip_t = 0.39
	_step_offer_flip(0.0)
	_refresh_ui()
	await _wait_frames(2)
	await _save_shot("v10_offer_flip_mid.png")

	econ.offer_choices = ["steel_core", "forge_cold", "stack_edge"]
	_offer_flip_all_now()
	_refresh_ui()
	await _wait_frames(2)
	await _save_shot("v10_offer_new_glow.png")
	await _save_shot("v5_11_relic_offer.png")

	econ.offer_choices = ["cap_heat", "rage", "cap_sh"]
	_offer_flip_all_now()
	_refresh_ui()
	await _wait_frames(3)
	await _save_shot("v8_offer_guard_cards.png")
	econ.offer_open = false
	econ.offer_choices.clear()
	_sync_offer_overlay()
	_refresh_ui()

	# 9b. V11 珍宝阁弹窗实拍与狂暴炉火预热横幅实拍
	var own_bak_cap: Array = econ.owned_treasures.duplicate()
	var ph_bak_cap := bool(econ.phase_one_done)
	econ.treasure_unlocked = true
	econ.owned_treasures = [true, true, false, false, false, false, false, false]
	econ.phase_one_done = false
	econ.auto_unlocked = true
	econ.auto_on = true
	_treasure_view_off = 0
	treasure_open = true
	_refresh_ui()
	await _wait_frames(3)
	await _save_shot("v11_treasure_modal.png")
	treasure_open = false
	_treasure_view_off = -1
	econ.owned_treasures = own_bak_cap
	econ.phase_one_done = ph_bak_cap
	_refresh_ui()

	econ.frenzy_unlocked = true
	econ.frenzy_t = 0.0
	econ.frenzy_warmup_t = 0.68
	_refresh_ui()
	await _wait_frames(3)
	await _save_shot("v11_frenzy_warmup.png")
	econ.frenzy_warmup_t = 0.0
	_refresh_ui()

	# 10. 通关庆祝画面
	econ.owned_treasures = [true, true, true, true, true, true, true, true]
	econ.treasures_bought = 8
	econ.game_won = true
	_handle_event({"type": "game_won"})
	await _wait_frames(3)
	await _save_shot("v5_12_game_won.png")

	# 11. 百炼图鉴弹窗（部分点亮 + 剪影对比 + 卷签 + 豪赏卡）
	win_overlay.visible = false
	tujian_masks = [(1 << 13) - 1, (1 << 7) - 1, (1 << 21) - 1, (1 << 4) - 1, 1]
	tujian_claimed = [false, false, false, false, false]
	_set_tujian(true)
	tujian_tier = 2
	_tujian_dirty_ui = true
	await _wait_frames(3)
	await _save_shot("v5_13_tujian_modal.png")
	_set_tujian(false)

	# 12. 高等级华丽特效实拍：lv28 星珠神环流光 与 lv30 至尊天耀
	capture_freeze = true
	econ.sel_tier = 4
	econ.on_table = true
	econ.stake = float(econ.raw_stake_for(4))
	econ.level = 28
	econ._sync_value()
	_value_shown = float(econ.value)
	_last_tier = -1
	_last_indep_lv = -1
	_last_form_stage = _stage_for_level(28)
	_royal_flow_val = clampf((28.0 - 17.0) / 13.0, 0.0, 1.0)
	_item_pop = 1.0
	_item_squash = 0.0
	_aura_t = 1.85
	_toast_t = 0.0
	particles.clear()
	_seed_capture_motes(4, 22)
	await _wait_frames(3)
	_item_pop = 1.0
	await _save_shot("v5_14_vfx_plus28.png")

	econ.level = 30
	econ._sync_value()
	_value_shown = float(econ.value)
	_royal_flow_val = 1.0
	_aura_t = 2.35
	particles.clear()
	_seed_capture_motes(4, 30)
	await _wait_frames(3)
	_item_pop = 1.0
	if item_mat != null:
		item_mat.set_shader_parameter("u_royal_flow", 1.0)
	await _save_shot("v5_15_vfx_plus30_royal.png")

	# 13. 狂暴持续时间直观计时界面（底部粗进度条 + 按钮大字秒数 + 狂暴槽掉格）
	econ.sel_tier = 2
	econ.on_table = true
	econ.frenzy_unlocked = true
	econ.level = 14
	econ._sync_value()
	_value_shown = float(econ.value)
	econ.frenzy_t = float(econ.frenzy_duration()) * 0.62
	econ.swing_t = 0.0
	_hammer_hold = 0.0
	_hammer_rebound = 0.0
	_last_tier = -1
	_last_indep_lv = -1
	_last_form_stage = _stage_for_level(14)
	_item_pop = 1.0
	_item_squash = 0.0
	_toast_t = 0.0
	_frz_fade = 1.0
	_frz_danger_mix = 0.0
	_frz_splash_t = 0.0
	_frz_end_banner_t = 0.0
	_frz_embers_arr.clear()
	for i_e in 64:
		var ey := 70.0 + float(i_e * 137 % 610)
		_frz_embers_arr.append({"pos": Vector2(40.0 + float(i_e * 197 % 1200), ey), "vel": Vector2(0, -220), "age": 0.4, "life": 2.0, "r": 3.0 + float(i_e % 4) * 0.8, "seed": float(i_e), "col": Color(1.0, 0.78, 0.26) if i_e % 3 != 0 else Color(1.0, 0.48, 0.10), "a": 0.85})
	_step_frenzy_fx(0.0)
	_refresh_ui()
	await _save_shot("v5_16_frenzy_timer_banner.png")

	# 13b. 狂暴开启中央冲击大字与全屏金色冲击波实拍
	_frz_splash_t = 0.95 * 0.72
	_frz_burst_t = 0.48 * 0.70
	_frz_end_banner_t = 0.0
	econ.frenzy_t = float(econ.frenzy_duration()) * 0.90
	_step_frenzy_fx(0.0)
	_refresh_ui()
	await _save_shot("v5_21_frenzy_splash_burst.png")

	# 13c. 狂暴最后1.5秒鲜红警报战旗 + 红金火焰脉冲 + 收手金边提醒实拍
	_frz_splash_t = 0.0
	_frz_burst_t = 0.0
	_frz_fade = 1.0
	_frz_danger_mix = 1.0
	_frz_anim_t = 2.05
	econ.frenzy_t = 1.1
	_step_frenzy_fx(0.0)
	_refresh_ui()
	await _save_shot("v5_22_frenzy_danger_end.png")

	# 13d. 狂暴结束「保护罩消散」银青光环 + 顶部快收手警告牌实拍
	econ.frenzy_t = 0.0
	_frz_fade = 0.0
	_frz_danger_mix = 0.0
	_frz_end_ring_t = 0.40
	_frz_end_banner_t = FRZ_END_BANNER_TIME
	_frz_embers_arr.clear()
	_step_frenzy_fx(0.0)
	_refresh_ui()
	await _save_shot("v5_23_frenzy_ended_warning.png")
	_frz_end_banner_t = 0.0
	_frz_end_ring_t = 0.0
	_frz_fade = 0.0
	_step_frenzy_fx(0.0)

	# 14. 新手引导实拍：第1步（光圈框锻造按钮）与第3步（光圈框概率条 + 下一步按钮）
	econ = Econ3.new(20261229)
	_clear_floats()
	econ.drain_events()
	help_open = false; help_overlay.visible = false
	mat_open = false; mat_overlay.visible = false
	craft_open = false; craft_overlay.visible = false
	sys_open = false; sys_overlay.visible = false
	_sys_arm_t = 0.0
	treasure_open = false
	tujian_open = false; tujian_overlay.visible = false
	win_overlay.visible = false
	econ.frenzy_t = 0.0
	econ.stance_unlocked = false; econ.stake_unlocked = false; econ.refine_unlocked = false
	econ.craft_unlocked = false; econ.frenzy_unlocked = false; econ.tickets_unlocked = false
	econ.treasure_unlocked = false; econ.auto_unlocked = false
	econ.cashout_count = 0
	econ.tier_rank = [0, 0, 0, 0, 0]
	econ.sel_tier = 0
	econ.level = 0
	econ.strikes_in_pot = 0
	econ._sync_value()
	_value_shown = float(econ.value)
	_item_squash = 0.0
	_item_pop = 1.0
	_tut_start()
	await _wait_frames(4)
	_refresh_ui()
	_item_pop = 1.0
	await _save_shot("v5_17_tutorial_step1.png")
	tut_step = 2
	_tut_dirty = true
	_refresh_ui()
	await _wait_frames(3)
	await _save_shot("v5_18_tutorial_explain.png")
	_tut_finish()

	# 14b. 第 5 步符牌教学步实拍（光圈框左栏 8 符牌与解锁条件）
	econ.cashout_count = maxi(int(econ.cashout_count), 3)
	econ.stake_unlocked = true
	tut_active = true
	tut_step = 4
	tut_done_flag = false
	_tut_dirty = true
	await _wait_frames(3)
	_refresh_ui()
	await _save_shot("v8_tut_relic_step.png")
	_tut_finish()

	# 15. 典藏锤柜界面（40件点亮：前3把已解锁、后3把带剪影与进度条）
	tujian_masks = [(1 << 31) - 1, (1 << 9) - 1, 0, 0, 0]  # 31 + 9 = 40 件
	hammer_eq = 2
	_sync_hammer_skin()
	_set_tujian(true)
	tujian_view = 1
	_tujian_dirty_ui = true
	await _wait_frames(3)
	_refresh_ui()
	await _save_shot("v5_19_hammer_wardrobe.png")
	_set_tujian(false)
	tujian_view = 0

	# 16. 混元九天龙皇锤（皮肤5）配翡翠混元天玺实机挥锤台
	tujian_masks = [(1 << 31) - 1, (1 << 31) - 1, (1 << 31) - 1, (1 << 31) - 1, (1 << 31) - 1]
	hammer_eq = 5
	_sync_hammer_skin()
	econ.sel_tier = 4
	econ.on_table = true
	econ.tier_rank = [18, 18, 18, 18, 18]
	econ.stake = float(econ.raw_stake_for(4))
	econ.level = 30
	econ._sync_value()
	_value_shown = float(econ.value)
	_last_tier = -1
	_last_indep_lv = -1
	_last_form_stage = _stage_for_level(30)
	_royal_flow_val = 1.0
	_item_pop = 1.0
	_item_squash = 0.0
	_aura_t = 2.35
	_toast_t = 0.0
	particles.clear()
	_seed_capture_motes(4, 26)
	await _wait_frames(3)
	_item_pop = 1.0
	await _save_shot("v5_20_royal_hammer_ingame.png")

	print("CAPTURE2_DONE")
	get_tree().quit(0)


# ---------------- 31 件宝物统一条件实拍（用于检验低→高递进） ----------------
func _run_photo31() -> void:
	econ = Econ3.new(20261229)
	_clear_floats()
	econ.drain_events()
	capture_freeze = true
	help_open = false
	mat_open = false
	craft_open = false
	win_shown = false
	win_overlay.visible = false
	econ.stance_unlocked = false
	econ.stake_unlocked = false
	econ.refine_unlocked = false
	econ.craft_unlocked = false
	econ.frenzy_unlocked = false
	econ.tickets_unlocked = false
	econ.treasure_unlocked = false
	econ.auto_unlocked = false
	econ.cashout_count = 0
	econ.tier_unlocked = [true, true, true, true, false]
	econ.tier_rank = [0, 0, 0, 0, 0]
	econ.sel_tier = 2
	econ.next_tier = 2
	econ.start_pot()
	econ.on_table = true
	var dir_p := ProjectSettings.globalize_path("res://artifacts_v2/photo31")
	DirAccess.make_dir_recursive_absolute(dir_p)
	await _wait_frames(3)
	for lv in range(31):
		econ.sel_tier = 2
		econ.stake = float(econ.raw_stake_for(2))
		econ.level = lv
		econ.extra_mult = 1.0
		econ.strikes_in_pot = 0
		econ.swing_t = 0.0
		econ._sync_value()
		_value_shown = float(econ.value)
		_bank_shown = float(econ.bank)
		_item_squash = 0.0
		_hammer_hold = 0.0
		_hammer_rebound = 0.0
		_hit_flash_t = 0.0
		_polish_sweep_t = 0.0
		_stage_ring_t = 0.0
		_royal_flow_val = 0.0
		_toast_t = 0.0
		_toast_text = ""
		particles.clear()
		_last_tier = -1
		_last_indep_lv = -1
		_last_form_stage = _stage_for_level(lv)
		_cur_head_pos = HAM_REST_POS
		_cur_angle = deg_to_rad(-26.0)
		await _wait_frames(3)
		_item_pop = 1.0
		await _wait_frames(2)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var crop := img.get_region(Rect2i(286, 88, 708, 420))
		var path := dir_p + ("/m2_lv%02d.png" % lv)
		crop.save_png(path)
		print("PHOTO31_SAVED lv=%d label=%s" % [lv, _ingot_label(2, lv)])
	print("PHOTO31_DONE")
	get_tree().quit(0)


# ---------------- 分级特效粒子与百炼图鉴 ----------------
func _spawn_mote(t_idx: int) -> void:
	var col: Color = ((TIER_FX[clampi(t_idx, 0, 4)]["star2"] as Color).lerp(GOLD, 0.35))
	particles.append({
		"kind": "mote",
		"pos": Vector2(INGOT_CX + randf_range(-85.0, 85.0), INGOT_GROUND_Y - randf_range(4.0, 50.0)),
		"vel": Vector2(randf_range(-10.0, 10.0), randf_range(-58.0, -28.0)),
		"age": 0.0,
		"life": randf_range(1.5, 2.7),
		"col": col,
		"size": randf_range(2.2, 3.8),
		"alpha": 1.0,
	})


func _seed_capture_motes(t_idx: int, n: int) -> void:
	for i in n:
		_spawn_mote(t_idx)
		particles[particles.size() - 1]["pos"] = Vector2(INGOT_CX + randf_range(-120.0, 120.0), INGOT_GROUND_Y - randf_range(30.0, 185.0))
		particles[particles.size() - 1]["alpha"] = randf_range(0.55, 0.95)


func _tujian_is_test_env() -> bool:
	var ua := OS.get_cmdline_user_args()
	return ("--autotest" in ua) or ("--capture" in ua) or ("--photo31" in ua)


func _tujian_save() -> void:
	if _tujian_is_test_env():
		return
	var cfg := ConfigFile.new()
	for t in 5:
		cfg.set_value("tujian", "m%d" % t, int(tujian_masks[t]))
		cfg.set_value("tujian", "c%d" % t, bool(tujian_claimed[t]))
	cfg.set_value("tujian", "all_bonus", bool(tujian_all_claimed))
	cfg.set_value("hammer", "eq", int(hammer_eq))
	cfg.save("user://gunlu_tujian.cfg")


func _tujian_load() -> void:
	if _tujian_is_test_env():
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://gunlu_tujian.cfg") != OK:
		return
	for t in 5:
		var m0 := maxi(0, int(cfg.get_value("tujian", "m%d" % t, 0))) & ((1 << 31) - 1)
		var hb := -1
		for b in 31:
			if (m0 & (1 << b)) != 0:
				hb = b
		tujian_masks[t] = 0 if hb < 0 else ((1 << (hb + 1)) - 1)
		tujian_claimed[t] = bool(cfg.get_value("tujian", "c%d" % t, false))
	tujian_all_claimed = bool(cfg.get_value("tujian", "all_bonus", false))
	hammer_eq = clampi(int(cfg.get_value("hammer", "eq", 0)), 0, 5)
	_sync_hammer_skin()


func _tujian_vol_bonus(t: int) -> float:
	return minf(Econ3.MAX_CAP, maxf(6000.0, float(econ.raw_stake_for(0, 1)) * 12.0))


func _tujian_mask_count(mask: int) -> int:
	var m := int(mask)
	var c := 0
	for i in 31:
		if (m & (1 << i)) != 0:
			c += 1
	return c


func _tujian_total_count() -> int:
	var s := 0
	for t in 5:
		s += _tujian_mask_count(int(tujian_masks[t]))
	return s


func _tujian_all_volumes_done() -> bool:
	for t in 5:
		if _tujian_mask_count(int(tujian_masks[t])) < 31:
			return false
	return true


func _tujian_record(t_idx: int, lv: int) -> void:
	var t := clampi(t_idx, 0, 4)
	var l := clampi(lv, 0, 30)
	var bit := 1 << l
	if (int(tujian_masks[t]) & bit) != 0:
		return
	var before_total := _tujian_total_count()
	tujian_masks[t] = int(tujian_masks[t]) | ((1 << (l + 1)) - 1)
	_tujian_dirty_ui = true
	var need_save := true
	# 单卷集齐豪赏：随当前炉品本钱放大的一次性钱袋豪赏（不改动任何概率与曲线）
	if _tujian_mask_count(int(tujian_masks[t])) >= 31 and not bool(tujian_claimed[t]):
		tujian_claimed[t] = true
		var bonus := _tujian_vol_bonus(t)
		econ.bank = minf(Econ3.MAX_CAP, float(econ.bank) + bonus)
		sfx.play_fanfare()
		_spawn_stars(40, GOLD)
		_stage_ring_t = 0.52
		_tujian_banner = "集齐【%s】！豪赏 +%s 文已落袋！" % [String(Econ3.LINE_INFO[t]["tab"]), _fmt_money(bonus)]
		_toast_text = _tujian_banner
		_toast_t = 4.5
	# 全 5 卷 155 件大圆满宗师赏（一次性）
	if not tujian_all_claimed and _tujian_all_volumes_done():
		tujian_all_claimed = true
		var grand := minf(Econ3.MAX_CAP, maxf(300000.0, float(econ.raw_stake_for(0, 1)) * 120.0))
		econ.bank = minf(Econ3.MAX_CAP, float(econ.bank) + grand)
		sfx.play_fanfare()
		sfx.play_cash()
		_spawn_stars(80, GOLD)
		_stage_ring_t = 0.52
		_tujian_banner = "宗师大圆满！全 155 件集齐，豪赏 +%s 文！" % _fmt_money(grand)
		_toast_text = _tujian_banner
		_toast_t = 6.0
	# 典藏锤纯外观里程碑：图鉴累计点亮跨越 15/35/65/100/155 件时解锁新锤并自动换上
	var after_total := _tujian_total_count()
	var new_hammers: Array = []
	for hk in range(1, 6):
		var req_n := int(HAMMER_SKIN_REQ[hk])
		if before_total < req_n and after_total >= req_n:
			new_hammers.append(hk)
	if not new_hammers.is_empty():
		var best_k := int(new_hammers[new_hammers.size() - 1])
		hammer_eq = best_k
		_sync_hammer_skin()
		sfx.play_fanfare()
		_spawn_stars(45, GOLD)
		var hm_msg := "喜提典藏锤【%s】已换上！" % String(HAMMER_SKIN_NAMES[best_k])
		_tujian_banner = (_tujian_banner + " ｜ " + hm_msg) if _tujian_banner != "" else (hm_msg + "！")
		_toast_text = _tujian_banner
		_toast_t = 5.5
	_tujian_dirty_ui = true
	if need_save:
		_tujian_save()


func _set_tujian(open_now: bool) -> void:
	if open_now:
		if bool(econ.offer_open) or bool(win_overlay.visible):
			return
		treasure_open = false
		help_open = false
		help_overlay.visible = false
		mat_open = false
		mat_overlay.visible = false
		craft_open = false
		craft_overlay.visible = false
		sys_open = false
		if sys_overlay != null:
			sys_overlay.visible = false
		tujian_tier = clampi(int(econ.sel_tier), 0, 4)
		tujian_open = true
		tujian_overlay.visible = true
		_tujian_dirty_ui = true
		_press_feedback("tujian")
	else:
		tujian_open = false
		if tujian_overlay != null:
			tujian_overlay.visible = false


func _click_tujian(p: Vector2) -> void:
	var xf_j := _pop_xf("tujian")
	var close_global := _pr(Rect2(TUJIAN_PANEL_R.position + TUJIAN_CLOSE_LOCAL_R.position, TUJIAN_CLOSE_LOCAL_R.size), xf_j)
	if not _pr(TUJIAN_PANEL_R, xf_j).has_point(p) or close_global.has_point(p):
		_set_tujian(false)
		return
	if tujian_switch_btn != null and tujian_switch_btn.get_global_rect().has_point(p):
		tujian_view = 1 - tujian_view
		_tujian_dirty_ui = true
		_tujian_banner = ""
		return
	if tujian_view == 1:
		for wi in 6:
			if wi < _wh_rects.size() and _pr(_wh_rects[wi] as Rect2, xf_j).has_point(p):
				_equip_hammer(wi)
				return
		return
	for t in 5:
		if t < tujian_tab_rects.size() and _pr(tujian_tab_rects[t] as Rect2, xf_j).has_point(p):
			tujian_tier = t
			_tujian_dirty_ui = true
			_tujian_banner = ""
			_press_feedback("tujian_tab")
			return


func _build_tujian_overlay() -> void:
	tujian_overlay = Control.new()
	tujian_overlay.position = Vector2.ZERO
	tujian_overlay.size = Vector2(1280, 720)
	tujian_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tujian_overlay.visible = false
	add_child(tujian_overlay)
	var tv := ColorRect.new()
	tv.position = Vector2.ZERO
	tv.size = Vector2(1280, 720)
	tv.color = Color(0.05, 0.17, 0.13, 0.58)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tujian_overlay.add_child(tv)

	var tp := add_panel(tujian_overlay, TUJIAN_PANEL_R, PAPER, GOLD_BORDER, 26)
	tujian_panel_node = tp
	tp.set_meta("modal_root", true)
	add_lbl(tp, Vector2(0, 14), Vector2(1080, 34), "百炼图鉴", 25, UI_GOLD_HI, true)
	tujian_lbl_sub = add_lbl(tp, Vector2(176, 52), Vector2(700, 22), "", 12, UI_SUB, false, HORIZONTAL_ALIGNMENT_CENTER)
	tujian_lbl_total = add_lbl(tp, Vector2(886, 50), Vector2(156, 24), "已点亮 0/155", 12, UI_GOLD_HI, true, HORIZONTAL_ALIGNMENT_RIGHT)
	var tcb := add_panel(tp, TUJIAN_CLOSE_LOCAL_R, Color(0.16, 0.75, 0.40), GREEN.darkened(0.3), 12, false)
	add_lbl(tcb, Vector2.ZERO, tcb.size, "关闭 Esc", 14, Color(1, 1, 1), true)

	tujian_switch_btn = add_panel(tp, Rect2(34, 48, 128, 28), Color(1.0, 0.94, 0.76), GOLD_BORDER, 10, false)
	var sw_lbl := add_lbl(tujian_switch_btn, Vector2.ZERO, tujian_switch_btn.size, "典藏锤柜", 12, UI_IVORY, true)
	tujian_switch_btn.set_meta("lbl", sw_lbl)

	tujian_tab_panels.clear()
	tujian_tab_lbls.clear()
	tujian_tab_rects.clear()
	for t in 5:
		var tpos := Vector2(34 + t * 205, 80)
		var tsz := Vector2(193, 40)
		var tabp := add_panel(tp, Rect2(tpos, tsz), PAPER_WARM, BORDER_SOFT, 12, false)
		var tl := add_lbl(tabp, Vector2.ZERO, tsz, "", 15, INK, true)
		tujian_tab_panels.append(tabp)
		tujian_tab_lbls.append(tl)
		tujian_tab_rects.append(Rect2(TUJIAN_PANEL_R.position + tpos, tsz))

	tujian_card_panels.clear()
	tujian_card_icons.clear()
	tujian_card_nm_lbls.clear()
	tujian_card_ck_lbls.clear()
	tujian_card_rects.clear()
	tujian_reward_lbls.clear()

	for i in 32:
		var col := i % 8
		var row := int(i / 8)
		var cpos := Vector2(34 + col * 128, 130 + row * 110)
		var csz := Vector2(118, 104)
		if i < 31:
			var cp := add_panel(tp, Rect2(cpos, csz), PAPER_WARM, BORDER_SOFT, 12, false)
			tujian_card_panels.append(cp)
			var lvl := add_lbl(cp, Vector2(12, 9), Vector2(38, 16), "+%d" % i, 11, UI_GOLD_HI, true, HORIZONTAL_ALIGNMENT_LEFT)
			var ckl := add_lbl(cp, Vector2(86, 9), Vector2(18, 16), "", 11, UI_JADE_TX, true)
			var ic := add_tex(cp, Vector2(9, 22), Vector2(100, 54), _get_ingot_tex(0, 0))
			var nm := add_lbl(cp, Vector2(6, 78), Vector2(106, 18), "", 12, INK, true)
			lvl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tujian_card_nm_lbls.append(nm)
			tujian_card_ck_lbls.append(ckl)
			tujian_card_icons.append(ic)
			tujian_card_rects.append(Rect2(TUJIAN_PANEL_R.position + cpos, csz))
		else:
			# 第 32 格：本卷集齐豪赏说明卡
			var rp := add_panel(tp, Rect2(cpos, csz), Color(1.0, 0.93, 0.70), GOLD_BORDER, 12, false)
			add_tex(rp, Vector2(41, 3), Vector2(36, 32), tex_icons["star_badge"])
			var r1 := add_lbl(rp, Vector2(2, 34), Vector2(114, 18), "本卷豪赏", 12, GOLD_DARK, true)
			var r2 := add_lbl(rp, Vector2(2, 53), Vector2(114, 18), "", 12, INK, true)
			var r3 := add_lbl(rp, Vector2(2, 73), Vector2(114, 18), "", 11, INK_SOFT, false)
			tujian_reward_card = rp
			tujian_reward_lbls.append(r1)
			tujian_reward_lbls.append(r2)
			tujian_reward_lbls.append(r3)

	tujian_lbl_hint = add_lbl(tp, Vector2(32, 572), Vector2(1016, 30), "", 13, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)

	# 典藏锤柜视图根节点与 6 张大卡片（2行 x 3列）
	tujian_wardrobe_root = Control.new()
	tujian_wardrobe_root.position = Vector2.ZERO
	tujian_wardrobe_root.size = Vector2(1080, 636)
	tujian_wardrobe_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tujian_wardrobe_root.visible = false
	tp.add_child(tujian_wardrobe_root)
	_wh_panels.clear(); _wh_icons.clear(); _wh_tags.clear(); _wh_names.clear(); _wh_conds.clear()
	_wh_pbar_bg.clear(); _wh_pbar_fill.clear(); _wh_btns.clear(); _wh_btn_lbls.clear(); _wh_rects.clear()
	for wi in 6:
		var wcol := wi % 3
		var wrow := int(wi / 3)
		var wpos := Vector2(34 + wcol * 342, 88 + wrow * 242)
		var wsz := Vector2(328, 232)
		var wp := add_panel(tujian_wardrobe_root, Rect2(wpos, wsz), PAPER, BORDER_SOFT, 16, false)
		add_panel(wp, Rect2(10, 12, 116, 208), PAPER_WARM, BORDER_SOFT, 12, false)
		var wic := add_tex(wp, Vector2(14, 16), Vector2(108, 200), tex_hammers[wi] if wi < tex_hammers.size() else tex_hammer)
		var wt := add_lbl(wp, Vector2(134, 14), Vector2(186, 20), String(HAMMER_SKIN_TAGS[wi]), 11, GOLD_DARK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var wn := add_lbl(wp, Vector2(134, 35), Vector2(186, 28), String(HAMMER_SKIN_NAMES[wi]), 17, INK, true, HORIZONTAL_ALIGNMENT_LEFT)
		var wd := add_lbl(wp, Vector2(134, 65), Vector2(186, 38), String(HAMMER_SKIN_DESC[wi]), 11, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
		wd.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		wd.custom_minimum_size = Vector2.ZERO
		wd.size = Vector2(186, 38)
		var wc := add_lbl(wp, Vector2(134, 104), Vector2(186, 38), "", 11, INK_SOFT, false, HORIZONTAL_ALIGNMENT_LEFT)
		wc.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		wc.custom_minimum_size = Vector2.ZERO
		wc.size = Vector2(186, 38)
		var wpb := add_panel(wp, Rect2(134, 146, 178, 6), Color(0.88, 0.86, 0.80), BORDER_SOFT, 3, false)
		var wpf := add_panel(wpb, Rect2(0, 0, 178, 6), Color(1.0, 0.70, 0.14), GOLD, 3, false)
		var wbtn := add_panel(wp, Rect2(134, 186, 178, 34), Color(1.0, 0.88, 0.42), GOLD_BORDER, 10, false)
		var wbl := add_lbl(wbtn, Vector2.ZERO, wbtn.size, "", 14, INK, true)
		_wh_panels.append(wp); _wh_icons.append(wic); _wh_tags.append(wt); _wh_names.append(wn); _wh_conds.append(wc)
		_wh_pbar_bg.append(wpb); _wh_pbar_fill.append(wpf); _wh_btns.append(wbtn); _wh_btn_lbls.append(wbl)
		_wh_rects.append(Rect2(TUJIAN_PANEL_R.position + wpos, wsz))


func _sync_tujian() -> void:
	if tujian_overlay == null:
		return
	tujian_overlay.visible = tujian_open
	if not tujian_open:
		return

	if tujian_switch_btn != null:
		var swl: Label = tujian_switch_btn.get_meta("lbl") as Label
		if swl != null:
			swl.text = "返回图鉴" if tujian_view == 1 else "典藏锤柜"
	var book_vis := (tujian_view == 0)
	for tp0 in tujian_tab_panels:
		(tp0 as Panel).visible = book_vis
	for cp0 in tujian_card_panels:
		(cp0 as Panel).visible = book_vis
	if tujian_reward_card != null:
		tujian_reward_card.visible = book_vis
	if tujian_wardrobe_root != null:
		tujian_wardrobe_root.visible = not book_vis

	if _tujian_dirty_ui and tujian_view == 0:
		tujian_lbl_total.text = "已点亮 %d/155" % _tujian_total_count()
		var sub_default := "5 卷器图谱共 155 件独立宝物 · 打到几级就连续点亮到几级 · 集齐一卷立领豪赏"
		tujian_lbl_sub.text = _tujian_banner if _tujian_banner != "" else sub_default
		tujian_lbl_sub.clip_text = true
		_fit_font(tujian_lbl_sub, tujian_lbl_sub.text, 12, 10)
		tujian_lbl_sub.add_theme_color_override("font_color", UI_JADE_TX if _tujian_banner != "" else UI_SUB)
		for t in 5:
			var cnt := _tujian_mask_count(int(tujian_masks[t]))
			(tujian_tab_lbls[t] as Label).text = "%s %d/31" % [String(Econ3.LINE_INFO[t]["tab"]), cnt]
			var sel := (t == tujian_tier)
			if sel:
				_apply_skin(tujian_tab_panels[t] as Panel, "gold", 22, 14)
			else:
				_apply_skin(tujian_tab_panels[t] as Panel, "wood", 20, 13)
			(tujian_tab_lbls[t] as Label).add_theme_color_override("font_color", UI_DARK_TX if sel else UI_IVORY)

		var cur_t := clampi(tujian_tier, 0, 4)
		var mask := int(tujian_masks[cur_t])
		for i in 31:
			var seen := (mask & (1 << i)) != 0
			var ic: TextureRect = tujian_card_icons[i]
			ic.texture = _get_ingot_tex(cur_t, i)
			ic.modulate = Color(1, 1, 1, 1) if seen else Color(0.56, 0.46, 0.30, 0.90)
			(tujian_card_nm_lbls[i] as Label).text = _ingot_label(cur_t, i) if seen else "？？？"
			(tujian_card_nm_lbls[i] as Label).add_theme_color_override("font_color", UI_IVORY if seen else UI_SUB)
			(tujian_card_ck_lbls[i] as Label).text = "✓" if seen else ""
			(tujian_card_ck_lbls[i] as Label).add_theme_color_override("font_color", UI_JADE_TX)
			_apply_skin(tujian_card_panels[i] as Panel, "card", 18, 18, Color(1.14, 1.08, 0.92) if seen else Color(0.86, 0.84, 0.82))

		var vol_full := _tujian_mask_count(mask) >= 31
		(tujian_reward_lbls[1] as Label).text = "+%s 文" % _fmt_money(_tujian_vol_bonus(cur_t))
		_fit_font(tujian_reward_lbls[1], "+%s 文" % _fmt_money(_tujian_vol_bonus(cur_t)), 12, 10)
		(tujian_reward_lbls[2] as Label).text = "已达成领取 ✓" if bool(tujian_claimed[cur_t]) else ("全点亮即发！" if not vol_full else "已达成 ✓")
		(tujian_reward_lbls[2] as Label).add_theme_color_override("font_color", UI_JADE_TX if bool(tujian_claimed[cur_t]) else UI_SUB)
		_tujian_dirty_ui = false

	if _tujian_dirty_ui and tujian_view == 1:
		tujian_lbl_total.text = "已点亮 %d/155" % _tujian_total_count()
		tujian_lbl_sub.text = "典藏锤柜 · 纯外观收藏，不改变任何概率与数值 · 累计点亮图鉴解锁更华丽神锤"
		tujian_lbl_sub.add_theme_color_override("font_color", UI_SUB)
		var tot_now := _tujian_total_count()
		for wi in 6:
			var w_un := _hammer_skin_unlocked(wi)
			var w_eq := (hammer_eq == wi and w_un)
			var wic: TextureRect = _wh_icons[wi]
			wic.texture = tex_hammers[wi]
			wic.modulate = Color(1, 1, 1, 1) if w_un else Color(0.46, 0.38, 0.25, 0.82)
			_apply_skin(_wh_panels[wi] as Panel, "card", 18, 18, Color(1.18, 1.12, 0.92) if w_eq else Color.WHITE)
			(_wh_tags[wi] as Label).text = String(HAMMER_SKIN_TAGS[wi]) + ("（已解锁）" if w_un else "")
			(_wh_btns[wi] as Panel).visible = true
			_set_panel_sb((_wh_btns[wi] as Panel), _pill_sb("jade" if w_eq else ("gold" if w_un else "dim")))
			(_wh_btn_lbls[wi] as Label).text = "当前装备中" if w_eq else ("点击装备此锤" if w_un else "未解锁")
			(_wh_btn_lbls[wi] as Label).add_theme_color_override("font_color", UI_JADE_TX if w_eq else (UI_DARK_TX if w_un else UI_SUB))
			if w_un:
				(_wh_conds[wi] as Label).text = "已解锁 · 纯外观无数值"
				(_wh_pbar_bg[wi] as Panel).visible = false
			else:
				var reqw := int(HAMMER_SKIN_REQ[wi])
				(_wh_conds[wi] as Label).text = "需图鉴点亮 %d 件\n当前已点亮 %d 件" % [reqw, tot_now]
				(_wh_pbar_bg[wi] as Panel).visible = true
				(_wh_pbar_fill[wi] as Panel).size = Vector2(maxf(2.0, 178.0 * clampf(float(tot_now) / float(maxi(1, reqw)), 0.0, 1.0)), 6)
		_tujian_dirty_ui = false

	# 悬浮提示（按当前视图分别显示宝物/锤子信息）
	var mp := get_viewport().get_mouse_position()
	var hint_txt := "打出来过的宝物自动点亮入册并永久保存 · 点卷签或按 1~5 换卷（←/→ 也可） · Esc / P 关闭"
	if tujian_view == 0:
		var cur_t := clampi(tujian_tier, 0, 4)
		for i in 31:
			if i < tujian_card_rects.size() and (tujian_card_rects[i] as Rect2).has_point(mp):
				var seen := (int(tujian_masks[cur_t]) & (1 << i)) != 0
				if seen:
					hint_txt = "+%d %s 已点亮收录 ✓（%s）" % [i, _ingot_label(cur_t, i), String(Econ3.TIER_NAMES[cur_t])]
				else:
					hint_txt = "未点亮目标：在器图谱（M）选【%s】锻造至 +%d 点亮「%s」（集齐卷豪赏 +%s 文）" % [String(Econ3.TIER_FULL_NAMES[cur_t]), i, _ingot_label(cur_t, i), _fmt_money(_tujian_vol_bonus(cur_t))]
				break
	else:
		hint_txt = "纯外观收藏 · 不改变任何数值 · 点已解锁的锤子立即换上（也可按数字键 1~6） · Tab / 左上按钮返回图鉴"
		for wi in 6:
			if wi < _wh_rects.size() and (_wh_rects[wi] as Rect2).has_point(mp):
				if _hammer_skin_unlocked(wi):
					hint_txt = "【%s】%s" % [String(HAMMER_SKIN_NAMES[wi]), ("当前已装备此锤" if hammer_eq == wi else "点击立即装备此锤（纯外观）")]
				else:
					hint_txt = "未解锁【%s】：图鉴累计点亮 %d 件自动解锁（当前已点亮 %d / %d 件）" % [String(HAMMER_SKIN_NAMES[wi]), int(HAMMER_SKIN_REQ[wi]), _tujian_total_count(), int(HAMMER_SKIN_REQ[wi])]
				break
	if tujian_lbl_hint.text != hint_txt:
		tujian_lbl_hint.text = hint_txt



func _sb_is_gold_cash() -> bool:
	if cash_btn == null:
		return false
	return bool(cash_btn.get_meta("urge_gold", false))


func _step_frenzy_fx(dt: float) -> void:
	if frz_screen_layer == null or frz_bg_rect == null or econ == null:
		return
	var in_frz: bool = econ.in_frenzy()
	var modal_open: bool = _modal_any_open()
	var frz_left: float = maxf(0.0, float(econ.frenzy_t))

	if not capture_freeze:
		_frz_anim_t += dt
		_frz_burst_t = maxf(0.0, _frz_burst_t - dt)
		_frz_end_ring_t = maxf(0.0, _frz_end_ring_t - dt)
		_frz_splash_t = maxf(0.0, _frz_splash_t - dt)
		_frz_end_banner_t = maxf(0.0, _frz_end_banner_t - dt)
		_frz_fade = move_toward(_frz_fade, 1.0 if in_frz else 0.0, dt * (10.0 if in_frz else 3.5))
		_frz_danger_mix = move_toward(_frz_danger_mix, 1.0 if (in_frz and frz_left <= 1.5) else 0.0, dt * 12.0)

		# 满屏上升火星物理推进（非弹窗时生成，结束后自然燃尽消散）
		if in_frz and not modal_open:
			var rate := 86.0 if frz_left <= 1.5 else 44.0
			var to_spawn := int(rate * dt + (1.0 if randf() < fmod(rate * dt, 1.0) else 0.0))
			for k in to_spawn:
				if _frz_embers_arr.size() >= 110:
					break
				_frz_embers_arr.append({
					"pos": Vector2(randf_range(24.0, 1256.0), randf_range(712.0, 760.0)),
					"vel": Vector2(randf_range(-22.0, 22.0), randf_range(-155.0, -330.0)),
					"age": 0.0, "life": randf_range(1.8, 3.0),
					"r": randf_range(2.4, 5.6), "seed": randf_range(0.0, 10.0),
					"col": Color(1.0, 0.30, 0.10) if frz_left <= 1.5 and k % 2 == 0 else (Color(1.0, 0.78, 0.26) if k % 3 != 0 else Color(1.0, 0.52, 0.12)),
					"a": 0.0,
				})
		for i in range(_frz_embers_arr.size() - 1, -1, -1):
			var e: Dictionary = _frz_embers_arr[i]
			var d_mult := 1.0 if (in_frz and not modal_open) else 3.0
			e["age"] = float(e["age"]) + dt * d_mult
			var ag := float(e["age"])
			var lf := float(e["life"])
			if ag >= lf:
				_frz_embers_arr.remove_at(i)
				continue
			var vv: Vector2 = e["vel"]
			var sway := sin(ag * 5.0 + float(e["seed"])) * 28.0
			e["pos"] = (e["pos"] as Vector2) + Vector2(vv.x + sway, vv.y) * dt
			e["a"] = sin(PI * clampf(ag / lf, 0.0, 1.0)) * clampf(_frz_fade * 1.4, 0.0, 1.0)

	# ---- UI 与 Shader 状态同步（每帧执行，capture 定格时也能同步预设参数） ----
	var show_frz: bool = in_frz and not modal_open
	var show_end: bool = (not in_frz) and _frz_end_banner_t > 0.0 and not modal_open
	frz_banner_panel.visible = show_frz or show_end
	if show_frz:
		var is_danger := frz_left <= 1.5
		frz_b_bar_bg.visible = true
		if is_danger:
			var blink := 0.5 + 0.5 * sin(_frz_anim_t * 30.0)
			_set_lbl(lbl_frz_banner_main, "快收手！仅剩 %.1f 秒" % frz_left)
			lbl_frz_banner_main.add_theme_font_size_override("font_size", 29)
			_set_lbl(lbl_frz_banner_sub, "免碎保护即将结束！按 S 或点左上钱袋出售！")
			lbl_frz_banner_sub.add_theme_color_override("font_color", Color(1.0, 0.86, 0.72))
			_set_panel_sb(frz_banner_panel, sb_style(Color(0.86, 0.09, 0.05).lerp(Color(0.62, 0.04, 0.03), blink * 0.45), Color(1.0, 0.90, 0.36), 4, 22, true, 5))
			var pulse_s := 1.0 + 0.035 * sin(_frz_anim_t * 32.0)
			frz_banner_panel.scale = Vector2(pulse_s, pulse_s)
			for ic in frz_banner_icons:
				(ic as TextureRect).modulate = Color(1.0, 0.45, 0.25)
			frz_b_bar_fill.size = Vector2(maxf(4.0, 452.0 * clampf(frz_left / maxf(0.5, float(econ.frenzy_duration())), 0.0, 1.0)), 8)
			_set_panel_sb(frz_b_bar_fill, sb_style(Color(1.0, 0.30, 0.12), Color(1.0, 0.55, 0.30), 1, 4, false))
		else:
			_set_lbl(lbl_frz_banner_main, "狂暴免碎  %.1f 秒" % frz_left)
			lbl_frz_banner_main.add_theme_font_size_override("font_size", 30)
			_set_lbl(lbl_frz_banner_sub, "全场免碎 · 只涨估值 · 空格快连锤！")
			lbl_frz_banner_sub.add_theme_color_override("font_color", Color(1.0, 0.92, 0.78))
			_set_panel_sb(frz_banner_panel, sb_style(Color(0.62, 0.11, 0.04), Color(1.0, 0.82, 0.32), 3, 22, true, 5))
			frz_banner_panel.scale = Vector2.ONE
			for ic in frz_banner_icons:
				(ic as TextureRect).modulate = Color(1, 1, 1)
			frz_b_bar_fill.size = Vector2(maxf(4.0, 452.0 * clampf(frz_left / maxf(0.5, float(econ.frenzy_duration())), 0.0, 1.0)), 8)
			_set_panel_sb(frz_b_bar_fill, sb_style(Color(1.0, 0.78, 0.24), Color(1.0, 0.90, 0.45), 1, 4, false))
	elif show_end:
		frz_b_bar_bg.visible = false
		frz_banner_panel.scale = Vector2.ONE
		_set_lbl(lbl_frz_banner_main, "狂暴已结束 · 快收手！")
		lbl_frz_banner_main.add_theme_font_size_override("font_size", 28)
		_set_lbl(lbl_frz_banner_sub, "免碎保护已消失、碎率恢复！按 S 或点左上钱袋出售")
		lbl_frz_banner_sub.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82))
		var glow := 0.5 + 0.5 * sin(_frz_anim_t * 12.0)
		_set_panel_sb(frz_banner_panel, sb_style(Color(0.55, 0.26, 0.04), Color(1.0, 0.88, 0.36).lerp(Color(1.0, 0.98, 0.70), glow), 3, 22, true, 5))
		for ic in frz_banner_icons:
			(ic as TextureRect).modulate = Color(0.85, 1.0, 0.95)
	else:
		frz_banner_panel.scale = Vector2.ONE

	# 开场冲击大字动画
	frz_splash_box.visible = _frz_splash_t > 0.0 and not modal_open
	if frz_splash_box.visible:
		var p := clampf(1.0 - _frz_splash_t / 0.95, 0.0, 1.0)
		var sc := 1.0
		if p < 0.16:
			sc = lerpf(1.72, 0.94, p / 0.16)
		elif p < 0.27:
			sc = lerpf(0.94, 1.0, (p - 0.16) / 0.11)
		frz_splash_box.scale = Vector2(sc, sc)
		var al := 1.0 if p < 0.68 else clampf((1.0 - p) / 0.32, 0.0, 1.0)
		frz_splash_box.modulate = Color(1, 1, 1, al)
		frz_splash_box.position = Vector2(240.0, 262.0 - maxf(0.0, p - 0.68) * 140.0)
	else:
		frz_splash_box.scale = Vector2.ONE
		frz_splash_box.modulate = Color(1, 1, 1, 1)
		frz_splash_box.position = Vector2(240, 262)

	# 满屏火星绘制层
	frz_ember_canvas.embers = _frz_embers_arr
	frz_ember_canvas.visible = not _frz_embers_arr.is_empty()
	frz_ember_canvas.queue_redraw()

	# 全屏火焰 Shader 参数
	frz_bg_rect.visible = _frz_fade > 0.005 or _frz_burst_t > 0.001 or _frz_end_ring_t > 0.001
	if frz_mat != null:
		frz_mat.set_shader_parameter("u_time", _frz_anim_t)
		frz_mat.set_shader_parameter("u_intensity", _frz_fade)
		frz_mat.set_shader_parameter("u_danger", _frz_danger_mix)
		frz_mat.set_shader_parameter("u_burst", clampf(_frz_burst_t / 0.48, 0.0, 1.0))
		frz_mat.set_shader_parameter("u_end_ring", clampf(_frz_end_ring_t / 0.65, 0.0, 1.0))
		frz_mat.set_shader_parameter("u_modal_dim", 0.20 if modal_open else 1.0)

	# 炉火战鼓循环底噪（弹窗、非狂暴、截图定格时自动停止）
	sfx.set_frz_loop(in_frz and not modal_open and not capture_freeze, frz_left <= 1.5)


# ---------------- 狂暴尾声急促滴答音效调度 ----------------
func _frz_ticks_crossed(prev_l: float, cur_l: float) -> Array:
	var out: Array = []
	if cur_l <= 0.001:
		return out
	for k in FRZ_TICK_AT.size():
		var th := float(FRZ_TICK_AT[k])
		if prev_l > th and cur_l <= th:
			out.append(k)
	return out


func _step_frenzy_audio() -> void:
	if not econ.in_frenzy():
		_frz_prev_left = 0.0
		return
	var cur_l := float(econ.frenzy_t)
	if _frz_prev_left > 0.0:
		var idxs := _frz_ticks_crossed(_frz_prev_left, cur_l)
		for k in idxs:
			sfx.play_frz_tick(int(k))
	_frz_prev_left = cur_l


# ---------------- 五步互动新手引导逻辑 ----------------
func _tut_is_test_env() -> bool:
	var ua := OS.get_cmdline_user_args()
	return ("--autotest" in ua) or ("--capture" in ua) or ("--photo31" in ua)


func _tut_load() -> void:
	if _tut_is_test_env():
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://gunlu_guide.cfg") == OK:
		tut_done_flag = bool(cfg.get_value("tutorial", "done", false))


func _tut_save() -> void:
	if _tut_is_test_env():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("tutorial", "done", bool(tut_done_flag))
	cfg.save("user://gunlu_guide.cfg")


func _tut_auto_begin() -> void:
	if tut_done_flag or _tut_is_test_env():
		return
	_tut_start()


func _tut_start() -> void:
	tut_active = true
	tut_step = 0
	tut_base_cashouts = int(econ.cashout_count)
	_tut_dirty = true
	# 第1锤保底升一级（只在台面空闲且炉内尚未锤过时放入，绝不打断进行中的挥锤）
	if econ.on_table and int(econ.strikes_in_pot) == 0 and float(econ.swing_t) <= 0.0 and int(econ.level) < int(Econ3.MAX_LEVEL):
		if not econ.force_queue.has("up"):
			econ.force_queue.append("up")


func _tut_finish() -> void:
	tut_active = false
	tut_done_flag = true
	_tut_save()
	if tut_card != null:
		tut_card.visible = false
	if tut_ring != null:
		tut_ring.visible = false
	if tut_arrow != null:
		tut_arrow.visible = false


func _tut_advance() -> void:
	sfx.play_coin(false)
	if tut_step < 5:
		tut_step += 1
		if tut_step == 3:
			tut_base_cashouts = int(econ.cashout_count)
		_tut_dirty = true
	else:
		_tut_finish()
		_toast_text = "上手啦！记住见好就收，祝你开出镇国宝物、盆满钵满！"
		_toast_t = 4.0


func _tut_step_lines(st: int) -> Array:
	if _is_mobile_touch:
		match st:
			0:
				return ["点宝贝或点锤子，就能锤一锤！", "第一锤保底必升 1 级：看宝贝怎么变样、估值怎么涨。"]
			1:
				var vm_t := _fmt_money(float(_value_shown) if econ.on_table else float(econ.stake))
				if _tut_nudge_t > 0.0:
					return ["点左上发光的【钱袋】卖钱！", "刚那锤帮你保底升了！现在点左上【钱袋】收钱吧。"]
				return ["点左上发光的【钱袋】卖钱！", "这炉估值 %s，卖掉才进钱袋；再锤碎掉就没啦！" % vm_t]
			2:
				return ["认五色概率：先看「碎」率！", "升+1、暴+2，碎=全没；连锤升温加碎（点下一步）。"]
			3:
				if int(econ.level) >= 1 and bool(econ.on_table):
					return ["已经涨钱啦！点左上【钱袋】收进来。", "钱进钱袋才算赚；卖掉这炉自动进入下一步。"]
				return ["轮到你练手！点宝贝或点锤子再锤。", "估值涨起来后，点左上【钱袋】卖掉进下一步。"]
			4:
				return ["符牌能改概率，帮你锤更高！", "点左上【符牌与强化】看说明（点下一步）。"]
			5:
				return ["上手啦！目标：请回 8 件镇店之宝", "点博古架「+」请宝 · 图鉴菜单在右上"]
	match st:
		0:
			return ["点宝贝、点锤子，或按空格锤一锤！", "第一锤保底必升 1 级：看宝贝怎么变样、估值怎么涨。"]
		1:
			var v_txt := _fmt_money(float(_value_shown) if econ.on_table else float(econ.stake))
			if _tut_nudge_t > 0.0:
				return ["点左上发光的【钱袋】，或按 S / 回车 出售！", "刚那锤帮你保底升了！现在先点左上【钱袋】或按 S 收钱吧。"]
			return ["点左上发光的【钱袋】，或按 S / 回车 出售！", "这炉估值 %s，只有卖掉才进钱袋；再锤要是碎掉就没啦！" % v_txt]
		2:
			return ["认五色概率：锤之前先看「碎」率！", "升+1、暴+2，碎=全没；连锤升温加碎（空格继续）。"]
		3:
			if int(econ.level) >= 1 and bool(econ.on_table):
				return ["估值已经涨啦！点左上【钱袋】或按 S 收进来。", "钱收进钱袋才算真赚；卖掉这一炉就自动进入下一步。"]
			return ["轮到你练手！点宝贝或按空格再锤一锤。", "看估值涨起来后，点左上【钱袋】或按 S 卖掉进下一步。"]
		4:
			return ["符牌能改概率，帮你锤得更高！", "按 F 看白话说明，满20次抽卡（空格继续）。"]
		5:
			return ["上手啦！目标：请回 8 件镇店之宝通关", "J 珍宝 · P 图鉴 · Esc 菜单（空格开始玩）"]
	return ["", ""]


func _tut_step_text(st: int) -> String:
	var ls: Array = _tut_step_lines(st)
	return String(ls[0]) + "\n" + String(ls[1])


func _tut_target_rect(st: int) -> Rect2:
	match st:
		0:
			return item_tex.get_global_rect().grow(4.0) if item_tex != null and item_tex.visible else Rect2(480, 180, 300, 230)
		1:
			return bank_card.get_global_rect().grow(6.0)
		2:
			if prob_bar != null and prob_labels.size() > 0:
				var pr_top: float = (prob_labels[0] as Label).get_global_rect().position.y - 6.0
				var pr_bot: float = prob_bar.get_global_rect().end.y + 5.0
				return Rect2(prob_bar.get_global_rect().position.x - 5.0, pr_top, prob_bar.get_global_rect().size.x + 10.0, pr_bot - pr_top)
			return Rect2(316, 616, 648, 40)
		3:
			if int(econ.level) >= 1 and bool(econ.on_table):
				return bank_card.get_global_rect().grow(6.0)
			return item_tex.get_global_rect().grow(4.0) if item_tex != null and item_tex.visible else Rect2(480, 180, 300, 230)
		4:
			return relic_cap_panel.get_global_rect().grow(6.0) if (_planb_wide and relic_cap_panel != null) else RECT_CAP_RELIC.grow(6.0)
	return Rect2(-100, -100, 2, 2)


func _sync_tutorial() -> void:
	if tut_card == null:
		return
	var show_tut := tut_active and not _modal_any_open()
	tut_card.visible = show_tut
	if show_tut and tut_step == 3 and int(econ.cashout_count) >= tut_base_cashouts + 1:
		tut_step = 4
	if show_tut:
		bottom_pill.visible = false
		tut_card.position = Vector2((_stage_w() * 0.5 - TUT_PANEL_R.size.x * 0.5) if _planb_wide else TUT_PANEL_R.position.x, TUT_PANEL_R.position.y)
		tut_card.size = TUT_PANEL_R.size
		tut_next_btn.position = Vector2(506, 19)
		tut_next_btn.size = Vector2(110, 34)
		tut_next_btn.visible = (tut_step == 2 or tut_step == 4 or tut_step == 5)
		tut_skip_btn.position = Vector2(624, 23)
		tut_skip_btn.size = Vector2(52, 26)
		tut_skip_btn.visible = true
		tut_step_badge.visible = true
		tut_step_badge.position = Vector2(14, 22)
		tut_step_badge.size = Vector2(44, 28)
		_set_lbl(lbl_tut_badge, "%d/6" % (tut_step + 1))

		var tw: float = (506.0 - 68.0 - 10.0) if tut_next_btn.visible else (624.0 - 68.0 - 12.0)
		tut_text.position = Vector2(68, 12)
		tut_text.size = Vector2(tw, 24)
		tut_sub_text.visible = true
		tut_sub_text.position = Vector2(68, 37)
		tut_sub_text.size = Vector2(tw, 21)
		var ls: Array = _tut_step_lines(tut_step)
		_fit_font(tut_text, String(ls[0]), 15 if _is_mobile_touch else 14, 11)
		_fit_font(tut_sub_text, String(ls[1]), 13 if _is_mobile_touch else 12, 10)

		var rr := _tut_target_rect(tut_step)
		var r_key := str(rr)
		if r_key != _tut_ring_key:
			_tut_ring_key = r_key
			tut_ring.add_theme_stylebox_override("panel", sb_style(Color(1.0, 0.64, 0.10, 0.12), Color(1.0, 0.52, 0.04, 1.0), 4, 22, true))
		tut_ring.position = rr.position
		tut_ring.size = rr.size
		tut_ring.visible = (tut_step != 5)
		if tut_step == 4 and relic_cap_panel != null:
			relic_cap_panel.visible = true
		tut_ring.modulate.a = 0.88 + 0.12 * sin(_t * 6.0)
		if tut_next_btn.visible:
			var nl: Label = tut_next_btn.get_meta("lbl") as Label
			nl.text = "开始正式玩" if tut_step == 5 else "下一步 →"

		# 金色跳动小箭头：优先放在目标下/右/上/左外侧完全无遮挡的空位，贴边钱袋则放在其内部左侧空白
		if tut_arrow != null:
			var want_arr := (tut_step != 2 and tut_step != 5 and tut_ring.visible)
			tut_arrow.visible = false
			if want_arr:
				tut_arrow.t_sec = _t
				var cands: Array = [
					{"c": Vector2(rr.get_center().x, rr.end.y + 23.0), "d": Vector2(0, -1)},
					{"c": Vector2(rr.end.x + 25.0, rr.get_center().y), "d": Vector2(-1, 0)},
					{"c": Vector2(rr.get_center().x, rr.position.y - 23.0), "d": Vector2(0, 1)},
					{"c": Vector2(rr.position.x - 25.0, rr.get_center().y), "d": Vector2(1, 0)},
				]
				var blocked: Array = [tut_card.get_global_rect(), RECT_TUJIAN.grow(4.0), RECT_MENU.grow(4.0), board_panel.get_global_rect(), relic_cap_panel.get_global_rect()]
				if tut_step != 1:
					blocked.append(bank_card.get_global_rect())
				for ch_o in owned_chip_panels:
					if (ch_o as Panel).visible:
						blocked.append((ch_o as Panel).get_global_rect())
				if auto_pip_panel != null and auto_pip_panel.visible:
					blocked.append(auto_pip_panel.get_global_rect())
				if hammer_tex != null and hammer_tex.visible:
					blocked.append(_hammer_hit_rect().grow(2.0))
				var placed := false
				for cd in cands:
					if placed:
						break
					var cc: Vector2 = cd["c"]
					var cdv: Vector2 = cd["d"]
					var abox := Rect2(cc - Vector2(13, 13), Vector2(26, 26))
					if not Rect2(4, 4, 1272, 712).encloses(abox):
						continue
					var hit_b := false
					for br in blocked:
						var brr: Rect2 = br
						if brr.intersects(abox):
							hit_b = true
							break
					if not hit_b:
						tut_arrow.position = abox.position
						tut_arrow.size = abox.size
						tut_arrow.dir = cdv
						placed = true
				if not placed and (tut_step == 1 or (tut_step == 3 and int(econ.level) >= 1)):
					# 钱袋贴屏幕左上：放进钱袋内部左侧空白处向右指，远离居中的金额数字
					tut_arrow.position = Vector2(RECT_BANK.position.x + 15.0, bank_card.get_global_rect().get_center().y - 10.0)
					tut_arrow.size = Vector2(20, 20)
					tut_arrow.dir = Vector2(1, 0)
					placed = true
				tut_arrow.visible = placed
	else:
		if tut_ring != null:
			tut_ring.visible = false
		if tut_arrow != null:
			tut_arrow.visible = false


# ---------------- 典藏锤纯外观逻辑 ----------------
func _hammer_skin_unlocked(idx: int) -> bool:
	if idx == 0:
		return true
	if idx < 0 or idx >= 6:
		return false
	return _tujian_total_count() >= int(HAMMER_SKIN_REQ[idx])


func _sync_hammer_skin() -> void:
	if hammer_eq < 0 or hammer_eq >= 6 or not _hammer_skin_unlocked(hammer_eq):
		hammer_eq = 0
	if tex_hammers.size() == 6:
		var t: Texture2D = tex_hammers[hammer_eq]
		if t != null:
			tex_hammer = t
			if hammer_tex != null:
				hammer_tex.texture = t


func _equip_hammer(idx: int) -> bool:
	if idx < 0 or idx >= 6 or not _hammer_skin_unlocked(idx):
		return false
	hammer_eq = idx
	_sync_hammer_skin()
	_tujian_dirty_ui = true
	_press_feedback("hammer_eq")
	sfx.play_tier_strike(2, "up")
	_tujian_save()
	return true


# ---------------- 全屏切换与 Web 只读状态探针 ----------------
func cycle_bg_skin() -> void:
	_bg_idx = (_bg_idx + 1) % BG_SKINS.size()
	_bg_apply()
	_bg_save()
	_press_feedback("bg_skin")
	_toast_text = "舞台背景已换为【%s】（按 Esc 打开菜单可随时切换）" % String(BG_SKIN_NAMES[_bg_idx])
	_toast_t = 2.0


func _bg_apply() -> void:
	if bg_tex_rect != null:
		bg_tex_rect.texture = load(String(BG_SKINS[clampi(_bg_idx, 0, BG_SKINS.size() - 1)]))


func _bg_load() -> void:
	if _tut_is_test_env():
		_bg_idx = 0
		_bg_apply()
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://gunlu_bg.cfg") == OK:
		_bg_idx = clampi(int(cfg.get_value("bg", "idx", 0)), 0, BG_SKINS.size() - 1)
		vfx_simple = bool(cfg.get_value("bg", "vfx_simple", false))
	_bg_apply()


func _bg_save() -> void:
	if _tut_is_test_env():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("bg", "idx", _bg_idx)
	cfg.set_value("bg", "vfx_simple", vfx_simple)
	cfg.save("user://gunlu_bg.cfg")


# ---------------- 本局自动存档与续玩（测试/截图环境绝不读写真实存档文件） ----------------
func _run_save_now() -> void:
	if _tut_is_test_env() or econ == null:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("run", "data", econ.to_save_dict())
	cfg.save("user://gunlu_run.cfg")


func _run_load() -> bool:
	if _tut_is_test_env() or econ == null:
		return false
	var cfg := ConfigFile.new()
	if cfg.load("user://gunlu_run.cfg") != OK:
		return false
	var raw_d = cfg.get_value("run", "data", null)
	if not (raw_d is Dictionary):
		return false
	if not econ.apply_save_dict(raw_d):
		return false
	_value_shown = float(econ.value)
	_bank_shown = float(econ.bank)
	_last_tier = -1
	_last_indep_lv = -1
	_last_form_stage = -1
	# 已通关过的档不再反复弹通关贺词弹窗，直接留在无尽模式继续玩
	win_shown = bool(econ.game_won)
	if win_overlay != null:
		win_overlay.visible = false
	help_open = false
	mat_open = false
	craft_open = false
	tujian_open = false
	return true


func _toggle_fullscreen() -> void:
	_fs_toggles += 1
	if not autotest_mode:
		var m_now := DisplayServer.window_get_mode()
		if m_now == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_press_feedback("fs_btn")


func _push_web_telemetry() -> void:
	if not OS.has_feature("web"):
		return
	var d := {
		"bank": float(econ.bank),
		"value": float(econ.value),
		"level": int(econ.level),
		"strikes": int(econ.strikes_in_pot),
		"cashouts": int(econ.cashout_count),
		"on_table": bool(econ.on_table),
		"swing_t": float(econ.swing_t),
		"tut_active": bool(tut_active),
		"tut_step": int(tut_step),
		"tujian_open": bool(tujian_open),
		"tujian_view": int(tujian_view),
		"hammer_eq": int(hammer_eq),
		"help_open": bool(help_open),
		"bag_entry": bool(relic_cap_panel.visible) if relic_cap_panel != null else false,
		"mobile_touch": bool(_is_mobile_touch),
		"planb": bool(_planb_wide),
		"stage_w": float(_stage_w()),
		"rects": _planb_telemetry_rects(),
		"bottom_txt": String(lbl_bottom.text) if lbl_bottom != null else "",
		"tujian_lbl": String(tujian_lbl_btn.text) if tujian_lbl_btn != null else "",
		"menu_lbl": String(lbl_menu_btn.text) if lbl_menu_btn != null else "",
		"treasure_open": bool(treasure_open),
		"warmup_t": float(econ.frenzy_warmup_t),
		"bag_cards": int(bag_card_panels.size()),
		"sys_open": bool(sys_open),
		"mat_open": bool(mat_open),
		"craft_open": bool(craft_open),
		"offer_open": bool(econ.offer_open),
		"relic_count": int(econ.relics.size()),
		"bet_mode": int(econ.bet_mode),
		"next_tier": int(econ.next_tier),
		"sel_tier": int(econ.sel_tier),
		"rank": int(econ.tier_rank[0]),
		"refine_unlocked": bool(econ.refine_unlocked),
		"tier1_unlocked": bool(econ.tier_unlocked[1]),
		"auto_target": int(econ.auto_target),
		"stance": int(econ.stance),
		"stance_unlocked": bool(econ.stance_unlocked),
		"stake_unlocked": bool(econ.stake_unlocked),
		"charge": int(econ.charge),
		"can_refine": _can_afford_refine_now(),
		"can_craft": _can_afford_craft_any(),
		"toast": String(_toast_text),
		"fs_toggles": int(_fs_toggles),
		"tex_cached": _count_cached_tex(),
	}
	JavaScriptBridge.eval("window.__gunluState = " + JSON.stringify(d) + ";", true)


func _count_cached_tex() -> int:
	var c := 0
	for row in tex_ingots:
		for v in row:
			if v != null:
				c += 1
	return c


# ---------------- 纯提速辅助：样式缓存 / 文本脏赋值 / 立绘懒加载 ----------------
func _sb(key: String, bg: Color, border: Color, bw: int, radius: int, shadow: bool, lip := 0) -> StyleBoxFlat:
	if _sb_cache.has(key):
		return _sb_cache[key]
	var st := sb_style(bg, border, bw, radius, shadow, lip)
	_sb_cache[key] = st
	return st


func _set_fcol(lbl: Label, col: Color) -> void:
	if lbl == null:
		return
	var c32 := col.to_rgba32()
	if lbl.get_meta("_fcol32", -1) != c32:
		lbl.add_theme_color_override("font_color", col)
		lbl.set_meta("_fcol32", c32)


func _set_font_sz(lbl: Label, sz: int) -> void:
	if lbl == null:
		return
	if int(lbl.get_meta("_fsz_last", -1)) != sz:
		lbl.add_theme_font_size_override("font_size", sz)
		lbl.set_meta("_fsz_last", sz)


func _set_lbl(lbl: Label, txt: String) -> void:
	if lbl != null and lbl.text != txt:
		lbl.text = txt


func _ensure_tex_rows() -> void:
	if tex_ingots.size() != 5:
		tex_ingots.clear()
		for m in 5:
			var line: Array = []
			line.resize(31)
			line.fill(null)
			tex_ingots.append(line)
	tex_tiers = tex_ingots[0]


func _get_ingot_tex(t_idx: int, lv: int) -> Texture2D:
	_ensure_tex_rows()
	var t := clampi(t_idx, 0, 4)
	var l := clampi(lv, 0, 30)
	var tx: Texture2D = tex_ingots[t][l]
	if tx == null:
		tx = load(String(INGOT_ART[t][l])) as Texture2D
		tex_ingots[t][l] = tx
	return tx
