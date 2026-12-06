-- adeMinimapPlus / Modules/Flyout/Grow.lua — 弹出方向表（单功能，一比一复刻 Flyout.lua:421-450）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

-- A4：edge/center 两表合为一张「缘/中」对表，避免重复键表。
local DIRS = {
    left  = { edge = { "TOPRIGHT",   "TOPLEFT",    -4, 0 }, center = { "RIGHT",  "LEFT",   -4, 0 }, tt = "left" },
    right = { edge = { "TOPLEFT",    "TOPRIGHT",    4, 0 }, center = { "LEFT",   "RIGHT",   4, 0 }, tt = "right" },
    up    = { edge = { "BOTTOMLEFT", "TOPLEFT",     0, 4 }, center = { "BOTTOM", "TOP",     0, 4 }, tt = "above" },
    down  = { edge = { "TOPLEFT",    "BOTTOMLEFT",  0, -4 }, center = { "TOP",    "BOTTOM",  0, -4 }, tt = "below" },
}
F.Grow = {}
local function Dir()
    local s = ns.db and ns.db.settings
    local g = (s and s.collectorGrowDir) or "auto"
    if g ~= "auto" then return g end
    local anchor = (s and s.btnGroupAnchor) or "BL"
    if anchor == "BL" or anchor == "TR" then return "left" end
    return "down"
end
F.Grow.Dir = Dir
function F.Grow.TT() return DIRS[Dir()].tt end
function F.Grow.Edge() return DIRS[Dir()].edge end
function F.Grow.Center() return DIRS[Dir()].center end

return F
