-- adeMapExt — 默认值唯一权威源（v7.2）。
-- 存档：ADEDB_MAPEXT = { settings = { panel={}, appearance={}, behavior={}, minimap={} } }
local ME = _G.adeMapExt or {}
_G.adeMapExt = ME

local V72_BG = "ff1a1a1a"
local V72_BORDER = "ff4d4d4d"
local V72_ACCENT = "ffeee4ae"

ME.DEFAULTS = {
    settings = {
        panel = {
            showPhase = true,
            useHexadecimal = false,
            showMap = true,
            showWorldMap = true,
            showInstance = true,
            showZone = true,
            showPanel = true,
            worldMapPanel = false,
            worldMapPosition = "bottom",
            worldMapOffsetTop = 2,
            worldMapOffsetBottom = -4,
        },
        appearance = {
            style = "double",
            mapNameMode = "inline",
            panelWidth = 240,
            fontSize = 14,
            alpha = 1.0,
            bgColor = V72_BG,
            bgAlpha = 0.4,
            borderColor = V72_BORDER,
            borderAlpha = 0.2,
            prefixClassColorEnabled = false,
            prefixColor = V72_ACCENT,
        },
        behavior = {
            locked = false,
            autoHideInCombat = false,
            showTooltip = true,
            growDirection = "up",
            updateInterval = 0.5,
        },
        minimap = {
            enabled = true,
            angle = 225,
        },
    },
}

function ME:InitDB()
    if type(_G.ADEDB_MAPEXT) ~= "table" then _G.ADEDB_MAPEXT = {} end
    local db = _G.ADEDB_MAPEXT
    if type(db.settings) ~= "table" then db.settings = {} end
    if ME.MergeDefaults then ME.MergeDefaults(db.settings, ME.DEFAULTS.settings) end
    db.version = ME.version
    self.db = db
    return db
end

ME.L = ME.Locale.Pick()
