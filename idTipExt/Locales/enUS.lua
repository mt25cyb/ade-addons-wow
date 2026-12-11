----------------------------------------------------------------------------
-- idTipExt enUS 本地化（默认语言）
-- 所有客户端先加载本文件填充英文默认值，zhCN / zhTW 按 GetLocale() 覆盖
-- key 顺序与 Core.lua 的文案表骨架 / ns.kinds 定义顺序一致
-- 零依赖：不引 AceLocale，直接填充 Core.lua 的 ns.L
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]
if not ns then return end

-- ns.kinds 的英文标签已在 Core.lua 定义，默认语言无需覆盖

ns.L.Enabled = "Enabled"
ns.L.HideInCombat = "Don't Show in Combat"
ns.L.Types = "Types"
ns.L.Style = "Display Style"
ns.L.BlankLineBeforeFirst = "Blank Line Before First Info"
ns.L.StyleSingle = "Single-line Segment"
ns.L.StyleDouble = "Two-segment"
ns.L.PrefixColor = "Prefix Color"
ns.L.ShowCaster = "Show Caster"
ns.L.CasterClassColor = "Color Caster Name by Class"
ns.L.PrefixClassColor = "Show Class Colors for Prefixes"
ns.L.ValueColor = "Info Color"

ns.L.Sections = {
	Items = "Items",
	Spells = "Spells",
	Units = "Units & Collections",
	Other = "Other",
}

ns.L.Tooltips = {
	faction = "Shows the faction ID next to each row in the reputation panel",
	questOverlay = "Shows the quest ID on the quest log details and NPC quest dialog",
	cooldown = "Shows the cooldown ID of Cooldown Manager entries",
	style = "Two-segment: prefix left, value right (AddDoubleLine). Single-line: one segment per ID (AddLine)",
	prefixClassColor = "When enabled, prefixes use the unit class color and the prefix color swatch is disabled",
	prefixColor = "Color of the ID prefix label, used when class colors for prefixes are off",
	valueColor = "Color of ID values (the part after the prefix)",
}

-- 资料片图标与名称（Core.lua）文案
ns.L.Expansion = {
	ExpansionIcon = "Expansion Icon",
	ExpansionName = "Expansion Name",
	ExpansionIconTip = "Show the expansion icon on the expansion line of item tooltips",
	ExpansionNameTip = "Show the expansion name on the expansion line of item tooltips",
	ItemEraConflictTip = "Disabled when ItemEra is loaded and either its expansion logo or expansion name option is enabled",
	Prefix = "Expansion:",
}

-- 坐骑信息子模块（MountInfo.lua）文案
ns.L.MountInfo = {
	ShowMountInfo = "Show Mount Info",
	ShowCollected = "Show Collection Status",
	ShowSource = "Show Mount Source",
	SourceNone = "Don't Show Source",
	SourceAlways = "Always Show Source",
	SourceUncollected = "Show Source When Uncollected",
	SourceModeTip = "Choose how mount source is shown; \"Show Source When Uncollected\" applies only when the mount is not collected",
	ShowLore = "Show Mount Lore",
	ShowSpeed = "Show Mount Speed",
	BlankLine = "Blank Line Before Mount Info",
	BlankLineAfter = "Blank Line After Mount Info",
	MountPrefix = "Mount:",
	SpeedPrefix = "Speed:",
	CollectedPrefix = "Collection:",
	Collected = " Collected",
	NotOwned = " Not Owned",
	SourcePrefix = "Source:",
	LorePrefix = "Lore:",
}

-- NPC 信息子模块（NPCInfo.lua）文案
ns.L.NPCInfo = {
	ShowNpcInfo = "Show NPC Info",
	NpcId = "NPC ID",
	ShowAliveTime = "Show Alive Time",
	AliveTimeTip = "Show how long the NPC has been alive, derived from the spawn time in its GUID",
	NpcIdPrefix = "NPC ID:",
	AlivePrefix = "Alive:",
	AliveDateTime = "Include Date/Time in Alive Line",
	CurrentTime = "Show Current Time",
	Layer = "Show Layer ID",
	Object = "Object Tooltips",
	ObjectTip = "Show spawn info on object tooltips (requires soft interact enabled)",
	Modifier = "Only Show With CTRL/ALT/SHIFT",
	Phase = "Phasing Alert",
	CurrentTimePrefix = "Current Time:",
	LayerPrefix = "Layer:",
	IndexPrefix = "Index:",
}
