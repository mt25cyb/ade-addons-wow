--[==[ 角色面板内嵌（b004 行内叠加）
    位置：进度条挂在原生属性行内、文字下方；左端对齐 Label（「爆击:」的左缘），
          右端对齐 Value 右缘。不增高原生行、不移动 Label/Value、不 reparent pane。
    根因修复：原方案增高原生行 + 把 CharacterStatsPane 移入自建 ScrollFrame，
          属性变动时高度测量/锚点竞态会让下方内容全部被裁（用户实测）；b004
          整体移除自建滚动容器与增高逻辑，原生面板布局与父级完全保留。
    不改原生脚本、不改 PAPERDOLL_STATCATEGORIES；所有自建帧可完整恢复。
    secret 纪律：数值只经 Collector.ReadSecondaryValues，绝不比较/算术 secret。
    原生行模板实证：z-ref_wow-dev-git/wow-ui-source/.../Mainline/CharacterFrame.xml:102-129
          CharacterStatFrameTemplate 187x15，Label LEFT x=11、Value RIGHT x=-8。
]==]
-- ADE v6.5：ns 统一走全局私有表（Core/InitDB 同一表）
local addonName = ...
local ns = _G.adeStatPlus or {}
_G.adeStatPlus = ns

local CharPanel = {}
ns.CharPanel = CharPanel

local SECONDARY = { "crit", "haste", "mastery", "vers" }
local BAR_H = 8
local BAR_TEXT_GAP = 3
local ROW_INSET = 11

local pane, bars = nil, {}
local mounted = false
local eventFrame
local hooked = false
local PositionBarTick         -- 前向声明：EnsureBar 的 OnSizeChanged 引用

local function Cfg() return ns.db.settings.charPanel end

-- 暴雪本地化 STAT_* 全局（StatMarks/Bars.lua:141-150 同款），运行时读取。
local NATIVE_LABELS = {
    crit = "STAT_CRITICAL_STRIKE", haste = "STAT_HASTE",
    mastery = "STAT_MASTERY", vers = "STAT_VERSATILITY",
}

local function BuildLabelMap()
    local fmt = STAT_FORMAT or "%s:"
    local map = {}
    for key, globalName in pairs(NATIVE_LABELS) do
        local name = _G[globalName]
        if type(name) == "string" then
            map[string.format(fmt, name)] = key
        end
    end
    return map
end

local function ForEachStatRow(callback)
    if not pane then return end
    -- statsFramePool 为 12.x 原生运行期字段（实证 StatMarks/Bars.lua:2127-2149）
    ---@diagnostic disable-next-line: undefined-field
    local pool = pane.statsFramePool
    if pool and pool.EnumerateActive then
        for row in pool:EnumerateActive() do callback(row) end
        return
    end
    for i = 1, select("#", pane:GetChildren()) do
        local child = select(i, pane:GetChildren())
        if child.Label and child.Value then callback(child) end
    end
end

local function MatchStatRow(row, labelMap)
    if row.Label and row.Label.GetText then
        local label = row.Label:GetText()
        if type(label) == "string" and not ns.Collector.IsSecret(label) then
            return labelMap[label]
        end
    end
    return nil
end

-- b004：自建滚动容器与 reparent 已移除（属性变动时内容消失的根因）。
-- b004：不再增高原生行、不再移动 Label/Value，原生布局完全保留。
local function EnsureBar(key)
    local visual = bars[key]
    if visual then return visual end
    local bar = CreateFrame("StatusBar", nil, UIParent, "BackdropTemplate")
    bar:SetHeight(BAR_H)
    bar:SetMinMaxValues(0, 100)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetColorTexture(0, 0, 0, 0.6)
    local tick = bar:CreateTexture(nil, "OVERLAY")
    tick:SetColorTexture(1, 1, 1, 0.9)
    tick:SetWidth(1)
    local spark = bar:CreateTexture(nil, "OVERLAY", nil, 4)
    spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
    spark:SetBlendMode("ADD")
    spark:SetSize(12, 12)
    visual = { bar = bar, bg = bg, tick = tick, spark = spark }
    -- 与 Bars.lua 同款：条宽解析完成后按缓存阀值重定位刻度
    bar:SetScript("OnSizeChanged", function()
        if visual.threshold then PositionBarTick(visual, visual.threshold) end
    end)
    bars[key] = visual
    return visual
end

--- 角色面板条：按实际阀值定位刻度（D71，与 Bars.PositionTicks 同款）。
PositionBarTick = function(visual, threshold)
    local bar = visual.bar
    local w = bar:GetWidth()
    if not w or w <= 0 then return end
    local tickX = math.min(math.max(math.min(1, threshold / 100) * w, 1), math.max(1, w - 1))
    visual.tick:ClearAllPoints()
    visual.tick:SetPoint("TOP", bar, "TOPLEFT", tickX, 2)
    visual.tick:SetPoint("BOTTOM", bar, "BOTTOMLEFT", tickX, -2)
    visual.tick:Show()
end

local function ApplyBar(visual, key, row, value, threshold)
    local cfg = Cfg().bars
    local def = ns.StatDefs[key]
    -- D85：others 组配置在 profile.others[key]，其余在 profile.stats[key]
    local scfg = (def.group == "others") and ns.db.settings.others[key] or ns.db.settings.stats[key]
    local cr, cg, cb = ns.ColorRGB((scfg and scfg.color) or def.color)
    visual.bar:SetParent(row)
    visual.bar:ClearAllPoints()
    -- b006：条叠在原生行文字「下面」——层级低于行一级（不再 +2 盖住黄字）；
    -- 左端改为 Label 的 BOTTOMRIGHT（即「爆击:」冒号右侧 / 黄字右侧），
    -- 右端仍对齐 Value 右缘。行高与 Label/Value 锚点一律不动。
    local label, valueFs = row.Label, row.Value
    if label and valueFs then
        visual.bar:SetPoint("TOPLEFT", label, "BOTTOMRIGHT", 0, -BAR_TEXT_GAP)
        visual.bar:SetPoint("TOPRIGHT", valueFs, "BOTTOMRIGHT", 0, -BAR_TEXT_GAP)
    else
        -- 行结构异常时退到行体左右 inset，仍不增高行
        visual.bar:SetPoint("TOPLEFT", row, "TOPLEFT", ROW_INSET, -BAR_H)
        visual.bar:SetPoint("TOPRIGHT", row, "TOPRIGHT", -ROW_INSET, -BAR_H)
    end
    visual.bar:SetHeight(BAR_H)
    -- 层级低于行一级：文字（Label/Value）绘制在条之上，条只作背景不再盖住黄字。
    -- 实证：_temp/_EQoL/EnhanceQoLDungeonRaid/MythicPlusTimer.lua:1590 同款
    -- row.bar:SetFrameLevel(math.max(0, row:GetFrameLevel() - 1))。
    visual.bar:SetFrameLevel(math.max(0, row:GetFrameLevel() - 1))
    visual.bar:SetStatusBarTexture(ns.Bars.TexturePath(cfg.texture))
    visual.bar:SetStatusBarColor(cr, cg, cb)
    visual.bg:SetAlpha(cfg.bgAlpha)
    -- D69：条材质透明度
    local fill = visual.bar:GetStatusBarTexture()
    if fill then fill:SetAlpha(cfg.textureAlpha) end
    -- D68：火花高度跟随条高度（D73 加大）
    visual.spark:SetSize(12, BAR_H + 16)
    if value then visual.bar:SetValue(value) else visual.bar:SetValue(0) end

    if cfg.showThreshold and threshold and type(threshold) == "number" and threshold > 0 then
        -- D71：按实际阀值定位；TOPLEFT/BOTTOMLEFT 相对点避免被挤到 50%
        visual.threshold = threshold
        PositionBarTick(visual, threshold)
    else
        visual.threshold = nil
        visual.tick:Hide()
    end
    if cfg.spark and value and value > 0 then
        local frac = math.min(1, value / 100)
        visual.spark:ClearAllPoints()
        visual.spark:SetPoint("CENTER", visual.bar, "LEFT", visual.bar:GetWidth() * frac, 0)
        visual.spark:Show()
    else
        visual.spark:Hide()
    end
    visual.bar:Show()
end

local function HideBars()
    for _, visual in pairs(bars) do visual.bar:Hide() end
end

--- 每次原生重排后重新挂载（hooksecurefunc 后置钩子）。
function CharPanel.Relayout()
    if not mounted or not pane or not pane:IsShown() then return false end
    local cfg = Cfg()
    local values = ns.Collector.ReadSecondaryValues(SECONDARY)
    local thresholds = cfg.bars.showThreshold and ns.Registry.Sources.GetThresholds() or nil
    local mountedRows = 0

    if cfg.bars.enabled then
        local labelMap = BuildLabelMap()
        ForEachStatRow(function(row)
            if not row:IsShown() then return end
            local key = MatchStatRow(row, labelMap)
            if not key then return end
            local visual = EnsureBar(key)
            -- b004：只把条挂到原生行内；原生行高、Label/Value 锚点与父级一律不动。
            ApplyBar(visual, key, row, values[key], thresholds and thresholds[key])
            mountedRows = mountedRows + 1
        end)
    else
        HideBars()
        return true  -- 禁用时无需挂载，视为已处理（避免 OnShow ticker 空转）
    end
    return mountedRows > 0
end

--- 配置变更 / 数值刷新入口。
function CharPanel.Refresh()
    if not mounted then return end
    CharPanel.Relayout()
end

local function OnEvent(self, event, name)
    -- ADDON_LOADED 不按名字过滤：12.x 角色面板打包在 Blizzard_UIPanels_Game（Mainline
    -- TOC 含 CharacterFrame.xml/PaperDollFrame.xml，z-ref 实证），原「Blizzard_CharacterFrame」
    -- addon 名已不存在，过滤恒 return 使事件挂载点失效。pane 已挂载时这里是幂等 Relayout。
    if event == "ADDON_LOADED" and mounted then return end
    if not pane then pane = _G.CharacterStatsPane end
    if pane and not mounted then
        mounted = true
        if not hooked and type(PaperDollFrame_UpdateStats) == "function" then
            hooksecurefunc("PaperDollFrame_UpdateStats", function()
                -- b004：不再改 pane 尺寸；行晚建时下一帧补挂一次即可。
                if not CharPanel.Relayout() and pane and pane:IsShown() then
                    C_Timer.After(0.05, function()
                        if pane and pane:IsShown() then CharPanel.Relayout() end
                    end)
                end
            end)
            hooked = true
        end
        if pane.HookScript then
            pane:HookScript("OnShow", function()
                CharPanel.Relayout()
                -- 原生 stats 行在 OnShow 之后才重建，短 ticker 补挂（不再涉及滚动测量）。
                local tries = 0
                C_Timer.NewTicker(0.05, function(self)
                    tries = tries + 1
                    if CharPanel.Relayout() or tries >= 8
                        or not (pane and pane:IsShown()) then self:Cancel() end
                end)
            end)
            pane:HookScript("OnHide", function()
                HideBars()
            end)
        end
        -- 首帧竞态：Blizzard 可能尚未完成第一次行构建
        C_Timer.After(0, function() CharPanel.Relayout() end)
    elseif mounted then
        CharPanel.Relayout()
    end
end

function CharPanel.Init()
    eventFrame = CreateFrame("Frame")
    eventFrame:SetScript("OnEvent", OnEvent)
    eventFrame:RegisterEvent("ADDON_LOADED")
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    ns.Collector.RegisterRefresh(CharPanel.Refresh)
    pane = _G.CharacterStatsPane
    OnEvent(eventFrame, "PLAYER_ENTERING_WORLD")
end
