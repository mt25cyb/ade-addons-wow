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
local function ApplyAnchor()
    if not win then return end
    local px = ns.Setting("listPos.x")
    local py = ns.Setting("listPos.y")
    win:ClearAllPoints()
    if ns.Setting("listGrow") == "up" then
        win:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", px or 20, py or 100)
    else
        win:SetPoint("TOPLEFT", UIParent, "TOPLEFT", px or 20, py or -100)
    end
end

local function ApplyCollapsed()
    if not win then return end
    if ns.Setting("listCollapsed") then
        win.scroll:Hide()
        win.scrollBar:Hide()
        win.resize:Hide()
        win:SetHeight(HEADER_H)
    else
        win.scroll:Show()
        win.scrollBar:Show()
        win.resize:Show()
        -- 动态高度：依条目累积高度显示，上限为用户调整后的高度（listHeight）
        if ns.Setting("listDynamicHeight") ~= false then
            local contentH = #entries * ROW_H + HEADER_H
            local maxH = math.max(ns.Setting("listHeight") or LIST_H, MIN_H)
            win:SetHeight(math.min(math.max(contentH, HEADER_H + ROW_H), maxH))
        else
            win:SetHeight(math.max(ns.Setting("listHeight") or LIST_H, MIN_H))
        end
    end
end

local function SavePos()
    if not win then return end
    local _, _, _, x, y = win:GetPoint()
    ns.WriteSetting("listPos.x", x)
    ns.WriteSetting("listPos.y", y)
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
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function(self) self:StartMoving() end)
    win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); SavePos() end)
    -- SD Modern 样式
    win:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                      edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    win:SetBackdropColor(0, 0, 0, 0.5)
    win:SetBackdropBorderColor(0, 0, 0, 0.5)
    win:SetFrameStrata("DIALOG")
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
        ApplyCollapsed()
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
        -- 抵消动态高度：按下时固定为当前高度，避免 sizing 中途被 ApplyCollapsed 覆盖
        win:StartSizing("BOTTOMRIGHT")
    end)
    resize:SetScript("OnMouseUp", function(self, button)
        win:StopMovingOrSizing()
        ns.WriteSetting("listWidth", math.max(win:GetWidth(), MIN_W))
        ns.WriteSetting("listHeight", math.max(win:GetHeight(), MIN_H))
    end)
    win.resize = resize
    win:SetResizeBounds(MIN_W, MIN_H, 800, 1000)

    -- 恢复位置与增长方向
    ApplyAnchor()
    ApplyCollapsed()
    return win
end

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
        ApplyCollapsed()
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
                ApplyCollapsed()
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
        ApplyCollapsed()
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
        SaveVisible(false)
    else
        Rebuild()   -- 打开时用最新 entries 重建 dataProvider（否则 Add 时的 Rebuild 在无 win 下跳过）
        win:Show()
        SaveVisible(true)
    end
end

function List.Open()
    BuildWindow()
    Rebuild()
    win:Show()
    SaveVisible(true)
end
function List.Close() if win then win:Hide(); SaveVisible(false) end end

function List.Init()
    LoadList()   -- 重载后恢复上次的清单
    if ns.db and ns.db.listVisible then
        BuildWindow()
        Rebuild()
        win:Show()   -- 恢复上次显示状态
    end
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_ENABLED" then
            -- 战斗中暂存的 Ctrl+左键目标宏，脱战后补设到 secure 按钮
            if pendingTargetMacro ~= nil and win and win.targetBtn then
                win.targetBtn:SetAttribute("macrotext", pendingTargetMacro)
                pendingTargetMacro = nil
            end
            if ns.Setting("listAutoShow") then
                BuildWindow():Show()
            end
        end
    end)
end

return List
