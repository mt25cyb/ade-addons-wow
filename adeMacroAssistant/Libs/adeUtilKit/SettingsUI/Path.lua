-- adeUtilKit / SettingsUI/Path.lua — 设置存档路径读写与应用回调。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI

function S.P() return (ns.db and ns.db.settings) or {} end
local P = S.P

function S.ReadPath(key)
    local cur = P()
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

function S.WritePath(key, value)
    local cur = ns.db.settings
    local segs = {}
    for seg in key:gmatch("[^%.]+") do segs[#segs + 1] = seg end
    for i = 1, #segs - 1 do
        if type(cur[segs[i]]) ~= "table" then cur[segs[i]] = {} end
        cur = cur[segs[i]]
    end
    cur[segs[#segs]] = value
end

function S.Apply(key)
    -- 宿主自定义应用：adeMacroAssistant 由 Options.lua 的 set 回调显式驱动各模块刷新。
    if ns.ApplyAll then ns:ApplyAll() end
end

function S.SetValue(key, value)
    S.WritePath(key, value)
    S.Apply(key)
    ns.RefreshSettings()
end
