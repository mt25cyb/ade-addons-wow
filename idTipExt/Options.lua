----------------------------------------------------------------------------
-- idTipExt 设置模块：暴雪原生 Settings API（零依赖）
-- 所有默认值来自 InitDB.lua 的 ns.DB_DEFAULTS；斜杠命令已拆到 Slash.lua
-- 控件依据：
--   Gethe/wow-ui-source:Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Settings.lua
--     CreateCheckbox(387) / CreateDropdown(409) / CreateColorSwatch(397) / RegisterAddOnSetting(173)
--   Gethe/wow-ui-source:Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingControls.lua:1464-1575
--     SettingsCheckboxWithColorSwatchControlMixin / CreateSettingsCheckboxWithColorSwatchInitializer
--   Gethe/wow-ui-source:Interface/AddOns/Blizzard_SettingsDefinitions_Frame/Mainline/InterfaceOverrides.lua:47-83
--     原生「显示职业颜色 + 同行色板」的色盘写法（勾选时色板禁用）
--   下拉 options 必须是返回选项数组的函数（container:GetData()）
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]

-- 类型选项的说明文案（其余类型不显示 tooltip）
local tooltipKeys = {
	faction = "faction",
	questOverlay = "questOverlay",
	cooldown = "cooldown",
}

local function varKey(key)
	return addonName .. "_" .. key
end

-- 所有控件共用同一套设置注册；varKey 是 SetOnValueChangedCallback 的唯一键，不可改
local function registerSetting(category, key, settingType, label)
	return Settings.RegisterAddOnSetting(category, varKey(key), key, idTipExtDB,
		settingType, label, ns.DB_DEFAULTS[key])
end

-- 子控件依赖主开关：读取存档当前值决定是否可用
local function dependOn(child, parent, key)
	child:SetParentInitializer(parent, function() return ns.db()[key] end)
end

-- ItemEra 冲突：其资料片标志/名称任一开启时，禁用本插件对应选项，并由 Core 隐藏资料片行
-- 自定义事件不能注册为 frame event，状态变更直接重绘当前设置分类
local settingsCategory
local itemEraWatching = false
local expansionControls = {}
local itemEraExpansionActive = ns.itemEraExpansionActive

local function refreshSettingsCategory()
	if not settingsCategory or not SettingsPanel or not SettingsPanel.GetCurrentCategory
		or not SettingsPanel.DisplayCategory then return end
	if SettingsPanel:GetCurrentCategory() ~= settingsCategory then return end
	SettingsPanel:DisplayCategory(settingsCategory)
end

local function watchItemEraExpansion(controls)
	for _, control in ipairs(controls) do
		control:AddModifyPredicate(function() return not itemEraExpansionActive() end)
	end
	expansionControls = controls
	if not itemEraWatching then
		local era = _G.ItemEra
		local dbSettings = era and era.DB_SETTINGS
		if dbSettings and dbSettings.RegisterCallback then
			dbSettings:RegisterCallback("OnValueChanged", refreshSettingsCategory)
			itemEraWatching = true
		end
	end
	refreshSettingsCategory()
end

local function registerCheckbox(category, key, label, tooltip)
	return Settings.CreateCheckbox(category, registerSetting(category, key, "boolean", label), tooltip)
end

-- v1.4.0 裁剪说明：slider 仅旧面板分组使用已删（含其 numberFormatter）；dropdown（style）
-- 与 swatch（prefixColor）为 tooltip 主功能基础选项所用，保留
local function optionsContainer(items)
	return function()
		local container = Settings.CreateControlTextContainer()
		for _, item in ipairs(items) do container:Add(item[1], item[2]) end
		return container:GetData()
	end
end

-- v1.4.0 裁剪说明：slider 仅旧面板分组使用已删；dropdown（style）与 swatch（prefixColor）
-- 为 tooltip 主功能基础选项所用，保留
local function registerDropdown(category, key, label, items, tooltip)
	return Settings.CreateDropdown(category, registerSetting(category, key, "string", label),
		optionsContainer(items), tooltip)
end

-- 原生色板：string 类型、8 位 hex（AARRGGBB）
local function registerSwatch(category, key, label, tooltip)
	return Settings.CreateColorSwatch(category, registerSetting(category, key, "string", label), tooltip)
end

-- 同行「复选框 + 色板」控件所需的取色与色盘；色值异常时回退到 DB_DEFAULTS
local function colorFromDB(key)
	local fallback = ns.parseHexColor(ns.DB_DEFAULTS[key], 1, 1, 1)
	return ns.parseHexColor(idTipExtDB[key], fallback.r, fallback.g, fallback.b)
end

local function openColorPicker(key, swatch)
	local info = {}
	info.swatch = swatch
	info.r, info.g, info.b = colorFromDB(key):GetRGB()
	info.swatchFunc = function()
		local r, g, b = ColorPickerFrame:GetColorRGB()
		idTipExtDB[key] = ns.rgbHex(r, g, b)
	end
	info.cancelFunc = function()
		local r, g, b = ColorPickerFrame:GetPreviousValues()
		idTipExtDB[key] = ns.rgbHex(r, g, b)
	end
	ColorPickerFrame:SetupColorPickerAndShow(info)
end

local function registerOptions()
	local version = C_AddOns.GetAddOnMetadata(addonName, "Version")
	local category, layout = Settings.RegisterVerticalLayoutCategory(addonName .. " " .. version)
	settingsCategory = category
	local L, M, N, E = ns.L, ns.L.MountInfo, ns.L.NPCInfo, ns.L.Expansion

	local function addHeader(sectionKey)
		if layout and CreateSettingsListSectionHeaderInitializer then
			layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.Sections[sectionKey]))
		end
	end

	-- 基础：总开关 / 不在战斗时显示 / 显示风格 / 前缀颜色（原生同行控件）/ 信息颜色
	registerCheckbox(category, "enabled", L.Enabled)
	registerCheckbox(category, "hideInCombat", L.HideInCombat)
	registerDropdown(category, "style", L.Style, {
		{ "double", L.StyleDouble }, { "single", L.StyleSingle },
	}, L.Tooltips.style)
	registerCheckbox(category, "blankLineBeforeFirst", L.BlankLineBeforeFirst)
	-- clickRequiresSet + invertClickRequiresSet：勾选职业颜色后同行色板禁用不可点
	local prefixClassSetting = registerSetting(category, "prefixClassColorEnabled", "boolean", L.PrefixClassColor)
	if layout then
		layout:AddInitializer(CreateSettingsCheckboxWithColorSwatchInitializer(
			prefixClassSetting,
			L.Tooltips.prefixClassColor,
			function(swatch) openColorPicker("prefixColor", swatch) end,
			true, true,
			function() return colorFromDB("prefixColor") end,
			L.PrefixColor,
			L.Tooltips.prefixColor
		))
	end
	registerSwatch(category, "valueColor", L.ValueColor, L.Tooltips.valueColor)

	-- ID 类型分组；法术ID / 坐骑ID 的附属选项紧跟其所在行
	for _, section in ipairs(ns.kindSections) do
		addHeader(section.name)
		for _, kind in ipairs(section) do
			if kind == "unit" then
				-- NPC 信息（NPCInfo.lua）：主开关 + 全部 NPCTime 子项
				local master = registerCheckbox(category, "npcInfoEnabled", N.ShowNpcInfo)
				local npcId = registerCheckbox(category, "unitEnabled", N.NpcId)
				local layer = registerCheckbox(category, "npcLayerEnabled", N.Layer)
				local alive = registerCheckbox(category, "npcAliveTimeEnabled", N.ShowAliveTime, N.AliveTimeTip)
				local datetime = registerCheckbox(category, "npcAliveDateTimeEnabled", N.AliveDateTime)
				local current = registerCheckbox(category, "npcCurrentTimeEnabled", N.CurrentTime)
				local object = registerCheckbox(category, "npcObjectEnabled", N.Object, N.ObjectTip)
				local modifier = registerCheckbox(category, "npcModifierEnabled", N.Modifier)
				local phase = registerCheckbox(category, "npcPhaseEnabled", N.Phase)
				for _, child in ipairs({ npcId, layer, alive, datetime, current, object, modifier, phase }) do
					dependOn(child, master, "npcInfoEnabled")
				end
			else
				local ck = ns.configKey(kind)
				local tooltipKey = tooltipKeys[kind]
				if kind ~= "expansion" then
					registerCheckbox(category, ck, ns.kinds[kind],
						tooltipKey and L.Tooltips[tooltipKey] or nil)
				end

				if kind == "expansion" then
					-- 资料片图标/名称：与资料片ID 同级；ItemEra 任一资料片选项开启时禁用
					registerCheckbox(category, ck, ns.kinds[kind],
						tooltipKey and L.Tooltips[tooltipKey] or nil)
					local icon = registerCheckbox(category, "expansionIconEnabled", E.ExpansionIcon,
						E.ExpansionIconTip .. "\n" .. E.ItemEraConflictTip)
					local name = registerCheckbox(category, "expansionNameEnabled", E.ExpansionName,
						E.ExpansionNameTip .. "\n" .. E.ItemEraConflictTip)
					watchItemEraExpansion({ icon, name })
				elseif kind == "spell" then
					-- 显示施法者：独立控制，不设 parent、不与法术ID 开关联动
					local caster = registerCheckbox(category, "unittokenEnabled", L.ShowCaster)
					-- 施法者名称按职业着色：仅当显示施法者启用时可用
					local casterColor = registerCheckbox(category, "casterClassColorEnabled", L.CasterClassColor)
					dependOn(casterColor, caster, "unittokenEnabled")
				elseif kind == "mount" then
					-- 显示坐骑信息（MountInfo.lua）：选项顺序与提示框整块顺序一致
					local master = registerCheckbox(category, "mountInfoEnabled", M.ShowMountInfo)
					local blankBefore = registerCheckbox(category, "mountInfoBlankLine", M.BlankLine)
					local collected = registerCheckbox(category, "mountCollectedEnabled", M.ShowCollected)
					-- 坐骑来源由勾选改为三态下拉（与「显示风格」同款控件）
					local source = registerDropdown(category, "mountSourceDisplay", M.ShowSource, {
						{ "none", M.SourceNone },
						{ "always", M.SourceAlways },
						{ "uncollected", M.SourceUncollected },
					}, M.SourceModeTip)
					local lore = registerCheckbox(category, "mountLoreEnabled", M.ShowLore)
					local speed = registerCheckbox(category, "mountSpeedEnabled", M.ShowSpeed)
					local blankAfter = registerCheckbox(category, "mountInfoBlankLineAfter", M.BlankLineAfter)
					dependOn(blankBefore, master, "mountInfoEnabled")
					dependOn(collected, master, "mountInfoEnabled")
					dependOn(source, master, "mountInfoEnabled")
					-- 原生 SetParentInitializer 只订阅父控件的值变化，不会沿父链级联；
					-- 因此故事直接依赖主开关，并在谓词里同时检查来源下拉
					lore:SetParentInitializer(master, function()
						return idTipExtDB.mountInfoEnabled and idTipExtDB.mountSourceDisplay ~= "none"
					end)
					dependOn(speed, master, "mountInfoEnabled")
					dependOn(blankAfter, master, "mountInfoEnabled")
				end
			end
		end
	end

	Settings.RegisterAddOnCategory(category)
	return category
end

ns.RegisterOnAddonLoaded(function(addon)
	if addon == "ItemEra" then
		watchItemEraExpansion(expansionControls)
	end
end)

ns.RegisterOnAddonLoaded(function(addon)
	if addon ~= addonName then return end
	ns.ensureDB()

	-- 各 API 齐备才注册，缺一个则退化为纯 hook 模式
	if Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting
		and Settings.CreateCheckbox and Settings.RegisterAddOnCategory then
		local category = registerOptions()
		ns.settingsCategoryID = category.ID
	end
end)

