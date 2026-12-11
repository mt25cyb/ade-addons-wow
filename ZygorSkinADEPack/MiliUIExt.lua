-- MiliUI_QuestTracker 兼容（独立模块）
--
-- 参考 MiliUI_QuestTracker/Modules/MythicPlus.lua 的做法：在 UIParent 上建独立帧，
-- 锚到 MiliUI 标题栏下方。区别在于挂载的是 Zygor 向导主窗体本身：
--   兼容开启 -> 持续把 ZGV.Frame:GetParent() 锚到 MiliUI bar 下方，并锁定 Zygor 窗口；
--   玩家取消 Zygor 的「锁定指南窗口」-> 自动关闭兼容开关并停止挂载，交还自由定位；
--   开启 Zygor「启用操作栏」时，按操作栏实际高度 + 10px 吸附间距下移避让；
--   M+ 面板会显示且「史诗钥石隐藏 Zygor」开启时，临时收起 Zygor，条件消失后恢复。
--
-- 依据：
--   MiliUI_QuestTracker/Core/Init.lua:58       _G.MiliUIQuestTracker = ns
--   MiliUI_QuestTracker/Modules/Chrome.lua:389 Chrome.GetBar()
--   MiliUI_QuestTracker/Modules/MythicPlus.lua:205-216,670-685
--   MiliUI_QuestTracker/Libs/Callbacks.lua      RegisterCallback / Fire
--   ZygorGuidesViewer/ZygorGuidesViewer.lua:570-572,2868-2870  frame_anchor 与 AlignFrame
--   ZygorGuidesViewer/Options.lua:400           windowlocked -> UpdateLocking
--   ZygorGuidesViewer/Skins/Default/ViewerFrame.xml:539       未锁定时才 StartMoving
--   ZygorGuidesViewer/ActionBar.lua:21,400      BAR_HEIGHT、吸附在 ZGV.Frame 顶部 +10
local _, ns = ...
local ZGV = ZygorGuidesViewer

ns.MiliUI = {}
local anchor
local installed = false
local hookInstalled = false
local mounting = false
local hiddenByUs = false
local frameWasShown = false
local masterWasShown = false

local function MiliUI()
	return _G.MiliUIQuestTracker
end

local function Master()
	return _G.ZygorGuidesViewerFrameMaster
end

-- M+ 面板的三条显示条件：选项开启、处于钥石、清单已折叠。
local function MythicPanelWillShow()
	local m = MiliUI()
	if not (m and m.db and m.db.mythicPlus) then return false end
	if not m.db.mythicPlus.enabled then return false end
	if not (m.MythicPlus and m.MythicPlus.IsInChallenge and m.MythicPlus.IsInChallenge()) then return false end
	if not (m.Tracker and m.Tracker.IsHidden and m.Tracker.IsHidden()) then return false end
	return true
end

local function CompatActive()
	local db = ns.GetDB()
	return db.miliuiCompatEnabled and MiliUI() ~= nil
end

local function HideZygor()
	if not hiddenByUs then
		frameWasShown = ZGV.Frame and ZGV.Frame:IsShown() or false
		local master = Master()
		masterWasShown = master and master:IsShown() or false
		hiddenByUs = true
	end
	if ns.InCombat() then return end
	if ZGV.Frame and ZGV.Frame:IsShown() then pcall(ZGV.Frame.Hide, ZGV.Frame) end
	local master = Master()
	if master and master:IsShown() then pcall(master.Hide, master) end
end

local function RestoreZygor()
	if not hiddenByUs then return end
	hiddenByUs = false
	if ns.InCombat() then return end
	if frameWasShown and ZGV.Frame and not ZGV.Frame:IsShown() then
		pcall(ZGV.Frame.Show, ZGV.Frame)
	end
	local master = Master()
	if masterWasShown and master and not master:IsShown() then
		pcall(master.Show, master)
	end
end

local function ApplyVisibility()
	local db = ns.GetDB()
	if db.miliuiCompatEnabled and db.hideZygorWhenMythicPlus and MythicPanelWillShow() then
		HideZygor()
	else
		RestoreZygor()
	end
end

-- 把 Zygor master 锚到 MiliUI 标题栏下方。master 本身是 ZGV.Frame 的父框，
-- 与 Zygor 自己的 frame_anchor 指向同一个对象；这里只改锚点，不改 Zygor 存档逻辑。
local function Mount()
	if not CompatActive() or ns.InCombat() then return end
	local m = MiliUI()
	local bar = m and m.Chrome and m.Chrome.GetBar and m.Chrome.GetBar()
	local master = Master()
	if not (bar and bar:IsShown() and master) then return end

	mounting = true
	local offset = 0
	if ZGV.db.profile.enable_actionbar and ZGV.ActionBar and ZGV.ActionBar.Frame then
		local ab = ZGV.ActionBar.Frame
		if ab:IsShown() then
			offset = (ab:GetHeight() or 0) * (ab:GetEffectiveScale() or 1) + 10
		end
	end

	master:ClearAllPoints()
	master:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -offset)
	master:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -offset)
	mounting = false
end

local function EnsureAnchor()
	if anchor then return anchor end
	local m = MiliUI()
	local bar = m and m.Chrome and m.Chrome.GetBar and m.Chrome.GetBar()
	if not bar then return nil end

	anchor = CreateFrame("Frame", "ZygorSkinADEPackMiliUIAnchor", UIParent)
	anchor:SetFrameStrata(bar:GetFrameStrata() or "MEDIUM")
	anchor:SetFrameLevel(bar:GetFrameLevel())
	anchor:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, 0)
	anchor:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, 0)
	anchor:SetHeight(1)
	anchor:Hide()
	return anchor
end

-- Zygor 解锁即交还自由定位：关掉本插件兼容开关（等价于设置页取消勾选）。
local function OnLockingChanged()
	if not ZGV.db.profile.windowlocked and ns.GetDB().miliuiCompatEnabled then
		ns.GetDB().miliuiCompatEnabled = false
		if ns.Options and ns.Options.RefreshControls then ns.Options.RefreshControls() end
	end
end

local function InstallHooks()
	if hookInstalled then return end
	if type(ZGV.UpdateLocking) ~= "function" then return end
	hookInstalled = true
	hooksecurefunc(ZGV, "UpdateLocking", OnLockingChanged)
end

local function Apply()
	if not CompatActive() then
		-- 设置页关闭兼容：交还 Zygor 自由定位，不强制改回锁定状态（由玩家自行决定）。
		RestoreZygor()
		return
	end
	-- 兼容开启期间必须锁定，否则拖动入口会 StartMoving（ViewerFrame.xml:539）与挂载冲突。
	if not ZGV.db.profile.windowlocked then
		ZGV.db.profile.windowlocked = true
		if type(ZGV.UpdateLocking) == "function" then ZGV:UpdateLocking() end
	end
	Mount()
	ApplyVisibility()
end
ns.MiliUI.Refresh = Apply

function ns.MiliUI.Install()
	if installed then return end
	if not ns.GetDB().miliuiCompatEnabled then return end
	local m = MiliUI()
	if not (m and m.RegisterCallback) then return end
	installed = true

	InstallHooks()

	m.RegisterCallback("TrackerHiddenChanged", "zygorskinadepack", Apply)
	m.RegisterCallback("Apply", "zygorskinadepack", Apply)
	EnsureAnchor()
	Apply()
end

-- Zygor 的 AlignFrame 会在尺寸/缩放变化时重排 master；挂载状态下需要重新覆盖锚点。
local zygorHookInstalled = false
local function HookZygorAlign()
	if zygorHookInstalled then return end
	if type(ZGV.AlignFrame) ~= "function" then return end
	zygorHookInstalled = true
	hooksecurefunc(ZGV, "AlignFrame", function()
		if not mounting and CompatActive() then Mount() end
	end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("CHALLENGE_MODE_START")
ev:RegisterEvent("CHALLENGE_MODE_COMPLETED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function()
	HookZygorAlign()
	Apply()
end)
