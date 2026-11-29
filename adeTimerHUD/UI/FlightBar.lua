--[==[ adeTimerHUD / UI/FlightBar.lua — 飞行计时条 + 大字警告

从原 Modules/TimerUI.lua（r039）拆分（r040）。对外保留 ShowWarn/HideFlightBar/FadeOutFlightBar。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon

local flightBar, fillTex, flightText, flightRouteText
local warnFrame, warnText

local function Build()
    flightBar = CreateFrame("Frame", "AdeTimerHudFlightBar", UIParent, "BackdropTemplate")
    flightBar:SetSize(230, 34)
    flightBar:SetBackdrop(UICommon.PanelBackdrop())
    flightBar:SetFrameStrata("DIALOG")
    fillTex = flightBar:CreateTexture(nil, "ARTWORK")
    fillTex:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    fillTex:SetVertexColor(0.2, 0.55, 1, 1)
    flightText = flightBar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    flightText:SetPoint("CENTER"); flightText:SetFont("Fonts\\ARKai_T.ttf", 18, "OUTLINE")
    flightText:SetTextColor(1, 1, 1)
    flightRouteText = flightBar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    flightRouteText:SetPoint("BOTTOM", flightBar, "TOP", 0, 4)
    flightRouteText:SetFont("Fonts\\ARKai_T.ttf", 22, "OUTLINE"); flightRouteText:SetTextColor(1, 1, 1)
    flightBar:SetMovable(true)
    flightBar:EnableMouse(true)
    flightBar:RegisterForDrag("LeftButton")
    flightBar:SetScript("OnDragStart", function(self) ns.FramePosition.BeginDrag(self) end)
    flightBar:SetScript("OnDragStop", function(self)
        local s = UICommon.Settings()
        s.barPos = s.barPos or {}
        local pos = s.barPos.flight or {}
        ns.FramePosition.FinishDrag(self, pos)
        s.barPos.flight = pos
    end)
    UICommon.ApplyBarPos(flightBar, "flight")
    flightBar:Hide()
    UICommon.Bars.flight = flightBar

    warnFrame = CreateFrame("Frame", nil, UIParent)
    warnFrame:SetSize(700, 70)
    warnFrame:SetPoint("CENTER", 0, 30)
    warnFrame:SetFrameStrata("DIALOG")
    warnText = warnFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    warnText:SetPoint("CENTER")
    warnText:SetFont("Fonts\\ARKai_T.TTF", 48, "OUTLINE")
    warnText:SetTextColor(1, 0.85, 0.2)
    warnFrame:Hide()
end

local M = {}
function M.Build() Build() end
function M.ApplyFonts() UICommon.ApplyBarAppearance("flight") end

function M.ShowWarn(msg)
    if not warnFrame then return end
    warnText:SetText(msg)
    warnFrame:Show()
    warnFrame.fadeElapsed = 0
    warnFrame:SetScript("OnUpdate", function(self, elapsed)
        self.fadeElapsed = (self.fadeElapsed or 0) + elapsed
        if self.fadeElapsed > 3 then
            self:Hide(); self:SetScript("OnUpdate", nil)
        end
    end)
end

function M.HideFlightBar()
    if flightBar then flightBar:Hide() end
end

function M.FadeOutFlightBar()
    if not flightBar then return end
    C_Timer.After(0.6, function()
        if not flightBar then return end
        flightBar:SetScript("OnUpdate", function(self, el)
            local a = (self.__fadeA or 1) - el / 0.8
            if a <= 0 then
                flightBar:SetAlpha(0); flightBar:Hide(); flightBar:SetAlpha(1)
                self.__fadeA = nil; self:SetScript("OnUpdate", nil)
            else
                self.__fadeA = a; flightBar:SetAlpha(a)
            end
        end)
    end)
end

function M.Update()
    if not flightBar then return end
    local db = _G.ADEDB_TIMERHUD
    if not (UICommon.PanelCfg("flight").enabled ~= false) then flightBar:Hide(); return end
    if ns.FlightWatch.IsTaxiActive() then
        if not flightBar:IsShown() then flightBar:Show() end
        -- r039：飞行条读 flight 独立状态
        local t = ns.Stopwatch.FlightElapsed()
        local total = db and db.taxiRoutes and db.taxiRoutes[ns.FlightWatch.GetTaxiRouteKey()]
        local ratio
        if total and total > 0 then
            ratio = math.min(t / total, 1)
            if t >= total * 0.98 then ratio = 1 end
            fillTex:SetVertexColor(0.2, 0.55, 1, 1)
        else
            ratio = (t % 60) / 60
            fillTex:SetVertexColor(1, 0.55, 0.2, 1)
        end
        local w, h = flightBar:GetWidth(), flightBar:GetHeight()
        fillTex:SetPoint("TOPLEFT", flightBar, "TOPLEFT", 8, -8)
        fillTex:SetSize((w - 16) * ratio, h - 16)
        flightText:SetText(ns.DurationFormat.Text(t, false, false))
        flightRouteText:SetText(ns.FlightWatch.GetRouteText())
    elseif ns.FlightWatch.IsSkyActive() then
        if not flightBar:IsShown() then flightBar:Show() end
        local st = ns.FlightWatch.SkyElapsed()
        local w, h = flightBar:GetWidth(), flightBar:GetHeight()
        fillTex:SetPoint("TOPLEFT", flightBar, "TOPLEFT", 8, -8)
        fillTex:SetSize((w - 16) * ((st % 60) / 60), h - 16)
        fillTex:SetVertexColor(0.2, 0.55, 1, 1)
        flightText:SetText(ns.DurationFormat.Text(st, false, false))
        flightRouteText:SetText("")
    end
end
ns.UI_FlightBar = M
return M
