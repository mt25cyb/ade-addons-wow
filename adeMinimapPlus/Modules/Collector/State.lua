-- adeMinimapPlus / Modules/Flyout/State.lua — 收纳共享状态（单功能）
-- 一比一复刻 EUI 的跨文件共享：_addonVisible / cachedAddonButtons / collectorOwnedFrames
-- 与 GetFFD 弱键表、战斗延迟队列。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = {}
ns.Collector = F

F._addonVisible = {}
F.cachedAddonButtons = {}
F.collectorOwnedFrames = {}
F.collectorSavedParents = {}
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

return F
