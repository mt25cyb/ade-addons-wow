-- ChoreTracker_EventTimers 1.0.0 · 巨龙时代事件计时
-- 数据源：_temp/_Event/InvasionTimer/Expansions/Dragonflight/{Storm,Daycare}.lua
local _, ns = ...

local L = ns.L
local format = string.format

local category = {
    key = 'eventTimersDragonflight',
    name = L['section:dragonflight'],
    timers = {
        -- Storm.lua:70-81 · interval 10800 / duration 7200 / 区域基准
        {
            key = 'elementalStorm',
            minimumLevel = 60,
            interval = 10800,
            duration = 7200,
            baseTime = {
                US = 1736154000,
                EU = 1736157600,
                CN = 1736150400,
            },
        },
        -- Daycare.lua:13-56 · interval 86400 / duration 86400 / 30 项轮转
        {
            key = 'littleScalesDaycare',
            minimumLevel = 60,
            interval = 86400,
            duration = 86400,
            baseTime = {
                US = 1690038000,
                EU = 1689998400,
                CN = 1736722800,
            },
            rotation = {
                11, 22, 33, 44, 55, 61, 12, 23, 34, 45, 51, 62, 13, 24, 35,
                41, 52, 63, 14, 25, 31, 42, 53, 64, 15, 21, 32, 43, 54, 65,
            },
        },
    },
}

ns:RegisterCategory(category)

-- 元素风暴：当前活跃的元素/地点名（Storm.lua:82-100 同款 POI 扫描）
local stormPoiIDs = {
    [2022] = { {7249, 7250, 7251, 7252}, {7253, 7254, 7255, 7256}, {7257, 7258, 7259, 7260} },
    [2023] = { {7221, 7222, 7223, 7224}, {7225, 7226, 7227, 7228} },
    [2024] = { {7229, 7230, 7231, 7232}, {7233, 7234, 7235, 7236}, {7237, 7238, 7239, 7240} },
    [2025] = { {7245, 7246, 7247, 7248}, {7298, 7299, 7300, 7301} },
}
local atlas = {
    '|A:elementalstorm-lesser-air:0:0|a',
    '|A:elementalstorm-lesser-earth:0:0|a',
    '|A:elementalstorm-lesser-fire:0:0|a',
    '|A:elementalstorm-lesser-water:0:0|a',
}

ns:RegisterNameResolver('elementalStorm', function(self, baseName)
    local names = {}
    for uiMapID, groups in pairs(stormPoiIDs) do
        for _, group in ipairs(groups) do
            for index, areaPoiID in ipairs(group) do
                if C_AreaPoiInfo.GetAreaPOIInfo(uiMapID, areaPoiID) then
                    local mapInfo = C_Map.GetMapInfo(uiMapID)
                    names[#names + 1] = atlas[index] .. (mapInfo and mapInfo.name or baseName)
                end
            end
        end
    end
    if #names == 0 then return baseName end
    return baseName .. ' · ' .. table.concat(names, ', ')
end)

-- 幼鳞日托所：30 项轮转对应的三组日常/竞速名（Daycare.lua:57-71）
ns:RegisterNameResolver('littleScalesDaycare', function(self, baseName)
    local rotationID = self:CurrentRotationValue(self:FindTimer('littleScalesDaycare'))
    if not rotationID then return baseName end

    local rotation1Index = math.floor(rotationID / 10)
    local rotation2Index = rotationID % 10

    local rotation1 = GetAchievementCriteriaInfo(18384, rotation1Index)
    local rotation2Daily = GetAchievementCriteriaInfo(18384, rotation2Index + 6)
    local rotation2Race = GetAchievementCriteriaInfo(18384, rotation2Index + 11)
    if not rotation1 or not rotation2Daily or not rotation2Race then return baseName end

    return format('%s · %s / %s / %s', baseName, rotation1, rotation2Daily, rotation2Race)
end)
