--[==[ adeTimerHUD / UI/CountdownPanel.lua — 倒计时（黄条 + 详情面板）

从原 Modules/TimerUI.lua（r039）拆分（r040）。黄条右键 5 分钟快捷、左键开详情面板。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon
local L = ns.L or {}
local GOLD = UICommon.GOLD
local CREAM = UICommon.CREAM

local yellowBar, yellowMain, yellowMs
local countdownPanel, cdNameBox, cdHourBox, cdMinBox, cdSecBox, cdDisplay, cdDisplayMs, cdStart
local Countdown5Min

local function BuildBar()
    yellowBar = CreateFrame("Frame", "AdeTimerHudYellowBar", UIParent, "BackdropTemplate")
    yellowBar:SetBackdrop(UICommon.PanelBackdrop())
    yellowMain = yellowBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    yellowMs = yellowBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    UICommon.ApplyDurationFont(yellowMain, yellowMs, "countdown", 20)
    -- r042：创建后固定宽度，按最宽样本预留
    UICommon.FixBarWidth(yellowBar, yellowMain, yellowMs, "00:00:00", ".000", 150)
    yellowBar:SetScript("OnMouseUp", function(self, button)
        if self.__wasDragged then self.__wasDragged = false; return end
        if button == "RightButton" then Countdown5Min()
        elseif button == "LeftButton" then
            countdownPanel:ClearAllPoints()
            countdownPanel:SetPoint("TOPLEFT", yellowBar, "TOPRIGHT", 8, -6)
            countdownPanel:Show()
        end
    end)
    UICommon.MakeDraggable(yellowBar, "countdown")
    UICommon.AddCloseButton(yellowBar, "countdown")
    yellowBar:Hide()
    UICommon.Bars.countdown = yellowBar
    UICommon.ApplyBarPos(yellowBar, "countdown")

    UICommon.SetBarLayout("countdown", function()
        UICommon.LayoutDurationText(yellowBar, yellowMain, yellowMs)
    end)
end

local function BuildPanel()
    countdownPanel = CreateFrame("Frame", "AdeTimerHudCountdownPanel", UIParent, "BackdropTemplate")
    countdownPanel:SetSize(280, 245)
    countdownPanel:SetBackdrop(UICommon.DialogBackdrop())
    UICommon.ApplyPanelColors(countdownPanel)
    countdownPanel:SetFrameStrata("DIALOG")
    countdownPanel:SetMovable(true)
    countdownPanel:EnableMouse(true)
    countdownPanel:RegisterForDrag("LeftButton")
    countdownPanel:SetScript("OnDragStart", function(self) ns.FramePosition.BeginDrag(self) end)
    countdownPanel:SetScript("OnDragStop", function(self) ns.FramePosition.FinishDrag(self) end)
    countdownPanel:SetPoint("TOPLEFT", yellowBar, "TOPRIGHT", 8, -6)

    local title = countdownPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("TOP", countdownPanel, "TOP", 0, -20)
    title:SetFont("Fonts\\ARKai_T.TTF", 14, "OUTLINE"); title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    title:SetText(L.COUNTDOWN or "Countdown")

    local function Label(text, x, y)
        local f = countdownPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f:SetPoint("TOP", countdownPanel, "TOP", x, y)
        f:SetFont("Fonts\\ARKai_T.TTF", 12, "OUTLINE"); f:SetTextColor(CREAM[1], CREAM[2], CREAM[3])
        f:SetText(text)
        return f
    end
    local nameLabel = Label(L.NAME or "Name", -82, -46)
    cdNameBox = CreateFrame("EditBox", nil, countdownPanel, "InputBoxTemplate")
    cdNameBox:SetSize(150, 20); cdNameBox:SetPoint("TOPLEFT", nameLabel, "TOPRIGHT", 6, 0)
    cdNameBox:SetAutoFocus(false)

    cdDisplay = countdownPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    cdDisplay:SetPoint("TOP", countdownPanel, "TOP", -12, -80)
    cdDisplay:SetFont("Fonts\\FRIZQT__.TTF", 34, "OUTLINE"); cdDisplay:SetTextColor(CREAM[1], CREAM[2], CREAM[3])
    cdDisplay:SetText("00:00")
    cdDisplayMs = countdownPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    UICommon.AnchorMsToMain(cdDisplay, cdDisplayMs)
    cdDisplayMs:SetFont("Fonts\\FRIZQT__.TTF", 17, "OUTLINE"); cdDisplayMs:SetTextColor(CREAM[1], CREAM[2], CREAM[3])

    Label(L.CD_TIME or "Countdown time", 0, -120)
    local function NumBox(x)
        local eb = CreateFrame("EditBox", nil, countdownPanel, "InputBoxTemplate")
        eb:SetSize(46, 22); eb:SetPoint("TOP", countdownPanel, "TOP", x, -146)
        eb:SetAutoFocus(false); eb:SetNumeric(true); eb:SetMaxLetters(3)
        return eb
    end
    cdHourBox, cdMinBox, cdSecBox = NumBox(-54), NumBox(0), NumBox(54)
    cdHourBox:SetText("00"); cdMinBox:SetText("05"); cdSecBox:SetText("00")

    local function Quick(sec, label, x)
        local b = CreateFrame("Button", nil, countdownPanel, "UIPanelButtonTemplate")
        b:SetSize(40, 20); b:SetPoint("TOP", countdownPanel, "TOP", x, -178); b:SetText(label)
        b:SetScript("OnClick", function()
            if ns.Countdown.IsRunning() then return end
            cdHourBox:SetText(string.format("%02d", math.floor(sec / 3600)))
            cdMinBox:SetText(string.format("%02d", math.floor((sec % 3600) / 60)))
            cdSecBox:SetText(string.format("%02d", sec % 60))
            ns.Countdown.Reset(sec)
        end)
    end
    Quick(180, "3" .. (L.MIN_SUFFIX or "m"), -44)
    Quick(300, "5" .. (L.MIN_SUFFIX or "m"), 0)
    Quick(600, "10" .. (L.MIN_SUFFIX or "m"), 44)

    cdStart = CreateFrame("Button", nil, countdownPanel, "UIPanelButtonTemplate")
    cdStart:SetSize(70, 24); cdStart:SetPoint("BOTTOMLEFT", countdownPanel, "BOTTOM", 0, 14)
    cdStart:SetText(L.START or "Start")
    cdStart:SetScript("OnClick", function()
        if ns.Countdown.IsRunning() then
            ns.Countdown.Toggle()
            cdStart:SetText(L.RESUME or "Resume")
        else
            local h = tonumber(cdHourBox:GetText()) or 0
            local m = tonumber(cdMinBox:GetText()) or 0
            local s = tonumber(cdSecBox:GetText()) or 0
            if ns.Countdown.Start(h * 3600 + m * 60 + s) then
                cdStart:SetText(L.PAUSE or "Pause")
                local cfg = UICommon.Settings().panels or {}
                cfg.countdown = cfg.countdown or {}
                cfg.countdown.enabled = true
                UICommon.LayoutBars()
            end
        end
    end)
    local cdReset = CreateFrame("Button", nil, countdownPanel, "UIPanelButtonTemplate")
    cdReset:SetSize(60, 24); cdReset:SetPoint("BOTTOMRIGHT", countdownPanel, "BOTTOM", 0, 14)
    cdReset:SetText(L.RESET or "Reset")
    cdReset:SetScript("OnClick", function()
        local h = tonumber(cdHourBox:GetText()) or 0
        local m = tonumber(cdMinBox:GetText()) or 0
        local s = tonumber(cdSecBox:GetText()) or 0
        ns.Countdown.Reset(h * 3600 + m * 60 + s)
        cdStart:SetText(L.START or "Start")
    end)
    UICommon.AddPanelCloseButton(countdownPanel)
    countdownPanel:Hide()
end

Countdown5Min = function()
    ns.Countdown.Start(300)
    local cfg = UICommon.Settings().panels or {}
    cfg.countdown = cfg.countdown or {}
    cfg.countdown.enabled = true
    UICommon.LayoutBars()
end

local M = {}
function M.Build() BuildBar(); BuildPanel() end
function M.Countdown5Min() Countdown5Min() end
function M.ApplyFonts()
    if countdownPanel then UICommon.ApplyDurationFont(cdDisplay, cdDisplayMs, "countdown", 34) end
    if yellowBar then UICommon.ApplyDurationFont(yellowMain, yellowMs, "countdown", 20) end
end
function M.Update()
    ns.Countdown.Update()
    local remain = ns.Countdown.GetRemain()
    if yellowBar and yellowBar:IsShown() then
        UICommon.SetDuration(yellowMain, yellowMs, remain, "countdown")
        UICommon.LayoutDurationText(yellowBar, yellowMain, yellowMs)  -- r042：固定宽下按文本变化重锚
    end
    if countdownPanel and countdownPanel:IsShown() then
        UICommon.SetDuration(cdDisplay, cdDisplayMs, remain, "countdown")
        cdStart:SetText(ns.Countdown.IsRunning() and (L.PAUSE or "Pause")
            or (ns.Countdown.IsPaused() and (L.RESUME or "Resume") or (L.START or "Start")))
    end
end
ns.UI_CountdownPanel = M
return M
