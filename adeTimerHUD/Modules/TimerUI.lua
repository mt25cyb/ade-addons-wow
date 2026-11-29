--[==[ adeTimerHUD / Modules/TimerUI.lua — 计时 UI 门面与调度器（r040 拆分后）

原 1021 行单文件按功能拆分为 UI/ 下 7 个模块（UICommon/FactionIcon/RecordsPanel/
StopwatchPanel/CountdownPanel/DungeonPanel/FlightBar）；本文件只保留：
  · ns.TimerUI 门面——原有全部公开 API 名不变，外部文件（Options/Core/Countdown/
    FlightWatch/Clock）零改动；
  · 20Hz 主调度——驱动各视图 Update，并汇总 layout 请求；
  · Init——按依赖序构建各模块，再 ApplyAll + Clock.ApplyAll（r033 顺序不变）。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local TimerUI = {}
ns.TimerUI = TimerUI

local UICommon = ns.UICommon

local elapsedAcc = 0

--- 面板显隐（设置页开关 / 菜单 / 关闭按钮统一入口）
function TimerUI.TogglePanel(key)
    local cfg = UICommon.Settings().panels or {}
    cfg[key] = cfg[key] or {}
    cfg[key].enabled = not (cfg[key].enabled ~= false)
    TimerUI.ApplyAll()
    ns.RefreshOptions()
end
TimerUI.ToggleBar = TimerUI.TogglePanel

function TimerUI.ToggleRecords()
    if ns.UI_RecordsPanel then ns.UI_RecordsPanel.Toggle() end
end

function TimerUI.ShowWarn(msg)
    if ns.UI_FlightBar then ns.UI_FlightBar.ShowWarn(msg) end
end
function TimerUI.HideFlightBar()
    if ns.UI_FlightBar then ns.UI_FlightBar.HideFlightBar() end
end
function TimerUI.FadeOutFlightBar()
    if ns.UI_FlightBar then ns.UI_FlightBar.FadeOutFlightBar() end
end

function TimerUI.ApplyIcon()
    if ns.UI_FactionIcon then ns.UI_FactionIcon.Apply() end
end

function TimerUI.ApplyAll()
    TimerUI.ApplyIcon()
    if ns.UI_StopwatchPanel then ns.UI_StopwatchPanel.ApplyFonts() end
    if ns.UI_CountdownPanel then ns.UI_CountdownPanel.ApplyFonts() end
    if ns.UI_DungeonPanel then ns.UI_DungeonPanel.ApplyFonts() end
    if ns.UI_CombatPanel then ns.UI_CombatPanel.ApplyFonts() end
    if ns.UI_FlightBar then ns.UI_FlightBar.ApplyFonts() end
    UICommon.LayoutBars()
end

local function OnTick(_, elapsed)
    elapsedAcc = elapsedAcc + elapsed
    if elapsedAcc < 0.05 then return end
    elapsedAcc = 0

    -- r042：横条宽度固定后不再因文本变化触发布局；各模块 Update 内自行重锚文本组
    if ns.UI_StopwatchPanel then ns.UI_StopwatchPanel.Update() end
    if ns.UI_CountdownPanel then ns.UI_CountdownPanel.Update() end
    if ns.UI_DungeonPanel then ns.UI_DungeonPanel.Update() end
    if ns.UI_CombatPanel then ns.UI_CombatPanel.Update() end
    if ns.UI_FlightBar then ns.UI_FlightBar.Update() end
end

local tick = CreateFrame("Frame")
tick:SetScript("OnUpdate", OnTick)

function TimerUI.Init()
    ns.UI_FactionIcon.Build()
    ns.UI_StopwatchPanel.Build()
    ns.UI_CountdownPanel.Build()
    ns.UI_DungeonPanel.Build()
    ns.UI_CombatPanel.Build()
    ns.UI_RecordsPanel.Build()
    ns.UI_FlightBar.Build()
    TimerUI.ApplyAll()
    if ns.Clock and ns.Clock.ApplyAll then ns.Clock.ApplyAll() end
end

return TimerUI
