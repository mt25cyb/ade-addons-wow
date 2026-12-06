--[==[ ADE_TrackList / UI/Panel.lua — 原版插件风格主面板
复刻 原版插件 Ui.lua:6-168,170-255,445-613 的面板结构：
  340 宽 BackdropTemplate + UI-Tooltip-Background、Autohide/Close 两个角落按钮、
  CreateFramePool 行池、RenderTree 全量重绘、淡入淡出与拖动落点。
差异：模块行可折叠（清单框架入口）；事件条目带倒计时条（用户拍板）。
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local L = ns.L
local FP = ns.FramePosition

local P = {}
ns.Panel = P

local f
local ROW_H = 20
local ROW_ICON_SIZE = 14
local TIME_TEXT_WIDTH = 64
local CLOCK_GAP = 4
local BTN_VISUAL_SIZE = 16
local CLOSE_ATLAS_NATIVE_SIZE = 25
local MENU_ATLAS_NATIVE_SIZE = 40
local HEADER_ICON_SCALE = BTN_VISUAL_SIZE / CLOSE_ATLAS_NATIVE_SIZE
local MENU_VISUAL_SIZE = math.floor(MENU_ATLAS_NATIVE_SIZE * HEADER_ICON_SCALE + 0.5)
local CLOSE_BTN_SIZE = 20
local MENU_BTN_SIZE = MENU_VISUAL_SIZE + 4
local EXPANDER_ATLAS_COLLAPSED = "common-button-list-plus"
local EXPANDER_ATLAS_EXPANDED = "common-button-list-minus"
-- 二级专业分组专用展开材质：原生 48×67、箭头向左（依据 UIKit/Widget/ListRow.lua:118-120
-- 的 b041 实证：SetRotation -90°=向上、+90°=向下）。本处：收缩→向右(180°)、展开→向下(90°)，
-- 与一级 +/- 明确区分。
local PROF_EXPANDER_ATLAS = "CovenantSanctum-Renown-DoubleArrow-Depressed"
local PROF_EXPANDER_W, PROF_EXPANDER_H = 14, (14 * (67 / 48))  -- 旋转后 67:48 比例，适配 ROW_H=20
local EXPANDER_ICON_GAP = 4
local EXPANDER_TEXT_GAP = 2
local PAD_Y = 1
local PADDING = 1
local DEFAULT_PANEL_WIDTH = 340
local MIN_PANEL_WIDTH = 260
local MAX_PANEL_WIDTH = 520
-- 背景透明度由 settings.panel.bgAlpha / rowAlpha 提供，默认值见 InitDB.lua:11-20。
local ProfKnowledge_BG_INSETS = { left = -3, right = -3, top = -1, bottom = -2 }
local TEX = "Interface\\AddOns\\" .. addonName .. "\\assets\\textures\\"
local initialized = false
local detailOverride = nil
local combatHidden = false
local contextHidden = false
local ApplyPosition
local SyncHoverVisibility
local ShowButtons, HideButtons

local function ApplyContextAlpha()
    if not f then return end
    f:SetAlpha((combatHidden or contextHidden) and 0 or 1)
end

function P.SetCombatHidden(value)
    combatHidden = value and true or false
    SyncHoverVisibility()
end

function P.SetContextHidden(value)
    contextHidden = value and true or false
    SyncHoverVisibility()
end

local combatFrame

local function SyncCombatHidden()
    local hidden = InCombatLockdown and InCombatLockdown() and ns.Setting("panel.hideInCombat") == true
    P.SetCombatHidden(hidden)
end

local function InitCombatWatcher()
    if combatFrame then return end
    combatFrame = CreateFrame("Frame")
    combatFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    combatFrame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            P.SetCombatHidden(ns.Setting("panel.hideInCombat") == true)
        else
            P.SetCombatHidden(false)
        end
    end)
    SyncCombatHidden()
end

function P.UpdateDetail(text)
    detailOverride = text
end

local function PanelWidth()
    local width = tonumber(ns.Setting("panel.width")) or DEFAULT_PANEL_WIDTH
    return math.max(MIN_PANEL_WIDTH, math.min(MAX_PANEL_WIDTH, width))
end

local function PanelAlpha()
    return ns.Setting("panel.bgAlpha")
end

local function RowAlpha()
    return ns.Setting("panel.rowAlpha")
end

local END_ONLY_WINDOW = 1800

local function BarWindow(data, now)
    if not data.endTime then return nil end
    if data.startTime then
        if data.endTime > data.startTime then return data.endTime - data.startTime end
        return nil
    end
    if now >= data.endTime - END_ONLY_WINDOW then return END_ONLY_WINDOW end
    return nil
end

--- 事件行共用渲染：即将到来为白色到开始倒计时，进行中为绿色到结束倒计时；
--- 仅在 DFCN 的 300 秒临近窗口内做 1 / 0.25 正弦闪烁。
local function RefreshEventRow(b, now)
    local data = b.data
    if not data or not ns.EventTracker then return "none", nil end
    local state, secondsLeft, flash = ns.EventTracker.GetState(data, now)
    if state == "completed" then
        b.middleText:SetText("")
        b.middleText:SetTextColor(0, 1, 0)
        b.leftText:SetTextColor(0.6, 0.6, 0.6)
        b.rightText:SetTextColor(0, 1, 0)
        b.rightText:SetText(L.STATE_COMPLETED)
        b.clock:Hide()
    elseif state == "upcoming" then
        b.middleText:SetText("")
        b.middleText:SetTextColor(1, 1, 1)
        b.leftText:SetTextColor(1, 1, 1)
        b.rightText:SetTextColor(1, 1, 1)
        b.rightText:SetText(ns.EventTracker.FormatCountdown(secondsLeft))
        b.clock:SetAtlas(ns.EventTracker.GetClockAtlas(secondsLeft), false)
        b.clock:Show()
    elseif state == "ongoing" then
        b.middleText:SetText(secondsLeft and (" <" .. L.STATE_ONGOING .. ">") or "")
        b.middleText:SetTextColor(0, 1, 0)
        b.leftText:SetTextColor(0, 1, 0)
        b.rightText:SetTextColor(0, 1, 0)
        b.rightText:SetText(secondsLeft and ns.EventTracker.FormatCountdown(secondsLeft) or L.STATE_ONGOING)
        b.clock:SetAtlas("MonsterFriend", false)
        b.clock:Show()
    elseif state == "expired" then
        b.middleText:SetText("")
        b.middleText:SetTextColor(1, 1, 1)
        b.leftText:SetTextColor(0, 1, 0)
        b.rightText:SetTextColor(0, 1, 0)
        b.rightText:SetText("00:00:00")
        b.clock:SetAtlas("MonsterFriend", false)
        b.clock:Show()
    else
        b.middleText:SetText("")
        b.clock:Hide()
    end
    b:SetAlpha(flash and ns.EventTracker.FlashAlpha() or 1)

    if (state == "upcoming" or state == "ongoing") and secondsLeft
        and ns.Setting("modules.event.showBar") ~= false then
        local window = BarWindow(data, now)
        if window and window > 0 then
            local value = 100 * (1 - math.max(0, math.min(1, secondsLeft / window)))
            b.bar:SetMinMaxValues(0, 100)
            b.bar:SetValue(value)
            local r, g, bl = 1, 1, 1
            if state == "ongoing" then r, g, bl = 0, 1, 0
            elseif secondsLeft < 600 then r, g, bl = 1, 0.3, 0.3
            elseif secondsLeft < 1200 then r, g, bl = 1, 0.75, 0.2
            elseif secondsLeft <= 1800 then r, g, bl = 0.7, 1, 0.4 end
            b.bar:SetStatusBarColor(r, g, bl, 0.9)
            b.bar:Show()
        end
    end
    return state, secondsLeft
end

local function GetP()
    return ns.db and ns.db.settings.panel or {}
end

--- 重载后的初始可见性：未悬停时隐藏按钮，autohide 开启时同时淡出面板；
--- 鼠标已经在面板上时保持显示，等真正 OnLeave 再走淡出逻辑。
SyncHoverVisibility = function()
    if not f then return end
    ApplyContextAlpha()
    if combatHidden or contextHidden then return end
    if f:IsMouseOver() then
        ShowButtons()
    else
        HideButtons()
        if GetP().autohide then f:SetAlpha(0) end
    end
end

--- 行池：照 原版插件 Ui.lua:170-255（在 Build 中创建，以 f.tree 为父级）
local framePool

local function ApplyRowFont(fontString)
    if not fontString or not ns.Media then return end
    ns.Media.ApplyFont(fontString,
        ns.Setting("panel.font.face"),
        ns.Setting("panel.font.size"),
        ns.Setting("panel.font.style"))
end

local function ApplyPanelFonts()
    if f then ApplyRowFont(f.detailText) end
    if framePool then
        for row in framePool:EnumerateActive() do
            ApplyRowFont(row.leftText)
            ApplyRowFont(row.middleText)
            ApplyRowFont(row.rightText)
        end
    end
end

local function BuildFramePool()
framePool = CreateFramePool("Button", f.tree, nil, function(pool, b)
    b.data = nil
    b.module = nil
    b:SetAlpha(1)
    b:Hide()
    b:ClearAllPoints()
    b.leftText:SetText()
    b.middleText:SetText()
    b.rightText:SetText()
    b.rightText:SetWidth(TIME_TEXT_WIDTH)
    b.middleText:SetTextColor(1, 1, 1)
    b.clock:SetTexture()
    b.clock:Hide()
    b.icon:SetTexture()
    b.icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE)
    b.expander:Hide()
    b.glow:Hide()
    b.highlight:SetAlpha(0.7)
    b.bar:Hide()
    b.bar:SetValue(0)
    b:SetScript("OnClick", nil)
end, false, function(b)
    b:SetHeight(ROW_H)
    b:SetWidth(PanelWidth())
    if not InCombatLockdown() then
        b:SetPropagateMouseClicks(true)
        b:SetPropagateMouseMotion(true)
    end

    b.background = b:CreateTexture(nil, "BACKGROUND")
    b.background:SetAllPoints()
    b.background:SetTexture("Interface/BUTTONS/WHITE8X8")
    b.background:SetVertexColor(0, 0, 0, RowAlpha())

    b.icon = b:CreateTexture(nil, "OVERLAY")
    b.icon:SetPoint("LEFT")
    b.icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE)
    b.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.icon:SetAlpha(1)

    b.expander = b:CreateTexture(nil, "OVERLAY")
    b.expander:SetPoint("LEFT", b.icon, "RIGHT", 4, 0)
    b.expander:SetSize(12, 12)
    b.expander:Hide()

    b.leftText = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.leftText:SetHeight(ROW_H)
    b.leftText:SetPoint("LEFT", b.icon, "RIGHT", 4, 0)
    b.leftText:SetJustifyH("LEFT")
    b.leftText:SetJustifyV("MIDDLE")
    b.leftText:SetFontHeight(13)

    b.middleText = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.middleText:SetPoint("LEFT", b.leftText, "RIGHT")
    b.middleText:SetHeight(ROW_H)
    b.middleText:SetJustifyH("CENTER")
    b.middleText:SetJustifyV("MIDDLE")
    b.middleText:SetFontHeight(13)
    b.middleText:SetTextColor(1, 1, 1)

    b.clock = b:CreateTexture(nil, "OVERLAY")
    b.clock:SetSize(16, 16)

    b.rightText = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.rightText:SetHeight(ROW_H)
    b.rightText:SetWidth(TIME_TEXT_WIDTH)
    b.rightText:SetPoint("RIGHT", b, "RIGHT", -2, 0)
    b.rightText:SetJustifyH("RIGHT")
    b.rightText:SetJustifyV("MIDDLE")
    b.rightText:SetFontHeight(13)
    b.clock:SetPoint("RIGHT", b.rightText, "LEFT", -CLOCK_GAP, 0)

    b.highlight = b:CreateTexture(nil, "HIGHLIGHT")
    b.highlight:SetAtlas("Professions_Recipe_Hover", false)
    b.highlight:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 4, 0)
    b.highlight:SetPoint("BOTTOMRIGHT")
    b.highlight:SetAlpha(0.7)

    b.glow = b:CreateTexture(nil, "OVERLAY")
    b.glow:SetAtlas("Professions_Recipe_Active", false)
    b.glow:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 4, 0)
    b.glow:SetPoint("BOTTOMRIGHT")
    b.glow:SetAlpha(0.7)
    b.glow:Hide()

    b.bar = CreateFrame("StatusBar", nil, b)
    b.bar:SetMinMaxValues(0, 100)
    b.bar:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", ROW_ICON_SIZE + 2, 0)
    b.bar:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 0)
    b.bar:SetHeight(3)
    b.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    b.barBg = b.bar:CreateTexture(nil, "BACKGROUND")
    b.barBg:SetAllPoints(b.bar)
    b.barBg:SetColorTexture(0, 0, 0, 0.6)
    b.bar:Hide()
    ApplyRowFont(b.leftText)
    ApplyRowFont(b.middleText)
    ApplyRowFont(b.rightText)
end)
end

local function AddModuleRow(mod)
    local b = framePool:Acquire()
    b:SetWidth(PanelWidth())
    b.module = mod
    b:SetAlpha(1)
    b.icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE)
    b.clock:Hide()
    b.leftText:SetTextColor(1, 1, 1)
    b.middleText:SetTextColor(1, 1, 1)
    b.middleText:SetJustifyH("CENTER")
    b.rightText:SetTextColor(1, 1, 1)
    local isProfession = mod.profession and mod.profession:IsLearned() and true or false

    if isProfession then
        local profession = mod.profession
        local Utils = ns.ProfKnowledge and ns.ProfKnowledge.Utils
        local remaining = profession.CalculateRemainingKps and profession:CalculateRemainingKps()
            or { weekly = 0, catchUp = 0, unique = 0 }
        b.leftText:SetText(Utils.WeeklyTextColor(L["W:"] .. tostring(remaining.weekly))
            .. " " .. Utils.CatchUpTextColor(tostring(remaining.catchUp)))

        local middleText = profession.name or profession.expansionName or mod.title or mod.key
        local skillLevel = profession.GetSkillLevel and profession:GetSkillLevel()
        if skillLevel then
            middleText = middleText .. " " .. tostring(skillLevel.skillLevel) .. "/"
                .. tostring(skillLevel.maxSkillLevel) .. " "
                .. NORMAL_FONT_COLOR:WrapTextInColorCode("+" .. tostring(skillLevel.bonusSkill))
        end
        b.middleText:SetText(middleText)

        local missing, unspent, isTreeFilled = 0, 0, false
        if profession.CalculateTreeKps then
            missing, unspent, isTreeFilled = profession:CalculateTreeKps()
        end
        local rightText
        if isTreeFilled then
            rightText = Utils.FILLED_TREE_ICON
        elseif unspent > 0 then
            rightText = Utils.UnspentKpsTextColor(tostring(unspent))
        else
            rightText = Utils.MissingTextColor(tostring(missing))
        end
        local uniqueText = Utils.UniqueTextColor(L["U:"] .. tostring(remaining.unique))
        b.rightText:SetText(uniqueText .. " " .. rightText)
        b.rightText:SetWidth(b.rightText:GetStringWidth() + 4)
        b.icon:SetTexture(profession.icon)
    else
        b.rightText:SetWidth(TIME_TEXT_WIDTH)
        if mod.iconAtlas then
            b.icon:SetAtlas(mod.iconAtlas, false)
        else
            b.icon:SetTexture(mod.icon or ("Interface\\Icons\\INV_Misc_QuestionMark"))
        end
        local title = mod.title or mod.key
        if mod.key == "event" then
            title = string.format(L.MODULE_EVENT_COUNT_FORMAT, mod.currentEntryCount)
        end
        b.middleText:SetText(title)
        local groupColor = ns.Setting("panel.groupColor")
        b.middleText:SetTextColor(groupColor.red, groupColor.green, groupColor.blue, 1)
        b.leftText:SetText("")
    end
    -- 分组行布局：<展开/收缩图标><分组图标><其他内容>（条目行 icon 仍靠左，由 AddEntryRow 恢复）。
    b.expander:ClearAllPoints()
    b.expander:SetPoint("LEFT", 0, 0)
    if isProfession then
        -- 二级：专用双箭头。收缩=向右(原生向左旋转 180°)，展开=向下(旋转 90°)。
        b.expander:SetAtlas(PROF_EXPANDER_ATLAS, false)
        b.expander:SetSize(PROF_EXPANDER_W, PROF_EXPANDER_H)
        b.expander:SetRotation(mod.expanded and math.rad(90) or math.rad(180))
    else
        -- 一级：沿用 +/- 材质，清除可能的旋转残留。
        b.expander:SetSize(12, 12)
        b.expander:SetRotation(0)
        b.expander:SetAtlas(mod.expanded and EXPANDER_ATLAS_EXPANDED or EXPANDER_ATLAS_COLLAPSED, true)
    end
    b.expander:Show()
    b.icon:ClearAllPoints()
    b.icon:SetPoint("LEFT", b.expander, "RIGHT", EXPANDER_ICON_GAP, 0)
    b.middleText:ClearAllPoints()
    if isProfession then
        b.leftText:ClearAllPoints()
        b.leftText:SetPoint("LEFT", b.icon, "RIGHT", EXPANDER_TEXT_GAP, 0)
        b.middleText:SetPoint("LEFT", b.leftText, "RIGHT", 0, 0)
        b.middleText:SetPoint("RIGHT", b.rightText, "LEFT", -EXPANDER_TEXT_GAP, 0)
        b.middleText:SetJustifyH("CENTER")
    else
        b.middleText:SetPoint("LEFT", b.icon, "RIGHT", EXPANDER_TEXT_GAP, 0)
    end
    b:SetScript("OnClick", function(self)
        if self:IsDragging() then return end
        mod.expanded = not mod.expanded
        if mod.onExpandChanged then mod.onExpandChanged(mod.expanded) end
        P.Render()
    end)
    b:Show()
    return b
end

local function AddEntryRow(data)
    local b = framePool:Acquire()
    b:SetWidth(PanelWidth())
    b.data = data
    b:SetAlpha(1)
    -- 行池复用：恢复条目行的 icon 靠左（分组行会把它锚到 expander 右侧）。
    b.icon:ClearAllPoints()
    b.icon:SetPoint("LEFT", 0, 0)
    b.icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE)
    b.leftText:SetTextColor(1, 1, 1)
    b.middleText:SetText("")
    b.middleText:SetJustifyH("CENTER")
    b.bar:Hide()
    b.expander:Hide()
    b.leftText:ClearAllPoints()
    b.leftText:SetPoint("LEFT", b.icon, "RIGHT", 4, 0)
    b.middleText:ClearAllPoints()
    b.middleText:SetPoint("LEFT", b.leftText, "RIGHT")

    local knowledgeRow = data.kind == "item" or data.kind == "trainer" or data.kind == "currency"
    if knowledgeRow then
        b.leftText:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
        b.middleText:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
        b.rightText:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
        b.icon:SetTexture(data.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        b.leftText:SetText(data.leftMarkup or data.shortName or data.name or "")
        b.middleText:SetText(data.middleText or "")
        b.middleText:SetJustifyH(data.kind == "item" and "LEFT" or "CENTER")
        b.rightText:SetText(data.rightMarkup or "")
        b.rightText:SetWidth(b.rightText:GetStringWidth() + 4)
        b.clock:Hide()
        b.highlight:SetAlpha(data.kind == "currency" and 0 or 0.7)
        if data.tracked then b.glow:Show() else b.glow:Hide() end
    else
        b.middleText:SetTextColor(1, 1, 1)
        b.rightText:SetTextColor(1, 1, 1)
        b.highlight:SetAlpha(0.7)
        if data.atlas then
            b.icon:SetAtlas(data.atlas, false)
        elseif data.icon then
            b.icon:SetTexture(data.icon)
        else
            b.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        end
        b.leftText:SetText(data.shortName or data.name or "")
        if data.startTime or data.endTime or data.isOngoing then
            RefreshEventRow(b, time())
        else
            b.clock:Hide()
            b.rightText:SetText("")
        end
    end

    -- 点击反馈按模块契约配置；货币行与 ProfKnowledge 原版一致没有点击行为。
    if data.kind ~= "currency" then
        b:SetScript("OnClick", function(self)
            if self:IsDragging() or not self.data then return end
            local mod = ns.registeredModules and ns.registeredModules[self.data.moduleKey]
            if mod and mod.onClick then
                mod.onClick(self.data)
            end
        end)
    end

    if data.kind ~= "currency" then
        b:SetScript("OnEnter", function(self)
            local d = self.data
            if not d then return end
            GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(d.name or d.shortName or "", 1, 1, 1)
            local timeLine
            if d.moduleKey == "event" and ns.EventTracker then
                local state, secondsLeft = ns.EventTracker.GetState(d, time())
                if state == "upcoming" and d.startTime then
                    timeLine = date("%H:%M", d.startTime)
                elseif state == "completed" then
                    timeLine = L.STATE_COMPLETED
                elseif state == "ongoing" then
                    timeLine = L.STATE_ONGOING
                    if secondsLeft then
                        timeLine = timeLine .. " " .. ns.EventTracker.FormatCountdown(secondsLeft)
                    end
                end
                if d.zoneName and d.zoneName ~= "" then
                    timeLine = (timeLine or "") .. " - " .. d.zoneName
                end
            elseif d.description then
                timeLine = d.description
            end
            if timeLine and timeLine ~= "" then GameTooltip:AddLine(timeLine, 1, 0.82, 0) end
            if d.moduleKey == "event" then
                GameTooltip:AddLine(L.HINT_LEFT_CLICK, 1, 0.82, 0)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    b:Show()
    return b
end

function P.Render()
    if not f then return end
    framePool:ReleaseAll()
    local contentHeight = PADDING
    local count = 0
    local eventExpanded = false
    local eventEntryCount = 0

    for _, key in ipairs(ns.moduleOrder or {}) do
        local mod = ns.registeredModules[key]
        if not mod then
            -- 模块已注销，跳过
        elseif not ns.ModuleEnabled(mod.key) then
            if mod.OnDisable then mod.OnDisable() end
        else
            if mod.OnEnable then mod.OnEnable() end
            local entries
            if mod.key == "event" then
                eventExpanded = mod.expanded == true
                entries = mod.GetEntries and mod.GetEntries() or {}
                mod.currentEntryCount = #entries
            end
            if not mod.hideHeader then
                local mb = AddModuleRow(mod)
                mb:SetPoint("TOPLEFT", f.tree, "TOPLEFT", 0, -(contentHeight + PAD_Y))
                contentHeight = contentHeight + PAD_Y + mb:GetHeight()
            end
            if mod.expanded then
                entries = entries or (mod.GetEntries and mod.GetEntries() or {})
                for _, data in ipairs(entries) do
                    local b
                    if data.isGroupRow and data.groupModule then
                        b = AddModuleRow(data.groupModule)
                    else
                        b = AddEntryRow(data)
                    end
                    b:SetPoint("TOPLEFT", f.tree, "TOPLEFT", 0, -(contentHeight + PAD_Y))
                    contentHeight = contentHeight + PAD_Y + b:GetHeight()
                    count = count + 1
                    if mod.key == "event" then eventEntryCount = eventEntryCount + 1 end
                end
            end
        end
    end

    f.tree:SetHeight(contentHeight)
    if ns.ModuleEnabled("event") and eventExpanded and eventEntryCount == 0 then
        f.detailText:SetText(L.NOTE_EMPTY)
        f.detailText:Show()
    elseif detailOverride then
        f.detailText:SetText(detailOverride)
        f.detailText:Show()
    else
        f.detailText:SetText()
        f.detailText:Hide()
    end
    f:SetHeight(contentHeight + (f.detailText:GetHeight() <= 1 and 1 or f.detailText:GetHeight() + 4))
    ApplyPosition()
    f.lastCount = count
end

function P.Show()
    if not f then return end
    GetP().shown = true
    f:SetAlpha(1)
    P.Render()
    f:Show()
    SyncHoverVisibility()
end

function P.Hide()
    if not f then return end
    GetP().shown = false
    f:Hide()
end

function P.Toggle()
    if f and f:IsShown() then
        P.Hide()
    else
        P.Show()
    end
end

-- 无有效当前坐标时给默认落点，并按统一坐标（UIParent 中心 X / 顶边 Y）写入存档。
ApplyPosition = function()
    if not f then return end
    local p = GetP()
    local pos = p.position
    if type(pos) ~= "table" or tonumber(pos.x) == nil or tonumber(pos.y) == nil then
        pos = type(pos) == "table" and pos or {}
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", 100, -100)
        FP.Save(f, pos)
        p.position = pos
    end
    FP.Apply(f, pos)
end

function P.Apply()
    if not f or not ns.db then return end
    SyncCombatHidden()
    local p = GetP()
    f:SetWidth(PanelWidth())
    f.detailText:SetWidth(PanelWidth())
    f:SetScale(p.scale or 1)
    ApplyPanelFonts()
    f:SetBackdropColor(0, 0, 0, PanelAlpha())
    if framePool then
        for row in framePool:EnumerateActive() do
            row.background:SetVertexColor(0, 0, 0, RowAlpha())
        end
    end
    f:Show()
    ApplyPosition()
    if p.locked then
        f:SetMovable(false)
        f:SetScript("OnDragStart", nil)
        f:SetScript("OnDragStop", nil)
    else
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", function(self) FP.BeginDrag(self) end)
        f:SetScript("OnDragStop", function(self) FP.FinishDrag(self, GetP().position) end)
    end
    if p.shown == false then
        f:Hide()
    else
        f:Show()
        SyncHoverVisibility()
    end
end

local function Build()
    if f then return f end
    local p = GetP()
    f = CreateFrame("Frame", "AdeTrackListPanel", UIParent, "BackdropTemplate")
    f:SetSize(PanelWidth(), 40)
    f:SetScale(p.scale or 1)
    f:RegisterForDrag("LeftButton")
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:SetBackdrop({ bgFile = "Interface/Tooltips/UI-Tooltip-Background", insets = ProfKnowledge_BG_INSETS })
    f:SetBackdropColor(0, 0, 0, PanelAlpha())

    -- Atlas 按钮依据：
    --   Blizzard_CompactRaidFrameManager.lua:23-32（atlasKey 拼接 -hover / -pressed）
    --   Blizzard_CompactRaidFrameManager.xml:252,264（GM-icon-settings / GM-icon-visible）
    --   Blizzard_CharacterCreate.xml:507-508（common-icon-redx + ADD 高亮）
    --   锁定图标按用户指定的 glues-characterSelect-icon-notify-lock（40x40 原生贴图）
    local function MakeAtlasButton(x, normal, hover, pressed, onClick, tooltip, visualSize, frameSize)
        local b = CreateFrame("Button", nil, f)
        b:SetSize(frameSize or CLOSE_BTN_SIZE, frameSize or CLOSE_BTN_SIZE)
        b:SetPoint("CENTER", f, "TOPRIGHT", x, CLOSE_BTN_SIZE / 2)
        b.normalAtlas, b.hoverAtlas, b.pressedAtlas = normal, hover, pressed
        b.tex = b:CreateTexture(nil, "OVERLAY")
        b.tex:SetSize(visualSize or BTN_VISUAL_SIZE, visualSize or BTN_VISUAL_SIZE)
        b.tex:SetPoint("CENTER")
        b.tex:SetAtlas(normal, false)
        b:SetScript("OnEnter", function(self)
            if GetP().autohide then UIFrameFadeIn(f, 0.1, f:GetAlpha(), 1) end
            ShowButtons()
            self.tex:SetAtlas(self.hoverAtlas or self.normalAtlas, false)
            if tooltip then
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(tooltip)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave", function(self)
            if GetP().autohide and GetP().shown then UIFrameFadeOut(f, 0.5, f:GetAlpha(), 0) end
            self.tex:SetAtlas(self.normalAtlas, false)
            GameTooltip:Hide()
        end)
        b:SetScript("OnMouseDown", function(self)
            self.tex:SetAtlas(self.pressedAtlas or self.hoverAtlas or self.normalAtlas, false)
        end)
        b:SetScript("OnMouseUp", function(self)
            self.tex:SetAtlas(self:IsMouseOver() and (self.hoverAtlas or self.normalAtlas) or self.normalAtlas, false)
        end)
        b:SetScript("OnClick", onClick)
        return b
    end

    local function ApplyAutohideAtlas()
        local on = GetP().autohide == true
        local base = on and "GM-icon-visible" or "GM-icon-visibleDis"
        f.hideButton.normalAtlas = base
        f.hideButton.hoverAtlas = base .. "-hover"
        f.hideButton.pressedAtlas = base .. "-pressed"
        f.hideButton.tex:SetAtlas(base, false)
    end

    f.hideButton = MakeAtlasButton(-107, "GM-icon-visibleDis", "GM-icon-visibleDis-hover",
        "GM-icon-visibleDis-pressed", function()
            GetP().autohide = not GetP().autohide
            ApplyAutohideAtlas()
            if ns.RefreshSettings then ns.RefreshSettings() end
        end, L.OPT_AUTO_HIDE, MENU_VISUAL_SIZE, MENU_BTN_SIZE)

    f.lockButton = CreateFrame("Button", nil, f)
    f.lockButton:SetSize(MENU_BTN_SIZE, MENU_BTN_SIZE)
    f.lockButton:SetPoint("CENTER", f, "TOPRIGHT", -73, CLOSE_BTN_SIZE / 2)
    f.lockButton.tex = f.lockButton:CreateTexture(nil, "OVERLAY")
    f.lockButton.tex:SetSize(MENU_VISUAL_SIZE, MENU_VISUAL_SIZE)
    f.lockButton.tex:SetPoint("CENTER")
    f.lockButton.tex:SetAtlas("glues-characterSelect-icon-notify-lock", false)
    local function ApplyLockVisual()
        local locked = GetP().locked == true
        f.lockButton.tex:SetAlpha(locked and 1 or 0.5)
        f.lockButton.tex:SetVertexColor(1, 1, 1)
    end
    f.lockButton:SetScript("OnClick", function()
        GetP().locked = not GetP().locked
        P.Apply()
        ApplyLockVisual()
        if ns.RefreshSettings then ns.RefreshSettings() end
    end)
    f.lockButton:SetScript("OnEnter", function(self)
        if GetP().autohide then UIFrameFadeIn(f, 0.1, f:GetAlpha(), 1) end
        ShowButtons()
        self.tex:SetVertexColor(1, 0.82, 0)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L.OPT_LOCK_PANEL)
        GameTooltip:Show()
    end)
    f.lockButton:SetScript("OnLeave", function(self)
        if GetP().autohide and GetP().shown then UIFrameFadeOut(f, 0.5, f:GetAlpha(), 0) end
        self.tex:SetVertexColor(1, 1, 1)
        GameTooltip:Hide()
    end)

    f.settingsButton = MakeAtlasButton(-39, "GM-icon-settings", "GM-icon-settings-hover",
        "GM-icon-settings-pressed", function()
            if ns.ToggleSettings then ns.ToggleSettings() end
        end, L.HINT_SETTINGS, MENU_VISUAL_SIZE, MENU_BTN_SIZE)

    f.closeButton = CreateFrame("Button", nil, f)
    f.closeButton:SetSize(CLOSE_BTN_SIZE, CLOSE_BTN_SIZE)
    f.closeButton:SetPoint("CENTER", f, "TOPRIGHT", -CLOSE_BTN_SIZE / 2, CLOSE_BTN_SIZE / 2)
    f.closeButton:SetNormalAtlas("common-icon-redx")
    f.closeButton:SetHighlightAtlas("common-icon-redx", "ADD")
    local closeNormal = f.closeButton:GetNormalTexture()
    closeNormal:ClearAllPoints()
    closeNormal:SetPoint("CENTER")
    closeNormal:SetSize(BTN_VISUAL_SIZE, BTN_VISUAL_SIZE)
    local closeHighlight = f.closeButton:GetHighlightTexture()
    closeHighlight:ClearAllPoints()
    closeHighlight:SetPoint("CENTER")
    closeHighlight:SetSize(BTN_VISUAL_SIZE, BTN_VISUAL_SIZE)
    closeHighlight:SetAlpha(0.2)
    f.closeButton:SetScript("OnClick", function() P.Toggle() end)
    f:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" and ns.ShowRightClickMenu then ns.ShowRightClickMenu() end
    end)
    f.closeButton:SetScript("OnEnter", function(self)
        if GetP().autohide then UIFrameFadeIn(f, 0.1, f:GetAlpha(), 1) end
        ShowButtons()
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L.HINT_TOGGLE)
        GameTooltip:Show()
    end)
    f.closeButton:SetScript("OnLeave", function(self)
        if GetP().autohide and GetP().shown then UIFrameFadeOut(f, 0.5, f:GetAlpha(), 0) end
        GameTooltip:Hide()
    end)

    ShowButtons = function()
        UIFrameFadeIn(f.hideButton, 0.1, f.hideButton:GetAlpha(), 1)
        UIFrameFadeIn(f.lockButton, 0.1, f.lockButton:GetAlpha(), 1)
        UIFrameFadeIn(f.settingsButton, 0.1, f.settingsButton:GetAlpha(), 1)
        UIFrameFadeIn(f.closeButton, 0.1, f.closeButton:GetAlpha(), 1)
    end
    HideButtons = function()
        for _, b in ipairs({ f.hideButton, f.lockButton, f.settingsButton, f.closeButton }) do
            b:SetAlpha(0)
        end
    end
    f:SetScript("OnEnter", function(self)
        if GetP().autohide and not (combatHidden or contextHidden) then UIFrameFadeIn(self, 0.1, self:GetAlpha(), 1) end
        ShowButtons()
    end)
    f:SetScript("OnLeave", function(self)
        if ns.IsShowingRightClickMenu and ns.IsShowingRightClickMenu() then return end
        if GetP().autohide then
            UIFrameFadeOut(self, 0.5, self:GetAlpha(), 0)
        else
            for _, b in ipairs({ f.hideButton, f.lockButton, f.settingsButton, f.closeButton }) do
                UIFrameFadeOut(b, 0.1, b:GetAlpha(), 0)
            end
        end
    end)

    ApplyAutohideAtlas()
    ApplyLockVisual()

    f.tree = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.tree:SetPoint("TOPLEFT", 0, 0)
    f.tree:SetPoint("TOPRIGHT", 0, 0)

    f.detailText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.detailText:SetPoint("TOP", f.tree, "BOTTOM", 0, -4)
    f.detailText:SetWidth(PanelWidth())
    f.detailText:SetJustifyH("CENTER")
    f.detailText:SetJustifyV("MIDDLE")
    f.detailText:SetFontHeight(13)
    f.detailText:SetText()

    BuildFramePool()
    f:Hide()
    return f
end

--- 每 0.5 秒按同一状态口径刷新倒计时；只有临近窗口内的行做 1 / 0.25 闪烁。
local ticker = CreateFrame("Frame")
local timer = 0
ticker:SetScript("OnUpdate", function(self, elapsed)
    if not f or not f:IsShown() then return end
    timer = timer + elapsed
    if timer < 0.5 then return end
    timer = 0
    if not framePool then return end
    local now = time()
    for row in framePool:EnumerateActive() do
        local d = row.data
        if d and d.moduleKey == "event" and (d.startTime or d.endTime or d.isOngoing) then
            RefreshEventRow(row, now)
        end
    end
end)

function P.Init()
    if initialized then return end
    initialized = true
    Build()
    InitCombatWatcher()
    P.Apply()
    P.Render()
end
