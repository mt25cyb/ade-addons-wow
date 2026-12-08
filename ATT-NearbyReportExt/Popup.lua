-- ATT-NearbyReportExt / Popup.lua — 目标信息面板（SilverDragon ClickTarget 全量复刻，无 3D 模型）
-- 架构依据：SilverDragon/targets/popup.lua:230-411（SecureActionButton + CloseButton + 元素）
--           :570-591（OnMouseDown/Up 拖动，anchor 不抢鼠标）
--           :344-385（动画）、queue.lua:47-101（队列/去重/战斗延迟）
-- 自绘：全部用暴雪原生模板/Atlas；不依赖 Ace3/LibWindow/HereBeDragons。
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
local P = {}
ns.Popup = P

local L = ns.L
local Data = ns.Data
local InCombatLockdown = InCombatLockdown
local UIFrameFadeIn, UIFrameFadeOut = UIFrameFadeIn, UIFrameFadeOut

local POPUP_W, POPUP_H = 260, 60
local ICON_SIZE = 46
local STACK_GAP = 8
local ANCHOR_NAME = "ATTNearbyReportExtAnchor"
local anchor
local Reflow      -- 前向声明：EnsureAnchor 的 OnDragStop 需调用
local SaveAnchor  -- 前向声明：EnsureAnchor 的 OnDragStop/OnMouseDown 需调用
local RequestHidePanel  -- 前向声明：BuildButton 的关闭/忽略需调用
local RefreshPreview    -- 前向声明：设置按钮/缩放回调需调用
local stack = {}
local pool = {}
local pendingCombat = {}
local combatRelease = {}   -- 战斗中待 Release 的 secure 帧（脱战后处理）
local nextID = 0

-- 预览/锚点状态机（两个正交布尔）
local previewOn = false
local anchorOn = false
local previewFrames = {}

--------------------------------------------------------------------------------
-- 锚点面板：默认隐藏；由设置页「调整位置」按钮开关，拖动它改变弹窗位置。
-- 弹窗本身不再支持 Alt+点击拖动（用户要求）。
--------------------------------------------------------------------------------
local function EnsureAnchor()
    if anchor then return anchor end
    anchor = CreateFrame("Frame", ANCHOR_NAME, UIParent, "BackdropTemplate")
    anchor:SetSize(POPUP_W, POPUP_H)
    anchor:SetMovable(true)
    anchor:SetClampedToScreen(true)
    anchor:EnableMouse(true)
    -- 高于弹窗：弹窗显示时与锚点同为 CENTER 重叠，层级不足会导致鼠标命中弹窗而非锚点
    anchor:SetFrameStrata("TOOLTIP")
    anchor:SetFrameLevel(100)
    anchor:RegisterForDrag("LeftButton")
    anchor:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                         edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
    anchor:SetBackdropColor(0.1, 0.6, 0.9, 0.35)
    anchor:SetBackdropBorderColor(0.3, 0.8, 1, 0.9)
    anchor.label = anchor:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchor.label:SetPoint("CENTER")
    anchor.label:SetText(L.ANCHOR_HINT or "Drag to move")
    anchor:SetScript("OnDragStart", function(self) self:StartMoving() end)
    anchor:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); SaveAnchor(); Reflow() end)
    -- 右键锁定位置并关闭锚点面板（左键仍用于拖动）
    anchor:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            SaveAnchor()
            anchorOn = false
            self:Hide()
            RefreshPreview()
        end
    end)
    local a = ns.db and ns.db.settings.anchor or {}
    anchor:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", a.x or -260, a.y or 270)
    anchor:Hide()
    return anchor
end

SaveAnchor = function()
    if not anchor then return end
    local _, _, _, x, y = anchor:GetPoint()
    ns.WriteSetting("anchor.x", x)
    ns.WriteSetting("anchor.y", y)
end

--------------------------------------------------------------------------------
-- 预览帧：只供观看的静态面板（非 secure、无拖动），按 maxStack 创建。
-- 状态机：previewOn / anchorOn 正交；两者都开时全部预览 + 锚点面板叠加显示
--（锚点在下、预览在其上按增长方向堆叠）。预览帧右键可单独关闭。
--------------------------------------------------------------------------------
local function BuildPreviewFrame(index)
    local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    f:SetSize(POPUP_W, POPUP_H)
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                    edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    f:SetBackdropColor(0, 0, 0, 0.6)
    f:SetBackdropBorderColor(0.08, 0.08, 0.08, 0.8)

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("LEFT", 8, 0)
    icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

    local name = f:CreateFontString(nil, "OVERLAY", "GameFontNormalMed3")
    name:SetPoint("BOTTOMLEFT", f, "LEFT", ICON_SIZE + 16, 10)
    name:SetJustifyH("LEFT")
    name:SetTextColor(1, 0.92, 0.25, 1)
    name:SetTextHeight(16)
    name:SetText("名称示例")

    local prog = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    prog:SetPoint("TOPLEFT", f, "LEFT", ICON_SIZE + 16, -10)
    prog:SetJustifyH("LEFT")
    prog:SetTextHeight(11)
    prog:SetText("36/86 (41.86%)")

    -- 预览帧右键关闭（仅隐藏该帧；左键无功能，操作只作用于锚点面板）
    f:EnableMouse(true)
    f:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            self.dismissed = true
            self:Hide()
        end
    end)

    f:Hide()
    return f
end

local function EnsurePreviewFrames()
    local n = math.max(ns.Setting("maxStack") or 4, 1)
    for i = 1, n do
        if not previewFrames[i] then previewFrames[i] = BuildPreviewFrame(i) end
        previewFrames[i]:SetScale(ns.Setting("scale") or 1.0)
    end
    for i = n + 1, #previewFrames do previewFrames[i]:Hide() end
end

RefreshPreview = function()
    EnsureAnchor()
    EnsurePreviewFrames()
    local a = anchor
    local scale = ns.Setting("scale") or 1.0
    a:SetScale(scale)

    -- 锚点面板：仅 anchorOn 时显示
    if anchorOn then a:Show() else a:Hide() end

    local n = math.max(ns.Setting("maxStack") or 4, 1)
    local growDown = ns.Setting("popupGrow") == "down"
    -- 锚点也开时，第 1 个预览从锚点面板外侧起堆；否则第 1 个预览落在锚点位置
    local prev = (previewOn and anchorOn) and a or nil
    for i = 1, n do
        local f = previewFrames[i]
        if not f then break end
        f:ClearAllPoints()
        f:SetScale(scale)
        if not previewOn or f.dismissed then
            f:Hide()
        else
            if prev then
                if growDown then
                    f:SetPoint("TOP", prev, "BOTTOM", 0, -STACK_GAP)
                else
                    f:SetPoint("BOTTOM", prev, "TOP", 0, STACK_GAP)
                end
            else
                f:SetPoint("CENTER", a, "CENTER")
            end
            f:Show()
            prev = f
        end
    end
end

--- 供设置缩放回调调用：重刷锚点/预览的缩放与排布
function P.RefreshPreview()
    RefreshPreview()
end

--- 开关预览（设置页「显示预览」按钮）
function P.TogglePreview()
    previewOn = not previewOn
    if previewOn then
        for _, f in ipairs(previewFrames) do f.dismissed = nil end  -- 重新显示时恢复右键关闭的预览
    end
    RefreshPreview()
    return previewOn
end

--- 开关锚点（设置页「显示锚点」按钮）
function P.ToggleAnchor()
    anchorOn = not anchorOn
    RefreshPreview()
    return anchorOn
end

--------------------------------------------------------------------------------
-- 战斗中不能改 secure 属性，延后到 PLAYER_REGEN_ENABLED
--------------------------------------------------------------------------------
-- 对齐 SD popup.lua:454-462：战斗中只打 waitingToHide 标记，保持显示直到自然淡出；
-- 真正的 Hide() 推迟到 PLAYER_REGEN_ENABLED。绝不 SetAlpha(0) 瞬间抹掉面板。
local function HideWhenPossible(btn)
    if not btn then return end
    if InCombatLockdown() then
        btn.waitingToHide = true
    else
        btn.waitingToHide = nil
        btn:Hide()
    end
end

--------------------------------------------------------------------------------
-- 构建弹窗
--------------------------------------------------------------------------------
local function BuildButton()
    nextID = nextID + 1
    local name = "ATTNearbyReportExtPopup" .. nextID
    -- SecureActionButtonTemplate：左键 /targetexact、右键 /click CloseButton（SilverDragon 同款）
    local b = CreateFrame("Button", name, UIParent,
        "SecureActionButtonTemplate, SecureHandlerShowHideTemplate, BackdropTemplate")
    b:SetSize(POPUP_W, POPUP_H)
    b:SetMovable(true)
    b:SetClampedToScreen(true)
    b:RegisterForClicks("AnyDown", "AnyUp")
    b:SetAttribute("type", "macro")
    b:SetAttribute("macrotext1", "")
    -- 面板右键只关闭（不忽略）：指向独立的 HideButton
    b:SetAttribute("macrotext2", "/click " .. name .. "HideButton")
    local hideBtn = CreateFrame("Button", name .. "HideButton", b, "SecureHandlerClickTemplate")
    hideBtn:SetAttribute("_onclick", [[ self:GetParent():CallMethod("RequestHide") ]])
    hideBtn:SetSize(1, 1)
    hideBtn:SetPoint("TOPLEFT")
    b.hideBtn = hideBtn

    -- 手绘风格：灰色底 + 1px 黑边（替代原深色底/亮边框）
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                    edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1,
                    insets = { left = 0, right = 0, top = 0, bottom = 0 } })
    b:SetBackdropColor(0, 0, 0, 0.6)
    b:SetBackdropBorderColor(0.08, 0.08, 0.08, 0.8)

    -- 左侧图标框（白底黑边方框 + 图标）
    b.iconFrame = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.iconFrame:SetSize(ICON_SIZE, ICON_SIZE)
    b.iconFrame:SetPoint("LEFT", 8, 0)
    b.iconFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                              edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    b.iconFrame:SetBackdropColor(1, 1, 1, 1)
    b.iconFrame:SetBackdropBorderColor(0.1, 0.1, 0.1, 1)

    b.icon = b.iconFrame:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b.iconFrame)
    b.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

    -- 关闭按钮（必须在文字之前创建：文字的 RIGHT 锚点引用 b.close）
    -- 左键关闭、右键忽略（用户要求）
    local close = CreateFrame("Button", name .. "CloseButton", b,
        "UIPanelCloseButtonNoScripts,SecureHandlerClickTemplate")
    b.close = close
    close:SetSize(16, 16)
    close:SetPoint("TOPRIGHT", b, "TOPRIGHT", -2, -2)
    close:GetDisabledTexture():SetTexture("")
    -- 12.x secure 按钮必须显式 RegisterForClicks：默认只响应左键，右键不会触发 _onclick
    close:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    close:SetAttribute("_onclick", [[
        local popup = self:GetParent()
        if button == "RightButton" then
            popup:CallMethod("DoIgnore")     -- 忽略此项（按 ID）+ 只关闭本条面板
        else
            popup:CallMethod("RequestHide")  -- 左键只关闭当前面板
        end
    ]])
    -- 关闭按钮专属 tooltip（原面板 tooltip 中的关闭按钮信息移至此）
    close:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(L.TT_OP_BTN_CLOSE, 1, 0.82, 0)
        GameTooltip:Show()
    end)
    close:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- 团队标记（显示用；retail 12.x SetRaidTarget 为 protected，标记走 secure 宏）
    b.raidIcon = b:CreateTexture(nil, "OVERLAY")
    b.raidIcon:SetSize(16, 16)
    b.raidIcon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    b.raidIcon:Hide()

    -- 战利品图标
    b.lootIcon = CreateFrame("Button", nil, b)
    b.lootIcon:SetSize(40, 40)
    b.lootIcon.texture = b.lootIcon:CreateTexture(nil, "OVERLAY", nil, 0)
    b.lootIcon.texture:SetAllPoints(b.lootIcon)
    b.lootIcon.texture:SetAtlas("BonusLoot-Chest")
    b.lootIcon.complete = b.lootIcon:CreateTexture(nil, "OVERLAY", nil, 1)
    b.lootIcon.complete:SetAllPoints(b.lootIcon)
    b.lootIcon.complete:SetAtlas("pvpqueue-conquestbar-checkmark")
    b.lootIcon.complete:Hide()
    b.lootIcon.count = b.lootIcon:CreateFontString(nil, "OVERLAY", "GameFontHighlightOutline")
    b.lootIcon.count:SetAllPoints(b.lootIcon)
    b.lootIcon:Hide()

    -- 备注图标（用可确认的原生 Atlas）
    b.noteIcon = b:CreateTexture(nil, "OVERLAY")
    b.noteIcon:SetSize(16, 16)
    b.noteIcon:SetAtlas("Waypoint-MapPin-ChatIcon")
    b.noteIcon:Hide()

    -- 死亡叉（XMarksTheSpot 查不到，用原生 Atlas 替代）
    b.dead = b:CreateTexture(nil, "OVERLAY")
    b.dead:SetSize(24, 24)
    b.dead:SetAtlas("common-icon-delete")
    b.dead:SetAlpha(0)

    -- 文字：名称（黄字 nameText = entry.name）在上、进度（progressText = ATT 动态色）在下。
    -- 与清单面板及 ATT 聊天输出 "[名字] n/n(n%)" 顺序一致。
    b.nameText = b:CreateFontString(nil, "ARTWORK", "GameFontNormalMed3")
    b.nameText:SetJustifyH("LEFT")
    b.nameText:SetJustifyV("MIDDLE")
    b.nameText:SetTextColor(1, 0.92, 0.25, 1)
    b.nameText:SetTextHeight(20)   -- 名称调大
    b.nameText:SetPoint("BOTTOMLEFT", b.iconFrame, "RIGHT", 10, 2)
    b.nameText:SetPoint("RIGHT", b.close, "LEFT", -8, 0)

    b.progressText = b:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    b.progressText:SetJustifyH("LEFT")
    b.progressText:SetJustifyV("MIDDLE")
    b.progressText:SetTextColor(1, 1, 1, 1)
    b.progressText:SetTextHeight(14)   -- 进度调小
    b.progressText:SetPoint("TOPLEFT", b.iconFrame, "RIGHT", 10, -2)
    b.progressText:SetPoint("RIGHT", b.close, "LEFT", -8, 0)

    b.source = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    b.source:SetJustifyH("RIGHT")
    b.source:SetJustifyV("MIDDLE")
    b.source:SetTextColor(1, 1, 1, 1)
    b.source:SetTextHeight(10)   -- 种类调小
    b.source:SetPoint("BOTTOMRIGHT", b.close, "BOTTOMRIGHT", -30, -2)

    -- 光效已移除（用户要求：不要黄色高亮框）

    -- 不设整框渐显：SecureActionButton 上整框 Alpha 动画可能停在 0 导致完全不可见。
    -- 主体恒 alpha=1（SD popup.lua:600 同款），仅子元素做渐显。
    b.animIn = b:CreateAnimationGroup()
    b.animIn:SetToFinalAlpha(true)
    for _, child in ipairs({ b.iconFrame, b.icon, b.nameText, b.progressText, b.source, b.close }) do
        local fade = b.animIn:CreateAnimation("Alpha")
        fade:SetTarget(child)
        fade:SetFromAlpha(0)
        fade:SetToAlpha(1)
        fade:SetDuration(0.25)
        fade:SetOrder(1)
    end
    b.animIn:SetScript("OnPlay", function()
        b:SetAlpha(1)
        for _, child in ipairs({ b.iconFrame, b.icon, b.nameText, b.progressText, b.source, b.close }) do
            child:SetAlpha(0)
        end
    end)

    -- 交互
    b.DoIgnore = function(self)
        local e = self.entry
        -- 按 ID（key = "npc:12345"）忽略：名称可能重复/改名，ID 唯一稳定
        if e then
            Data.SetIgnored(e.key, true, e.name)
            if ns.List then ns.List.Remove(e) end  -- 同步从清单移除
        end
        RequestHidePanel(self)   -- 只关闭被点的这一条，并从 stack 移除使其它面板重排
    end
    b.RequestHide = function(self) RequestHidePanel(self) end

    b:SetScript("OnMouseDown", function(self, button)
        if self.waitingToHide then return end
        local e = self.entry
        if not e then return end
        if button == "RightButton" then return end  -- 由 secure macrotext2 处理（只关闭）
        if IsShiftKeyDown() then
            Data.OpenInATT(e)   -- 打开 ATT 窗口
        elseif IsControlKeyDown() then
            Data.Pin(e)
        end
        -- 位置改由设置页「调整位置」按钮开关锚点面板拖动（不再 Alt+点击）
    end)
    b:SetScript("OnEnter", function(self)
        self.hover = true
        if InCombatLockdown() then
            -- UIFrameFadeIn 的 fade manager 会调 frame:Show()（protected）；
            -- 战斗中 alpha 不受保护，直接设值即可（仅悬停反馈，无动画）。
            self:SetAlpha(1)
        else
            UIFrameFadeIn(self, 0.1, self:GetAlpha(), 1)
        end
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:SetText(self.entry and self.entry.name or "")
        Data.SetTooltip(GameTooltip, self.entry, "popup")  -- 三段式，含操作说明
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self)
        self.hover = nil
        GameTooltip:Hide()
    end)
    b:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
        GameTooltip:Hide()
    end)
    -- 字体描边选项
    for _, fs in ipairs({ b.nameText, b.progressText, b.source, b.lootIcon.count }) do
        Data.ApplyFontOutline(fs, "popupFontOutline")
    end
    return b
end

--------------------------------------------------------------------------------
-- 队列 / 布局
--------------------------------------------------------------------------------
local function Release(btn)
    if not btn then return end
    if InCombatLockdown() then
        -- 竞态：RequestHidePanel 非战斗分支注册的 0.22s 延时回调可能在战斗中触发；
        -- 此时 secure 弹窗的 ClearAllPoints/SetAttribute 均受保护，
        -- 与 RequestHidePanel 战斗分支一致，标记后延后到脱战由 FlushCombat 回收。
        btn.waitingToHide = true
        combatRelease[#combatRelease + 1] = btn
        return
    end
    HideWhenPossible(btn)
    btn:ClearAllPoints()
    btn:SetScript("OnUpdate", nil)
    btn.entry = nil
    btn:SetAttribute("macrotext1", "")
    pool[#pool + 1] = btn
end

Reflow = function()
    if InCombatLockdown() then return end
    local scale = ns.Setting("scale") or 1.0
    EnsureAnchor():SetScale(scale)   -- 锚点面板同受面板缩放控制
    for i, b in ipairs(stack) do
        b:SetScale(scale)
        b:ClearAllPoints()
        if i == 1 then
            b:SetPoint("CENTER", EnsureAnchor(), "CENTER")
        elseif ns.Setting("popupGrow") == "down" then
            b:SetPoint("TOP", stack[i - 1], "BOTTOM", 0, -STACK_GAP)
        else
            b:SetPoint("BOTTOM", stack[i - 1], "TOP", 0, STACK_GAP)
        end
    end
end

--- 关闭单个面板：必须从 stack 移除再 Reflow，否则已关闭面板仍占据堆叠位置，
--- 新面板会锚到隐藏帧上导致位置错位（用户反馈的根因）。
RequestHidePanel = function(b)
    if not b then return end
    for i, v in ipairs(stack) do
        if v == b then
            table.remove(stack, i)
            if InCombatLockdown() then
                -- 战斗中 UIFrameFadeOut 的 fade manager 会调 frame:Show()（protected），
                -- 改走 HideWhenPossible 标记 + 脱战后 Release，绝不触发 fade。
                HideWhenPossible(b)
                combatRelease[#combatRelease + 1] = b
            else
                UIFrameFadeOut(b, 0.2, b:GetAlpha(), 0)
                C_Timer.After(0.22, function() Release(b) end)
            end
            Reflow()   -- 剩余面板重新以锚点为起点排布
            return
        end
    end
    -- 不在 stack（已关闭/战斗中隐藏）则直接走 HideWhenPossible
    HideWhenPossible(b)
end

local function StartTimer(b)
    local duration = ns.Setting("duration") or 30
    b.elapsed = 0
    b:SetScript("OnUpdate", function(self, elapsed)
        if self.hover then return end
        self.elapsed = self.elapsed + elapsed
        if self.elapsed >= duration then
            P.Remove(self.entry)
        end
    end)
end

function P.Show(entry)
    if not entry then return end
    if Data.IsIgnored(entry.key) then return end
    if InCombatLockdown() then
        -- 对齐 SD queue.lua:51-66：队列中与已显示面板按 ID 去重，避免战斗中重复入队
        for _, queued in ipairs(pendingCombat) do
            if queued.key == entry.key then return end
        end
        for _, shown in ipairs(stack) do
            if shown.entry and shown.entry.key == entry.key then return end
        end
        entry.unit = nil   -- SD queue.lua:66：清掉可能失效的单位引用
        pendingCombat[#pendingCombat + 1] = entry
        return
    end
    local maxStack = ns.Setting("maxStack") or 4
    if #stack >= maxStack then
        local oldest = table.remove(stack, 1)
        Release(oldest)
    end
    local b = pool[#pool] or BuildButton()
    if pool[#pool] then pool[#pool] = nil end
    b.entry = entry
    b.nameText:SetText(entry.name)
    b.progressText:SetText(Data.StatusText(entry) or L.STATUS_INCOMPLETE)
    b.source:SetText(entry.kind == "object" and L.SOURCE_OBJECT or L.SOURCE_NPC)
    b.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    b.icon:SetDesaturated(entry.kind == "object")
    b:SetAttribute("macrotext1", entry.kind == "npc" and entry.name
        and ("/cleartarget \n/targetexact " .. entry.name) or "")
    b:SetAlpha(1)
    b:Show()
    b.animIn:Play()
    stack[#stack + 1] = b
    StartTimer(b)
    Reflow()
end

function P.Remove(entry)
    if not entry then return end
    for _, b in ipairs(stack) do
        if b.entry == entry then RequestHidePanel(b); return end
    end
end

function P.Clear()
    for i = #stack, 1, -1 do
        local b = table.remove(stack, i)
        Release(b)
    end
end

function P.FlushCombat()
    if InCombatLockdown() then return end
    -- LIFO 补显（SD queue.lua:75 table.remove 尾部取，最新先显示）
    while #pendingCombat > 0 do
        P.Show(table.remove(pendingCombat))
    end
    -- 战斗中标记过 waitingToHide 的帧，脱战后统一真正 Hide
    for _, btn in ipairs(stack) do
        if btn.waitingToHide then HideWhenPossible(btn) end
    end
    for _, btn in ipairs(pool) do
        if btn.waitingToHide then HideWhenPossible(btn) end
    end
    -- 战斗中 RequestHidePanel 跳过了 fade 的帧，脱战后统一 Release 回池
    for i = #combatRelease, 1, -1 do
        Release(combatRelease[i])
        combatRelease[i] = nil
    end
end

function P.Init()
    EnsureAnchor()
end

-- 战斗补显监听独立于 ADDON_LOADED 链：即使 Core 的初始化链中某模块报错，
-- 脱战后仍能 flush pendingCombat（SD queue.lua 同款的战斗延迟策略）。
local combatFrame = CreateFrame("Frame")
combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
combatFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then P.FlushCombat() end
end)

return P
