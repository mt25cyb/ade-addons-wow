--[==[ adeTimerHUD / UI/StopwatchPanel.lua — 手动正计时（蓝条 + 详情面板；r047 由红改蓝）

从原 Modules/TimerUI.lua（r039）拆分（r040）。蓝条右键 Toggle、左键开详情面板。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon
local L = ns.L or {}
local GOLD = UICommon.GOLD
local CREAM = UICommon.CREAM
-- r039：MiniTimer 状态色（MiniTimer.lua:152-154）
local RUN_GREEN = { 0.35, 1.00, 0.50 }
local PAUSE_YEL = { 1.00, 0.86, 0.30 }

local redBar, redMain, redMs
local timerPanel, timerText, timerMs, mainBtn, resetBtn, recordBtn

local function BuildBar()
    redBar = CreateFrame("Frame", "AdeTimerHudRedBar", UIParent, "BackdropTemplate")
    redBar:SetBackdrop(UICommon.PanelBackdrop())
    redMain = redBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    redMs = redBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    UICommon.ApplyDurationFont(redMain, redMs, "timer", 20)
    -- r042：创建后固定宽度，按最宽样本 "00:00:00" + ".000" 预留，数字变化不再调宽
    UICommon.FixBarWidth(redBar, redMain, redMs, "00:00:00", ".000", 150)
    redBar:SetScript("OnMouseUp", function(self, button)
        if self.__wasDragged then self.__wasDragged = false; return end
        if button == "RightButton" then ns.Stopwatch.Toggle()
        elseif button == "LeftButton" and timerPanel then
            timerPanel:ClearAllPoints()
            timerPanel:SetPoint("TOPLEFT", redBar, "TOPRIGHT", 8, -6)
            timerPanel:Show()
        end
    end)
    UICommon.MakeDraggable(redBar, "stopwatch")
    UICommon.AddCloseButton(redBar, "stopwatch")
    redBar:Hide()
    UICommon.Bars.stopwatch = redBar
    UICommon.ApplyBarPos(redBar, "stopwatch")

    UICommon.SetBarLayout("stopwatch", function()
        UICommon.LayoutDurationText(redBar, redMain, redMs)
    end)
end

local function BuildPanel()
    timerPanel = CreateFrame("Frame", "AdeTimerHudTimerPanel", UIParent, "BackdropTemplate")
    timerPanel:SetSize(212, 132)
    timerPanel:SetBackdrop(UICommon.DialogBackdrop())
    UICommon.ApplyPanelColors(timerPanel)
    timerPanel:SetFrameStrata("DIALOG")
    timerPanel:SetMovable(true)
    timerPanel:EnableMouse(true)
    timerPanel:RegisterForDrag("LeftButton")
    timerPanel:SetScript("OnDragStart", function(self) ns.FramePosition.BeginDrag(self) end)
    timerPanel:SetScript("OnDragStop", function(self) ns.FramePosition.FinishDrag(self) end)
    timerPanel:SetPoint("TOPLEFT", redBar, "TOPRIGHT", 8, -6)

    timerText = timerPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    timerText:SetPoint("CENTER", timerPanel, "CENTER", -12, 24)
    timerText:SetJustifyH("CENTER")
    timerMs = timerPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    UICommon.AnchorMsToMain(timerText, timerMs)
    UICommon.ApplyDurationFont(timerText, timerMs, "timer", 32)

    local function MakeBtn(label, w, color, onClick)
        local b = CreateFrame("Button", nil, timerPanel, "UIPanelButtonTemplate")
        b:SetSize(w, 27)
        b:SetText(label)
        local fs = b:GetFontString()
        if fs then fs:SetTextColor(color[1], color[2], color[3]) end
        b:SetScript("OnClick", onClick)
        return b
    end
    mainBtn = MakeBtn(L.START or "Start", 76, CREAM, function() ns.Stopwatch.Toggle() end)
    mainBtn:SetPoint("CENTER", timerPanel, "CENTER", -47, -12)
    resetBtn = MakeBtn(L.RESET or "Reset", 56, { 1, 0.72, 0.65 }, function() ns.Stopwatch.Reset() end)
    resetBtn:SetPoint("CENTER", timerPanel, "CENTER", 47, -12)
    recordBtn = MakeBtn(L.RECORD or "Record", 122, CREAM, function() ns.TimerUI.ToggleRecords() end)
    recordBtn:SetPoint("CENTER", timerPanel, "CENTER", 0, -40)
    UICommon.AddPanelCloseButton(timerPanel)
    timerPanel:Hide()
end

local M = {}
function M.Build() BuildBar(); BuildPanel() end
function M.ApplyFonts()
    if timerPanel then UICommon.ApplyDurationFont(timerText, timerMs, "timer", 32) end
    if redBar then UICommon.ApplyDurationFont(redMain, redMs, "timer", 20) end
end
function M.Update()
    local elapsed = ns.Stopwatch.GetElapsed()
    if redBar and redBar:IsShown() then
        UICommon.SetDuration(redMain, redMs, elapsed, "stopwatch")
        UICommon.LayoutDurationText(redBar, redMain, redMs)  -- r042：固定宽下按文本变化重锚
    end
    if timerPanel and timerPanel:IsShown() then UICommon.SetDuration(timerText, timerMs, elapsed, "stopwatch") end
    if mainBtn then
        local mstate = ns.Stopwatch.GetState()
        mainBtn:SetText(mstate == "running" and (L.PAUSE or "Pause")
            or (mstate == "paused" and (L.RESUME or "Resume") or (L.START or "Start")))
        local tint = (mstate == "running" and RUN_GREEN) or (mstate == "paused" and PAUSE_YEL) or GOLD
        if timerText then timerText:SetTextColor(tint[1], tint[2], tint[3]) end
        local mfs = mainBtn:GetFontString()
        if mfs then mfs:SetTextColor(tint[1], tint[2], tint[3]) end
    end
end
ns.UI_StopwatchPanel = M
return M
