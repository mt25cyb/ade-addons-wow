-- ChoreTracker_EventTimers 1.0.0 · 争霸艾泽拉斯事件计时
-- 数据源：_temp/_Event/InvasionTimer/Expansions/BattleForAzeroth/Assault.lua
local _, ns = ...

local L = ns.L

-- Assault.lua:31-43 · interval 68400 / duration 25200 / 区域基准 / 6 地图轮转
local timer = {
    key = 'factionAssault',
    minimumLevel = 50,
    interval = 68400,
    duration = 25200,
    baseTime = {
        US = 1548032400,
        EU = 1548000000,
        CN = 1546743600,
    },
    rotation = { 896, 862, 895, 863, 942, 864 },
}

ns:RegisterCategory({
    key = 'eventTimersBattleForAzeroth',
    name = L['section:battleForAzeroth'],
    timers = { timer },
})

-- 当前突袭地图名（Assault.lua:43-61：轮转 id 即 uiMapID）
ns:RegisterNameResolver('factionAssault', function(self, baseName)
    local rotationID = self:CurrentRotationValue(timer)
    if not rotationID then return baseName end
    local mapInfo = C_Map.GetMapInfo(rotationID)
    if mapInfo and mapInfo.name then
        return baseName .. ' · ' .. mapInfo.name
    end
    return baseName
end)
