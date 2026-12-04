-- adeMinimapPlus / Modules/Flyout/Grow.lua — 弹出方向表（单功能，一比一复刻 Flyout.lua:421-450）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

F.Grow = {
    edge = {
        left  = { "TOPRIGHT",   "TOPLEFT",    -4, 0 },
        right = { "TOPLEFT",    "TOPRIGHT",    4, 0 },
        up    = { "BOTTOMLEFT", "TOPLEFT",     0, 4 },
        down  = { "TOPLEFT",    "BOTTOMLEFT",  0, -4 },
    },
    center = {
        left  = { "RIGHT",  "LEFT",   -4, 0 },
        right = { "LEFT",   "RIGHT",   4, 0 },
        up    = { "BOTTOM", "TOP",     0, 4 },
        down  = { "TOP",    "BOTTOM",  0, -4 },
    },
    tt = { left = "left", right = "right", up = "above", down = "below" },
}

function F.Grow.Dir()
    local s = ns.db and ns.db.settings
    local g = (s and s.collectorGrowDir) or "auto"
    if g ~= "auto" then return g end
    -- EUI auto：竖直行（左下/右上定位）→ left，水平行（右下/左上定位）→ down。
    local anchor = (s and s.btnGroupAnchor) or "BL"
    if anchor == "BL" or anchor == "TR" then return "left" end
    return "down"
end

function F.Grow.TT() return F.Grow.tt[F.Grow.Dir()] or "left" end
function F.Grow.Edge() return F.Grow.edge[F.Grow.Dir()] or F.Grow.edge.left end
function F.Grow.Center() return F.Grow.center[F.Grow.Dir()] or F.Grow.center.left end

return F
