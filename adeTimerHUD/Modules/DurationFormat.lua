--[==[ adeTimerHUD / Modules/DurationFormat.lua — 横条计时格式（规划 §三十一 §31.5）
输入浮点秒数（`GetTime()` 毫秒精度，实证 wiki `_1-1_Main.md:8697`），输出主段 + 毫秒段：
  · 主段恒为 `MM:SS`；showHours=true 或 小时>0 时输出 `HH:MM:SS`（用户「达到小时也显示 HH」）。
  · 毫秒段 showMs=true 时输出 `.123`（三位数），否则空串；分隔符随段走——隐藏的段不留多余 `:` / `.`。
飞行条与记录列表不走本模块，仍用 MiniTimer 原 `MM:SS`（MinTimer.lua:241-250）。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local DurationFormat = {}
ns.DurationFormat = DurationFormat

--- 返回 main, ms 两段文本（ms 段含前导 "."，供 UI 用半号字体渲染）
---@param seconds number 秒（可为负，钳到 0）
---@param showHours boolean|nil 是否显示小时段（小时>0 时强制显示）
---@param showMs boolean|nil 是否显示三位数毫秒段
---@return string main, string ms
function DurationFormat.Parts(seconds, showHours, showMs)
    local sec = tonumber(seconds) or 0
    if sec < 0 then sec = 0 end
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = math.floor(sec % 60)
    local main
    if showHours == true or h > 0 then
        main = string.format("%02d:%02d:%02d", h, m, s)
    else
        main = string.format("%02d:%02d", m, s)
    end
    local ms = ""
    if showMs == true then
        local milli = math.floor((sec - math.floor(sec)) * 1000 + 0.5)
        if milli >= 1000 then milli = 999 end
        ms = string.format(".%03d", milli)
    end
    return main, ms
end

--- 连成一段（大字体警告/不需要分段着色时用）
function DurationFormat.Text(seconds, showHours, showMs)
    local main, ms = DurationFormat.Parts(seconds, showHours, showMs)
    return main .. ms
end

return DurationFormat
