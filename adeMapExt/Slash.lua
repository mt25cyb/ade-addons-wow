-- adeMapExt — 斜杠命令（v7.2）：/adeMapExt、/ademe，均支持子命令。
local addonName = ...
local ns = _G[addonName]

_G.SLASH_ADEMAPEXT1 = "/adeMapExt"
_G.SLASH_ADEMAPEXT2 = "/ademe"
SlashCmdList.ADEMAPEXT = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)") or ""
    local geo = ns.GeoCmd
    if not geo then return end
    if cmd == "" or cmd == "toggle" then geo.Toggle()
    elseif cmd == "options" or cmd == "config" or cmd == "settings" then geo.Config()
    elseif cmd == "reset" then geo.Reset()
    elseif cmd == "clear" then geo.Clear()
    elseif cmd == "hex" then geo.Hex()
    elseif cmd == "dec" then geo.Dec()
    elseif cmd == "lock" then geo.Lock()
    elseif cmd == "show" then geo.Show()
    elseif cmd == "hide" then geo.Hide()
    elseif cmd == "debug" then geo.Debug()
    else ns.PrintPanelMsg(ns.L.CMD_HELP or "/ademe: options | reset | show | hide | lock") end
end
