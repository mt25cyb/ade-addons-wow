--[==[ adeMacroAssistant / UI/MinimapIcon.lua — 小地图图标（v7r2）
图标材质交 MinimapButton 碎片解析：单独指定 > TOC IconAtlas > TOC IconTexture（路径/FileID）。
左键：打开设置界面（与 /adema 同路径，即 ns.Settings.Toggle）；右键：无功能。
位置/显隐由 adeUtilKit/MinimapButton 碎片维护。 ]==]
local addonName = ...
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local M = {}
ns.UI_MinimapIcon = M

local btn

function M.Build()
    if btn then return end
    btn = ns.MinimapButton.Create({
        name = "MacroAssistant",
        addonName = addonName,   -- 碎片按 IconAtlas → IconTexture 优先级自动解析
        db = function() return ns.db and ns.db.settings or {} end,  -- getter：settings 可能被整表重置
        onClick = function()
            if ns.Settings and ns.Settings.Toggle then ns.Settings.Toggle() end
        end,
        -- 右键无功能：不传 onRightClick
    })
    M.button = btn
end

function M.Apply()
    if btn and btn.Refresh then btn.Refresh() end
end

ns.UI_MinimapIcon = M
return M
