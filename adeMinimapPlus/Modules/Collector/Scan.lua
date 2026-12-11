-- adeMinimapPlus / Modules/Flyout/Scan.lua — 按钮扫描/过滤/tooltip 重定向（一比一复刻 Buttons.lua:184-210,268-366）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

local FOLIO_REPLACEMENT_BUTTONS = { "PlumberLandingPageMinimapButton" }
-- b051：资料片按钮的 LibDBIcon 表示（Plumber 默认走 LDB → LibDBIcon10_PlumberLandingButton，
-- HideButtons.lua:31-34 实证）也不收纳——它应由「隐藏资料片按钮」开关管，留在小地图。
local EXTRA_BLACKLIST = { "LibDBIcon10_PlumberLandingButton" }
-- 暴雪原生小地图帧一律不收纳（截图反馈：系统时钟 TimeManagerClockButton 被误收）。
-- 名单取三款参考插件共识：BetterMinimapButtons:8-17 / MinimapButtonDrawer Core.lua:131-140 / KiwiMBC:81-83。
local BLIZZARD_MINIMAP_FRAMES = {
    -- 地图容器/缩放/方向
    "Minimap", "MinimapCluster", "MinimapBackdrop", "MinimapCompassTexture", "MinimapNorthTag", "HybridMinimap",
    "MinimapZoomIn", "MinimapZoomOut", "MinimapBorder", "MinimapBorderTop", "MiniMapPing",
    -- 系统按钮（时钟/日历/追踪/邮件/队列/世界地图）
    "TimeManagerClockButton", "GameTimeFrame", "MiniMapTracking", "MiniMapTrackingButton",
    "MiniMapMailFrame", "MiniMapMailIcon", "QueueStatusButton", "QueueStatusMinimapButton", "MiniMapWorldMapButton",
    "MinimapZoneTextButton", "MinimapZoneText", "MiniMapToggleButton",
    -- 难度/资料片/活动
    "MiniMapInstanceDifficulty", "GuildInstanceDifficulty", "MiniMapChallengeMode",
    "ExpansionLandingPageMinimapButton", "GarrisonLandingPageMinimapButton", "AddonCompartmentFrame",
    "MiniMapBattlefieldFrame", "MiniMapLFGFrame", "MiniMapCraftingOrderFrame", "MiniMapRecordingButton",
    "MiniMapVoiceChatFrame", "FeedbackUIButton",
}
local collectorBlacklist = {}
for _, name in ipairs(BLIZZARD_MINIMAP_FRAMES) do collectorBlacklist[name] = true end
for _, name in ipairs(FOLIO_REPLACEMENT_BUTTONS) do collectorBlacklist[name] = true end
for _, name in ipairs(EXTRA_BLACKLIST) do collectorBlacklist[name] = true end

local collectorPinPatterns = {
    "^HandyNotes", "^TomTom", "^HereBeDragons", "^Questie", "^GatherMate", "^pin", "^Pin",
}
local function IsPinFrame(name)
    if not name then return false end
    for _, pat in ipairs(collectorPinPatterns) do if name:match(pat) then return true end end
    return false
end

-- tooltip 重定向（照 Buttons.lua:290-314）
local hooked = {}
function F.HookAddonBtnTT(btn)
    if hooked[btn] then return end
    hooked[btn] = true
    btn:HookScript("OnEnter", function(self)
        local gpt = F.Grow.Edge()
        for _, tt in ipairs({ _G.GameTooltip, _G.LibDBIconTooltip }) do
            if tt and tt:IsShown() and tt:GetOwner() == self then
                tt:ClearAllPoints()
                tt:SetPoint(gpt[1], self, gpt[2], gpt[3], gpt[4])
            end
        end
    end)
end

function F.GatherMinimapButtons()
    wipe(F.cachedAddonButtons)
    if not Minimap then return end
    -- B1：补齐参考插件共用的多容器扫描（MinimapButtonDrawer Core.lua:952-965）。
    -- 部分插件把按钮挂在 MinimapBackdrop / MinimapCluster / Cluster.MinimapContainer 下，只扫 Minimap 会漏收。
    local sources = { Minimap, MinimapBackdrop, MinimapCluster,
                      MinimapCluster and MinimapCluster.MinimapContainer }
    if F.collectorPanel then sources[#sources + 1] = F.collectorPanel end
    -- b044：列表模式按钮挂在 F.listContent（panel 内 ScrollFrame 的 content），
    -- 也纳入扫描源，否则 Gather 抓不到、Apply 重建时按钮丢失。
    if F.listContent then sources[#sources + 1] = F.listContent end
    -- b025：部分插件（如 AllTheThings）被 HidingBar reparent 到自建条里，
    -- 已不在 Minimap 子树；把这些条也纳入扫描（HidingBar.lua:816-829,918 实证）。
    local hb = _G.HidingBar
    if hb and type(hb.bars) == "table" then
        for _, bar in pairs(hb.bars) do sources[#sources + 1] = bar end
    end
    local seen, seenBtn, seenKey = {}, {}, {}   -- b051：seenKey 按逻辑名去重，规避同插件多 frame
    local function logicalKey(btn)
        local label = F.GetMinimapButtonLabel and F.GetMinimapButtonLabel(btn)
        return label and label ~= "" and label:lower() or nil
    end
    for _, source in ipairs(sources) do
        if source and not seen[source] then
        seen[source] = true
        for _, child in ipairs({ source:GetChildren() }) do
            if not F.collectorOwnedFrames[child] then
                local name = child:GetName()
                if not collectorBlacklist[name] and not IsPinFrame(name) then
                    local isBtn = child:IsObjectType("Button") and name
                        and (not name:match("%d+$") or name:match("^LibDBIcon10_"))
                    local isLibDB = (not child:IsObjectType("Button")) and name and name:match("^LibDBIcon10_")
                    if isBtn or isLibDB then
                    -- b025：宽度下限 20→18（ATT 允许尺寸低至 18，AllTheThings
                    -- src/Settings/Pages/Features.lua:61 实证）；并识别 ATT 的
                    -- `-Minimap` 命名与 button.texture 字段（Minimap Button.lua:6,69,84）。
                    local isATT = (name == "AllTheThings-Minimap"
                        or name == "LibDBIcon10_AllTheThings"
                        or (child.texture ~= nil and name and name:find("AllTheThings")))
                    local w = child:GetWidth() or 0
                    -- b034：跳过 HidingBar 为同一 LDB 建的第二表示（ADDON_HidingBar_*），
                    -- 避免同插件两个按钮同时收纳/隐藏造成反复横跳（HidingBar.lua:995-997）。
                    local isHbOwn = name and name:match("^ADDON_HidingBar_")
                    local key = logicalKey(child)
                    -- b051：同一逻辑按钮多 frame（LibDBIcon + 自绘）只收一个；
                    -- 按来源顺序 Minimap 先于 MinimapCluster，优先保留 LibDBIcon 表示。
                    if not isHbOwn and not seenBtn[child] and not (key and seenKey[key])
                       and (isATT or w >= 18 or F._addonVisible[child] ~= nil) then
                            seenBtn[child] = true
                            if key then seenKey[key] = child end
                            if F._addonVisible[child] == nil then F._addonVisible[child] = child:IsShown() end
                            F.cachedAddonButtons[#F.cachedAddonButtons + 1] = child
                            F.HookAddonBtnTT(child)
                        end
                    end
                end
            end
        end
        end
    end
    local solo, count = nil, 0
    for _, btn in ipairs(F.cachedAddonButtons) do
        if F._addonVisible[btn] ~= false then count = count + 1; solo = btn end
    end
    F._soloAddonButton = (count == 1) and solo or nil
end

function F.IsUngrouped(btn)
    -- 单按钮：不建收纳（照 Flyout.lua:126-134）
    if btn == F._soloAddonButton then return true end
    local s = ns.db and ns.db.settings
    if not s then return false end
    local ug = s.ungroupedButtons
    if type(ug) ~= "table" then return false end
    local name = btn:GetName()
    if not name then return false end
    local v = ug[name]
    if type(v) == "number" or v == true then return true end
    return false
end

function F.CollectCollectorButtons()
    local collected = {}
    for _, btn in ipairs(F.cachedAddonButtons) do
        -- b050：收纳启用时收纳盒接管所有小地图按钮的显隐（HidingBar.lua:1286-1287
        -- 同款「收纳即显示」），不再按 _addonVisible=false 过滤——否则初始 hidden
        -- 的按钮（PSJ XML hidden=true）既不在小地图也不进收纳盒。
        if not F.IsUngrouped(btn) then
            collected[#collected + 1] = btn
        end
    end
    table.sort(collected, function(a, b)
        return F.GetMinimapButtonLabel(a):lower() < F.GetMinimapButtonLabel(b):lower()
    end)
    return collected
end

return F
