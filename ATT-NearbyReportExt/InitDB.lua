-- ATT-NearbyReportExt / InitDB.lua — 默认存档（settings.*）
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
ns.L = ns.Locale.Pick()

local defaults = {
    settings = {
        enabled = true,          -- 启用弹出式目标信息面板
        duration = 30,           -- 显示时长
        maxStack = 4,            -- 最大堆叠数
        scale = 1.0,             -- 弹出提示面板缩放（同时作用于锚点面板）
        showNPC = true,          -- 发现生物
        showObject = true,       -- 发现宝藏
        showCompleted = true,    -- 发现已完成
        showUnknown = true,      -- 发现未知/无来源
        listEnabled = true,      -- 启用最近发现清单面板
        listMax = 50,            -- 清单最大条目数
        listAutoShow = false,    -- 发现新目标时自动打开清单
        showMinimap = true,      -- 显示小地图图标
        minimapAngle = 220,      -- 小地图按钮角度
        listGrow = "down",       -- 清单增长方向：down / up
        -- 位置默认给绝对坐标（units）；首次运行时 List.EnsureAnchors 会按当前屏幕换算成百分比
        -- 并写入 posUnit="pct"，之后一律存百分比（改分辨率/缩放后相对位置保持不变）。
        listPos = { x = 20, y = -100 },         -- 当前生效坐标（镜像 = listPosDown 或 listPosUp）
        listPosDown = { x = 20, y = -100 },     -- down 锚点：面板左上角
        listPosUp = { x = 20, y = -240 },       -- up 锚点：面板左下角
        listCollapsed = false,       -- 清单最小化（标题栏按钮控制，不暴露到设置页）
        listDynamicHeight = true,   -- 清单动态高度：依条目累积高度显示，上限为调整后的高度
        listLock = false,        -- 锁定位置：禁用拖动与尺寸手柄
        listHideInCombat = false, -- 战斗中隐藏清单
        listHideInInstance = false, -- 副本中隐藏（地下城/团队/场景战役）
        listFade = false,        -- 面板淡出：静置用 listFadeAlpha，悬停/更新为 1
        listFadeAlpha = 0.4,     -- 面板淡出透明度
        listAutoExpand = false,  -- 有新发现时自动展开
        showMapID = false,       -- 位置中显示地图 ID
        popupFontOutline = "outline", -- 目标信息文字描边：none / outline / thick
        listFontOutline = "outline",  -- 清单文字描边：none / outline / thick
        popupGrow = "up",        -- 提示增长方向：up / down
        anchor = { x = -260, y = 270 },  -- 相对 UIParent 右下区的锚点偏移
    },
}
ns.defaults = defaults

local function Merge(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            Merge(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

function ns.InitDB()
    if type(_G.ATTNEARBYREPORTEXT_DB) ~= "table" then _G.ATTNEARBYREPORTEXT_DB = {} end
    local db = _G.ATTNEARBYREPORTEXT_DB
    if type(db.settings) ~= "table" then db.settings = {} end
    Merge(db.settings, defaults.settings)
    ns.db = db
end

function ns.Setting(key)
    local cur = ns.db and ns.db.settings
    if type(key) ~= "string" or type(cur) ~= "table" then return nil end
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

function ns.WriteSetting(key, value)
    local cur = ns.db and ns.db.settings
    if type(key) ~= "string" or type(cur) ~= "table" then return end
    local parts = {}
    for seg in key:gmatch("[^%.]+") do parts[#parts + 1] = seg end
    for i = 1, #parts - 1 do
        if type(cur[parts[i]]) ~= "table" then cur[parts[i]] = {} end
        cur = cur[parts[i]]
    end
    cur[parts[#parts]] = value
end
