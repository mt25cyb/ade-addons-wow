--[==[ ADE_TimePanel / UI/MinimapIcon.lua — 小地图图标（v7r2）
图标材质交 MinimapButton 碎片解析：单独指定 > TOC IconAtlas > TOC IconTexture（路径/FileID）。
左键：显示/隐藏时钟面板（ns.db.settings.shown，与设置页同源）；右键：复用阵营图标菜单；
tooltip：标题行为 TOC 本地化插件名（MinimapButton 碎片固定），内容复用阵营图标（含时间数据）。位置/显隐由 MinimapButton 碎片维护。 ]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local M = {}
ns.UI_MinimapIcon = M

local btn

function M.Build()
    if btn then return end
    btn = ns.MinimapButton.Create({
        name = "TimePanel",
        addonName = addonName,   -- 碎片按 IconAtlas → IconTexture 优先级自动解析
        db = function() return ns.db and ns.db.settings or {} end,  -- getter：settings 可能被整表重置
        onClick = function()
            local s = ns.db and ns.db.settings or {}
            s.shown = not s.shown
            if ns.Clock and ns.Clock.ApplyAll then ns.Clock.ApplyAll() end
            ns.RefreshSettings()
        end,
        onRightClick = function(self)
            if ns.UI_FactionIcon and ns.UI_FactionIcon.OpenContextMenu then
                ns.UI_FactionIcon.OpenContextMenu(self)
            end
        end,
        onTooltip = function(self)
            -- 标题行（插件名）已由 MinimapButton 碎片设置，这里只追加内容。
            if ns.UI_FactionIcon and ns.UI_FactionIcon.AppendTooltip then
                ns.UI_FactionIcon.AppendTooltip(self)
                return true
            end
            return false
        end,
    })
    M.button = btn
end

function M.Apply()
    if btn and btn.Refresh then btn.Refresh() end
end

ns.UI_MinimapIcon = M
return M
