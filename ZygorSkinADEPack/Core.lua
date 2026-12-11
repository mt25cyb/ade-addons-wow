-- Zygor Skin ADE Pack 1.0.0
-- 三套 Zygor 向导皮肤（暴雪 / 永恒 / 玻璃）的统一调度入口。
local ADDON_NAME, ns = ...
local ZGV = ZygorGuidesViewer
local L = ns.L

ns.MEDIA = "Interface\\AddOns\\ZygorSkinADEPack\\Media\\"

-- style id 与显示名。ZGV:SetSkin 在 opacitytoggle 打开时会查找 id.."-glass"，
-- 因此 Palettes 会为每个 id 同时注册 -glass 变体。
ns.STYLES = {
	blizzard = "zygorskinade-blizzard",
	forever  = "zygorskinade-forever",
	glass    = "zygorskinade-glass",
}
ns.STYLE_DISPLAY = {
	["zygorskinade-blizzard"] = L.STYLE_BLIZZARD,
	["zygorskinade-forever"]  = L.STYLE_FOREVER,
	["zygorskinade-glass"]    = L.STYLE_GLASS,
}

local DEFAULTS = {
	style = "zygorskinade-glass",
	glassPct = 35,
	headerPct = 15,
	backLayer = true,
	hideTracker = true,
	miliuiCompatEnabled = true,
	hideZygorWhenMythicPlus = true,
}
ns.DEFAULTS = DEFAULTS

local function Clamp(n, lo, hi)
	if n < lo then return lo end
	if n > hi then return hi end
	return n
end
ns.Clamp = Clamp

local function InCombat()
	return InCombatLockdown and InCombatLockdown()
end
ns.InCombat = InCombat

local db
function ns.GetDB()
	if type(ZygorSkinADEPackDB) ~= "table" then
		ZygorSkinADEPackDB = {}
	end
	for k, v in pairs(DEFAULTS) do
		if type(ZygorSkinADEPackDB[k]) ~= type(v) then
			ZygorSkinADEPackDB[k] = v
		end
	end
	if not ns.STYLE_DISPLAY[ZygorSkinADEPackDB.style] then
		ZygorSkinADEPackDB.style = DEFAULTS.style
	end
	ZygorSkinADEPackDB.glassPct = Clamp(math.floor(ZygorSkinADEPackDB.glassPct + 0.5), 0, 100)
	ZygorSkinADEPackDB.headerPct = Clamp(math.floor(ZygorSkinADEPackDB.headerPct + 0.5), 0, 100)
	db = ZygorSkinADEPackDB
	return db
end

function ns.IsActive(id)
	if not db then return false end
	-- 优先用 Zygor 当前 style，覆盖玩家从 Zygor 原生下拉切换的情况。
	local current = ZGV.CurrentSkinStyle and ZGV.CurrentSkinStyle.id
	if current and ns.STYLE_DISPLAY[current] then
		return current == id
	end
	return db.style == id
end

local pendingRefresh = false

function ns.ApplyAll()
	if not (ZGV and ZGV.Frame and ZGV.Frame.Border and ZGV.db and ZGV.db.profile) then
		return
	end
	local style = db.style

	-- Zygor 自己的透明度设置跟随当前风格：玻璃风格用我们的百分比，其余关闭透明。
	ZGV.db.profile.opacitytoggle = (style == ns.STYLES.glass)
	if style == ns.STYLES.glass then
		ZGV.db.profile.opacity = db.headerPct / 100
		ZGV.db.profile.opacitymain = Clamp(db.glassPct / 100 + 0.05, 0, 1)
	else
		ZGV.db.profile.opacity = 1
		ZGV.db.profile.opacitymain = 1
	end

	if not ZGV.CurrentSkinStyle or ZGV.CurrentSkinStyle.id ~= style then
		pcall(ZGV.SetSkin, ZGV, ZGV.db.profile.skin, style)
	end

	if ns.Glass then ns.Glass.Refresh() end
	if ns.Forever then ns.Forever.Refresh() end
	if ns.Blizzard then ns.Blizzard.Refresh() end
	if ns.MiliUI then ns.MiliUI.Refresh() end
	if ns.Options then ns.Options.Refresh() end
end

function ns.RequestRefresh()
	if InCombat() then
		pendingRefresh = true
		return
	end
	ns.ApplyAll()
end

function ns.SwitchStyle(key)
	local id = ns.STYLES[key] or key
	if not ns.STYLE_DISPLAY[id] then return false end
	ns.GetDB().style = id
	ns.RequestRefresh()
	return true
end

-- 把三套风格注入 Zygor 原生「Viewer skin」下拉，保留原有 style 的显示。
local dropdownHooked = false
local function InstallDropdown()
	if dropdownHooked then return end
	local option = ZGV.optiontables and ZGV.optiontables.display and ZGV.optiontables.display.args.skinstyle
	if not option then return end
	dropdownHooked = true
	local values, get, set = option.values, option.get, option.set
	option.values = function(...)
		local t = values and values(...) or {}
		for id, name in pairs(ns.STYLE_DISPLAY) do
			t[id] = name
		end
		return t
	end
	option.get = function(...)
		if ns.STYLE_DISPLAY[ZGV.db.profile.skinstyle] then
			return ZGV.db.profile.skinstyle
		end
		return get and get(...) or nil
	end
	-- Zygor 原 setter 直接把字符串 id 交给 SetSkin；拦掉本插件无效 id，
	-- 否则 GetStyle 返回 nil 会在 Skins.lua:115 抛错。
	option.set = function(self, value)
		if type(value) == "string" and value:find("^zygorskinade%-") and not ns.STYLE_DISPLAY[value] then
			return
		end
		if set then set(self, value) end
	end
end
ns.InstallDropdown = InstallDropdown

local installed = false
local function Install()
	if installed then return end
	if not (ZGV and ZGV.db and ZGV.db.profile and ZGV.Skins) then return end
	-- 存档若被旧版本写入自定义 id，Zygor 在 OnInitialize 里 SetSkin 会失败并使 Frame 留空。
	-- 此时它已完全初始化（PLAYER_LOGIN），重建是安全的；之后 ApplyAll 会再切到玩家选的皮肤。
	if not ZGV.Frame then
		pcall(ZGV.SetSkin, ZGV, "default", "starlight")
	end
	if not ZGV.Frame then return end
	installed = true

	if ns.Palettes then ns.Palettes.RegisterStyles() end
	if ns.Glass then ns.Glass.Install() end
	if ns.Forever then ns.Forever.Install() end
	if ns.Blizzard then ns.Blizzard.Install() end
	if ns.MiliUI then ns.MiliUI.Install() end
	InstallDropdown()
	ns.ApplyAll()

	-- Zygor 与 ElvUI 等会在登录后才完成布局，延时重刷保证贴图与层叠落地。
	if C_Timer and C_Timer.After then
		C_Timer.After(1, ns.ApplyAll)
		C_Timer.After(3, ns.ApplyAll)
	end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_LOGOUT")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
		ns.GetDB()
		-- 已污染的存档：Zygor 的 OnInitialize 已先于此执行并报错，这里只把存档 id 改回，
		-- 不在此时调用 SetSkin（Zygor 初始化未完成，调用会再次触发 ApplySkin）。Frame 交给 Install 重建。
		if ZGV and ZGV.db and ZGV.db.profile and ns.STYLE_DISPLAY[ZGV.db.profile.skinstyle] then
			ZGV.db.profile.skinstyle = "starlight"
		end
		if ns.Options then ns.Options.Register() end
	elseif event == "PLAYER_LOGIN" then
		Install()
	elseif event == "PLAYER_LOGOUT" then
		-- 绝不能让自定义 id 留在 Zygor 存档里，否则下次登录它先于本插件初始化时必然报错。
		if ZGV and ZGV.db and ZGV.db.profile and ns.STYLE_DISPLAY[ZGV.db.profile.skinstyle] then
			ZGV.db.profile.skinstyle = "starlight"
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		if pendingRefresh then
			pendingRefresh = false
			ns.ApplyAll()
		end
	end
end)
