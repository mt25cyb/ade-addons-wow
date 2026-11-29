--[==[ ADE_TrackList / UI/WorldMapOverlay.lua — 世界地图事件叠加层
从 DFCN_AutoQuestHelper/EventSchedulerOverlay.lua 一比一移植显示与交互：
  3 行 180x34、DIALOG/frameLevel 4000、最大化 scale 1.5、时钟 atlas 四档、
  HH:MM:SS、事件 atlas、超级追踪勾选、tooltip、已开始绿色 + 0.5s 正弦闪烁。
差异：开关读 ADE_TrackList.settings.modules.event.worldMapOverlay；数据源走 ns.EventTracker。
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local L = ns.L or {}

local W = {}
ns.WorldMapOverlay = W

local MAX_EVENTS = 3
local MAXIMIZED_OVERLAY_SCALE = 1.5
local overlay
local eventFrames = {}
local initialized = false

local function Enabled()
    return ns.ModuleEnabled("event") and ns.Setting("modules.event.worldMapOverlay") ~= false
end

local function IsMaximized()
    if not WorldMapFrame or type(WorldMapFrame.IsMaximized) ~= "function" then return false end
    local ok, result = pcall(WorldMapFrame.IsMaximized, WorldMapFrame)
    return ok and result == true
end

local function UpdateFocusMarks()
    local shown = 0
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    for i = 1, MAX_EVENTS do
        local frame = eventFrames[i]
        local data = frame.data
        if data then
            if pinType == Enum.SuperTrackingMapPinType.AreaPOI and pinID == data.areaPoiID then
                pcall(frame.check.SetAtlas, frame.check, "jailerstower-wayfinder-rewardcheckmark")
                frame.check:Show()
            else
                frame.check:Hide()
            end
            shown = shown + 1
        end
    end
    W.Layout(shown)
end

local function SetClock(clock, seconds, expired)
    local atlas = expired and "MonsterFriend" or ns.EventTracker.GetClockAtlas(seconds)
    pcall(clock.SetAtlas, clock, atlas)
    pcall(clock.SetSize, clock, 20, 20)
end

function W.Layout(shown)
    local maxW = 0
    for i = 1, shown do
        local frame = eventFrames[i]
        local textW = frame.timeText:GetStringWidth() or 0
        local nameW = frame.nameText:GetStringWidth() or 0
        if nameW > textW then textW = nameW end
        local w = 2 + 22 + textW + 2
        if w > maxW then maxW = w end
    end
    local y = -2
    for i = 1, shown do
        local frame = eventFrames[i]
        frame:SetWidth(maxW)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", overlay, "TOPLEFT", 2, y)
        frame.clock:ClearAllPoints()
        frame.clock:SetPoint("LEFT", frame, "LEFT", 2, 7)
        if frame.check:IsShown() then
            frame.check:ClearAllPoints()
            frame.check:SetPoint("LEFT", frame, "LEFT", 5, 7)
        end
        frame.timeText:ClearAllPoints()
        frame.timeText:SetPoint("LEFT", frame, "LEFT", 22, 7)
        frame.eventIcon:ClearAllPoints()
        frame.eventIcon:SetPoint("LEFT", frame, "LEFT", 6, -6)
        frame.nameText:ClearAllPoints()
        frame.nameText:SetPoint("LEFT", frame, "LEFT", 22, -6)
        frame:Show()
        y = y - 35
    end
    for i = shown + 1, MAX_EVENTS do eventFrames[i]:Hide() end
    if shown > 0 then
        overlay:SetWidth(maxW + 4)
        overlay:SetHeight(2 + shown * 34 + (shown - 1) + 2)
        overlay:Show()
    else
        overlay:Hide()
    end
end

function W.Refresh()
    if not overlay or not WorldMapFrame or not WorldMapFrame:IsShown() then return end
    overlay:SetScale(IsMaximized() and MAXIMIZED_OVERLAY_SCALE or 1)
    if not Enabled() then overlay:Hide(); return end
    if C_EventScheduler and C_EventScheduler.CanShowEvents
        and not C_EventScheduler.CanShowEvents() then overlay:Hide(); return end

    local upcoming = ns.EventTracker.GetUpcoming(MAX_EVENTS)
    local now = time()
    local shown = 0
    for i = 1, MAX_EVENTS do
        local frame = eventFrames[i]
        local data = upcoming[i]
        if data then
            local secondsLeft = data.startTime - now
            if secondsLeft < 0 then secondsLeft = 0 end
            local expired = ns.EventTracker.IsExpired(data, now)
            frame.data = data
            frame:SetAlpha(1)
            SetClock(frame.clock, secondsLeft, expired)
            frame.timeText:SetText(expired and "00:00:00" or ns.EventTracker.FormatCountdown(secondsLeft))
            local color = expired and 0 or 1
            frame.timeText:SetTextColor(color, 1, color)
            frame.nameText:SetTextColor(color, 1, color)
            if data.atlas then
                pcall(frame.eventIcon.SetAtlas, frame.eventIcon, data.atlas)
                frame.eventIcon:Show()
                frame.eventIcon:SetVertexColor(color, 1, color)
            else
                frame.eventIcon:Hide()
            end
            frame.nameText:SetText(data.shortName or data.name or "")
            shown = shown + 1
        else
            frame.data = nil
            frame:SetAlpha(1)
            frame.timeText:SetText("")
            frame.timeText:SetTextColor(1, 1, 1)
            frame.eventIcon:Hide()
            frame.nameText:SetText("")
            frame.nameText:SetTextColor(1, 1, 1)
        end
    end
    UpdateFocusMarks()
end

local function Build()
    if overlay or not WorldMapFrame then return end
    local mapView = WorldMapFrame.ScrollContainer or WorldMapFrame
    overlay = CreateFrame("Frame", nil, mapView)
    overlay:SetSize(200, 80)
    overlay:SetPoint("LEFT", mapView, "LEFT", 3, 0)
    overlay:SetFrameStrata("DIALOG")
    overlay:SetFrameLevel(4000)
    overlay:Hide()

    for i = 1, MAX_EVENTS do
        local eventFrame = CreateFrame("Frame", nil, overlay)
        eventFrame:SetSize(180, 34)
        local clock = eventFrame:CreateTexture(nil, "OVERLAY")
        clock:SetSize(20, 20)
        clock:SetPoint("LEFT", eventFrame, "LEFT", 2, 0)
        local timeText = eventFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        timeText:SetFont(GameFontNormal:GetFont(), 10, "THICKOUTLINE")
        timeText:SetTextColor(1, 1, 1, 1)
        timeText:SetJustifyH("LEFT")
        timeText:SetJustifyV("MIDDLE")
        timeText:SetWordWrap(false)
        timeText:SetText("")
        local eventIcon = eventFrame:CreateTexture(nil, "OVERLAY")
        eventIcon:SetSize(14, 14)
        eventIcon:Hide()
        local check = eventFrame:CreateTexture(nil, "OVERLAY")
        check:SetSize(14, 14)
        check:SetDrawLayer("OVERLAY", 7)
        check:Hide()
        local nameText = eventFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        nameText:SetFont(GameFontNormal:GetFont(), 10, "THICKOUTLINE")
        nameText:SetTextColor(1, 1, 1, 1)
        nameText:SetJustifyH("LEFT")
        nameText:SetJustifyV("MIDDLE")
        nameText:SetWordWrap(false)
        nameText:SetText("")
        eventFrame.clock, eventFrame.timeText, eventFrame.eventIcon = clock, timeText, eventIcon
        eventFrame.check, eventFrame.nameText = check, nameText
        eventFrame:Hide()
        eventFrames[i] = eventFrame

        eventFrame:SetScript("OnMouseUp", function(self, button, upInside)
            if button == "LeftButton" and upInside then
                ns.EventTracker.Focus(self.data, UpdateFocusMarks)
            end
        end)
        eventFrame:SetScript("OnEnter", function(self)
            local data = self.data
            if not data then return end
            local zoneName = data.zoneName
            if not zoneName and C_EventScheduler and C_EventScheduler.GetEventZoneName then
                zoneName = C_EventScheduler.GetEventZoneName(data.areaPoiID)
            end
            local timeLine = date("%H:%M", data.startTime)
            if zoneName and zoneName ~= "" then timeLine = timeLine .. " - " .. zoneName end
            GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(data.name, 1, 1, 1)
            GameTooltip:AddLine(timeLine, 1, 0.82, 0)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.HINT_LEFT_CLICK or "", 1, 0.82, 0)
            securecall(GameTooltip.Show, GameTooltip)
        end)
        eventFrame:SetScript("OnLeave", function() securecall(GameTooltip.Hide, GameTooltip) end)
    end

    overlay:SetScript("OnUpdate", function(self, elapsed)
        if not Enabled() then self:Hide(); return end
        local now = time()
        for i = 1, MAX_EVENTS do
            local frame = eventFrames[i]
            local data = frame.data
            if data then
                if ns.EventTracker.IsExpired(data, now) then
                    frame:SetAlpha(0.5 + 0.5 * math.sin(GetTime() * 6))
                else
                    frame:SetAlpha(1)
                end
            end
        end
        self.timer = (self.timer or 0) + elapsed
        if self.timer >= 0.5 then
            self.timer = 0
            local expired = false
            for i = 1, MAX_EVENTS do
                local data = eventFrames[i].data
                if data then
                    if now >= data.startTime + ns.EventTracker.EXPIRED_KEEP_SECONDS then
                        expired = true
                        break
                    end
                end
            end
            if expired then W.Refresh() else UpdateFocusMarks() end
        end
    end)

    WorldMapFrame:HookScript("OnShow", function()
        ns.EventTracker.Request()
        W.Refresh()
    end)
    WorldMapFrame:HookScript("OnHide", function() overlay:Hide() end)
    if type(WorldMapFrame.Maximize) == "function" then
        hooksecurefunc(WorldMapFrame, "Maximize", function() C_Timer.After(0, W.Refresh) end)
    end
    if type(WorldMapFrame.Minimize) == "function" then
        hooksecurefunc(WorldMapFrame, "Minimize", function() C_Timer.After(0, W.Refresh) end)
    end
    if WorldMapFrame:IsShown() then
        ns.EventTracker.Request()
        W.Refresh()
    end
end

function W.Init()
    if initialized then return end
    initialized = true
    Build()
end
