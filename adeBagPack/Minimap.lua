-- adeBagPack / Minimap.lua — v7.2 小地图按钮（adeUtilKit MinimapButton 组合碎片）
-- 左键 = 设置页；右键 = 两项上下文菜单（整理背包 / 设置）。
local ABP = _G.adeBagPack
if not ABP then return end
local L = ABP.L

local Minimap = {}
ABP.Minimap = Minimap

local button

function Minimap:OpenMenu(owner)
    if not (ABP.ContextMenu and ABP.ContextMenu.Show) then
        ABP.Pack:Start("bag")
        return
    end
    ABP.ContextMenu.Show(owner, function(rows)
        rows:Title(L["MENU_TITLE"])
        rows:Action(L["MENU_SORT_BAGS"], function() ABP.Pack:Start("bag") end)
        rows:Action(L["MENU_SETTINGS"], function() ABP.OpenSettings() end, { disabledInCombat = true })
        rows:Close()
    end)
end

function Minimap:Init()
    if button then return end
    if not (ABP.MinimapButton and ABP.MinimapButton.Create) then
        ABP:ShowMessage(tostring(L["MINIMAP_LIB_MISSING"]), 1, 0, 0)
        return
    end
    local p = ABP:GetProfile()
    if not p or not p.minimap then return end

    -- db 代理：读实时取 settings.minimap；写（拖动改角）直接落回真实存档。
    -- v7.2 MinimapButton 内部 db.minimapAngle = a，经 __newindex 写回，无需覆盖其脚本。
    local db = setmetatable({}, {
        __index = function(_, key)
            local settings = ABP:GetProfile() or {}
            local m = settings.minimap or {}
            if key == "minimapEnabled" then return not m.hide end
            if key == "minimapAngle" then return m.minimapAngle or m.minimapPos or 220 end
        end,
        __newindex = function(_, key, value)
            local settings = ABP:GetProfile()
            if not settings or not settings.minimap then return end
            if key == "minimapAngle" then settings.minimap.minimapAngle = value end
        end,
    })

    button = ABP.MinimapButton.Create({
        name = "AdeBagPackMinimapButton",
        addonName = ABP.name,
        iconAtlas = "bag-main",
        db = db,
        onClick = function() ABP.OpenSettings() end,
        onRightClick = function(self) Minimap:OpenMenu(self) end,
        onTooltip = function()
            GameTooltip:AddLine(L["TIP_LEFT"] .. " - " .. L["TIP_LEFT_SETTINGS"], 1, 1, 1)
            GameTooltip:AddLine(L["TIP_RIGHT"] .. " - " .. L["TIP_RIGHT_FUNCS"], 1, 1, 1)
        end,
    })
end
