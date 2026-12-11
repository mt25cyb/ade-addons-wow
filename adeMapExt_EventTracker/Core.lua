--[==[ adeMapExt_EventTracker — 世界地图最近事件叠加层
从 DFCN_AutoQuestHelper/EventSchedulerOverlay.lua 移植；数据/显示层合并精简自
adeTrackList/Modules/EventTracker.lua 与 UI/WorldMapOverlay.lua（已验证去耦合版本）。
API 依据：EventSchedulerUIDocumentation.lua:44-56,168-178；
AreaPoiInfoDocumentation.lua:155-179。
]==]
local addonName = ...
local ET = _G.adeMapExt_EventTracker or {}
_G.adeMapExt_EventTracker = ET

local MAX_CACHE = 10
local MAXIMIZED_OVERLAY_SCALE = 1.5
local EXPIRED_KEEP_SECONDS = 300
local cachedScheduled
local cachedEntryMap
local initialized = false

local overlay
local eventFrames = {}
local lastShown = 0

local function Enabled()
    return ET.Setting("enabled") ~= false
end

local function MaxEvents()
    local n = tonumber(ET.Setting("maxEvents")) or 3
    return math.max(1, math.min(10, n))
end

local function IsSecret(value)
    return (issecretvalue and issecretvalue(value)) or (issecurevalue and issecurevalue(value))
end

local function GetShortName(name)
    if not name or IsSecret(name) then return name end
    local asciiPos = name:find(":", 1, true)
    local fullPos = name:find("：", 1, true)
    local cut, offset
    if asciiPos and fullPos then
        if asciiPos < fullPos then cut, offset = asciiPos, 1 else cut, offset = fullPos, #"：" end
    elseif asciiPos then cut, offset = asciiPos, 1
    elseif fullPos then cut, offset = fullPos, #"："
    else return name end
    local short = name:sub(cut + offset):gsub("^[%s]*", "")
    while short:sub(1, #"　") == "　" do short = short:sub(#"　" + 1) end
    return short == "" and name or short
end

function ET.FormatCountdown(seconds)
    seconds = math.max(0, seconds or 0)
    return string.format("%02d:%02d:%02d",
        math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), math.floor(seconds % 60))
end

local function GetClockAtlas(seconds)
    if seconds < 600 then return "MonsterEnemy" end
    if seconds < 1200 then return "MonsterNeutral" end
    if seconds <= 1800 then return "MonsterFriend" end
    return "RaidMember"
end

-- 预留接口：本期不按资料片分组；后续可用 C_EventScheduler.GetEventUiMapID(areaPoiID)
-- 取得 uiMapID 后在此按资料片归类。
function ET.GetExpansionGroup(data)
    if not data then return nil, nil end
    return nil, nil
end

local function BuildEntries()
    local list = {}
    local map = {}
    if not C_EventScheduler then
        cachedScheduled, cachedEntryMap = list, map
        return
    end
    if C_EventScheduler.CanShowEvents and not C_EventScheduler.CanShowEvents() then
        cachedScheduled, cachedEntryMap = list, map
        return
    end
    if C_EventScheduler.HasData and not C_EventScheduler.HasData() then
        cachedScheduled, cachedEntryMap = nil, nil
        return
    end
    local now = time()
    local scheduled = C_EventScheduler.GetScheduledEvents()
    if scheduled then
        local seen = {}
        for _, info in ipairs(scheduled) do
            if #list >= MAX_CACHE then break end
            local key = info.eventKey or (tostring(info.areaPoiID) .. "-" .. tostring(info.startTime))
            if not seen[key] and info.startTime and info.startTime + EXPIRED_KEEP_SECONDS > now and info.areaPoiID then
                seen[key] = true
                local poi = C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo(nil, info.areaPoiID)
                if poi and poi.name then
                    local entry = {
                        key = key,
                        name = poi.name,
                        shortName = GetShortName(poi.name),
                        atlas = info.displayInfo and info.displayInfo.overrideAtlas or poi.atlasName,
                        areaPoiID = info.areaPoiID,
                        startTime = info.startTime,
                        zoneName = C_EventScheduler.GetEventZoneName and C_EventScheduler.GetEventZoneName(info.areaPoiID) or nil,
                    }
                    list[#list + 1] = entry
                    map[key] = entry
                end
            end
        end
    end
    cachedScheduled, cachedEntryMap = list, map
end

local function Invalidate()
    cachedScheduled, cachedEntryMap = nil, nil
end

local function IsHidden(key)
    local show = ET.Setting("showEvents")
    -- 未记录时默认显示；只有显式 false 才是隐藏。
    return type(show) == "table" and show[key] == false
end

local function GetUpcoming(limit)
    local now = time()
    local out = {}
    for attempt = 1, 2 do
        if not cachedScheduled then BuildEntries() end
        for _, data in ipairs(cachedScheduled or {}) do
            if #out >= limit then break end
            if data.startTime + EXPIRED_KEEP_SECONDS > now and not IsHidden(data.key) then
                out[#out + 1] = data
            end
        end
        if #out > 0 or attempt == 2 then break end
        Invalidate()
    end
    return out, cachedEntryMap or {}
end

-- 设置页需要列出最近见过的事件名（含被隐藏的），按事件名勾选。
function ET.GetKnownEvents()
    if not cachedScheduled then BuildEntries() end
    local out = {}
    for _, data in ipairs(cachedScheduled or {}) do
        out[#out + 1] = { key = data.key, name = data.shortName or data.name,
            fullName = data.name, hidden = IsHidden(data.key) }
    end
    return out
end

local function RequestEvents()
    if C_EventScheduler and C_EventScheduler.RequestEvents then C_EventScheduler.RequestEvents() end
end

local function Focus(data)
    if not data or not data.areaPoiID then return end
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    if pinType == Enum.SuperTrackingMapPinType.AreaPOI and pinID == data.areaPoiID then
        C_SuperTrack.ClearSuperTrackedMapPin()
    else
        securecall(C_SuperTrack.SetSuperTrackedMapPin, Enum.SuperTrackingMapPinType.AreaPOI, data.areaPoiID)
        if OpenMapToEventPoi then OpenMapToEventPoi(data.areaPoiID) end
    end
end

local function IsFocused(data)
    if not data or not data.areaPoiID then return false end
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    return pinType == Enum.SuperTrackingMapPinType.AreaPOI and pinID == data.areaPoiID
end

local function UpdateFocusMarks(shown)
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    for i = 1, #eventFrames do
        local frame = eventFrames[i]
        local data = frame.data
        if data then
            if pinType == Enum.SuperTrackingMapPinType.AreaPOI and pinID == data.areaPoiID then
                pcall(frame.check.SetAtlas, frame.check, "jailerstower-wayfinder-rewardcheckmark")
                frame.check:Show()
            else
                frame.check:Hide()
            end
        end
    end
    ET.Layout(shown)
end

local function IsMaximized()
    if not WorldMapFrame or type(WorldMapFrame.IsMaximized) ~= "function" then return false end
    local ok, result = pcall(WorldMapFrame.IsMaximized, WorldMapFrame)
    return ok and result == true
end

function ET.Layout(shown)
    if not overlay then return end
    local maxW = 0
    for i = 1, shown do
        local frame = eventFrames[i]
        local textW = frame.timeText:GetStringWidth() or 0
        local nameW = frame.nameText:GetStringWidth() or 0
        if nameW > textW then textW = nameW end
        maxW = math.max(maxW, 2 + 22 + textW + 2)
    end
    local y = -2
    for i = 1, shown do
        local frame = eventFrames[i]
        frame:SetWidth(maxW)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", overlay, "TOPLEFT", 2, y)
        frame.clock:ClearAllPoints(); frame.clock:SetPoint("LEFT", frame, "LEFT", 2, 7)
        if frame.check:IsShown() then
            frame.check:ClearAllPoints(); frame.check:SetPoint("LEFT", frame, "LEFT", 5, 7)
        end
        frame.timeText:ClearAllPoints(); frame.timeText:SetPoint("LEFT", frame, "LEFT", 22, 7)
        frame.eventIcon:ClearAllPoints(); frame.eventIcon:SetPoint("LEFT", frame, "LEFT", 6, -6)
        frame.nameText:ClearAllPoints(); frame.nameText:SetPoint("LEFT", frame, "LEFT", 22, -6)
        frame:Show()
        y = y - 35
    end
    for i = shown + 1, #eventFrames do eventFrames[i]:Hide() end
    if shown > 0 then
        overlay:SetWidth(maxW + 4)
        overlay:SetHeight(2 + shown * 34 + (shown - 1) + 2)
        overlay:Show()
    else
        overlay:Hide()
    end
end

local function BuildEventFrame(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(180, 34)
    local clock = frame:CreateTexture(nil, "OVERLAY")
    clock:SetSize(20, 20)
    frame.clock = clock
    local timeText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    timeText:SetFont(GameFontNormal:GetFont(), 10, "THICKOUTLINE")
    timeText:SetJustifyH("LEFT"); timeText:SetJustifyV("MIDDLE"); timeText:SetWordWrap(false)
    frame.timeText = timeText
    local eventIcon = frame:CreateTexture(nil, "OVERLAY")
    eventIcon:SetSize(14, 14); eventIcon:Hide()
    frame.eventIcon = eventIcon
    local check = frame:CreateTexture(nil, "OVERLAY")
    check:SetSize(14, 14); check:SetDrawLayer("OVERLAY", 7); check:Hide()
    frame.check = check
    local nameText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    nameText:SetFont(GameFontNormal:GetFont(), 10, "THICKOUTLINE")
    nameText:SetJustifyH("LEFT"); nameText:SetJustifyV("MIDDLE"); nameText:SetWordWrap(false)
    frame.nameText = nameText
    frame:SetScript("OnMouseUp", function(self, button, upInside)
        if button == "LeftButton" and upInside then Focus(self.data) end
    end)
    frame:SetScript("OnEnter", function(self)
        local data = self.data
        if not data then return end
        local timeLine = date("%H:%M", data.startTime)
        if data.zoneName and data.zoneName ~= "" then timeLine = timeLine .. " - " .. data.zoneName end
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(data.name, 1, 1, 1)
        GameTooltip:AddLine(timeLine, 1, 0.82, 0)
        securecall(GameTooltip.Show, GameTooltip)
    end)
    frame:SetScript("OnLeave", function() securecall(GameTooltip.Hide, GameTooltip) end)
    frame:Hide()
    return frame
end

local function EnsureFrames()
    if overlay then return end
    if not WorldMapFrame then return end
    local mapView = WorldMapFrame.ScrollContainer or WorldMapFrame
    overlay = CreateFrame("Frame", nil, mapView)
    overlay:SetSize(200, 80)
    overlay:SetPoint("LEFT", mapView, "LEFT", 3, 0)
    overlay:SetFrameStrata("DIALOG")
    overlay:SetFrameLevel(4000)
    overlay:Hide()
    for _ = 1, 10 do
        eventFrames[#eventFrames + 1] = BuildEventFrame(overlay)
    end
    overlay:SetScript("OnUpdate", function(self, elapsed)
        if not Enabled() then self:Hide(); return end
        local now = time()
        for i = 1, #eventFrames do
            local frame = eventFrames[i]
            local data = frame.data
            if data then
                local expired = now >= data.startTime and now < data.startTime + EXPIRED_KEEP_SECONDS
                frame:SetAlpha(expired and (0.5 + 0.5 * math.sin(GetTime() * 6)) or 1)
            end
        end
        self.timer = (self.timer or 0) + elapsed
        if self.timer >= 0.5 then
            self.timer = 0
            ET.Refresh()
        end
    end)
    WorldMapFrame:HookScript("OnShow", function()
        RequestEvents()
        ET.Refresh()
    end)
    WorldMapFrame:HookScript("OnHide", function() overlay:Hide() end)
    if type(WorldMapFrame.Maximize) == "function" then
        hooksecurefunc(WorldMapFrame, "Maximize", function() C_Timer.After(0, ET.Refresh) end)
    end
    if type(WorldMapFrame.Minimize) == "function" then
        hooksecurefunc(WorldMapFrame, "Minimize", function() C_Timer.After(0, ET.Refresh) end)
    end
end

function ET.Refresh()
    if not overlay or not WorldMapFrame or not WorldMapFrame:IsShown() then return end
    overlay:SetScale(IsMaximized() and MAXIMIZED_OVERLAY_SCALE or 1)
    if not Enabled() then overlay:Hide(); return end
    if C_EventScheduler and C_EventScheduler.CanShowEvents and not C_EventScheduler.CanShowEvents() then
        overlay:Hide(); return
    end
    local upcoming = GetUpcoming(MaxEvents())
    local now = time()
    local shown = 0
    for i = 1, MaxEvents() do
        local frame = eventFrames[i]
        local data = upcoming[i]
        if data then
            local secondsLeft = math.max(0, data.startTime - now)
            local expired = now >= data.startTime and now < data.startTime + EXPIRED_KEEP_SECONDS
            frame.data = data
            frame:SetAlpha(1)
            pcall(frame.clock.SetAtlas, frame.clock, expired and "MonsterFriend" or GetClockAtlas(secondsLeft))
            pcall(frame.clock.SetSize, frame.clock, 20, 20)
            frame.timeText:SetText(expired and "00:00:00" or ET.FormatCountdown(secondsLeft))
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
            frame.eventIcon:Hide()
            frame.nameText:SetText("")
        end
    end
    lastShown = shown
    UpdateFocusMarks(shown)
end

function ET.Init()
    if initialized then return end
    initialized = true
    EnsureFrames()
    RequestEvents()
    ET.Refresh()
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("EVENT_SCHEDULER_UPDATE")
events:RegisterEvent("AREA_POIS_UPDATED")
events:RegisterEvent("SUPER_TRACKING_CHANGED")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ET:InitDB()
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        ET.Init()
        RequestEvents()
    elseif event == "SUPER_TRACKING_CHANGED" then
        if overlay and overlay:IsShown() then UpdateFocusMarks(lastShown) end
        return
    end
    Invalidate()
    ET.Refresh()
end)
