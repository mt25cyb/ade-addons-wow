----------------------------------------------------------------------------
-- idTipExt 存档默认值（唯一权威源）
-- 每一项行末注释注明它对应设置页的哪个选项；非选项的内部字段单独标注。
-- v1.4.0：地理监视面板与世界地图信息面板拆出为独立插件 adeMapExt（gw* 键随之迁出）。
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]

-- key 顺序与设置页控件显示顺序一致（分组见 Core.lua 的 ns.kindSections 与 Options.lua）
ns.DB_DEFAULTS = {
	-- 基础
	enabled = true,                     -- 启用（总开关）
	hideInCombat = true,                -- 不在战斗时显示（战斗中不写入任何 ID 信息）
	style = "double",                   -- 显示风格：两段式显示 "double" / 单段式显示 "single"
	blankLineBeforeFirst = true,        -- 首行信息前加一空行做分隔（提示框中本插件的第一行）
	prefixClassColorEnabled = true,     -- 前缀显示职业颜色（启用时同行「前缀颜色」色板禁用，不可点击）
	prefixColor = "ff17C864",           -- 前缀颜色（前缀显示职业颜色启用时禁用）
	valueColor = "ff3399FF",            -- 信息颜色（ID 值默认色，不含前缀）
	version = 5,                        -- 内部字段：存档版本（非选项）

	-- 物品装备
	itemEnabled = true,                 -- 物品ID
	itemspellEnabled = true,            -- 物品法术ID
	currencyEnabled = true,             -- 货币ID
	enchantEnabled = true,              -- 附魔ID
	gemEnabled = true,                  -- 宝石ID
	bonusEnabled = false,               -- 加成ID
	setEnabled = true,                  -- 套装ID
	visualEnabled = true,               -- 外观ID
	sourceEnabled = true,               -- 来源ID
	iconEnabled = true,                 -- 图标ID
	expansionEnabled = false,           -- 资料片ID
	expansionIconEnabled = false,       -- 资料片图标（与资料片ID 同级，固定单段式）
	expansionNameEnabled = false,       -- 资料片名称（与资料片ID 同级，固定单段式）

	-- 法术技能（施法者及其职业色是法术ID 的附属选项，紧跟法术ID）
	spellEnabled = true,                -- 法术ID
	unittokenEnabled = true,            -- 显示施法者（法术ID 下的附属选项，独立控制）
	casterClassColorEnabled = true,     -- 施法者名称按职业着色（显示施法者的附属选项）
	abilityEnabled = true,              -- 技能ID
	macroEnabled = true,                -- 宏ID
	talentEnabled = true,               -- 天赋ID
	artifactpowerEnabled = true,        -- 神器能量ID
	traitnodeEnabled = false,           -- 特质节点ID
	traitentryEnabled = false,          -- 特质条目ID
	traitdefEnabled = false,            -- 特质定义ID

	-- 单位与藏品（NPC 信息 / 坐骑信息子模块附属选项紧跟各自 ID）
	npcInfoEnabled = true,              -- 显示 NPC 信息（除物种 ID 外的子项共同主开关）
	unitEnabled = true,                 -- NPC ID（「显示 NPC 信息」子项；键名保留以兼容 configKey("unit")）
	npcLayerEnabled = false,            -- 显示分层 ID
	npcAliveTimeEnabled = true,         -- 显示存活时间（「显示 NPC 信息」子项，取自 GUID 刷新时间）
	npcAliveDateTimeEnabled = true,     -- 存活时间行附刷新时刻
	npcCurrentTimeEnabled = false,      -- 显示当前时间
	npcObjectEnabled = false,           -- 物体提示框显示 NPC 时间信息（需启用 soft interact）
	npcModifierEnabled = false,         -- 仅按住 CTRL/ALT/SHIFT 时显示
	npcPhaseEnabled = false,            -- 相位切换（new connection）聊天提示
	speciesEnabled = true,              -- 物种ID
	mountEnabled = true,                -- 坐骑ID
	mountInfoEnabled = true,            -- 显示坐骑信息（坐骑ID 下的附属选项；坐骑提示框与玩家当前坐骑共用）
	mountCollectedEnabled = true,       -- 显示收藏状态
	mountSourceDisplay = "uncollected", -- 坐骑来源下拉：不显示 "none" / 总是显示 "always" / 未收集时显示 "uncollected"
	mountLoreEnabled = false,           -- 显示坐骑故事（仅当坐骑来源不是「不显示来源」时可用）
	mountSpeedEnabled = true,           -- 显示坐骑速度（玩家当前坐骑的光环说明百分比）
	mountInfoBlankLine = true,          -- 坐骑信息前加一空行做分隔
	mountInfoBlankLineAfter = true,     -- 坐骑信息后加一空行做分隔

	-- 其它（原「世界」+「面板直显」合并；任务ID叠加紧跟任务ID）
	objectEnabled = true,               -- 物体ID
	questEnabled = true,                -- 任务ID
	questOverlayEnabled = true,         -- 任务ID叠加
	achievementEnabled = true,          -- 成就ID
	criteriaEnabled = true,             -- 条件ID
	areapoiEnabled = true,              -- 区域兴趣点ID
	vignetteEnabled = true,             -- 小插曲ID
	factionEnabled = true,              -- 声望ID
	cooldownEnabled = false,            -- 冷却ID
}

-- 存档初始化：旧存档迁移 + 已存在值校验 + 缺失键按 DB_DEFAULTS 补齐（幂等，ADDON_LOADED 每次都跑）
-- 关键约束：迁移与校验不得写入「缺失键」，否则会抢在补齐之前把硬编码旧默认值写进全新存档
function ns.ensureDB()
	if not idTipExtDB then idTipExtDB = {} end
	local DB = idTipExtDB
	local DEFAULTS = ns.DB_DEFAULTS
	-- 只有带版本号的旧存档才跑迁移；全新存档一律走默认值补齐
	local isOldDB = type(DB.version) == "number"

	-- 旧「单行显示」布尔开关一次性迁移为显示风格（仅旧存档带 compact 时）
	if DB.compact ~= nil then
		if DB.style ~= "single" and DB.style ~= "double" then
			DB.style = DB.compact and "single" or "double"
		end
		DB.compact = nil
	end
	-- v1.4.6：旧「显示坐骑来源」布尔开关迁移为三态下拉（仅旧键存在时执行）
	if DB.mountSourceEnabled ~= nil then
		if DB.mountSourceDisplay == nil then
			DB.mountSourceDisplay = DB.mountSourceEnabled and "always" or "none"
		end
		DB.mountSourceEnabled = nil
	end
	-- v1.4.0：地理监视面板与世界地图信息面板拆出为 adeMapExt（其首启会从旧档一次性
	-- 迁移 pw*/gw* 键）；本插件不再读写这些键，旧档残留在此一次性清理
	if isOldDB and DB.version < 5 then
		for key in pairs(DB) do
			if string.sub(key, 1, 2) == "pw" or string.sub(key, 1, 2) == "gw" then
				DB[key] = nil
			end
		end
	end

	-- 已存在的键才做合法性校验；非法值一律回退到当前默认值，不再硬编码旧默认值
	DB.version = DEFAULTS.version
	if DB.style ~= nil and DB.style ~= "single" and DB.style ~= "double" then
		DB.style = DEFAULTS.style
	end
	if DB.enabled ~= nil and type(DB.enabled) ~= "boolean" then DB.enabled = DEFAULTS.enabled end
	if DB.prefixColor ~= nil and type(DB.prefixColor) ~= "string" then DB.prefixColor = DEFAULTS.prefixColor end
	if DB.mountSourceDisplay ~= nil and DB.mountSourceDisplay ~= "none"
		and DB.mountSourceDisplay ~= "always" and DB.mountSourceDisplay ~= "uncollected" then
		DB.mountSourceDisplay = DEFAULTS.mountSourceDisplay
	end

	-- 最后补齐所有缺失键：全新存档的每个默认值都从这里来
	for key, value in pairs(DEFAULTS) do
		if DB[key] == nil then DB[key] = value end
	end
end

-- 打开设置页（右键菜单与斜杠命令共用）
function ns.OpenSettings()
	local categoryID = ns.settingsCategoryID
	if categoryID and Settings and Settings.OpenToCategory then
		Settings.OpenToCategory(categoryID)
	end
end
