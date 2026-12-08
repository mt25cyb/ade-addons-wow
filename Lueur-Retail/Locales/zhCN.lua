-- Lueur : textes en chinois simplifié (traduction automatique, non relue)
local _, ns = ...

local L = {}
ns.LOCALES.zhCN = L

L.LANGUAGE_NAME = "简体中文"   -- 该语言的自称：菜单以此名称呈现它
L.PREFIX = "|cffffd200Lueur|r："   -- 聊天消息前缀
L.YES = "是"
L.NO = "否"
L.SETTING = "%s：%s"          -- 一项设置及其取值
L.FORMAT_PERCENT = "%d%%"
L.FORMAT_RANGE = "%d 码"
L.CONFIRM = "确认？"       -- 等待再次点击的按钮上

-- pas de mots de commande propres : les noms anglais répondent
L.COMMANDS = {
	["小地图"] = "minimap", ["开"] = "on", ["关"] = "off",
	["预览"] = "preview", ["效果"] = "effect", ["大小"] = "size", ["强度"] = "intensity",
	["偏移"] = "offset", ["淡出"] = "fade", ["显示"] = "show", ["范围"] = "range",
	["方向"] = "arc", ["专属"] = "exclusive", ["轮廓"] = "silhouette",
	["矿石"] = "ore", ["草药"] = "herb", ["木料"] = "wood", ["任务"] = "quest", ["其他"] = "other",
	["按键"] = "key", ["无"] = "none", ["调试"] = "debug",
	["目标"] = "objectives", ["状态"] = "status", ["语言"] = "language", ["帮助"] = "help",
	-- 以下别名对齐 deDE / esES / frFR 的覆盖：范围切换与资源点命令
	["共享"] = "shared", ["颜色"] = "color", ["默认"] = "default",
	["图标"] = "icon", ["字体"] = "font", ["宝箱"] = "chest", ["浮标"] = "bobber",
	["战斗"] = "combat", ["副本"] = "instance", ["不可用"] = "unavailable", ["专业"] = "profession",
	["忽略"] = "ignore", ["列表"] = "list", ["清除"] = "clear",
	["资源点"] = "nodes", ["交替"] = "switch", ["扫描"] = "scan",
}

---------------------------------------------------------------------------
-- Catégories, états, effets
---------------------------------------------------------------------------

L.CATEGORY_ORE = "矿石"
L.CATEGORY_ORE_TIP = "矿脉与矿点。"
L.CATEGORY_HERB = "草药"
L.CATEGORY_HERB_TIP = "可采集的植物。"
L.CATEGORY_QUEST = "任务"
L.CATEGORY_QUEST_TIP = "与当前某个任务相关的物体。"
L.CATEGORY_CHEST = "宝箱"
L.CATEGORY_CHEST_TIP = "可拾取的箱子、木箱及其他容器。"
L.CATEGORY_BOBBER = "钓鱼浮标"
L.CATEGORY_BOBBER_TIP = "你钓线上的浮标。"
L.CATEGORY_OTHER = "其他物体"
L.CATEGORY_OTHER_TIP = "日常物体：门、邮箱、拉杆……"

L.NAME_ORE = "矿石"
L.NAME_HERB = "草药"
L.NAME_QUEST = "任务"
L.NAME_CHEST = "宝箱"
L.NAME_BOBBER = "浮标"
L.NAME_OTHER = "其他"
L.NAME_NONE = "无"
L.NAME_UNNAMED = "所有无名物体"

L.SAMPLE_ORE = "铜矿脉"
L.SAMPLE_HERB = "宁神花"
L.SAMPLE_QUEST = "补给箱"
L.SAMPLE_CHEST = "破损的箱子"
L.SAMPLE_BOBBER = "钓鱼浮标"
L.SAMPLE_OTHER = "邮箱"

L.STATE_FAR = "超出范围"
L.STATE_READY = "在范围内"
L.STATE_LOCKED = "不可用"

L.EFFECT_AURA = "光环"
L.EFFECT_AURA_TIP = "一圈柔和的光晕，带细环、彗星与萤火。"
L.EFFECT_SUBTLE = "柔和"
L.EFFECT_SUBTLE_TIP = "柔和的光晕，没有圆环与彗星。"
L.EFFECT_SIGIL = "符印"
L.EFFECT_SIGIL_TIP = "一圈符文缓缓环绕物体转动。"
L.EFFECT_BRACKETS = "四角框"
L.EFFECT_BRACKETS_TIP = "四只角框住物体，并在其进入范围后锁定。"
L.EFFECT_VORTEX = "漩涡"
L.EFFECT_VORTEX_TIP = "光臂盘绕着物体，如同正在开启的传送门。"
L.EFFECT_FLAME = "火焰"
L.EFFECT_FLAME_TIP = "火舌从物体上升起，颜色与其一致。"
L.EFFECT_RIFT = "裂隙"
L.EFFECT_RIFT_TIP = "光环围绕的黑洞将火花螺旋吸入。"
L.EFFECT_STORM = "雷暴"
L.EFFECT_STORM_TIP = "雷云在物体上方聚集，闪电从中落下。"
L.EFFECT_GEYSER = "喷泉"
L.EFFECT_GEYSER_TIP = "光之喷泉从物体中涌出，再洒落在四周。"
L.EFFECT_SPIRIT = "精魂"
L.EFFECT_SPIRIT_TIP = "两团光灵绕着物体飞舞，拖出一条光带。"
L.EFFECT_BEAM = "光柱"
L.EFFECT_BEAM_TIP = "一道光柱自物体升起，火花沿柱上飘。"
L.EFFECT_BEACON = "信标"
L.EFFECT_BEACON_TIP = "一枚水晶悬浮于物体上方，由一缕光线与之相连。"
L.EFFECT_ORBIT = "环绕"
L.EFFECT_ORBIT_TIP = "幽光环绕物体盘旋，拖曳出光尾。"
L.EFFECT_RIPPLE = "涟漪"
L.EFFECT_RIPPLE_TIP = "涟漪在物体四周的地面上扩散。"
L.EFFECT_SPARKLE = "闪光"
L.EFFECT_SPARKLE_TIP = "微光在物体四周闪烁，没有圆环。"

---------------------------------------------------------------------------
-- Menu
---------------------------------------------------------------------------

L.HEADER_SILHOUETTE = "轮廓"
L.HEADER_OBJECTS = "高亮物体"
L.HEADER_HIDE = "隐藏效果"
L.HEADER_DETECTION = "探测"
L.HEADER_GENERAL = "通用"
L.HEADER_ADVANCED = "高级"
L.SETTINGS = "设置"

L.SCOPE_ALL = "全部"
L.SCOPE_ALL_TIP = "所做的设置会应用到所有类别。原本为该设置单独设定过数值的类别将失去该设定。"
L.SCOPE_ONE_TIP = "所做的设置仅应用于当前类别，且无论其他类别如何变化都会保留。"
L.EFFECT = "效果"
L.EFFECT_TIP = "光效的形状。"
L.LOOK_OF_ALL = "所有物体的外观"
L.LOOK_OF = "外观：%s"
L.OF_CATEGORY = "%s（%s）"     -- 一项设置，以及它刚发生改变时所对应的类别
L.SHARED = "与所有物体相同"
L.SHARED_TIP = "取消该类别独立的效果与外观：恢复为所有物体的设置。"

L.SIZE = "大小"
L.SIZE_TIP = "效果的大小。"
L.INTENSITY = "强度"
L.INTENSITY_TIP = "效果的亮度。"
L.OFFSET = "垂直偏移"
L.OFFSET_TIP = "将效果相对物体的姓名板上下移动。请在真实物体前调整：预览不会体现此偏移。"
L.FADE = "随姓名板淡出"
L.FADE_TIP = "效果随物体的姓名板一同淡出，例如被场景遮挡时。"

L.SILHOUETTE = "从我的角色身后穿过"
L.SILHOUETTE_TIP = "效果会沿你的角色轮廓裁切，使其看似从身后穿过，而非覆盖在你身上。"
L.ZONE_SIZE = "裁切范围"
L.ZONE_SIZE_TIP = "若效果咬进你的角色，调大；若效果离得太远，调小。"
L.ZONE_HEIGHT = "裁切高度"
L.ZONE_HEIGHT_TIP = "上下移动裁切范围。"
L.ZONE_SHOW = "显示裁切范围"
L.ZONE_SHOW_TIP = "用红色描出裁切范围：它应贴合你的角色。关闭本窗口后消失。"

L.SHOW_NAME = "显示名称"
L.SHOW_NAME_TIP = "在物体上方写出其名称，替代游戏原本写的那个。"
L.SHOW_ICON = "显示图标"
L.SHOW_ICON_TIP = "在物体上方显示其交互图标，替代游戏原本画的那个。"
L.TEXT_SIZE = "文字大小"
L.TEXT_SIZE_TIP = "写在物体上方的名称文字的大小，与游戏自带文字相比。"
L.FONT = "字体"
L.FONT_TIP = "写在物体上方的名称文字的字体。"
L.FONT_GAME = "游戏字体"
L.COLOR = "颜色"
L.COLOR_TIP = "这些物体上效果的颜色。"
L.COLOR_SECOND = "第二颜色"
L.COLOR_SECOND_TIP = "这些物体上特效的细线和火花的颜色。未选择时与第一颜色相同。"
L.TIP_COLOR_SAME = "右键点击：与第一颜色相同"
L.TIP_COLOR_SWAP = "Shift+点击：交换两种颜色"
L.TIP_COLOR_SET = "左键点击：选择颜色"
L.TIP_COLOR_RESET = "右键点击：恢复原始颜色"
L.IGNORED = "忽略的物体：%d"
L.IGNORED_TIP = "无论属于哪个类别都不会获得效果的物体。/lueur ignore list 会列出它们，/lueur ignore clear 会把它们全部忘掉。"
L.IGNORE_TARGET = "忽略目标"
L.IGNORE_TARGET_TIP = "忽略你此刻正对的物体，或停止忽略它。"

L.HIDE_COMBAT = "战斗中"
L.HIDE_COMBAT_TIP = "当你处于战斗中时没有效果。"
L.HIDE_INSTANCE = "在副本中"
L.HIDE_INSTANCE_TIP = "在地下城、团队副本和战场中没有效果。"
L.HIDE_LOCKED = "对我无法使用的物体"
L.HIDE_LOCKED_TIP = "效果会在游戏暂时拒绝的物体上熄灭：技能太低、物体已锁定……游戏只在你进入可及范围后才会说明。"
L.HIDE_UNTRAINED = "没有相应专业的草药、矿石与木料"
L.HIDE_UNTRAINED_TIP = "若该角色没有草药学，草药上不会有效果；没有采矿，矿石上也不会有效果；没有伐木，木料上也不会有效果。"

L.RANGE = "范围"
L.RANGE_TIP = "游戏选取高亮物体的最远距离。"
L.DIRECTION = "方向"
L.DIRECTION_TIP = "游戏在何处寻找要选取的物体。"
L.ARC_0 = "正前方"
L.ARC_0_TIP = "仅正对着你的物体。"
L.ARC_1 = "前方"
L.ARC_1_TIP = "你前方的任何物体。"
L.ARC_2 = "全方位"
L.ARC_2_TIP = "各个方向，包括你的背后。"
L.GLOW_ONLY = "保留游戏的名称和图标"
L.GLOW_ONLY_TIP = "Lueur 不再显示物体的名称和图标，保留游戏或其他插件在那里显示的内容。启用 Plumber 的 Soft Target 姓名板时始终生效。"

L.KEY = "交互按键"
L.KEY_TIP = "当高亮物体在范围内时，拾取、采集或使用的按键。这是游戏自身的交互按键：对 NPC 同样有效，也可在游戏按键设置中更改。"
L.KEY_NONE = "未绑定"
L.KEY_LISTEN = "请按一个键"
L.KEY_LISTEN_TIP = "按下要使用的按键、鼠标按钮或滚轮方向。Esc 取消。"
L.KEY_TAKEN = "%s 已用于“%s”。再按一次将其改作交互按键，或按其他键。"
L.TIP_KEY_SET = "左键：选择按键"
L.TIP_KEY_CLEAR = "右键：移除按键"

L.LANGUAGE = "语言"
L.LANGUAGE_TIP = "Lueur 文本与命令所用的语言。"
L.LANGUAGE_AUTO = "自动"

L.ENABLE = "启用 Lueur"
L.ENABLE_TIP = "禁用后，Lueur 会将你原本的瞄准设置交还游戏。"
L.MINIMAP = "小地图按钮"
L.MINIMAP_TIP = "在小地图边缘显示 Lueur 的按钮。"
L.DEBUG = "聊天栏诊断"
L.DEBUG_TIP = "在聊天窗口中描述每个被选定的物体，以及 Lueur 对它的判断。"

L.HEADER_SWITCH = "两个采集专业"
L.NODE_SWITCH = "交替两种追踪"
L.NODE_SWITCH_TIP = "游戏显示寻找草药的圆点，或寻找矿物的圆点，从不两者同时。每当你移动得够远，Lueur 就会开启另一种追踪，并把两者的图标都保留在小地图上。每个角色有各自的设置。"
L.NODE_SWITCH_YARDS = "切换之间的距离"
L.NODE_SWITCH_YARDS_TIP = "在你走过这么远之后，Lueur 才会开启另一种追踪。"

L.PREVIEW_NO_MODEL = "此客户端没有可用的 3D 模型"
L.PREVIEW_HINT = "拖动：旋转　右键拖动：移动　滚轮：缩放"
L.HEADER_PROFILE = "配置文件"
L.HEADER_PROFILE_TIP = "一组带名称的特效、检测和隐藏设置。每个角色使用在此选择的配置文件。"
L.PROFILE_DEFAULT = "默认"
L.PROFILE_NEW = "新建"
L.PROFILE_NEW_TIP = "以原始设置创建一个配置文件，并交给此角色使用。"
L.PROFILE_COPY = "复制"
L.PROFILE_COPY_TIP = "以当前配置文件的设置创建一个新的，并交给此角色使用。"
L.PROFILE_RENAME = "重命名"
L.PROFILE_RENAME_TIP = "为此配置文件另取一个名称。"
L.PROFILE_DELETE = "删除"
L.PROFILE_DELETE_TIP = "删除此配置文件。使用它的角色将改用第一个配置文件。再次点击以确认。"
L.PROFILE_OK = "确定"
L.PROFILE_CANCEL = "取消"
L.DEFAULTS = "默认值"
L.DEFAULTS_TIP = "将效果与探测设置恢复为初始值。再次点击确认。"
L.FOOTER = "Lueur %s  ·  /lueur 帮助：查看全部命令"

L.OPTIONS_NOTE = "让矿脉、草药、任务物品和宝箱在你靠近时发光。"
L.OPTIONS_OPEN = "打开 Lueur 的设置"

L.TIP_ENABLED = "已启用"
L.TIP_DISABLED = "已禁用"
L.TIP_LEFT_CLICK = "左键：打开设置"
L.TIP_RIGHT_CLICK = "右键：启用或禁用"
L.TIP_DRAG = "拖动：移动此按钮"

---------------------------------------------------------------------------
-- Messages des commandes
---------------------------------------------------------------------------

L.MSG_ENABLED = "已启用。"
L.MSG_DISABLED = "已禁用，你的原始设置已恢复。"
L.MSG_RESTART = "完全重启游戏以完成 Lueur 的更新。"
L.MSG_SILHOUETTE_ON = "效果从你的角色身后穿过。"
L.MSG_SILHOUETTE_OFF = "效果覆盖在你的角色上。"
L.MSG_CUTOUT_UNAVAILABLE = "裁切不可用：%s。"
L.MSG_ZONE_SHOWN = "裁切范围以红色描出：它应贴合你的角色。"
L.MSG_ZONE_HIDDEN = "裁切范围描边已隐藏。"
L.MSG_SILHOUETTE_VALUES = "轮廓：大小 %d%%，高度 %d%%"
L.MSG_SILHOUETTE_USAGE = "用法：/lueur 轮廓 | 显示 | <大小 {bodyScale}> [高度 {bodyShift}]"
L.MSG_EFFECTS = "可用效果：%s（当前：%s）"
L.MSG_FONTS = "可用字体：%s（当前：%s）"
L.MSG_COLOR_TWO = "%s：颜色 %s 和 %s"
L.MSG_COLOR = "%s：颜色 %s"
L.MSG_NO_PICKER = "此客户端没有取色器：请输入 /lueur color <类别> <rrggbb>。"
L.MSG_SHARED = "%s：恢复为所有物体的效果与外观。"
L.MSG_HIDE_COMBAT = "战斗中隐藏效果：%s"
L.MSG_HIDE_INSTANCE = "副本中隐藏效果：%s"
L.MSG_HIDE_LOCKED = "对无法使用的物体隐藏效果：%s"
L.MSG_HIDE_UNTRAINED = "对未学习专业的草药、矿石与木料隐藏效果：%s"
L.MSG_GLOW_ONLY = "仅光效，姓名板交给游戏或其他插件：%s"
L.MSG_IGNORED = "%s 将不再获得效果。"
L.MSG_UNIGNORED = "%s 已不再被忽略。"
L.MSG_IGNORED_ALREADY = "%s 已被忽略，所有同名物体也是如此。再执行一次可取消忽略。"
L.MSG_IGNORE_NO_TARGET = "正前方没有可忽略的物体。"
L.MSG_IGNORE_LIST = "忽略的物体：%s"
L.MSG_IGNORE_EMPTY = "没有忽略任何物体。"
L.MSG_RANGE = "范围：%d 码"
L.MSG_RANGE_COMBAT = "范围：%d 码，离开战斗后应用。"
L.MSG_RANGE_CLIENT = "范围：请求 %d 码，客户端保留 %s。"
L.MSG_KEY_COMBAT = "战斗中无法更改按键绑定。"
L.MSG_KEY_REFUSED = "游戏拒绝了按键“%s”。"
L.MSG_KEY_REPLACED = "%s 不再触发“%s”。"

L.FAIL_NO_MASK = "此客户端不支持遮罩"
L.FAIL_MASK_TEXTURE = "未找到遮罩纹理（请完全重启游戏）"
L.FAIL_MASK_REFUSED = "客户端拒绝了遮罩"

L.STATUS_CLIENT = "客户端 %s（%s），语言 %s；Lueur 文本：%s。当前生效的数值："
L.STATUS_CVAR_UNKNOWN = "此客户端未知"
L.STATUS_CVAR_DEFAULT = "（默认 %s）"
L.STATUS_EXPECTED = "Lueur 期望：范围 %d，弧度 %d"
L.STATUS_GLOW_ONLY = "仅光效：%s | Plumber 的软目标名称：%s"
L.STATUS_SILHOUETTE = "效果在角色身后：%s"
L.STATUS_UNAVAILABLE = "不可用，%s"
L.STATUS_DIRECT = "从“softinteract”直接读取目标：%s"
L.STATUS_NOT_YET = "尚未观察到"
L.STATUS_RANGE_API = "可读取交互范围：%s"
L.STATUS_LINE = "钓线投放中：%s | 引导进行中：%s"
L.STATUS_HIDE = "战斗中隐藏：%s | 副本中隐藏：%s | 不可用物体上隐藏：%s | 当前已暂停：%s"
L.STATUS_SWITCH = "交替切换追踪：%s | 可用：%s"
L.MSG_PROFILES = "配置文件：%s。此角色使用：%s。"
L.MSG_PROFILE_UNNAMED = "配置文件需要一个名称。"
L.MSG_PROFILE_TAKEN = "已有另一个配置文件名为 %s。"
L.STATUS_PROFILE = "配置文件：%s | 配置文件数：%d"
L.STATUS_COST = "自上次 status 以来的 CPU：目标 %d 次调用，每次 %.3f 毫秒（最长 %.2f）| 动画 %d 帧，每帧 %.3f 毫秒（最长 %.2f）"
L.STATUS_TRAINED = "没有相应专业时草药、矿石与木料上不显示效果：%s | 草药学：%s，采矿：%s，伐木：%s"
L.STATUS_OBJECTS = "此角色显示的类别：%s | 忽略的物体：%d"
L.STATUS_OWN = "有独立设置的类别：%s"
L.STATUS_EFFECT = "效果：%s | 纹理：%s"
L.STATUS_KEY = "交互按键：%s"
L.TEXTURES_PENDING = "尚未加载"
L.TEXTURES_MISSING = "缺失，显示回退效果（请完全重启游戏）"
L.TEXTURES_LOADED = "已加载"

L.OBJECTIVES_HEADER = "%d 个进行中的任务目标："
L.OBJECTIVES_NOT_ITEM = "  （非物体：仅与完整名称比较）"
L.OBJECTIVES_LEARNED = "从提示栏学到：%s（%s）"


---------------------------------------------------------------------------
-- Diagnostic (/lueur debug)
---------------------------------------------------------------------------

L.DEBUG_NO_TARGET = "不再有交互目标"
L.DEBUG_PAUSED = "已暂停（战斗中或副本中）"
L.DEBUG_LINE_OUT = "钓线投放：请求 %d 码，客户端保留 %s"
L.DEBUG_LINE_IN = "钓线收回：请求 %d 码，客户端保留 %s"
L.DEBUG_IGNORED = "%s 已忽略（不是世界物体）"
L.DEBUG_SKIPPED = "%s 已忽略（在你的忽略物体列表中）"
L.DEBUG_HIDDEN = "%s → %s，无效果（类别隐藏或未知）"
L.DEBUG_UNTRAINED = "%s → %s，无效果（此角色没有该专业）"
L.DEBUG_NO_PLATE = "%s → %s，已探测但无姓名板：无法显示效果"
L.DEBUG_CVARS_BACK = "%s 被 %s 改动：Lueur 重新应用其设置。"
L.DEBUG_SHOWN = "%s → %s，%s"
L.DEBUG_CURSOR = "光标：%s"
L.DEBUG_VIA = "目标：%s"
L.VIA_DIRECT = "直接"
L.VIA_SWEEP = "扫描"
L.DEBUG_RANGE = "在交互范围内：%s"
L.DEBUG_OBJECT = "物体 ID：%s"
L.DEBUG_FISHING = "钓鱼：%s"
L.DEBUG_QUEST = "任务相关：%s"
L.DEBUG_MATCH = "通过以下方式关联到目标：%s（%d 个进行中的目标）"
L.MATCH_NONE = "无"
L.MATCH_CURSOR = "无，它的光标已说明它是什么"
L.MATCH_TOOLTIP = "其提示栏"
L.MATCH_NAME = "其名称"
L.MATCH_WORD = "“%s”一词"
L.MATCH_LOOT = "它的战利品，此前已拾取"
L.DEBUG_CHEST = "被认作容器的依据：%s"
L.DEBUG_SECRET = "隐藏身份：%s"
L.DEBUG_BEHIND = "在镜头后方：%s"

---------------------------------------------------------------------------
-- Aide (/lueur help). {réglage} : ses bornes ; {réglage=} : sa valeur par défaut
---------------------------------------------------------------------------

L.HELP_HEADER = "命令："
-- 2.1.0 : son, PNJ, objets à lire, alternance en ville, raccourcis
L.SOUND = "发现提示音"
L.SOUND_TIP = "新物体发光时播放的声音（同一物体每 30 秒一次）。"
L.SOUND_NONE = "无"
L.SOUND_WAYPOINT = "路径点"
L.SOUND_PING = "信号"
L.SOUND_CHIME = "钟声"
L.SOUND_TOAST = "通知"
L.SOUND_COIN = "硬币"
L.SOUND_PAGE = "翻页"
L.MSG_SOUNDS = "声音：%s。当前：%s。"
L.OTHER_READABLES = "其他物体：仅可阅读的"
L.OTHER_READABLES_TIP = "在“其他物体”类别中，只有书本、便条和告示牌会发光。"
L.NODE_SWITCH_REST = "城市和旅店除外"
L.NODE_SWITCH_REST_TIP = "在休息区域不交替追踪。乘坐飞行点、站在船上、战斗中、面对敌对目标或公共冷却期间也从不交替。"
L.DEBUG_NOT_READABLE = "%s → 不可阅读的其他物体：无效果"
L.MSG_CVAR_GIVEN = "%s 也由 %s 管理：为避免冲突，Lueur 将其交给该插件。/lueur on 可取回。"
L.MSG_INTERACT_OFF = "互动键已在游戏选项中关闭：Lueur 也随之关闭，它需要这个键。/lueur on 可同时重新开启两者。"
L.WRITER_UNKNOWN = "游戏或未知插件"
L.STATUS_WRITER = "%s 最后由 %s 改动，%d 秒前"
L.STATUS_GIVEN = "%s 已让给 %s"
L.STATUS_GAMEPAD = "手柄界面：%s（此时游戏会自行设定互动键、距离和方向）"
L.BINDING_TOGGLE = "开启或关闭 Lueur"
L.BINDING_SWITCH = "开启或关闭追踪交替"
L.BINDING_IGNORE = "忽略发光的物体"

L.HELP = {
	"/lueur — 打开或关闭设置窗口（等同于点击小地图按钮）",
	"/lueur minimap — 显示或隐藏小地图按钮",
	"/lueur on | off — 启用或禁用 Lueur（off 会恢复你的设置）",
	"/lueur preview — 打开设置窗口的预览，在 3D 物体上展示特效",
	"/lueur effect [类别] <名称> — 将此特效用于所有类别，或其中一个（ore, herb, quest, chest, bobber, other）；不带名称时列出全部特效",
	"/lueur color <类别> <rrggbb> [<rrggbb>] | swap | default — 某类别特效的颜色，以及细线和火花用的第二颜色；swap 交换两者；不带颜色时显示当前颜色",
	"/lueur shared <类别> — 让某类别恢复为所有物体的特效和外观",
	"/lueur size [类别] <{size}> — 特效的大小（默认 {size=}）",
	"/lueur intensity [类别] <{intensity}> — 特效的亮度，单位 %（默认 {intensity=}）",
	"/lueur offset [类别] <{offsetY}> — 特效的垂直偏移（默认 {offsetY=}）",
	"/lueur fade [类别] — 特效是否随姓名板淡出（物体被场景遮挡时）",
	"/lueur name | icon [类别] — 是否在物体上方显示名称或图标；text [类别] <{textSize}> 设置名称的大小，单位 %（默认 {textSize=}）",
	"/lueur font [类别] <名称> | default — 物体名称的字体；不带名称时列出全部字体",
	"/lueur silhouette [类别] — 特效是否从你的角色身后穿过，而不是盖住角色",
	"/lueur silhouette show | <大小 %> [高度 %] — 显示并调整裁切区域",
	"/lueur range <{range}> — 游戏选取物体的距离，单位为码（默认 {range=}）",
	"/lueur arc <{arc}> — 0 正前方，1 前方，2 所有方向（默认 {arc=}）",
	"/lueur glowonly — Lueur 是否只绘制光效，把目标的姓名板（名称、图标）交给游戏或其他插件",
	"/lueur combat | instance | unavailable | profession — 是否在战斗中、副本中、无法使用的物体上、未学专业的草药和矿石上隐藏特效",
	"/lueur key <按键> | none — 绑定用来拾取高亮物体的按键（F, SHIFT-E, BUTTON4…）；不带按键时显示当前按键",
	"/lueur ore | herb | quest | chest | bobber | other — 为此角色显示或隐藏某个类别",
	"/lueur profile [<名称>] — 列出配置文件，或让此角色使用该名称的配置文件",
	"/lueur switch [<{nodeSwitchYards}>] — 同时拥有两个采集专业时：随着你的移动交替切换寻找草药和寻找矿物；数字用来设置切换间隔，单位为码（默认 {nodeSwitchYards=}）",
	"/lueur sound [类别] <名称> | none — 新物体发光时的声音；不带名称则列出",
	"/lueur books — 其他物体中是否只让可阅读的发光（书本、告示牌）",
	"/lueur switch rest — 在城市和旅店中是否暂停交替追踪",
	"/lueur ignore — 忽略你面对的物体及同名物体（对已忽略的物体执行两次：取消忽略）；ignore list, ignore clear, ignore <名称>",
	"/lueur language <auto | de | en | es | fr | it | ko | pt | ru | zhCN | zhTW> — Lueur 的文本和命令使用的语言",
	"/lueur debug — 说明每个被选取的物体，以及 Lueur 对它的判断",
	"/lueur objectives — 列出用来与物体名称比较的任务目标",
	"/lueur status — 显示客户端实际采用的值",
	"/lueur help — 显示此列表",
}

-- merged from old retail fork
L.CATEGORY_WOOD = "木料"
L.CATEGORY_WOOD_TIP = "可伐取的树木、木堆（正式服的伐木）。"
L.NAME_WOOD = "木料"
L.EFFECT_RETICLE = "准星"
L.EFFECT_RETICLE_TIP = "一圈清晰的圆环与彗星，覆于较淡的光晕之上。"
L.SAMPLE_WOOD = "萨拉斯木料"
L.NODES_PAGE = "小地图上的采集物"
L.HEADER_NODES = "小地图图标"
L.NODE_HERBS = "草药图标"
L.NODE_HERBS_TIP = "你的追踪放到小地图上的每种草药，会显示为该草药自己的图标，而不是一个普通圆点。"
L.NODE_ORE = "矿石图标"
L.NODE_ORE_TIP = "你的追踪放到小地图上的每条矿脉，会显示为其矿石的图标，而不是一个普通圆点。"
L.NODE_WOOD = "木料图标"
L.NODE_WOOD_TIP = "你的追踪放到小地图上的每处木料，会显示为木料的图标，而不是一个普通圆点。"
L.NODE_SIZE = "图标大小"
L.NODE_SIZE_TIP = "图标在小地图上有多大。"
L.EXCLUSIVE = "仅显示高亮目标"
L.EXCLUSIVE_TIP = "游戏只显示获得效果的目标的名称与图标。不勾选时，会显示所有交互目标的名称与图标：NPC、世界物体……"
L.LANGUAGE_AUTO_TIP = "跟随游戏语言。"
L.PREVIEW = "预览"
L.PREVIEW_STOP = "停止预览"
L.PREVIEW_TIP = "在本窗口旁显示效果，遍历每个类别及其各状态，直到你停止。"
L.MSG_EXCLUSIVE_ON = "游戏现在只显示获得效果的目标的名称与图标。"
L.MSG_EXCLUSIVE_OFF = "游戏显示所有交互目标的名称与图标（NPC、世界物体……）。"
L.STATUS_GATE = "仅为高亮目标保留名称与图标：%s | 当前原生显示：%s"
L.GATE_OPEN = "开启"
L.GATE_CLOSED = "关闭"
L.MSG_NODES_UNAVAILABLE = "小地图图标不可用：%s。"
L.FAIL_NO_SCAN = "此客户端不允许插件读取小地图上的圆点"
L.FAIL_SCAN_ERROR = "游戏拒绝了小地图扫描（输入 /lueur scan 可查看原因）"
L.STATUS_NODES = "小地图图标：%s"
L.STATUS_NODES_SHOWN = "草药 %s，矿石 %s，木料 %s，追踪已交替 %s"
L.SCAN_HEADER = "小地图扫描：%s"
L.SCAN_READY = "可用"
L.SCAN_TRACKING = "采集追踪：%s"
L.SCAN_SKILL = "技能读取：草药学 %s，采矿 %s"
L.SCAN_VIEW = "小地图半径：%s 码 | 随你转动：%s | 地图位置已知：%s | 圆点在 %s 单位内响应"
L.SCAN_TWICE = "两个圆点重叠处名称重复：%s"
L.SCAN_PLACED = "图标：%d 个精确定位，%d 个成簇，%d 个粗略，%d 个保留自已关闭的追踪，%d 个未重新找到 | 上次扫描：%d 个点，用时 %.2f 秒，仔细查看了 %d 个簇"
L.SCAN_NODE = "%s：%s，在 %s 单位内响应，位于距小地图中心 (%+.0f, %+.0f) 处"
L.SCAN_HOW_EXACT = "精确定位"
L.SCAN_HOW_CLUSTER = "成簇"
L.SCAN_HOW_ROUGH = "粗略"
L.SCAN_HOW_HELD = "保留自已关闭的追踪"
L.SCAN_HOW_MISSED = "未重新找到"
L.SCAN_FOUND = "上次扫描读取到 %d 个名称、%d 个图标："
L.SCAN_NOT_NODE = "既不是 Lueur 已知的草药，也不是矿脉"
L.SCAN_NEEDS = "，需要 %d"
L.SCAN_CAVE = "，在洞穴中"
L.SCAN_VIGNETTES = "游戏列出的小地图事件：%s"
L.SCAN_DATA = "指针下方圆点除文本外的数据：%s"
L.SCAN_POINTER = "指针下方：%s"
L.SCAN_ZONE = "游戏在指针周围命名 %s 的地方，已尝试 %s：%d 个点，%d × %d 单位，中心距指针 (%+.1f, %+.1f)，%d 个点处名称重复"
L.SCAN_ZONE_COLUMNS = "逐列"
L.SCAN_ZONE_ROWS = "逐行"
L.SCAN_ZONE_LINES = "其行自上而下（高度：左..右）：%s"
L.SCAN_NOTHING = "无内容（把指针放到小地图的一个圆点上，再输入一次命令）"
