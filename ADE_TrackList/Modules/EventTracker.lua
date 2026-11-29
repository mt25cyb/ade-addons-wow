--[==[ ADE_TrackList / Modules/EventTracker.lua — 事件追踪模块（数据层）
从 DFCN_AutoQuestHelper/EventSchedulerOverlay.lua:16-41,168-205,266-348 摘取并去插件耦合。
API 依据：
  z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md:3129-3151（C_EventScheduler.*）
  z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md:357（C_AreaPoiInfo.GetAreaPOIInfo）
  z-ref_wow-dev-git/wow-ui-source/.../EventSchedulerUIDocumentation.lua:75-94（GetOngoingEvents / GetScheduledEvents）、158-182（OngoingEventInfo / ScheduledEventInfo）
  z-ref_wow-dev-git/wow-ui-source/.../AreaPoiInfoDocumentation.lua:155-179（AreaPOIInfo）
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local L = ns.L or {}

local MAX_CACHE = 10
local MAX_EVENTS = 3
local EXPIRED_KEEP_SECONDS = 300
local UPCOMING_LIMIT_SECONDS = 3600
local cached = nil
local cachedScheduled = nil
local initialized = false

local ET = {}
ns.EventTracker = ET

local floor = math.floor

local function IsSecret(value)
    return (issecretvalue and issecretvalue(value)) or (issecurevalue and issecurevalue(value))
end

--- 按半角/全角冒号截掉事件名前缀（照 DFCN GetShortEventName:16-41）
local function GetShortEventName(name)
    if not name or IsSecret(name) then return name end
    local asciiPos = name:find(":", 1, true)
    local fullPos = name:find("：", 1, true)
    local cut, offset
    if asciiPos and fullPos then
        if asciiPos < fullPos then cut, offset = asciiPos, 1 else cut, offset = fullPos, #"：" end
    elseif asciiPos then cut, offset = asciiPos, 1
    elseif fullPos then cut, offset = fullPos, #"："
    else return name end
    local shortName = name:sub(cut + offset)
    shortName = shortName:gsub("^[%s]*", "")
    while shortName:sub(1, #"　") == "　" do shortName = shortName:sub(#"　" + 1) end
    if shortName == "" then return name end
    return shortName
end
ET.GetShortName = GetShortEventName

function ET.FormatCountdown(seconds)
    seconds = seconds or 0
    if seconds < 0 then seconds = 0 end
    local h = floor(seconds / 3600)
    local m = floor(seconds % 3600 / 60)
    local s = floor(seconds % 60)
    return string.format("%02d:%02d:%02d", h, m, s)
end

--- 时钟 atlas 四档（照 DFCN SetClockTexture:156-167）
function ET.GetClockAtlas(seconds)
    if seconds < 600 then return "MonsterEnemy" end
    if seconds < 1200 then return "MonsterNeutral" end
    if seconds <= 1800 then return "MonsterFriend" end
    return "RaidMember"
end

--- 已开始但未超过宽限期：世界地图 overlay 继续沿用 DFCN 的原判定。
function ET.IsExpired(data, now)
    if not data then return false end
    if not data.startTime then
        if data.endTime then return now >= data.endTime end
        return false
    end
    local endTime = data.endTime or (data.startTime + EXPIRED_KEEP_SECONDS)
    return now >= data.startTime and now <= endTime
end

ET.EXPIRED_KEEP_SECONDS = EXPIRED_KEEP_SECONDS
ET.UPCOMING_LIMIT_SECONDS = UPCOMING_LIMIT_SECONDS
ET.NEAR_SECONDS = EXPIRED_KEEP_SECONDS
ET.FLASH_MIN_ALPHA = 0.25
ET.FLASH_MAX_ALPHA = 1

--- 主面板状态：即将到来 / 进行中分开；返回 状态、剩余秒数、是否进入临近闪烁窗口。
--- 临近阈值取 DFCN 的 EXPIRED_KEEP_SECONDS=300（已开始 5 分钟内脉冲）；
--- 即将到来按距开始 300 秒，进行中另保留距结束 300 秒的临近期。
function ET.GetState(data, now)
    now = now or time()
    if not data then return "none", nil, false end
    if data.isCompleted then return "completed", nil, false end

    if data.isOngoing then
        local secondsLeft = data.poiInfo and data.poiInfo.secondsLeft
        if secondsLeft == nil and C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOISecondsLeft and data.areaPoiID then
            secondsLeft = C_AreaPoiInfo.GetAreaPOISecondsLeft(data.areaPoiID)
        end
        if secondsLeft and secondsLeft > 0 then
            return "ongoing", secondsLeft, secondsLeft <= ET.NEAR_SECONDS
        end
        return "ongoing", nil, false
    end

    if data.startTime then
        local secondsToStart = data.startTime - now
        if secondsToStart > 0 then
            return "upcoming", secondsToStart, secondsToStart <= ET.NEAR_SECONDS
        end
        if data.endTime then
            local secondsToEnd = data.endTime - now
            if secondsToEnd > 0 then
                local flash = (now - data.startTime <= ET.NEAR_SECONDS) or secondsToEnd <= ET.NEAR_SECONDS
                return "ongoing", secondsToEnd, flash
            end
        end
        return "expired", 0, false
    end

    if data.endTime then
        local secondsToEnd = data.endTime - now
        if secondsToEnd > 0 then
            return "ongoing", secondsToEnd, secondsToEnd <= ET.NEAR_SECONDS
        end
        return "expired", 0, false
    end

    return "none", nil, false
end

function ET.FlashAlpha(elapsed)
    local wave = 0.5 + 0.5 * math.sin((elapsed or GetTime()) * 6)
    return ET.FLASH_MIN_ALPHA + (ET.FLASH_MAX_ALPHA - ET.FLASH_MIN_ALPHA) * wave
end

local function ResolvePoiInfo(eventInfo)
    if not eventInfo or not eventInfo.areaPoiID then return nil end
    local poiInfo = C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo(nil, eventInfo.areaPoiID)
    if poiInfo and eventInfo.displayInfo and eventInfo.displayInfo.overrideAtlas then
        poiInfo.atlasName = eventInfo.displayInfo.overrideAtlas
    end
    return poiInfo
end

local function GetZoneName(areaPoiID)
    if C_EventScheduler and C_EventScheduler.GetEventZoneName then
        return C_EventScheduler.GetEventZoneName(areaPoiID)
    end
end

local function BuildEntries()
    local list = {}
    local scheduledList = {}
    if not C_EventScheduler then
        cached = list
        cachedScheduled = scheduledList
        return list
    end
    if C_EventScheduler.CanShowEvents and not C_EventScheduler.CanShowEvents() then
        cached = list
        cachedScheduled = scheduledList
        return list
    end
    if C_EventScheduler.HasData and not C_EventScheduler.HasData() then
        cached = nil
        cachedScheduled = nil
        return {}
    end

    local now = time()
    local ongoing = C_EventScheduler.GetOngoingEvents and C_EventScheduler.GetOngoingEvents()
    if ongoing then
        for _, eventInfo in ipairs(ongoing) do
            if #list >= MAX_CACHE then break end
            if eventInfo.areaPoiID then
                local poiInfo = ResolvePoiInfo(eventInfo)
                if poiInfo and poiInfo.name then
                    list[#list + 1] = {
                        key = "ongoing-" .. tostring(eventInfo.areaPoiID),
                        moduleKey = "event",
                        name = poiInfo.name,
                        shortName = GetShortEventName(poiInfo.name),
                        atlas = poiInfo.atlasName,
                        areaPoiID = eventInfo.areaPoiID,
                        zoneName = GetZoneName(eventInfo.areaPoiID),
                        poiInfo = poiInfo,
                        isOngoing = true,
                        isWeekly = true,
                        isCompleted = eventInfo.rewardsClaimed == true,
                    }
                end
            end
        end
    end

    local scheduled = C_EventScheduler.GetScheduledEvents()
    if scheduled then
        local seenEvents = {}
        for _, eventInfo in ipairs(scheduled) do
            if #scheduledList >= MAX_CACHE then break end
            local key = eventInfo.eventKey or (tostring(eventInfo.areaPoiID) .. "-" .. tostring(eventInfo.startTime))
            local isDup = seenEvents[key] == true
            seenEvents[key] = true
            if not isDup and eventInfo.endTime and eventInfo.endTime > now
                and eventInfo.areaPoiID then
                local poiInfo = ResolvePoiInfo(eventInfo)
                if poiInfo and poiInfo.name then
                    local entry = {
                        key = key,
                        moduleKey = "event",
                        name = poiInfo.name,
                        shortName = GetShortEventName(poiInfo.name),
                        atlas = poiInfo.atlasName,
                        startTime = eventInfo.startTime,
                        endTime = eventInfo.endTime,
                        areaPoiID = eventInfo.areaPoiID,
                        zoneName = GetZoneName(eventInfo.areaPoiID),
                        poiInfo = poiInfo,
                        isWeekly = false,
                        isCompleted = eventInfo.rewardsClaimed == true,
                    }
                    scheduledList[#scheduledList + 1] = entry
                    if #list < MAX_CACHE then list[#list + 1] = entry end
                end
            end
        end
    end

    cached = list
    cachedScheduled = scheduledList
    return list
end

function ET.Invalidate()
    cached = nil
    cachedScheduled = nil
end

--- 模块契约：按主面板显示范围返回条目。
--- mixed/upcoming/ongoing 只取 scheduled 事件（不含周常活动事件）；all 含周常活动事件。
--- 三种非 all 模式不设世界地图的 3 条上限，已完成项仍由 modules.event.showCompleted 控制；
--- mixed 与 upcoming 中的未开始条目只保留距开始 1 小时以内。
local function UpcomingWithinLimit(data, now)
    return data.startTime > now and data.startTime - now <= UPCOMING_LIMIT_SECONDS
end

local function ScheduledInMode(data, mode, now)
    if not data.startTime or not data.endTime then return false end
    if mode == "upcoming" then return UpcomingWithinLimit(data, now) end
    if mode == "ongoing" then return data.startTime <= now and data.endTime > now end
    if mode == "mixed" then
        if data.startTime <= now then return data.endTime > now end
        return UpcomingWithinLimit(data, now)
    end
    return false
end

function ET.GetEntries()
    local mode = ns.Setting("modules.event.displayMode")
    local showCompleted = ns.Setting("modules.event.showCompleted") == true
    if mode == "all" then
        if not cached then BuildEntries() end
        if showCompleted then return cached end
        local out = {}
        for _, data in ipairs(cached or {}) do
            if not data.isCompleted then out[#out + 1] = data end
        end
        return out
    end

    if not cachedScheduled then BuildEntries() end
    local now = time()
    local out = {}
    for _, data in ipairs(cachedScheduled or {}) do
        if data.isWeekly ~= true
            and (showCompleted or not data.isCompleted)
            and ScheduledInMode(data, mode, now) then
            out[#out + 1] = data
        end
    end
    return out
end

--- 世界地图最近 3 项：只取 scheduled，保持 DFCN overlay 原语义；
--- 仅由世界地图 overlay 调用，includeCompleted 缺省为 true。
function ET.GetUpcoming(limit, includeCompleted)
    limit = limit or MAX_EVENTS
    if includeCompleted == nil then includeCompleted = true end
    local now = time()
    local out = {}
    for attempt = 1, 2 do
        local entries = cachedScheduled
        if not entries then
            BuildEntries()
            entries = cachedScheduled or {}
        end
        for _, data in ipairs(entries) do
            if #out >= limit then break end
            if data.startTime and data.startTime + EXPIRED_KEEP_SECONDS > now
                and (includeCompleted or not data.isCompleted) then
                out[#out + 1] = data
            end
        end
        if #out > 0 or attempt == 2 then break end
        cached = nil
        cachedScheduled = nil
    end
    return out
end

--- 左键切换超级追踪并定位地图（照 DFCN FocusEvent:74-86）
function ET.Focus(data, onChanged)
    if not data or not data.areaPoiID then return end
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    if pinType == Enum.SuperTrackingMapPinType.AreaPOI and pinID == data.areaPoiID then
        C_SuperTrack.ClearSuperTrackedMapPin()
    else
        securecall(C_SuperTrack.SetSuperTrackedMapPin, Enum.SuperTrackingMapPinType.AreaPOI, data.areaPoiID)
        if OpenMapToEventPoi then OpenMapToEventPoi(data.areaPoiID) end
    end
    if onChanged then onChanged() end
end

function ET.IsFocused(data)
    if not data or not data.areaPoiID then return false end
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    return pinType == Enum.SuperTrackingMapPinType.AreaPOI and pinID == data.areaPoiID
end

function ET.Request()
    if C_EventScheduler and C_EventScheduler.RequestEvents then C_EventScheduler.RequestEvents() end
end

local updater = CreateFrame("Frame")
updater:RegisterEvent("EVENT_SCHEDULER_UPDATE")
updater:RegisterEvent("AREA_POIS_UPDATED")
updater:RegisterEvent("PLAYER_ENTERING_WORLD")
updater:RegisterEvent("SUPER_TRACKING_CHANGED")
updater:SetScript("OnEvent", function(self, event)
    ET.Invalidate()
    if event == "PLAYER_ENTERING_WORLD" then ET.Request() end
    if ns.RefreshAll then ns.RefreshAll() end
end)

function ET.Init()
    if initialized then return end
    initialized = true
    -- 模块注册发生在 ADDON_LOADED 之前，此时 ns.db 尚未初始化；
    -- 展开状态必须在这里（InitDB 之后）从存档读取。
    local spec = ns.GetModule("event")
    if spec then spec.expanded = ns.Setting("modules.event.expanded") ~= false end
    ET.Request()
end

ns.RegisterModule({
    key = "event",
    title = L.MODULE_EVENT or "Event Tracking",
    expanded = true, -- ET.Init() 在 InitDB 后按存档覆盖
    currentEntryCount = 0,
    iconAtlas = "QuestLog-tab-icon-event",
    enabledKey = "modules.event.enabled",
    GetEntries = function() return ET.GetEntries() end,
    onClick = function(data) ET.Focus(data) end,
    Refresh = function() ET.Invalidate() end,
    onExpandChanged = function(value)
        ns.WriteSetting("modules.event.expanded", value and true or false)
    end,
})
