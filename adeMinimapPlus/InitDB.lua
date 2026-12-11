-- adeMinimapPlus / InitDB.lua — 默认存档（ADEDB_MINIMAPPLUS.settings.*）
-- v3 重构：只保留 EUI「微缩地图与便捷功能按钮」分组选项（O1–O12）。
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
ns.L = ns.Locale and ns.Locale.Pick() or {}
ns.Modules = ns.Modules or {}

local defaults = {
    settings = {
        -- O1 取消微缩地图按钮分组：按钮名 -> true/number（存量顺序）
        ungroupedButtons = {},
        -- O2 组内按钮大小 14–40（EUI 默认 24）
        addonBtnSize = 31,  -- b026：与 MBB 同尺寸基准（原 24），减少图标视觉大小差异
        -- O3 显示额外按钮（存「隐藏」的键，EUI 口径）
        hideExtraBtns = {},
        extraBtnOrder = { "greatVault", "friendsOnline", "groupButton" },
        -- O4 悬停额外按钮
        mouseoverExtraBtns = false,
        -- O7 好友提示框上限 0–30
        friendsMaxRows = 0,
        -- O8 自定义提示框大小 0.5–2.0
        customTooltipScale = 1.0,
        -- O9 按钮组定位（TR/BR/BL/TL → 45/315/225/135°）与增长方向（cw 顺时针 / ccw 逆时针）
        btnGroupAnchor = "BL",
        btnGroupGrowDir = "cw",
        groupAngleOffset = -28,
        -- O10 按钮组自由移动（整组沿圆周滑动，拖锚点按钮）
        groupFreeMove = false,
        -- O11 隐藏插件收纳按钮（v4 改为「隐藏」，默认启用）
        hideCompartmentButton = true,
        addonCompartmentScale = 0.9,
        addonCompartmentCorner = "TOPRIGHT",
        -- O12 滚动缩放（EUI 默认 true）
        scrollZoom = true,
        -- 飞出收纳（按钮行最末的 Group Button）：列表视图 + 弹出方向
        collectorAsList = false,
        collectorGrowDir = "auto",
        collectorCols = 6,  -- b022：收纳盒每行按钮数 4~16（EUI 原固定 4）
        collectorSpacing = 4, -- b030：收纳按钮间距（横纵同步，默认沿用原常量 4）
        collectorMasque = false, -- b025：可选 Masque 皮肤（默认关闭）
        collectorEnabled = true,
        -- v4 新增：图标间距/好友备注（btnRowDistance 已删除，整组固定贴边）
        btnRowSpacing = 0,
        friendsShowNotes = false,
        interactableBtnSize = 32,
        -- v4 新增隐藏开关（默认启用）
        hideActivityButton = true,
        hideExpansionButton = true,
        -- 设置入口（小地图图标）
        minimapEnabled = true,
        minimapAngle = 310,
    },
}
ns.defaults = defaults

local function EnsureDB()
    local db = _G.ADEDB_MINIMAPPLUS
    if type(db) ~= "table" then db = {}; _G.ADEDB_MINIMAPPLUS = db end
    if type(db.settings) ~= "table" then db.settings = {} end
    -- b015：先备份旧 flyout* 键（改名 collector*），再合并默认值，随后迁移。
    local legacy = {}
    for old, new in pairs({ flyoutAsList = "collectorAsList", flyoutGrowDir = "collectorGrowDir", flyoutEnabled = "collectorEnabled" }) do
        if db.settings[old] ~= nil then legacy[new] = db.settings[old] end
        db.settings[old] = nil
    end
    if ns.MergeDefaults then ns.MergeDefaults(db.settings, defaults.settings) end
    for new, value in pairs(legacy) do db.settings[new] = value end
    -- b008 一次性迁移：清除已删除的旧键，避免残留污染。
    db.settings.btnRowDistance = nil
    db.settings.btnRowPosition = nil
    db.settings.freeMoveBtns = nil
    db.settings.btnPositions = nil
    db.settings.extraFlyoutScale = nil
    db.settings.openMicroMenuOnMiddleClick = nil
    ns.db = db
end

function ns.InitDB()
    if ns.db then return end
    EnsureDB()
end

function ns.ResetAllSettings()
    if not ns.db then return end
    local function copy(t)
        if type(t) ~= "table" then return t end
        local out = {}
        for k, v in pairs(t) do out[k] = copy(v) end
        return out
    end
    ns.db.settings = copy(defaults.settings)
    if ns.ApplyAll then ns.ApplyAll() end
    if ns.RefreshSettings then ns.RefreshSettings() end
end
