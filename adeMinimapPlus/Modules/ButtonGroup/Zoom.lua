-- adeMinimapPlus / Modules/ButtonGroup/Zoom.lua — 滚动缩放（单功能）
-- 照 EUI 10.0.7：选项 Scroll to Zoom（Options.lua:1267-1273）+ Apply.lua:177-212,1189-1207。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local mod = {}
ns.Modules.Zoom = mod

local blocker

local function EnsureBlocker()
    if blocker then return end
    blocker = CreateFrame("Frame", nil, Minimap)
    blocker:SetAllPoints(Minimap)
    blocker:SetPassThroughButtons("LeftButton", "RightButton")
    blocker:SetPropagateMouseMotion(true)
    blocker:SetScript("OnMouseWheel", function(_, delta)
        local s = ns.db and ns.db.settings
        if not s or not s.scrollZoom then return end
        local zoom = Minimap:GetZoom()
        local levels = Minimap:GetZoomLevels()
        local nextZoom = math.max(0, math.min(levels - 1, zoom + delta))
        if nextZoom ~= zoom then Minimap:SetZoom(nextZoom) end
    end)
end

function mod.Init() EnsureBlocker() end

function mod.Apply(s)
    if not blocker then return end
    s = s or (ns.db and ns.db.settings)
    if s and s.scrollZoom then
        blocker:EnableMouseWheel(true)
    else
        blocker:EnableMouseWheel(false)
    end
end

return mod
