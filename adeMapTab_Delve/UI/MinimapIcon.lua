--[==[ adeMapTab_Delve / UI / MinimapIcon.lua — ADE v7.2
小地图图标改走内置 adeUtilKit/MinimapButton 碎片（零外部依赖）：
- 位置/显隐存 addon.db.settings.minimap.enabled / angle；
- 单一入口：点击打开战团统计窗口（RosterWindow:Toggle）；
- 图标走 TOC ## IconTexture（Metadata 碎片）。
]==]
local addonName, addon = "adeMapTab_Delve", _G.adeMapTab_Delve

local MinimapIcon = addon.MinimapIcon
local btn

local function OnClick()
    if addon.RosterWindow and addon.RosterWindow.Toggle then addon.RosterWindow:Toggle() end
end

local function MinimapDB()
    local m = (addon.db and addon.db.minimap) or {}
    return setmetatable({}, {
        __index = function(_, key)
            if key == "minimapEnabled" then
                local shown = addon.db and addon.db.showMinimapIcon
                if shown ~= nil then return shown end
                return not m.hide
            end
            if key == "minimapAngle" then return m.minimapPos end
            return nil
        end,
        __newindex = function(_, key, value)
            if key == "minimapEnabled" then
                m.hide = not value
                if addon.db then addon.db.showMinimapIcon = value end
            elseif key == "minimapAngle" then m.minimapPos = value end
        end,
    })
end

function MinimapIcon:Init()
    if btn then return end
    if not addon.MinimapButton then return end
    btn = addon.MinimapButton.Create({
        name = "adeMapTabDelveMinimapButton",
        addonName = addonName,
        db = MinimapDB,
        onClick = OnClick,
        onTooltip = function()
            if addon.L["MINIMAP_TIP_LEFT_ACTION"] then GameTooltip:AddLine(addon.L["MINIMAP_TIP_LEFT_ACTION"]) end
        end,
    })
    MinimapIcon:ApplyShown()
end

function MinimapIcon:ApplyShown()
    if not btn then return end
    local minimap = addon.db and addon.db.minimap
    if minimap then minimap.hide = addon.db.showMinimapIcon == false end
    if btn.Refresh then btn:Refresh() end
end

function MinimapIcon:RefreshDB()
    MinimapIcon:ApplyShown()
end
