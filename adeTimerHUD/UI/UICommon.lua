--[==[ adeTimerHUD / UI/UICommon.lua — 计时 UI 共享基础设施

从原 Modules/TimerUI.lua（r039，1021 行）按功能拆分而来（r040）。
职责：配置读取、时长文本、字体/外观、位置存档、吸附布局、拖动、关闭按钮、尺寸计算。
本模块不创建任何业务帧；所有视图模块通过 ns.UICommon 调用这些 helper。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = {}
ns.UICommon = UICommon

local L = ns.L or {}

UICommon.GOLD = { 0.92, 0.78, 0.35 }
UICommon.CREAM = { 1.00, 0.93, 0.70 }
UICommon.PAD = 10            -- 面板四边等距内边距（字号固定，尺寸自动算）
UICommon.STACK_KEYS = { "stopwatch", "countdown", "dungeon", "combat" }

-- 前向声明（r015 教训：闭包引用的函数须先声明）
local LayoutBars
UICommon.LayoutBars = function() end

-- 横条注册表：各视图模块 Build 时登记，供吸附/拖动/外观统一访问
UICommon.Bars = {}
UICommon.FixedWidth = {}   -- r042：各横条创建时的固定宽，供吸附取最宽

-- r060：吸附组容器——吸附成员 reparent 到它，拖动以它为唯一主体（r059 之前
-- 逐成员 dx/dy 搬运 + 各自 ClampBarPoint 是拖动垂直失效/重叠的根因）。
-- 容器 scale 恒为 1（相对 UIParent），成员各自 SetScale(stack.scale)，
-- 因此成员在容器本地坐标中的高度 = ScreenHeight(member)，排布无 scale 叠加。
local StackContainer = CreateFrame("Frame", nil, UIParent)
StackContainer:SetMovable(true)
StackContainer:SetSize(1, 1)
UICommon.StackContainer = StackContainer

-- r060：[bar] = 该条在容器内的顶边偏移（0 = 容器顶边），供关闭吸附/取消勾选时
-- 换算回 UIParent 坐标。排布时写入，脱离时读取。
local stackOffsets = {}

function UICommon.Settings()
    return (ns.db and ns.db.settings) or {}
end
function UICommon.TimerSettings()
    return UICommon.Settings().timer or {}
end
function UICommon.PanelCfg(key)
    return (UICommon.Settings().panels or {})[key] or {}
end
function UICommon.StackCfg()
    return UICommon.Settings().stack or {}
end

function UICommon.SetDuration(mainFS, msFS, seconds, key)
    local f = UICommon.PanelCfg(key)
    local main, ms = ns.DurationFormat.Parts(seconds, f.showHours ~= false, f.showMs == true)
    mainFS:SetText(main)
    if msFS then msFS:SetText(ms) end
    return main, ms
end

local function ApplyTextGroup(fs, group, size)
    if not fs or not group then return end
    fs:SetFont(ns.Media.FontPath(group.face), size, ns.Media.OutlineFlags(group.outline))
    if group.color then
        local hex = tostring(group.color):gsub("#", "")
        if #hex == 6 then hex = "ff" .. hex end
        if #hex == 8 then
            local a = tonumber(hex:sub(1, 2), 16) or 255
            local r = tonumber(hex:sub(3, 4), 16) or 0
            local g = tonumber(hex:sub(5, 6), 16) or 0
            local b = tonumber(hex:sub(7, 8), 16) or 0
            fs:SetTextColor(r / 255, g / 255, b / 255, a / 255)
        end
    end
end
UICommon.ApplyTextGroup = ApplyTextGroup

function UICommon.ApplyDurationFont(mainFS, msFS, groupKey, size)
    local fonts = UICommon.Settings().font or {}
    local group = fonts[groupKey]
    if not group then return end
    ApplyTextGroup(mainFS, group, size)
    if msFS then
        ApplyTextGroup(msFS, fonts.ms or group, math.max(6, math.floor(size * 0.5 + 0.5)))
    end
end

function UICommon.PanelBackdrop()
    return {
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    }
end

--- 三面板统一材质（r041：对齐 MiniTimer 记录面板同款——Tooltip 底/边、edgeSize 12）
-- 依据 _temp/_Time/MiniTimer/MiniTimer.lua:812-819
function UICommon.DialogBackdrop()
    return {
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    }
end

--- 三面板统一配色（r041：MiniTimer 记录面板 0.04/0.04/0.08 @0.97、边框 GOLD @0.9）
function UICommon.ApplyPanelColors(panel)
    panel:SetBackdropColor(0.04, 0.04, 0.08, 0.97)
    panel:SetBackdropBorderColor(UICommon.GOLD[1], UICommon.GOLD[2], UICommon.GOLD[3], 0.9)
end

-- r061：三套定位收敛到 Modules/FramePosition.lua，存档语义统一为
-- x = 中心 X、y = 顶边 Y（UIParent 坐标），与 Clock.position 完全一致。
local function SaveBarPos(bar, key)
    local s = UICommon.Settings()
    s.barPos = s.barPos or {}
    local p = s.barPos[key] or {}
    ns.FramePosition.Save(bar, p)
    s.barPos[key] = p
end
UICommon.SaveBarPos = SaveBarPos

local function BarParentRatio(bar)
    return ns.FramePosition.Ratio(bar)
end
UICommon.BarParentRatio = BarParentRatio

local function ScreenHeight(bar)
    local _, h = ns.FramePosition.ScreenSize(bar)
    return h
end
UICommon.ScreenHeight = ScreenHeight

local function SetBarPoint(bar, x, top)
    -- x 已是中心 X；Apply 内部 Clamp 后按中心/顶边反算 BOTTOMLEFT offset
    return ns.FramePosition.Apply(bar, { x = x, y = top })
end
UICommon.SetBarPoint = SetBarPoint

-- 详情面板/记录面板：无存档，拖动后原地钳回屏幕内
function UICommon.ClampFrameToScreen(frame)
    ns.FramePosition.ClampToScreen(frame)
end

function UICommon.ApplyBarPos(bar, key)
    -- r060：容器成员由 LayoutBars 相对容器定位，不接受 barPos 的 UIParent 绝对落点
    if bar:GetParent() == StackContainer then return end
    local p = UICommon.Settings().barPos and UICommon.Settings().barPos[key]
    if p and tonumber(p.x) and tonumber(p.y) then
        SetBarPoint(bar, p.x, p.y)
    else
        local offsets = { stopwatch = -60, countdown = -100, dungeon = -140, combat = -180, flight = 120 }
        bar:ClearAllPoints()
        bar:SetPoint("CENTER", UIParent, "CENTER", 0, offsets[key] or 0)
    end
end

function UICommon.ApplyBarAppearance(key)
    local bar = UICommon.Bars[key]
    if not bar then return end
    local cfg = UICommon.PanelCfg(key)
    -- r053：吸附组统一缩放——参与吸附的横条取 stack.scale，脱离吸附后用自身
    -- panels[key].scale；切换成员身份时新旧 scale 可能不同，下面的原地缩放逻辑照常生效。
    local stack = UICommon.StackCfg()
    local inStack = stack.enabled and stack.members and stack.members[key] == true
    local scaleSource = inStack and stack.scale or cfg.scale
    -- r052/r061：缩放变化时重算 barPos 使视觉中心保持原地。x 已是中心语义，
    -- 直接以当前中心为轴同比缩放；y 存档是顶边，需按「中心不动」换算新顶边。
    -- 容器成员的当前位置从 stack.pos（中心/顶边）+ 该条 offset 取，不用容器本地坐标。
    local newScale = math.max(0.5, math.min(2, tonumber(scaleSource) or 1))
    local oldScale = bar:GetScale() or 1
    local barW = bar:GetWidth() or 0
    if bar:IsShown() and barW > 0 and math.abs(newScale - oldScale) > 0.001 then
        local currentX, currentTop
        if bar:GetParent() == StackContainer then
            currentX = (stack.pos and tonumber(stack.pos.x))
                or select(1, ns.FramePosition.Current(StackContainer))
            currentTop = ((stack.pos and tonumber(stack.pos.y))
                or select(2, ns.FramePosition.Current(StackContainer)))
                - (stackOffsets[bar] or 0)
        else
            currentX, currentTop = ns.FramePosition.Current(bar)
        end
        local oldH = ScreenHeight(bar)
        local ratio = newScale / oldScale
        local topAfter = currentTop + (oldH * ratio - oldH) / 2
        local s = UICommon.Settings()
        s.barPos = s.barPos or {}
        local p = s.barPos[key]
        if p and tonumber(p.x) and tonumber(p.y) then
            s.barPos[key] = {
                x = currentX + (p.x - currentX) * ratio,
                y = topAfter + (p.y - currentTop) * ratio,
            }
        else
            s.barPos[key] = { x = currentX, y = topAfter }
        end
        -- r058/r060：stack.pos 的整组缩放补偿已移出本函数，由 LayoutBars 按组高换算一次。
    end
    local bg = {
        -- r047：正计时/战斗主题色对调（正计时蓝、战斗红）
        stopwatch = { 0.08, 0.22, 0.45 }, countdown = { 0.62, 0.48, 0.14 },
        dungeon = { 0.10, 0.35, 0.18 }, combat = { 0.55, 0.12, 0.12 },
        flight = { 0.00, 0.00, 0.00 },
    }
    local border = {
        stopwatch = { 0.40, 0.70, 1.00 }, countdown = { 1, 0.9, 0.5 },
        dungeon = { 0.35, 0.85, 0.5 }, combat = { 1, 0.5, 0.5 },
        flight = UICommon.GOLD,
    }
    local c, e = bg[key] or bg.flight, border[key] or UICommon.GOLD
    bar:SetBackdropColor(c[1], c[2], c[3], math.max(0, math.min(1, tonumber(cfg.bgAlpha) or 0.8)))
    bar:SetBackdropBorderColor(e[1], e[2], e[3], math.max(0, math.min(1, tonumber(cfg.borderAlpha) or 0.8)))
    bar:SetAlpha(math.max(0, math.min(1, tonumber(cfg.alpha) or 1)))
    bar:SetScale(newScale)
    -- r063：对齐 Clock 的「SetScale 后立即按存档落点」顺序。此前只改 barPos
    -- 不落点，SetScale 改变 ratio 后 anchor offset 仍是旧值 → 边缩放边飘。
    -- 容器成员位置由 LayoutBars 统一排布，此处只处理独立条。
    if math.abs(newScale - oldScale) > 0.001 and bar:GetParent() ~= StackContainer then
        local pos = UICommon.Settings().barPos and UICommon.Settings().barPos[key]
        if pos and tonumber(pos.x) and tonumber(pos.y) then
            SetBarPoint(bar, pos.x, pos.y)
        end
    end
end

--- 横条关闭按钮（12px、仅指向按钮自身显示、无 HIGHLIGHT 防闪烁）
function UICommon.AddCloseButton(bar, key)
    local close = CreateFrame("Button", nil, bar)
    close:SetSize(12, 12)
    close:SetPoint("TOPRIGHT", -3, -3)
    local tex = close:CreateTexture(nil, "ARTWORK")
    tex:SetAtlas("common-icon-redx")
    tex:SetAllPoints(close)
    tex:SetAlpha(0)
    close:SetScript("OnClick", function()
        local cfg = UICommon.Settings().panels or {}
        cfg[key] = cfg[key] or {}
        cfg[key].enabled = false
        bar:Hide()
        UICommon.LayoutBars()
        ns.RefreshOptions()
    end)
    close:SetScript("OnEnter", function() tex:SetAlpha(1) end)
    close:SetScript("OnLeave", function() tex:SetAlpha(0) end)
    return close
end

--- 详情面板关闭按钮（r041：常显；只隐藏自身，不改横条启用态）
function UICommon.AddPanelCloseButton(panel)
    local close = CreateFrame("Button", nil, panel)
    close:SetSize(12, 12)
    close:SetPoint("TOPRIGHT", -8, -8)
    local tex = close:CreateTexture(nil, "ARTWORK")
    tex:SetAtlas("common-icon-redx")
    tex:SetAllPoints(close)
    close:SetScript("OnClick", function() panel:Hide() end)
    return close
end

--- r060：判断某条当前是否真正挂在吸附容器里（配置勾选 + 开关开 + 已 reparent）
local function IsInStack(key)
    local stack = UICommon.StackCfg()
    local bar = UICommon.Bars[key]
    return stack.enabled == true and stack.members and stack.members[key] == true
        and bar and bar:GetParent() == StackContainer
end
UICommon.IsInStack = IsInStack

function UICommon.MakeDraggable(bar, key)
    bar:SetMovable(true)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar.__wasDragged = false
    bar:SetScript("OnDragStart", function(self)
        self.__wasDragged = true
        -- r060：吸附成员不自己移动——移动容器即整组平移，成员相对偏移天然同步，
        -- 不再逐条 dx/dy 搬运与各自钳制（r058/r059 重叠根因）。
        -- r071：起止统一走 FramePosition，与时钟面板同一套。
        ns.FramePosition.BeginDrag(IsInStack(key) and StackContainer or self)
    end)
    bar:SetScript("OnDragStop", function(self)
        if IsInStack(key) then
            -- r071：吸附容器也走 FinishDrag→Save（原 Current 直写漏了 Clamp，
            -- 且与时钟口径不一致）；下一次 LayoutBars 用 stack.pos 重新落位。
            local stack = UICommon.StackCfg()
            if type(stack.pos) ~= "table" then stack.pos = {} end
            ns.FramePosition.FinishDrag(StackContainer, stack.pos)
        else
            -- r071：不再先 ClampFrameToScreen 再 SaveBarPos（重复钳制），
            -- FinishDrag 内部 Save 已含统一 Clamp。
            local s = UICommon.Settings()
            s.barPos = s.barPos or {}
            local pos = s.barPos[key] or {}
            ns.FramePosition.FinishDrag(self, pos)
            s.barPos[key] = pos
        end
        UICommon.LayoutBars()
    end)
end

--- r060：取消吸附结算。在调用方把 members[key] 置 false 之后调用：
-- 1) 先重排剩余成员（它们会自动填补被取消条留下的空位）；
-- 2) 把脱离条落到「剩余组队尾下方」，避免与补位后的成员重叠——这正是
--    「拖动时预存坐标」方案无法解决的冲突：预存坐标=组内原位，而剩余条
--    上移后恰好占据该位。
-- 全取消（组内已无成员）时组无补位，脱离条保持原视觉位置。
function UICommon.SettleDetachedBar(key)
    local bar = UICommon.Bars[key]
    if not bar or bar:GetParent() ~= StackContainer then return end
    local stack = UICommon.StackCfg()
    local wasOffset = stackOffsets[bar] or 0
    local groupTop = stack.pos and tonumber(stack.pos.y)
    local groupX = stack.pos and tonumber(stack.pos.x)

    local remain = 0
    for _, k in ipairs(stack.order or UICommon.STACK_KEYS) do
        local b = UICommon.Bars[k]
        if b and b ~= bar and b:IsShown() and stack.members and stack.members[k] == true then
            remain = remain + 1
        end
    end

    -- 先把该条 reparent 回 UIParent（保留吸附统一宽度）；剩余成员的重排由
    -- 随后的 LayoutBars 完成。取容器原位置作换算基准（容器此刻仍在旧位置）。
    local currentX, currentTop = ns.FramePosition.Current(StackContainer)
    local baseTop = groupTop or currentTop
    local baseX = groupX or currentX
    bar:SetParent(UIParent)
    -- SetParent 不会改写 anchor；立刻重锚回 UIParent，避免紧随的 LayoutBars
    -- 读到「父已是 UIParent、anchor 仍指向容器」的中间态坐标。
    ns.FramePosition.Apply(bar, { x = baseX, y = baseTop - wasOffset })
    stackOffsets[bar] = nil

    UICommon.LayoutBars()
    if not stack.enabled then return end

    local x, top
    if remain > 0 then
        local gap = tonumber(stack.gap) or 4
        x = baseX
        top = baseTop - (StackContainer:GetHeight() or 0) - gap
        -- 说明：容器高度 = 剩余成员总高（= 队尾条底边）；其下 gap 处即脱离条顶边。
        -- top 是条自身顶边口径，不再减自身高。
    else
        x, top = baseX, baseTop - wasOffset
    end
    SetBarPoint(bar, x, top)
    SaveBarPos(bar, key)
end
UICommon.SettleDetachedBar = UICommon.SettleDetachedBar

function UICommon.ExpectedWidth(mainFS, msFS)
    local mw = mainFS:GetStringWidth() or 0
    local sw = (msFS and msFS:GetText() ~= "") and (msFS:GetStringWidth() or 0) or 0
    return math.max(40, mw + sw + 2 + UICommon.PAD * 2)
end

--- r042：创建时按最宽样本文本设定固定尺寸，之后不再随数字变化调整。
-- 注意：原 SizeForText 同时设宽高；r042 拆分时若只设宽度，横条高度会停在极小默认值而不可见。
function UICommon.FixBarWidth(bar, mainFS, msFS, sampleMain, sampleMs, minWidth)
    local oldMain, oldMs = mainFS:GetText(), msFS and msFS:GetText()
    mainFS:SetText(sampleMain)
    if msFS then msFS:SetText(sampleMs) end
    local w = UICommon.ExpectedWidth(mainFS, msFS)
    local mainH = mainFS:GetStringHeight() or 20
    local msH = (msFS and msFS:GetText() ~= "") and (msFS:GetStringHeight() or 0) or 0
    UICommon.FixedWidth[bar] = math.max(minWidth or 40, w)
    bar:SetSize(UICommon.FixedWidth[bar], math.max(20, math.max(mainH, msH) + UICommon.PAD * 2))
    mainFS:SetText(oldMain)
    if msFS then msFS:SetText(oldMs) end
end

--- r042：时长文本组布局——主体 BOTTOMRIGHT、毫秒 BOTTOMLEFT 左移 1px 上移 3px（用户实测锚点）。
-- 依据用户实测：msFS:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", left + mainW - 1, bottom + 3)。
-- 两段宽由 GetStringWidth 实测，整组在宿主内水平居中。
function UICommon.LayoutDurationText(bar, mainFS, msFS)
    local mainW = mainFS:GetStringWidth() or 0
    local mainH = mainFS:GetStringHeight() or 0
    local msW = (msFS and msFS:GetText() ~= "") and (msFS:GetStringWidth() or 0) or 0
    local msH = (msFS and msFS:GetText() ~= "") and (msFS:GetStringHeight() or 0) or 0
    local groupW = mainW + 2 + msW
    local left = (bar:GetWidth() - groupW) / 2
    local bottom = (bar:GetHeight() - math.max(mainH, msH)) / 2

    mainFS:ClearAllPoints()
    mainFS:SetPoint("BOTTOMRIGHT", bar, "BOTTOMLEFT", left + mainW, bottom)

    if msFS then
        msFS:ClearAllPoints()
        msFS:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", left + mainW - 2, bottom + 2)
    end
end

--- r042：面板内时长文本——主体保持原锚点，毫秒按同款偏移（相对主体右下 -1/+3）。
function UICommon.AnchorMsToMain(mainFS, msFS)
    if not msFS then return end
    msFS:ClearAllPoints()
    msFS:SetPoint("BOTTOMLEFT", mainFS, "BOTTOMRIGHT", -2, 2)
end

--- 布局：自动宽高 + 吸附组统一排布（关闭的面板自动替位）
-- 各视图模块通过 UICommon.SetBarLayout(key, fn) 注册自己的尺寸/锚点逻辑。
local barLayouts = {}
function UICommon.SetBarLayout(key, fn) barLayouts[key] = fn end

LayoutBars = function()
    local inInstance = IsInInstance()
    local stack = UICommon.StackCfg()
    -- r065：组缩放不再补偿容器锚点（用户要求缩放不动容器）；成员各自缩放由
    -- ApplyBarAppearance 处理，间距由下方 cursor/ratio 换算保持恒定。
    for key, bar in pairs(UICommon.Bars) do
        if bar and key ~= "flight" then
            UICommon.ApplyBarAppearance(key)
            bar:SetShown(UICommon.PanelCfg(key).enabled ~= false)
        end
    end
    -- r063：统一宽度基准固定为「所有吸附候选横条（STACK_KEYS）」的最大自然屏宽，
    -- 不随当前谁参与吸附而重算。四条横条（含脱离的）始终同宽，避免取消成员后
    -- 吸附组变窄、脱离条保持旧宽造成尺寸不一致。放在 barLayouts 之前，
    -- 让 LayoutDurationText 用最终宽度算文本锚点。
    local globalMaxScreenW = 0
    for _, k in ipairs(UICommon.STACK_KEYS) do
        local b = UICommon.Bars[k]
        if b then
            local w = UICommon.FixedWidth[b] or b:GetWidth() or 0
            globalMaxScreenW = math.max(globalMaxScreenW, w * BarParentRatio(b))
        end
    end
    if globalMaxScreenW > 0 then
        for _, k in ipairs(UICommon.STACK_KEYS) do
            local b = UICommon.Bars[k]
            if b then b:SetWidth(globalMaxScreenW / math.max(0.01, BarParentRatio(b))) end
        end
    end

    for key, fn in pairs(barLayouts) do
        local bar = UICommon.Bars[key]
        if bar and bar:IsShown() then fn(bar, inInstance) end
    end

    -- r060：把指定条从容器移出，按它在容器内的顶边偏移换算回 UIParent 坐标。
    -- 基准取 stack.pos（容器左缘/顶边，与 GetLeft/GetTop 同口径），不依赖
    -- 子帧 GetLeft/GetTop（容器化后那是容器本地坐标）。
    local function DetachBar(bar, key)
        if not bar or bar:GetParent() ~= StackContainer then return end
        local off = stackOffsets[bar] or 0
        local cx, cy = ns.FramePosition.Current(StackContainer)
        local sx = (stack.pos and tonumber(stack.pos.x)) or cx
        local sy = (stack.pos and tonumber(stack.pos.y)) or cy
        bar:SetParent(UIParent)
        stackOffsets[bar] = nil
        -- r062：保留吸附时的统一宽度，不恢复各自 FixedWidth（否则脱离瞬间变窄）
        SetBarPoint(bar, sx, sy - off)
        SaveBarPos(bar, key)
    end

    if stack.enabled then
        local order, gap = stack.order or UICommon.STACK_KEYS, tonumber(stack.gap) or 4
        local members = {}
        for _, k in ipairs(order) do
            local b = UICommon.Bars[k]
            if b and b:IsShown() and stack.members and stack.members[k] == true then
                members[#members + 1] = b
            end
        end

        if #members > 0 then
            -- 组高 = 各条屏幕高 + (n-1)*gap
            local totalH = 0
            for i, b in ipairs(members) do
                totalH = totalH + ScreenHeight(b)
                if i > 1 then totalH = totalH + gap end
            end
            StackContainer:SetSize(globalMaxScreenW, math.max(1, totalH))

            local ax, top
            if stack.pos and tonumber(stack.pos.x) and tonumber(stack.pos.y) then
                ax, top = stack.pos.x, stack.pos.y
                -- r065：缩放不再移动容器锚点（用户要求「缩放不要动容器」）。
                -- 原 scaleChanged 的组中心补偿会 top±组高/2，正是缩放时组位漂移之源。
            else
                if StackContainer:GetParent() == UIParent and StackContainer:GetLeft() then
                    ax, top = ns.FramePosition.Current(StackContainer)
                else
                    ax, top = ns.FramePosition.Current(members[1])
                end
            end
            -- r061：Clamp + 落点统一走 helper；成员相对容器定位，不再各自被钳到边界
            stack.pos = { x = ax, y = top }
            ax, top = ns.FramePosition.Apply(StackContainer, stack.pos)
            stack.pos = { x = ax, y = top }

            -- r062：成员 reparent 到容器 + 纵向相对排布。cursor 是「顶边偏移」，
            -- 必须锚容器 TOPLEFT：锚 BOTTOMLEFT 会让第一条底边贴容器底边、
            -- 后续条全排到容器外（整组偏上，且结算落点压到下一条）。
            -- r065：cursor 是「UIParent 屏幕单位」的顶边偏移，而 SetPoint 的
            -- offset 相对父（容器）口径、会再乘成员自身 scale。故落点须 ÷ratio
            -- 抵消：offset = -cursor/ratio ⇒ 视觉间距恒等于 gap，不随缩放漂移。
            -- stackOffsets 仍存屏幕单位（DetachBar/结算按 stack.pos 同口径换算）。
            local cursor = 0
            for _, b in ipairs(members) do
                if b:GetParent() ~= StackContainer then b:SetParent(StackContainer) end
                b:ClearAllPoints()
                local ratio = math.max(0.01, BarParentRatio(b))
                b:SetPoint("TOPLEFT", StackContainer, "TOPLEFT", 0, -cursor / ratio)
                stackOffsets[b] = cursor
                cursor = cursor + ScreenHeight(b) + gap
            end
        end

        -- 兜底：配置上已脱离但仍挂在容器里的条（设置页直接改 members 时）移出容器
        for k, b in pairs(UICommon.Bars) do
            if b and b:GetParent() == StackContainer
                and (not stack.members or stack.members[k] ~= true) then
                DetachBar(b, k)
            end
        end
    else
        for k, b in pairs(UICommon.Bars) do
            if b and b:GetParent() == StackContainer then DetachBar(b, k) end
        end
        -- r063：宽度已由上方全局基准统一，关闭吸附不再恢复各自 FixedWidth
    end
end
UICommon.LayoutBars = LayoutBars

return UICommon
