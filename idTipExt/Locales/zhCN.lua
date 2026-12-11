----------------------------------------------------------------------------
-- idTipExt zhCN 本地化（简体中文）
-- 按 GetLocale() 覆盖 enUS 默认值；key 顺序与 enUS.lua / Core.lua 一致
-- 零依赖：不引 AceLocale，直接覆盖 Core.lua 的 ns.L 与 ns.kinds 标签
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]
if not ns or GetLocale() ~= "zhCN" then return end

-- 类型标签：顺序与 Core.lua 的 ns.kinds 定义一致
local kindLabels = {
	spell = "法术ID",
	item = "物品ID",
	itemspell = "物品法术ID",
	unit = "NPC ID",
	quest = "任务ID",
	talent = "天赋ID",
	achievement = "成就ID",
	criteria = "条件ID",
	ability = "技能ID",
	artifactpower = "神器能量ID",
	currency = "货币ID",
	enchant = "附魔ID",
	bonus = "加成ID",
	gem = "宝石ID",
	mount = "坐骑ID",
	macro = "宏ID",
	set = "套装ID",
	visual = "外观ID",
	source = "来源ID",
	species = "物种ID",
	icon = "图标ID",
	areapoi = "区域兴趣点ID",
	vignette = "小插曲ID",
	expansion = "资料片ID",
	object = "物体ID",
	traitnode = "特质节点ID",
	traitentry = "特质条目ID",
	traitdef = "特质定义ID",
	unittoken = "施法者",
	faction = "声望ID",
	questOverlay = "任务ID叠加",
	cooldown = "冷却ID",
}
for key, label in pairs(kindLabels) do
	ns.kinds[key] = label
end

ns.L.Enabled = "启用"
ns.L.HideInCombat = "不在战斗时显示"
ns.L.Types = "类型"
ns.L.Style = "显示风格"
ns.L.BlankLineBeforeFirst = "首行信息前加一空行"
ns.L.StyleSingle = "单段式显示"
ns.L.StyleDouble = "两段式显示"
ns.L.PrefixColor = "前缀颜色"
ns.L.ShowCaster = "显示施法者"
ns.L.CasterClassColor = "施法者名称按职业着色"
ns.L.PrefixClassColor = "前缀显示职业颜色"
ns.L.ValueColor = "信息颜色"

ns.L.Sections = {
	Items = "物品装备",
	Spells = "法术技能",
	Units = "单位与藏品",
	Other = "其它",
}

ns.L.Tooltips = {
	faction = "打开声望面板时，每一行声望条旁边直接标出声望阵营ID",
	questOverlay = "在任务日志详情面板与 NPC 任务对话框上叠加显示任务ID",
	cooldown = "在冷却管理器（Cooldown Manager）条目的提示框上显示冷却ID",
	style = "两段式显示：前缀居左、值居右（AddDoubleLine）；单段式显示：每个 ID 一行左对齐（AddLine）",
	prefixClassColor = "启用后前缀按单位职业颜色显示，同行「前缀颜色」色板禁用不可点击",
	prefixColor = "ID 前缀标签的颜色（前缀显示职业颜色关闭时生效）",
	valueColor = "ID 信息中值的颜色（不含前缀）",
}

-- 资料片图标与名称（Core.lua）文案
ns.L.Expansion = {
	ExpansionIcon = "资料片图标",
	ExpansionName = "资料片名称",
	ExpansionIconTip = "在物品提示框的资料片行显示资料片图标",
	ExpansionNameTip = "在物品提示框的资料片行显示资料片名称",
	ItemEraConflictTip = "ItemEra 已加载且开启「资料片标志」或「资料片名称」时禁用",
	Prefix = "资料片:",
}

-- 坐骑信息子模块（MountInfo.lua）文案
ns.L.MountInfo = {
	ShowMountInfo = "显示坐骑信息",
	ShowCollected = "显示收藏状态",
	ShowSource = "显示坐骑来源",
	SourceNone = "不显示来源",
	SourceAlways = "总是显示来源",
	SourceUncollected = "未收集时显示来源",
	SourceModeTip = "选择坐骑来源的显示方式；「未收集时显示来源」仅在收藏状态为未拥有时显示",
	ShowLore = "显示坐骑背景故事",
	ShowSpeed = "显示坐骑速度",
	BlankLine = "坐骑信息前加空行",
	BlankLineAfter = "坐骑信息后加空行",
	MountPrefix = "坐骑:",
	SpeedPrefix = "速度:",
	CollectedPrefix = "收藏状态:",
	Collected = " 已收藏",
	NotOwned = " 未拥有",
	SourcePrefix = "来源:",
	LorePrefix = "故事背景:",
}

-- NPC 信息子模块（NPCInfo.lua）文案
ns.L.NPCInfo = {
	ShowNpcInfo = "显示 NPC 信息",
	NpcId = "NPC ID",
	ShowAliveTime = "显示存活时间",
	AliveTimeTip = "根据 GUID 中的刷新时间显示 NPC 已存活时长，可辅助追踪刷新与区域重置",
	NpcIdPrefix = "NPC ID:",
	AlivePrefix = "存活时间:",
	AliveDateTime = "存活行附刷新时刻",
	CurrentTime = "显示当前时间",
	Layer = "显示分层 ID",
	Object = "物体提示框显示信息",
	ObjectTip = "在物体提示框显示刷新信息（需启用 soft interact）",
	Modifier = "仅按住 CTRL/ALT/SHIFT 时显示",
	Phase = "相位切换提示",
	CurrentTimePrefix = "当前时间:",
	LayerPrefix = "分层:",
	IndexPrefix = "索引:",
}
