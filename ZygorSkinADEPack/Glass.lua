-- 玻璃皮肤：照搬 ZygorGlass 的透明度 / 层叠 / 隐藏原生任务追踪器逻辑。
-- 隐藏追踪器是全局选项，不受当前皮肤限制；窗体美化只在玻璃皮肤激活时生效。
local _, ns = ...
local ZGV = ZygorGuidesViewer

local applying = false
local hooked = false
local trackerHooked = false
local pendingTrackerSync = false

local function GetDB() return ns.GetDB() end

local function GetBlizzardTracker()
	if ZGV and ZGV.Replacements and ZGV.Replacements.ObjectiveTracker then
		return ZGV.Replacements.ObjectiveTracker
	end
	return _G.ObjectiveTrackerFrame or _G.QuestWatchFrame or _G.WatchFrame
end

local function SyncObjectiveTracker(forceRestore)
	if ns.InCombat() then
		pendingTrackerSync = true
		return
	end
	pendingTrackerSync = false

	local db = GetDB()
	local wantHide = db.hideTracker and not forceRestore

	if ZGV and ZGV.db and ZGV.db.profile then
		ZGV.db.profile.hidetracker = wantHide
		if ZGV.Replacements and ZGV.Replacements.UpdateVisibility then
			pcall(ZGV.Replacements.UpdateVisibility, ZGV.Replacements, (not wantHide) and "force" or nil)
		end
	end

	local tracker = GetBlizzardTracker()
	if not tracker then return end
	if not trackerHooked and tracker.HookScript then
		trackerHooked = true
		tracker:HookScript("OnShow", function(self)
			if ns.InCombat() then
				pendingTrackerSync = true
				return
			end
			if GetDB().hideTracker and ZGV and ZGV.Frame and ZGV.Frame:IsShown() then
				pcall(self.Hide, self)
			end
		end)
	end

	local zygorVisible = ZGV and ZGV.Frame and ZGV.Frame:IsShown()
	if wantHide and zygorVisible then
		if tracker:IsShown() then pcall(tracker.Hide, tracker) end
	else
		if not tracker:IsShown() then pcall(tracker.Show, tracker) end
	end
end
ns.Glass = { SyncTracker = SyncObjectiveTracker }

local function StyleTabs()
	if not (ns.IsActive(ns.STYLES.glass) and ZGV and ZGV.Tabs and type(ZGV.Tabs.Pool) == "table") then
		return
	end
	local a = GetDB().glassPct / 100
	for _, t in pairs(ZGV.Tabs.Pool) do
		if t.DecorLeft and t.DecorLeft.SetAlpha then t.DecorLeft:SetAlpha(a) end
		if t.DecorMiddle and t.DecorMiddle.SetAlpha then t.DecorMiddle:SetAlpha(a) end
		if t.DecorRight and t.DecorRight.SetAlpha then t.DecorRight:SetAlpha(a) end
		if t.Button then
			if t.Button.SetBackdropColor then t.Button:SetBackdropColor(0, 0, 0, a) end
			if t.Button.SetBackdropBorderColor then t.Button:SetBackdropBorderColor(0, 0, 0, 0) end
		end
	end
end

local function StyleFrames()
	if applying or not ns.IsActive(ns.STYLES.glass) then return end
	if not (ZGV and ZGV.Frame and ZGV.Frame.Border and ZGV.db and ZGV.db.profile) then return end
	applying = true

	local db = GetDB()
	local a = db.glassPct / 100
	local stepA = ns.Clamp(a + 0.05, 0, 1)
	local strata = db.backLayer and "BACKGROUND" or "MEDIUM"

	if ZygorGuidesViewerFrameMaster and ZygorGuidesViewerFrameMaster.SetFrameStrata then
		ZygorGuidesViewerFrameMaster:SetFrameStrata(strata)
	end
	if ZGV.Frame.SetFrameStrata then
		ZGV.Frame:SetFrameStrata(strata)
	end

	ZGV.db.profile.opacitymain = stepA
	local b = ZGV.Frame.Border
	if b.Back and b.Back.SetAlpha then b.Back:SetAlpha(a) end
	if b.Toolbar then
		if b.Toolbar.SetBackdropColor then b.Toolbar:SetBackdropColor(0, 0, 0, a) end
		if b.Toolbar.SetBackdropBorderColor then b.Toolbar:SetBackdropBorderColor(0, 0, 0, 0) end
	end
	if b.TabContainer then
		local center = b.TabContainer.Center or (b.TabContainer.GetRegions and b.TabContainer:GetRegions())
		if center and center.SetAlpha then center:SetAlpha(a) end
	end

	StyleTabs()
	applying = false
end

function ns.Glass.Refresh()
	if not ns.IsActive(ns.STYLES.glass) then return end
	StyleFrames()
	SyncObjectiveTracker(false)
end

function ns.Glass.Install()
	if hooked then return end
	if not (ZGV and ZGV.Frame and ZGV.Frame.Border) then return end
	hooked = true
	if ZGV.ApplySkin then hooksecurefunc(ZGV, "ApplySkin", StyleFrames) end
	if ZGV.Tabs then
		if ZGV.Tabs.ApplySkin then hooksecurefunc(ZGV.Tabs, "ApplySkin", StyleTabs) end
		if ZGV.Tabs.SetAsCurrent then hooksecurefunc(ZGV.Tabs, "SetAsCurrent", StyleTabs) end
		if ZGV.Tabs.ReanchorTabs then hooksecurefunc(ZGV.Tabs, "ReanchorTabs", StyleTabs) end
	end
	if ZGV.Frame.HookScript then
		ZGV.Frame:HookScript("OnShow", function()
			StyleFrames()
			SyncObjectiveTracker(false)
		end)
		ZGV.Frame:HookScript("OnHide", function()
			SyncObjectiveTracker(false)
		end)
	end
end

local regen = CreateFrame("Frame")
regen:RegisterEvent("PLAYER_REGEN_ENABLED")
regen:SetScript("OnEvent", function()
	if pendingTrackerSync then SyncObjectiveTracker(false) end
end)
