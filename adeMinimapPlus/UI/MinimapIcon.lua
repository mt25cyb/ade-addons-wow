-- adeMinimapPlus / UI/MinimapIcon.lua — 设置入口（小地图图标 + 斜杠命令）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local M = {}
ns.UI_MinimapIcon = M

local btn

function M.Build()
    if btn then return end
    btn = ns.MinimapButton.Create({
        name = "MinimapPlus",
        addonName = addonName,
        db = function() return ns.db and ns.db.settings or {} end,
        onClick = function()
            if ns.ToggleSettings then ns.ToggleSettings() end
        end,
    })
    M.button = btn
end

function M.Apply()
    if btn and btn.Refresh then btn.Refresh() end
end

-- 斜杠命令：/amp、/ademinimapplus
SLASH_ADEMINIMAPPLUS1 = "/amp"
SLASH_ADEMINIMAPPLUS2 = "/ademinimapplus"
SlashCmdList["ADEMINIMAPPLUS"] = function()
    if ns.ToggleSettings then ns.ToggleSettings() end
end

return M
