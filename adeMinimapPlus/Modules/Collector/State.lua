-- adeMinimapPlus / Modules/Flyout/State.lua — 收纳共享状态（单功能）
-- 一比一复刻 EUI 的跨文件共享：_addonVisible / cachedAddonButtons / collectorOwnedFrames
-- 与 GetFFD 弱键表、战斗延迟队列。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = {}
ns.Collector = F

-- b053：HidingBar 核心复刻数据结构（Core.lua）
F.minimapButtons = {}
F.btnParams = {}
F.btnSettings = {}
F._addonVisible = {}
F.cachedAddonButtons = {}
F.collectorOwnedFrames = {}
F.collectorSavedRegions = {}
F.addonButtonHooks = {}
F._freeMoveHooked = {}
F.collectorGrowDir = "auto"

-- 外部弱键表：存 frame 状态，不污染暴雪帧（照 EUI NewFrameData 语义）。
F.GetFFD = function(frame)
    if not F._ffd then F._ffd = setmetatable({}, { __mode = "k" }) end
    local d = F._ffd[frame]
    if not d then d = {}; F._ffd[frame] = d end
    return d
end

-- 战斗延迟队列：同 key 覆盖，PLAYER_REGEN_ENABLED 排空（照 EUI NewCombatQueue）。
F._queue = {}
local queueFrame = CreateFrame("Frame")
queueFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
queueFrame:SetScript("OnEvent", function()
    if InCombatLockdown() then return end
    local pending = F._queue
    F._queue = {}
    for _, fn in pairs(pending) do
        local ok, err = pcall(fn)
        if not ok and _G.defaultHandler then
            _G.defaultHandler("adeMinimapPlus flyout queue: " .. tostring(err))
        end
    end
end)

function F.QueueApplyAll()
    if InCombatLockdown() then
        F._queue.ApplyAll = function() if ns.ApplyAll then ns.ApplyAll() end end
    elseif ns.ApplyAll then
        ns.ApplyAll()
    end
end

-- ADE 默认强调色 #EEE4AE（v7r2 公约 §5）；替代 EUI 绿。
F.ACCENT = { red = 238/255, green = 228/255, blue = 174/255 }

-- b030：组按钮大小（interactableBtnSize）与环按钮等比缩放基准。
-- EUI _ClassicRingButton 原生 31×31；纹理由创建处按 scale=size/31 等比缩放，
-- 保持圆环/圆盘/图标比例、槽位间距（RowModes stepPx）与贴边锚点一致。
F.RING_BASE_SIZE = 31
function F.GroupButtonSize()
    local s = ns.db and ns.db.settings
    local v = (s and s.interactableBtnSize) or F.RING_BASE_SIZE
    if type(v) ~= "number" or v <= 0 then return F.RING_BASE_SIZE end
    return v
end

-- b043：收纳按钮宿主——列表模式挂在内部 ScrollFrame 的 content 上，
-- 网格模式挂在 panel 上。守卫/回钉/显隐判断统一走这里，避免散落的 parent 比较。
F.listContent = nil
function F.GetCollectorHost()
    local s = ns.db and ns.db.settings
    if s and s.collectorAsList and F.listContent then return F.listContent end
    return F.collectorPanel
end

return F
