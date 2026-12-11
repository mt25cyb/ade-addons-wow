-- ChoreTracker_ProgressBar 1.0.0 · Display hook：在计时条目文本下方插入进度条
local addonName, ns = ...

local Addon = (_G.ChoreTrackerProgressBarNS and _G.ChoreTrackerProgressBarNS.Addon) or ns.Addon
local AceGUI = LibStub('AceGUI-3.0')
local LSM = LibStub('LibSharedMedia-3.0')

local STATUS_GREEN = { 0, 1, 0 }   -- 活动期（CT STATUS_COLOR[2]）
local STATUS_YELLOW = { 1, 1, 0 }  -- 等待期（CT STATUS_COLOR[1]）

local function getProfile()
    return Addon.db.profile.timers.progressBar
end

local function clamp01(value)
    if value < 0 then return 0 end
    if value > 1 then return 1 end
    return value
end

-- 进度值与配色，与 CT 文本行的状态判断同源（Display.lua:642-650）
local function computeState(timer, timerData, now, showWaiting)
    local startsAt, endsAt = timer.startsAt, timer.endsAt
    if not startsAt or not endsAt then return nil end

    local activeSpan = endsAt - startsAt
    if activeSpan <= 0 then return nil end

    if now >= startsAt and now <= endsAt then
        return clamp01((now - startsAt) / activeSpan), STATUS_GREEN
    end

    if not showWaiting or now >= startsAt then return nil end

    -- 等待期：startsAt 是下一次开始（Display.lua:647-649），上一次结束 = startsAt - interval + duration
    local interval = timerData.interval or activeSpan
    local waitSpan = interval - activeSpan
    if waitSpan <= 0 then return nil end
    local waitElapsed = now - (startsAt - interval + activeSpan)
    return clamp01(waitElapsed / waitSpan), STATUS_YELLOW
end

function ns:InstallHooks()
    local display = Addon:GetModule('Display')
    local originalAddTimers = display.AddTimers

    display.AddTimers = function(selfDisplay, changed, children, seenFrames)
        originalAddTimers(selfDisplay, changed, children, seenFrames)

        local profile = getProfile()
        if not profile.enable or #selfDisplay.enabledTimers == 0 then return end
        -- AceBucket 传入 received 表（AceBucket-3.0.lua:76-86），字段为 'timers' 时 CT 重建行
        if not (changed == nil or changed.timers ~= nil) then return end

        local timerFrame = selfDisplay:GetSectionFrame('timers')
        local rows = timerFrame.children
        local timersModule = Addon:GetModule('Timers')

        local now = time()
        local inserts = {}

        -- enabledTimers 与 rows 按 AddLine 调用顺序一一对应（Display.lua:577-652）
        for i, timerData in ipairs(selfDisplay.enabledTimers) do
            local row = rows[i]
            local timer = timerData.key and timersModule.timers[timerData.key]
            if row and timer then
                local value, color = computeState(timer, timerData, now, profile.showWaiting)
                if value then
                    inserts[#inserts + 1] = {
                        index = i,
                        value = value,
                        color = color,
                    }
                end
            end
        end

        -- 倒序插入：AddChild(bar, beforeWidget) 在 beforeWidget 之前插入（AceGUI-3.0.lua:437-453）；
        -- 倒序可避免先插入的进度条打乱未处理行的定位。
        for j = #inserts, 1, -1 do
            local item = inserts[j]
            local bar = AceGUI:Create(ns.WidgetType)
            bar:SetHeight(profile.height)
            bar:SetValue(item.value)
            -- 颜色：动态（状态色）或自定义固定色
            if profile.colorMode == 'custom' and profile.customColor then
                local c = profile.customColor
                bar:SetColor(c[1], c[2], c[3], c[4] or 1)
            else
                bar:SetColor(item.color[1], item.color[2], item.color[3], 1)
            end
            -- 材质：LSM key → 路径（Solid = WHITE8X8，LibSharedMedia-3.0.lua:197）
            local tex = profile.texture
            if LSM and tex then tex = LSM:Fetch('statusbar', tex) or tex end
            bar:SetTexture(tex)

            local nextRow = rows[item.index + 1]
            if nextRow then
                timerFrame:AddChild(bar, nextRow)
            else
                timerFrame:AddChild(bar)
            end
        end
    end
end
