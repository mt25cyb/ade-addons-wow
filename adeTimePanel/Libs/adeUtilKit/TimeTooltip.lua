-- adeUtilKit / TimeTooltip.lua — 时间数据 tooltip（自 EnhanceQoL v6 移植）
-- 底本：_temp/_EQoL/EnhanceQoL/Core/Streams/Stream_Time.lua:57-90,259-308
-- 只移植「服务器时间 / 本地时间」两行；按用户要求排除保存副本（280-287）与每日/每周重置（289-295）。
-- 用暴雪原生 GameTooltip，不依赖 EnhanceQoL 的 DataHub/DataPanel/Locale。
local ns = _G.ADE_TimePanel or {}
ns.TimeTooltip = ns.TimeTooltip or {}
local TT = ns.TimeTooltip

local date = date

--- 12/24 小时制 + 可选秒（底本 Stream_Time.lua:57-77）。
local function FormatTime(h, m, s, use24, showSeconds)
    if h == nil or m == nil then return "" end
    local suffix = ""
    if not use24 then
        local isPM = h >= 12
        suffix = isPM and (TIMEMANAGER_PM or "PM") or (TIMEMANAGER_AM or "AM")
        h = h % 12
        if h == 0 then h = 12 end
    end
    if showSeconds then
        s = s or 0
        if use24 then return ("%02d:%02d:%02d"):format(h, m, s) end
        return ("%d:%02d:%02d %s"):format(h, m, s, suffix)
    end
    if use24 then return ("%02d:%02d"):format(h, m) end
    return ("%d:%02d %s"):format(h, m, suffix)
end

local function LocalParts()
    local t = date("*t")
    if not t then return nil end
    return t.hour, t.min, t.sec
end

--- 服务器时间：GetGameTime 只有时/分，秒沿用本地秒（底本 :85-90）。
local function ServerParts(fallbackSec)
    if not GetGameTime then return nil end
    local h, m = GetGameTime()
    if h == nil or m == nil then return nil end
    return h, m, fallbackSec
end

--- 在时间面板（或任意 owner）的 GameTooltip 中追加时间数据行。
--- 不 ClearLines / 不 Show，由调用方决定与既有提示行共存。
--- settings = { timeSource = "SERVER"|"LOCAL", use24 = bool, showSeconds = bool }
function TT.Append(owner, settings)
    if not GameTooltip then return end
    settings = settings or {}
    local L = ns.L or {}
    local lh, lm, ls = LocalParts()
    local sh, sm, ss = ServerParts(ls)
    local use24 = settings.use24 == true
    local showSeconds = settings.showSeconds == true

    -- 同时显示本地时间与服务器时间（不随面板 timeSource 切换，按用户 2026-12-03 要求）。
    local function Add(label, h, m, s)
        if h == nil or m == nil then return end
        GameTooltip:AddDoubleLine(label, FormatTime(h, m, s, use24, showSeconds),
            1, 1, 1, 0.84, 0.75, 0.65)
    end
    Add(L.TIP_SERVER_TIME or "Server time", sh, sm, ss)
    Add(L.TIP_LOCAL_TIME or "Local time", lh, lm, ls)
end

return TT
