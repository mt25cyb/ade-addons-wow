--[==[ adeTimerHUD / Modules/Countdown.lua — 倒计时状态机（规划 §三十一）
一比一移植 MiniTimer 倒计时：`cdRunning/cdPaused/cdTotal/cdRemain/cdLastTick`，
到期聊天 + 屏幕大字 + SoundKitID 888（失败回退 8960，MiniTimer.lua:1408-1434）。
输入由 TimerUI 的倒计时面板提供（时/分/秒 EditBox + 3/5/10 快捷按钮）。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local Countdown = {}
ns.Countdown = Countdown

local L = ns.L or {}

local cdRunning = false
local cdPaused = false
local cdTotal = 0
local cdRemain = 0
local cdLastTick = 0

local function Settings()
    return (ns.db and ns.db.settings) or {}
end

function Countdown.GetRemain()
    return cdRemain
end
function Countdown.GetTotal()
    return cdTotal
end
function Countdown.IsRunning()
    return cdRunning
end
function Countdown.IsPaused()
    return cdPaused
end

--- 开始（seconds<=0 不启动，返回 false）
function Countdown.Start(seconds)
    local t = tonumber(seconds) or 0
    if t <= 0 then return false end
    cdTotal, cdRemain = t, t
    cdRunning, cdPaused = true, false
    cdLastTick = GetTime()
    return true
end

function Countdown.Toggle()
    if cdRunning then
        cdRunning, cdPaused = false, true
    elseif cdRemain > 0 then
        cdRunning, cdPaused = true, false
        cdLastTick = GetTime()
    end
end

function Countdown.Reset(seconds)
    cdRunning, cdPaused = false, false
    cdRemain = tonumber(seconds) or 0
    cdTotal = cdRemain
end

--- 每 0.2 秒由 TimerUI 的 OnUpdate 驱动；到期返回 true 一次
local function Expire()
    cdRemain = 0
    cdRunning, cdPaused = false, false
    local s = Settings().timer or {}
    if s.countdownSound ~= false then
        local ok = pcall(PlaySound, 888)
        if not ok then pcall(PlaySound, 8960) end
    end
    ns.TimerUI.ShowWarn((L.COUNTDOWN or "Countdown") .. (L.TIME_UP or "Time's up!"))
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage((L.CD_PREFIX or "[Countdown] ") .. (L.TIME_UP or "Time's up!"))
    end
end

function Countdown.Update()
    if not cdRunning then return end
    local now = GetTime()
    cdRemain = cdRemain - (now - cdLastTick)
    cdLastTick = now
    if cdRemain <= 0 then Expire() end
end

return Countdown
