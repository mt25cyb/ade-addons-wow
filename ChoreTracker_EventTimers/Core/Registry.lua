-- ChoreTracker_EventTimers 1.0.0 · 共享命名空间与注册中心
local addonName, ns = ...

local Addon = LibStub('AceAddon-3.0'):GetAddon('ChoreTracker')
local L = LibStub('AceLocale-3.0'):GetLocale('ChoreTracker_EventTimers')

ns.Addon = Addon
ns.L = L
ns.CT_L = Addon.L

ns.categories = {}
ns.nameResolvers = {}

local C_CVar_GetCVar = C_CVar.GetCVar
local GetCurrentRegion = GetCurrentRegion

-- 与 InvasionTimer/Core.lua:17-28 一致的区域归一：portal CVar 优先，回退 GetCurrentRegion
local region = 'US'
do
    local portal = C_CVar_GetCVar('portal')
    if not portal or #portal ~= 2 then
        local regionID = GetCurrentRegion()
        portal = regionID and ({ 'US', 'KR', 'EU', 'TW', 'CN' })[regionID]
    end
    if portal == 'CN' or portal == 'TW' or portal == 'KR' then
        region = 'CN'
    elseif portal == 'EU' then
        region = 'EU'
    else
        region = 'US'
    end
end
ns.region = region

function ns:RegisterCategory(category)
    self.categories[#self.categories + 1] = category
end

function ns:RegisterNameResolver(timerKey, resolver)
    self.nameResolvers[timerKey] = resolver
end

function ns:GetBaseTime(timer)
    return timer.baseTime and timer.baseTime[region]
end

-- 与 InvasionTimer/Core.lua:72-78 一致的轮转索引：当前周期落在 rotation 的第几项
function ns:CurrentRotationIndex(timer)
    local baseTime = self:GetBaseTime(timer)
    local rotation = timer.rotation
    if not baseTime or not rotation or #rotation == 0 then return nil end

    local now = GetServerTime()
    local round = (math.floor((now - baseTime) / timer.interval) + 1) % #rotation
    if round == 0 then round = #rotation end
    return round
end

function ns:CurrentRotationValue(timer)
    local index = self:CurrentRotationIndex(timer)
    return index and timer.rotation[index] or nil
end

function ns:FindTimer(key)
    for _, category in ipairs(self.categories) do
        for _, timer in ipairs(category.timers) do
            if timer.key == key then return timer, category end
        end
    end
end
