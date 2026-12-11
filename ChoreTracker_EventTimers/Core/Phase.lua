-- ChoreTracker_EventTimers 1.0.0 · baseTime -> offset 相位换算
local _, ns = ...

local C_DateAndTime_GetSecondsUntilWeeklyReset = C_DateAndTime.GetSecondsUntilWeeklyReset

-- 与 ChoreTracker/Modules/Timers.lua:37 完全一致的重置锚点：下一次周重置时刻 + 1 秒
function ns:GetWeeklyResetAnchor()
    return time() + C_DateAndTime_GetSecondsUntilWeeklyReset() + 1
end

-- InvasionTimer/Core.lua:70 用 (now - baseTime) % interval 判定当前周期；
-- ChoreTracker/Timers.lua:41 用 lastStart = weeklyReset + offset 作为周期锚点。
-- 令 weeklyReset + offset ≡ baseTime (mod interval)，两条周期序列即可对齐。
function ns:ComputeOffset(baseTime, interval)
    local weeklyReset = self:GetWeeklyResetAnchor()
    return (baseTime - weeklyReset) % interval
end

-- 依据当前锚点刷新所有已注册 timer 的 offset（只写数据字段，不 hook CT 算法）
function ns:RefreshOffsets()
    local weeklyReset = self:GetWeeklyResetAnchor()
    for _, category in ipairs(self.categories) do
        for _, timer in ipairs(category.timers) do
            local baseTime = self:GetBaseTime(timer)
            if baseTime then
                timer.offset = (baseTime - weeklyReset) % timer.interval
            end
        end
    end
    return weeklyReset
end

-- 跨周重置后 CT 自己不会改 offset；用一个低频 ticker 重算并触发一次标准刷新。
function ns:StartPhaseTicker()
    local lastAnchor = self:GetWeeklyResetAnchor()
    C_Timer.NewTicker(60, function()
        local anchor = self:GetWeeklyResetAnchor()
        if anchor ~= lastAnchor then
            lastAnchor = anchor
            self:RefreshOffsets()
            self.Addon:GetModule('Timers'):UpdateTimers()
        end
    end)
end
