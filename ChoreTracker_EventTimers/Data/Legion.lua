-- ChoreTracker_EventTimers 1.0.0 · 军团再临事件计时
-- 数据源：_temp/_Event/InvasionTimer/Expansions/Legion/Invasion.lua
local _, ns = ...

local L = ns.L

-- Invasion.lua:27-43 · interval 52200 (Remix) / duration 21600 / 区域基准
local timer = {
    key = 'legionInvasion',
    minimumLevel = 45,
    interval = 52200,
    duration = 21600,
    baseTime = {
        US = 1762421400,
        EU = 1762434000,
        CN = 1762450200,
    },
}
-- 原常规参数（活动结束后切换，Invasion.lua:32 注释）：interval = 66600

ns:RegisterCategory({
    key = 'eventTimersLegion',
    name = L['section:legion'],
    timers = { timer },
})

-- 当前突袭地图名（Invasion.lua:14-25, 44-58）
local maps = {
    [630] = 5175, -- Azsuna
    [641] = 5210, -- Val'sharah
    [650] = 5177, -- Highmountain
    [634] = 5178, -- Stormheim
}

ns:RegisterNameResolver('legionInvasion', function(self, baseName)
    for uiMapID, areaPoiID in pairs(maps) do
        local seconds = C_AreaPoiInfo.GetAreaPOISecondsLeft(areaPoiID)
        if seconds and seconds > 0 then
            local mapInfo = C_Map.GetMapInfo(uiMapID)
            if mapInfo and mapInfo.name then
                return baseName .. ' · ' .. mapInfo.name
            end
        end
    end
    return baseName
end)
