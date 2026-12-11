-- ChoreTracker_EventTimers 1.0.0 · 暗影国度事件计时
-- 数据源：_temp/_Event/InvasionTimer/Expansions/Shadowlands/Tormentor.lua
local _, ns = ...

local L = ns.L

-- Tormentor.lua:12-40 · interval 7200 / duration 7200 / 区域基准 / 15 项轮转
local timer = {
    key = 'tormentorOfTorghast',
    minimumLevel = 60,
    interval = 7200,
    duration = 7200,
    baseTime = {
        US = 1670389200,
        EU = 1670360400,
        CN = 1626786000,
    },
    rotation = {
        1, 6, 15, 4, 7, 11, 3, 10, 12, 5, 9, 13, 2, 8, 14,
    },
}

ns:RegisterCategory({
    key = 'eventTimersShadowlands',
    name = L['section:shadowlands'],
    timers = { timer },
})

-- 当前折磨者名（Tormentor.lua:41-44：成就 15054 的 criteria）
ns:RegisterNameResolver('tormentorOfTorghast', function(self, baseName)
    local rotationID = self:CurrentRotationValue(timer)
    if not rotationID then return baseName end
    local criteriaString = GetAchievementCriteriaInfo(15054, rotationID)
    if criteriaString then
        return baseName .. ' · ' .. criteriaString
    end
    return baseName
end)
