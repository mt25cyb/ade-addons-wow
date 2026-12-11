-- 原生设置面板与斜杠命令（用户可见文本全部走 Locales）。
-- 面板 API 依据：ZygorGlass.lua:213-280（category / checkbox / slider）
--               idTipExt/Options.lua:29-31,69-87（dropdown / RegisterAddOnSetting 字面量类型）
local _, ns = ...
local ZGV = ZygorGuidesViewer
local L = ns.L

ns.Options = {}
local categoryID
local settingsCategory

local function Changed()
	ns.RequestRefresh()
	if ns.MiliUI then ns.MiliUI.Refresh() end
end

local function RegisterAddOn(category, varName, key, varType, label, default)
	return Settings.RegisterAddOnSetting(category, varName, key, ZygorSkinADEPackDB,
		varType, label, default)
end

local function Register()
	if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting) then
		return
	end
	ns.GetDB()
	local category = Settings.RegisterVerticalLayoutCategory(L.CATEGORY)
	settingsCategory = category

	local styleSetting = RegisterAddOn(category, "ZYGORSKINADE_STYLE", "style", "string",
		L.SETTINGS_STYLE, ns.DEFAULTS.style)
	styleSetting:SetValueChangedCallback(Changed)
	Settings.CreateDropdown(category, styleSetting, function()
		local container = Settings.CreateControlTextContainer()
		container:Add(ns.STYLES.blizzard, L.STYLE_BLIZZARD)
		container:Add(ns.STYLES.forever, L.STYLE_FOREVER)
		container:Add(ns.STYLES.glass, L.STYLE_GLASS)
		return container:GetData()
	end, L.SETTINGS_STYLE_TIP)

	local trackerSetting = RegisterAddOn(category, "ZYGORSKINADE_HIDE_TRACKER", "hideTracker",
		"boolean", L.SETTINGS_HIDE_TRACKER, ns.DEFAULTS.hideTracker)
	trackerSetting:SetValueChangedCallback(Changed)
	Settings.CreateCheckbox(category, trackerSetting, L.SETTINGS_HIDE_TRACKER_TIP)

	-- MiliUI 兼容总开关：插件未加载时禁用该行，并在提示里说明原因。
	local compatSetting = RegisterAddOn(category, "ZYGORSKINADE_MILIUI_COMPAT", "miliuiCompatEnabled",
		"boolean", L.SETTINGS_MILIUI_COMPAT, ns.DEFAULTS.miliuiCompatEnabled)
	compatSetting:SetValueChangedCallback(Changed)
	local miliuiLoaded = C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("MiliUI_QuestTracker") or false
	local compatTip = miliuiLoaded and L.SETTINGS_MILIUI_COMPAT_TIP
		or (L.SETTINGS_MILIUI_MISSING .. " " .. L.SETTINGS_MILIUI_COMPAT_TIP)
	local compatControl = Settings.CreateCheckbox(category, compatSetting, compatTip)
	if not miliuiLoaded then
		compatControl:AddModifyPredicate(function() return false end)
	end

	-- 子选项依赖总开关：读取存档当前值决定是否可用（idTipExt/Options.lua:35-37）。
	local mplusSetting = RegisterAddOn(category, "ZYGORSKINADE_HIDE_MYTHIC", "hideZygorWhenMythicPlus",
		"boolean", L.SETTINGS_HIDE_MYTHIC, ns.DEFAULTS.hideZygorWhenMythicPlus)
	mplusSetting:SetValueChangedCallback(Changed)
	-- SetParentInitializer 属于 SettingsListElementInitializer（CreateCheckbox 的返回值），
	-- 不在 setting 上（Blizzard_SettingControls.lua:299）；用错对象会抛错并让整页注册中断。
	local mplusControl = Settings.CreateCheckbox(category, mplusSetting, L.SETTINGS_HIDE_MYTHIC_TIP)
	mplusControl:SetParentInitializer(compatControl, function()
		return miliuiLoaded and ZygorSkinADEPackDB.miliuiCompatEnabled
	end)

	local layerSetting = RegisterAddOn(category, "ZYGORSKINADE_BACK_LAYER", "backLayer",
		"boolean", L.SETTINGS_BACK_LAYER, ns.DEFAULTS.backLayer)
	layerSetting:SetValueChangedCallback(Changed)
	Settings.CreateCheckbox(category, layerSetting, L.SETTINGS_BACK_LAYER_TIP)

	if Settings.CreateSlider and Settings.CreateSliderOptions then
		local function slider(varName, key, label, tooltip, default)
			local opts = Settings.CreateSliderOptions(0, 100, 5)
			if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
				opts:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v)
					return string.format("%d%%", math.floor(v + 0.5))
				end)
			end
			local setting = RegisterAddOn(category, varName, key, "number", label, default)
			setting:SetValueChangedCallback(Changed)
			Settings.CreateSlider(category, setting, opts, tooltip)
		end
		slider("ZYGORSKINADE_GLASS_PCT", "glassPct", L.SETTINGS_GLASS_PCT,
			L.SETTINGS_GLASS_PCT_TIP, ns.DEFAULTS.glassPct)
		slider("ZYGORSKINADE_HEADER_PCT", "headerPct", L.SETTINGS_HEADER_PCT,
			L.SETTINGS_HEADER_PCT_TIP, ns.DEFAULTS.headerPct)
	end

	Settings.RegisterAddOnCategory(category)
	if category.GetID then categoryID = category:GetID() end
end
ns.Options.Register = Register

function ns.Options.Refresh()
	-- 控件值由 RegisterAddOnSetting 直接绑定存档，无需手动回写。
end

-- 兼容开关被运行时逻辑改写（Zygor 解锁）时，若设置页正开着就重绘一次。
-- 做法同 idTipExt/Options.lua:46-51。
function ns.Options.RefreshControls()
	if not settingsCategory or not SettingsPanel then return end
	if not SettingsPanel.GetCurrentCategory or not SettingsPanel.DisplayCategory then return end
	if SettingsPanel:GetCurrentCategory() ~= settingsCategory then return end
	SettingsPanel:DisplayCategory(settingsCategory)
end

SLASH_ZYGORSKINADE1 = "/zygorskinadepack"
SLASH_ZYGORSKINADE2 = "/zade"
SlashCmdList.ZYGORSKINADE = function(msg)
	local db = ns.GetDB()
	local cmd = (msg or ""):match("^%s*(.-)%s*$"):lower()

	if cmd == "" then
		if categoryID and Settings and Settings.OpenToCategory then
			Settings.OpenToCategory(categoryID)
			return
		end
		print("|cff00ff88" .. L.CATEGORY .. ":|r " .. L.CMD_HELP)
		return
	end

	if cmd == "blizzard" or cmd == "forever" or cmd == "glass" then
		ns.SwitchStyle(cmd)
		print("|cff00ff88" .. L.CATEGORY .. ":|r " .. ns.STYLE_DISPLAY[ns.STYLES[cmd]])
	elseif cmd == "reset" then
		for k, v in pairs(ns.DEFAULTS) do db[k] = v end
		ns.RequestRefresh()
		print("|cff00ff88" .. L.CATEGORY .. ":|r " .. L.CMD_RESET)
	else
		print("|cff00ff88" .. L.CATEGORY .. ":|r " .. L.CMD_HELP)
	end
end
