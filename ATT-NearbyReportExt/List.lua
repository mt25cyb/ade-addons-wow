-- ATT-NearbyReportExt / List.lua — 最近发现清单面板
-- 样式依据：SilverDragon_History/looks/modern.lua:8-24（黑底半透明 + 发丝边 + 28px 标题栏）
-- 控件依据：ScrollTemplates.xml:4（WowScrollBoxList）、MinimalScrollBar.xml:15-22
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
local List = {}
ns.List = List

local L = ns.L
local Data = ns.Data
local InCombatLockdown = InCombatLockdown
local entries = {}
local win
local dataProvider

-- 自动隐藏状态：放在所有函数之前声明，避免 Toggle/Open 在声明前引用而变成全局。
local activeByUser = false
local autoHidden = false
local ShouldAutoHide   -- 前向声明：必须早于 Toggle/Open（415 行）的引用
local pendingTargetMacro   -- 战斗中暂存的 Ctrl+左键目标宏（secure 帧战斗中不可 SetAttribute）

local ROW_H = 36          -- 两行布局（原 26）
local TEXT_H = 9          -- 原 GameFontNormalSmall 约 13px，缩小 1/3
local HEADER_H = 28
local LIST_W, LIST_H = 240, 140   -- 默认宽高 = 最小值（用户要求）
local MIN_W, MIN_H = 240, 140
local BAR_W = 18

local function GetIconAtlas()
    return C_AddOns.GetAddOnMetadata(addonName, "IconAtlas") or "nameplates-icon-elite-silver"
end

--------------------------------------------------------------------------------
-- 行
--------------------------------------------------------------------------------
local function AddLine(frame)
    frame:SetHeight(ROW_H)
    -- 斑马纹背景
    frame.bg = frame:CreateTexture(nil, "BACKGROUND")
    frame.bg:SetAllPoints()
    frame.bg:SetTexture("Interface\\Buttons\\WHITE8X8")

    frame.icon = frame:CreateTexture(nil, "ARTWORK")
    frame.icon:SetSize(24, 24)
    frame.icon:SetPoint("LEFT", 4, 0)
    frame.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    frame.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

    -- 左侧：第一行黄色名称、第二行 ATT 动态色进度（两行紧凑，垂直居中）
    frame.nameText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.nameText:SetPoint("TOPLEFT",  30, -8)
    frame.nameText:SetJustifyH("LEFT")
    frame.nameText:SetTextColor(1, 0.92, 0.25, 1)
    frame.nameText:SetTextHeight(TEXT_H)
    frame.progressText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.progressText:SetPoint("TOPLEFT", 30, -8 - TEXT_H - 1)
    frame.progressText:SetJustifyH("LEFT")
    frame.progressText:SetTextHeight(TEXT_H)

    -- 右侧：第一行发现时间、第二行坐标（两行紧凑居中，间距与左侧一致）
    frame.time = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.time:SetPoint("TOPRIGHT", -6, -8)
    frame.time:SetJustifyH("RIGHT")
    frame.time:SetTextColor(0.75, 0.75, 0.75, 1)
    frame.time:SetTextHeight(TEXT_H)
    frame.coords = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.coords:SetPoint("TOPRIGHT", -6, -8 - TEXT_H - 1)
    frame.coords:SetJustifyH("RIGHT")
    frame.coords:SetTextHeight(TEXT_H)
    for _, fs in ipairs({ frame.nameText, frame.progressText, frame.time, frame.coords }) do
        Data.ApplyFontOutline(fs, "listFontOutline")
    end
end

local function RefreshLine(frame, entry, index)
    frame.entry = entry
    frame.bg:SetVertexColor(0.08, 0.08, 0.08, (index or 0) % 2 == 0 and 0.55 or 0.18)
    if not entry then
        frame.nameText:SetText(""); frame.progressText:SetText("")
        frame.time:SetText(""); frame.coords:SetText("")
        return
    end
    frame.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    frame.nameText:SetText(entry.name)
    frame.progressText:SetText(Data.StatusText(entry) or "")
    frame.time:SetText(date("%H:%M", entry.time or time()))
    frame.coords:SetText(Data.CoordText(entry) or "")
    -- 左键 Pin（OnMouseDown 处理）；Ctrl+左键目标走隐藏 secure 宏按钮。
    -- targetBtn 是 SecureActionButtonTemplate，战斗中 SetAttribute 受保护 → 暂存，脱战补设。
    if win and win.targetBtn then
        local macro = entry.kind == "npc" and entry.name
            and ("/cleartarget \n/targetexact " .. entry.name) or ""
        if InCombatLockdown() then
            pendingTargetMacro = macro
        else
            win.targetBtn:SetAttribute("macrotext", macro)
        end
    end
    frame:SetAttribute("type", "macro")
    frame:SetAttribute("macrotext1", "/click [mod:ctrl] " .. win.targetBtn:GetName())
end

--------------------------------------------------------------------------------
-- 标题栏红按钮（SD 的 128-RedButton 系列）
--------------------------------------------------------------------------------
local function RedButton(parent, mode)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(24, 24)
    btn:SetNormalAtlas("128-RedButton-" .. mode)
    btn:SetPushedAtlas("128-RedButton-" .. mode .. "-Pressed")
    btn:SetDisabledAtlas("128-RedButton-" .. mode .. "-Disabled")
    btn:SetHighlightAtlas("128-RedButton-" .. mode .. "-Highlight", "ADD")
    return btn
end

--------------------------------------------------------------------------------
-- 折叠 / 尺寸 / 增长方向
--------------------------------------------------------------------------------
-- 内容区高度：容器高 = 标题栏高 + 内容区高。内容区高由三态决定：
--   最小化 -> 0（只剩标题栏）
--   动态高度 -> 条目累积高度，上限为设定高度减去标题栏
--   非动态高度 -> 设定高度减去标题栏（固定内容区高）
local function ContentHeight()
    if ns.Setting("listCollapsed") then return 0 end
    local maxContent = math.max((ns.Setting("listHeight") or LIST_H) - HEADER_H, 0)
    if ns.Setting("listDynamicHeight") ~= false then
        return math.min(#entries * ROW_H, maxContent)
    end
    return maxContent
end

-- 位置以「百分比」存储（相对当前屏幕宽高的比例），恢复时按当前分辨率换算：
-- 改了分辨率/UI 缩放后，面板仍停在相同的相对位置，不会跑到屏幕外。
--   listPosDown = down 锚点（面板左上角 A：x 占屏宽比例、y 占屏高比例，y 负 = 距顶）
--   listPosUp   = up   锚点（面板左下角 B）
--   listPos     = 当前生效镜像
-- 恒等：listPosUp.y = listPosDown.y - 高度占屏高比例。
local function GrowUp()
    return ns.Setting("listGrow") == "up"
end

-- 当前屏幕尺寸（region units）：宽取 UIParent:GetWidth()，高用精确 768/effectiveScale。
-- 百分比 = units/屏幕 units，等价于像素/屏幕像素，与 effectiveScale 无关（不受缩放时序影响）。
local function ScreenUnits()
    local scale = (UIParent and UIParent:GetEffectiveScale()) or 1
    local sh = 768 / scale
    local sw = (UIParent and UIParent:GetWidth()) or sh
    return sw, sh
end

local anchorsReady = false

-- 每会话首次：旧存档（绝对 units）一次性转百分比；再以 listPos + 当前方向重建两套。
local function EnsureAnchors()
    if anchorsReady or not win then return end
    anchorsReady = true
    local sw, sh = ScreenUnits()
    if ns.Setting("posUnit") ~= "pct" then
        -- 兼容旧存档：把绝对坐标按当前屏幕换算成百分比，仅转换一次
        ns.WriteSetting("listPos.x", (ns.Setting("listPos.x") or 20) / sw)
        ns.WriteSetting("listPos.y", (ns.Setting("listPos.y") or -100) / sh)
        ns.WriteSetting("posUnit", "pct")
    end
    local hPct = (HEADER_H + ContentHeight()) / sh
    local px = ns.Setting("listPos.x") or 0.01
    local py = ns.Setting("listPos.y") or -0.08
    if GrowUp() then
        ns.WriteSetting("listPosUp.x", px)
        ns.WriteSetting("listPosUp.y", py)
        ns.WriteSetting("listPosDown.x", px)
        ns.WriteSetting("listPosDown.y", py + hPct)
    else
        ns.WriteSetting("listPosDown.x", px)
        ns.WriteSetting("listPosDown.y", py)
        ns.WriteSetting("listPosUp.x", px)
        ns.WriteSetting("listPosUp.y", py - hPct)
    end
end

-- 当前方向锚点坐标（百分比 → 当前屏幕 region units，供 SetPoint 使用）
local function GetAnchor()
    local sw, sh = ScreenUnits()
    if GrowUp() then
        return (ns.Setting("listPosUp.x") or 0.01) * sw, (ns.Setting("listPosUp.y") or -0.125) * sh
    end
    return (ns.Setting("listPosDown.x") or 0.01) * sw, (ns.Setting("listPosDown.y") or -0.08) * sh
end

-- 高度变化后：锚点方向坐标不动，更新「另一方向」+ 镜像（均以百分比存储）。
local function SyncOther(h)
    if not win then return end
    h = h or (HEADER_H + ContentHeight())
    local sw, sh = ScreenUnits()
    if GrowUp() then
        local bx, by = GetAnchor()                 -- 锚 B（up）不动（units）
        ns.WriteSetting("listPosDown.x", bx / sw)
        ns.WriteSetting("listPosDown.y", (by + h) / sh)
        ns.WriteSetting("listPos.x", bx / sw)
        ns.WriteSetting("listPos.y", by / sh)
    else
        local ax, ay = GetAnchor()                 -- 锚 A（down）不动（units）
        ns.WriteSetting("listPosUp.x", ax / sw)
        ns.WriteSetting("listPosUp.y", (ay - h) / sh)
        ns.WriteSetting("listPos.x", ax / sw)
        ns.WriteSetting("listPos.y", ay / sh)
    end
end

-- 拖动 / sizing 结束后，读取 frame 真实位置，转成百分比写入两套。
local function RefreshFromScreen()
    if not win then return end
    local left, top = win:GetLeft(), win:GetTop()
    if not left or not top then return end
    local h = win:GetHeight() or LIST_H
    local sw, sh = ScreenUnits()
    local ax = left / sw                   -- 左上角 x 占屏宽
    local ay = (top - sh) / sh             -- 左上角距顶 占屏高（负）
    ns.WriteSetting("listPosDown.x", ax)
    ns.WriteSetting("listPosDown.y", ay)
    ns.WriteSetting("listPosUp.x", ax)
    ns.WriteSetting("listPosUp.y", ay - h / sh)
    ns.WriteSetting("posUnit", "pct")
end

-- 建立锚点：按当前方向用百分比换算出的 units 锚定（GetAnchor 已转成 units），再同步另一方向。
-- 不做任何 clamp：位置完全由存档决定，拖动与重载必然一致，不会跳位。
local function ApplyAnchor()
    if not win then return end
    EnsureAnchors()
    local ax, ay = GetAnchor()   -- 百分比 → 当前屏幕 units
    win:ClearAllPoints()
    if GrowUp() then
        win:SetPoint("BOTTOMLEFT", UIParent, "TOPLEFT", ax, ay)
    else
        win:SetPoint("TOPLEFT", UIParent, "TOPLEFT", ax, ay)
    end
    SyncOther()
end

function List.ApplyLock()
    if not win then return end
    local locked = ns.Setting("listLock") == true
    win:SetMovable(not locked)
    if win.resize then
        -- 内容区为 0（最小化/空清单）时尺寸手柄无意义，始终隐藏。
        win.resize:SetShown((not locked) and ContentHeight() > 0)
    end
end


-- 应用高度：容器 = 标题栏 + 内容区；内容区为 0 时只剩标题栏。
-- 只 SetHeight + 同步另一方向存储点，绝不 SetPoint 重算位置。
-- 高度基准统一用「逻辑高度」HEADER_H+ContentHeight()，不读 win:GetHeight()——
-- 后者在初始化/折叠瞬间可能被 resize bounds 夹住，导致锚点与存储点不一致。
local function ApplyHeight()
    if not win then return end
    local contentH = ContentHeight()
    local targetH = HEADER_H + contentH
    win:SetHeight(targetH)
    if contentH > 0 then
        win.scroll:Show()
        win.scrollBar:Show()
    else
        win.scroll:Hide()
        win.scrollBar:Hide()
        win.resize:Hide()
    end
    SyncOther(targetH)
    List.ApplyLock()
end

-- 切换增长方向：直接复用已保存的 listPosDown / listPosUp，按新方向锚定（无 clamp，位置不跳）。
function List.ApplyLayout()
    if not win then return end
    ApplyAnchor()
end

-- 拖动 / sizing 结束后：读取真实位置写两套坐标 + 镜像，再归一化锚点。
-- 关键：拖动停止可能落在 sub-pixel 位置（如 X.3），若直接存该值，重载 SetPoint(X.3) 会被
-- WoW 吸附到物理像素网格（X.0）→ 跳 1 像素；吸附后的 X.0 是稳定网格点，所以二次重载不再跳。
-- 修法：先按当前位置 SetPoint 一次，让 WoW 当场吸附，再读回吸附后的坐标存储，
-- 保证「存储值 == 重载后渲染位置」，两者一致就不再跳。
local function SavePos()
    if not win then return end
    local left, top = win:GetLeft(), win:GetTop()
    if not left or not top then return end
    local sw, sh = ScreenUnits()
    win:ClearAllPoints()
    win:SetPoint("TOPLEFT", UIParent, "TOPLEFT", left, top - sh)  -- 触发像素吸附
    RefreshFromScreen()   -- 读吸附后的实际位置转百分比写入两套
    local ax, ay = GetAnchor()   -- 百分比 → units
    ns.WriteSetting("listPos.x", ax / sw)
    ns.WriteSetting("listPos.y", ay / sh)
    ApplyAnchor()
    -- 兜底：个别环境下像素吸附在渲染阶段才最终确定，下一帧再读一次覆盖存储，
    -- 确保存档值恒等于面板最终渲染位置（不影响当前位置，仅更新存储）。
    C_Timer.After(0, function()
        if win then
            RefreshFromScreen()
            local cx, cy = GetAnchor()
            local cw, ch = ScreenUnits()
            ns.WriteSetting("listPos.x", cx / cw)
            ns.WriteSetting("listPos.y", cy / ch)
        end
    end)
end

--------------------------------------------------------------------------------
-- 窗口构建
--------------------------------------------------------------------------------
local function BuildWindow()
    if win then return win end
    win = CreateFrame("Frame", "ATTNearbyReportExtList", UIParent, "BackdropTemplate")
    win:SetSize(ns.Setting("listWidth") or LIST_W, ns.Setting("listHeight") or LIST_H)
    win:SetMovable(true)
    win:SetResizable(true)
    -- 关闭常驻自动贴边：它会在尺寸/位置变化时把面板推回屏幕内并移动锚点角。
    -- 位置完全交给存档（拖动时记录、重载时还原），不做任何 clamp，确保拖动/重载一致不跳。
    win:SetClampedToScreen(false)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function(self)
        if ns.Setting("listLock") == true then return end
        self:StartMoving()
    end)
    win:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- 只记录坐标，不重设位置：任何 SetPoint 重算都会让面板在松手时偏移。
        -- 锚点归一化由 ApplyHeight 显式定位负责，无需在此重锚。
        SavePos()
    end)
    -- SD Modern 样式
    win:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                      edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    win:SetBackdropColor(0, 0, 0, 0.5)
    win:SetBackdropBorderColor(0, 0, 0, 0.5)
    -- 层级对齐 SilverDragon_History：其面板 SilverDragonHistoryFrame 未调用 SetFrameStrata，
    -- 即 CreateFrame 默认的 MEDIUM。此前这里设 DIALOG 导致面板层级过高。
    win:SetFrameStrata("MEDIUM")
    win:Hide()

    -- 标题栏图标（TOC IconAtlas）
    win.icon = win:CreateTexture(nil, "ARTWORK")
    win.icon:SetSize(24, 24)
    win.icon:SetPoint("TOPLEFT", 2, -2)
    win.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    win.icon:SetAtlas(GetIconAtlas())

    win.title = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    win.title:SetJustifyV("MIDDLE")
    win.title:SetJustifyH("CENTER")
    win.title:SetPoint("TOPLEFT", 0, -8)
    win.title:SetPoint("TOPRIGHT", 0, -8)
    win.title:SetText(L.LIST_TITLE)

    -- 右上垃圾桶（清空）；左侧最小化按钮；无关闭按钮
    win.clear = RedButton(win, "Delete")
    win.clear:SetPoint("TOPRIGHT", win, "TOPRIGHT", -2, -2)
    win.clear:SetScript("OnClick", function() List.Clear() end)

    win.collapse = RedButton(win, "Minus")
    win.collapse:SetPoint("TOPRIGHT", win.clear, "TOPLEFT", -2, 0)
    win.collapse:SetScript("OnClick", function()
        ns.WriteSetting("listCollapsed", not ns.Setting("listCollapsed"))
        ApplyHeight()
    end)

    -- 滚动区：右侧留 BAR_W，滚动条在面板内
    local scroll = CreateFrame("Frame", nil, win, "WowScrollBoxList")
    scroll:SetPoint("TOPLEFT", win, "TOPLEFT", 0, -HEADER_H)
    scroll:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -BAR_W, 0)
    win.scroll = scroll

    local bar = CreateFrame("EventFrame", nil, win, "MinimalScrollBar")
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 2, -3)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 2, 3)
    bar:SetHideTrackIfThumbExceedsTrack(true)
    win.scrollBar = bar

    -- 隐藏 secure 按钮：Ctrl+左键目标用（宏 /targetexact 需 protected）
    win.targetBtn = CreateFrame("Button", "ATTNearbyReportExtListTarget", UIParent,
        "SecureActionButtonTemplate")
    win.targetBtn:SetAttribute("type", "macro")
    win.targetBtn:SetAttribute("macrotext", "")
    win.targetBtn:SetSize(1, 1)
    win.targetBtn:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
    win.targetBtn:Hide()

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(ROW_H)
    view:SetElementInitializer("InsecureActionButtonTemplate", function(frame, entry)
        if not frame.initialized then
            AddLine(frame)
            frame:SetScript("OnMouseDown", function(self, button)
                local e = self.entry
                if not e then return end
                if button == "RightButton" then
                    List.Remove(e)
                elseif IsShiftKeyDown() then
                    Data.OpenInATT(e)
                elseif IsControlKeyDown() then
                    return  -- Ctrl+左键由 secure 宏 targetBtn 处理
                else
                    Data.Pin(e)   -- 左键 Pin（用户要求）
                end
            end)
            frame:SetScript("OnEnter", function(self)
                local e = self.entry
                if not e then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(e.name)
                Data.SetTooltip(GameTooltip, e, "list")
                GameTooltip:Show()
            end)
            frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
            frame.initialized = true
        end
        RefreshLine(frame, entry, entry and entry._rowIndex)
    end)
    view:SetPadding(0, 0, 0, 0, 0)
    ScrollUtil.InitScrollBoxListWithScrollBar(scroll, bar, view)
    win.view = view

    -- 右下角尺寸手柄：SilverDragon_History/module.lua:443-460 同款
    -- （OnMouseDown → StartSizing；OnMouseUp → StopMovingOrSizing + 存尺寸）。
    -- 关键：不用 RegisterForDrag（父帧 OnDragStop 的 StopMovingOrSizing 会掐断 sizing）。
    local resize = CreateFrame("Button", nil, win)
    resize:SetSize(16, 16)
    resize:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", 1, -1)
    resize:EnableMouse(true)
    resize:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    resize:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight", "ADD")
    resize:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resize:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        -- 抵消动态高度：按下时固定为当前高度，避免 sizing 中途被 ApplyHeight 覆盖
        win:StartSizing("BOTTOMRIGHT")
    end)
    resize:SetScript("OnMouseUp", function(self, button)
        win:StopMovingOrSizing()
        ns.WriteSetting("listWidth", math.max(win:GetWidth(), MIN_W))
        ns.WriteSetting("listHeight", math.max(win:GetHeight(), MIN_H))
        -- 只记录坐标；定位交给 ApplyHeight 显式完成，避免 sizing 结束时位置被重算。
        SavePos()
        ApplyHeight()
    end)
    win.resize = resize
    -- 高度下限设为标题栏高（而非 MIN_H）：折叠时 SetHeight(HEADER_H) 不会被夹到 MIN_H，
    -- 这样「最小化只剩标题栏」在任何时序下都成立。用户拖拽的实际下限由 OnMouseUp 里
    -- 的 math.max(高度, MIN_H) 保证。
    win:SetResizeBounds(MIN_W, HEADER_H, 800, 1000)

    -- 面板淡出：悬停恢复 1，离开淡回设定值
    win:EnableMouse(true)
    win:SetScript("OnEnter", function(self)
        self.hover = true
        List.ApplyFade()
    end)
    win:SetScript("OnLeave", function(self)
        self.hover = nil
        List.ApplyFade()
    end)

    -- 首次建窗：先把高度定到目标值，再按最终高度建立锚点角，最后 ApplyHeight 同步存储。
    win:SetHeight(HEADER_H + ContentHeight())
    ApplyAnchor()
    ApplyHeight()
    -- 登录初期 UIParent 的缩放/布局可能尚未最终确定：下一帧按已存坐标再锚定一次，
    -- 保证首次进入时锚点角标准、位置与存储一致（否则会「收缩到中间 / 首次切换跳位」）。
    C_Timer.After(0, function()
        if win then ApplyAnchor() end
    end)
    List.ApplyFade()
    return win
end

local TouchUpdate  -- 前向声明：Rebuild 先于此定义，裸调用必须绑定 local 而非全局

local function Rebuild()
    if not dataProvider then dataProvider = CreateDataProvider()
    else dataProvider:Flush() end
    for i = #entries, 1, -1 do
        local e = entries[i]
        e._rowIndex = #entries - i + 1
        dataProvider:Insert(e)
    end
    if win then
        win.scroll:SetDataProvider(dataProvider)
        win.title:SetText(string.format(L.LIST_COUNT, #entries))
        ApplyHeight()
        TouchUpdate()
    end
end

--------------------------------------------------------------------------------
-- 清单持久化：写入 ns.db.list（SavedVariables），重载后由 link 重建 entry。
-- 只存可序列化的标量字段；group（ATT 对象）与 icon 在重载后由 Data.Enrich 补回。
--------------------------------------------------------------------------------
local function SaveList()
    if not ns.db then return end
    local saved = {}
    for i, e in ipairs(entries) do
        saved[i] = {
            link = e.link, uid = e.uid, key = e.key, name = e.name,
            status = e.status, kind = e.kind, mapID = e.mapID,
            worldX = e.worldX, worldY = e.worldY, id = e.id,
            searchLink = e.searchLink, time = e.time,
        }
    end
    ns.db.list = saved
end

local function LoadList()
    if not ns.db or type(ns.db.list) ~= "table" then return end
    for _, saved in ipairs(ns.db.list) do
        if type(saved) == "table" and saved.link then
            local e = Data.ParseLink(saved.link)
            if e then
                -- 覆盖为存档时的原值（ParseLink 的 time 是当前时间）
                for _, k in ipairs({ "uid", "key", "name", "status", "kind", "mapID",
                                     "worldX", "worldY", "id", "searchLink", "time" }) do
                    if saved[k] ~= nil then e[k] = saved[k] end
                end
                entries[#entries + 1] = e
            end
        end
    end
    local max = ns.Setting("listMax") or 50
    while #entries > max do table.remove(entries, 1) end
end

function List.Add(entry)
    if not entry or Data.IsIgnored(entry.key) then return end
    if ns.Setting("listEnabled") == false then return end
    for i, e in ipairs(entries) do
        if e.uid == entry.uid then
            entries[i] = entry
            Rebuild()
            SaveList()
            if ns.Setting("listAutoExpand") and ns.Setting("listCollapsed") then
                ns.WriteSetting("listCollapsed", false)
                ApplyHeight()
            end
            return
        end
    end
    entries[#entries + 1] = entry
    local max = ns.Setting("listMax") or 50
    while #entries > max do table.remove(entries, 1) end
    Rebuild()
    SaveList()
    if ns.Setting("listAutoExpand") and ns.Setting("listCollapsed") then
        ns.WriteSetting("listCollapsed", false)
        ApplyHeight()
    end
end

function List.Remove(entry)
    if not entry then return end
    for i, e in ipairs(entries) do
        if e.key == entry.key or e.uid == entry.uid then
            table.remove(entries, i); Rebuild(); SaveList(); return
        end
    end
end

function List.Clear() wipe(entries); Rebuild(); SaveList() end

local function SaveVisible(shown)
    if ns.db then ns.db.listVisible = shown and true or false end
end

function List.Toggle()
    BuildWindow()
    if win:IsShown() then
        win:Hide()
        activeByUser = false
        autoHidden = false
        SaveVisible(false)
    else
        Rebuild()   -- 打开时用最新 entries 重建 dataProvider（否则 Add 时的 Rebuild 在无 win 下跳过）
        activeByUser = true
        if ShouldAutoHide() then
            autoHidden = true
        else
            win:Show()
            autoHidden = false
        end
        SaveVisible(true)
    end
end

function List.Open()
    BuildWindow()
    Rebuild()
    activeByUser = true
    if ShouldAutoHide() then
        autoHidden = true
    else
        win:Show()
        autoHidden = false
    end
    SaveVisible(true)
end
function List.Close() if win then win:Hide(); activeByUser = false; autoHidden = false; SaveVisible(false) end end

--------------------------------------------------------------------------------
-- 位置锁定 / 战斗隐藏 / 副本隐藏 / 面板淡出
--------------------------------------------------------------------------------
local function InInstance()
    local instanceType = select(2, GetInstanceInfo())
    return instanceType == "party" or instanceType == "raid" or instanceType == "scenario"
end

ShouldAutoHide = function()
    if ns.Setting("listHideInCombat") and InCombatLockdown() then return true end
    if ns.Setting("listHideInInstance") and InInstance() then return true end
    return false
end

-- 自动隐藏只改可见性，不覆盖玩家主动开关（activeByUser）。
local function ApplyAutoHide()
    if not win then return end
    if ShouldAutoHide() then
        if win:IsShown() then
            autoHidden = true
            win:Hide()
        end
    elseif autoHidden and activeByUser then
        -- 取消隐藏条件时恢复显示；若面板从未由用户主动打开则不自动弹出。
        autoHidden = false
        win:Show()
    end
end
List.ApplyAutoHide = ApplyAutoHide

-- 淡出：悬停/更新时 alpha=1，更新后 1 秒淡回设定值；战斗中只 SetAlpha（alpha 不受保护）。
local fadeTimer
function List.ApplyFade()
    if not win then return end
    if not ns.Setting("listFade") then
        if fadeTimer then fadeTimer:Cancel(); fadeTimer = nil end
        win:SetAlpha(1)
        return
    end
    local target = ns.Setting("listFadeAlpha") or 0.4
    if win.hover then
        win:SetAlpha(1)
        return
    end
    win:SetAlpha(1)
    if fadeTimer then fadeTimer:Cancel() end
    fadeTimer = C_Timer.After(1, function()
        fadeTimer = nil
        if win and not win.hover then win:SetAlpha(target) end
    end)
end

TouchUpdate = function()
    if not win then return end
    if ns.Setting("listFade") then List.ApplyFade() end
end
List.TouchUpdate = TouchUpdate

local stateFrame = CreateFrame("Frame")
stateFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
stateFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
stateFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
stateFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
stateFrame:SetScript("OnEvent", function(self, event)
    -- 直接用事件判定战斗态，避免 PLAYER_REGEN_DISABLED 边界 InCombatLockdown() 尚未翻转。
    if event == "PLAYER_REGEN_DISABLED" and ns.Setting("listHideInCombat") and win and win:IsShown() then
        autoHidden = true
        win:Hide()
        return
    end
    ApplyAutoHide()   -- REGEN_ENABLED 时 ShouldAutoHide 为 false，走恢复分支
    List.ApplyLock()
end)

function List.Init()
    LoadList()   -- 重载后恢复上次的清单
    if ns.db and ns.db.listVisible then
        BuildWindow()
        Rebuild()
        activeByUser = true
        if ShouldAutoHide() then
            autoHidden = true
        else
            win:Show()   -- 恢复上次显示状态
            autoHidden = false
        end
    end
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_ENTERING_WORLD" then
            -- UI 缩放/布局在世界加载后最终生效：按已存坐标重锚一次，
            -- 修正登录初期定位（否则首次进入会收缩到中间、首次切换跳位）。
            if win then ApplyAnchor() end
            return
        end
        if event == "PLAYER_REGEN_ENABLED" then
            -- 战斗中暂存的 Ctrl+左键目标宏，脱战后补设到 secure 按钮
            if pendingTargetMacro ~= nil and win and win.targetBtn then
                win.targetBtn:SetAttribute("macrotext", pendingTargetMacro)
                pendingTargetMacro = nil
            end
            if ns.Setting("listAutoShow") then
                BuildWindow()
                activeByUser = true
                ApplyAutoHide()
                if not autoHidden then win:Show() end
            end
        end
    end)
end

return List
