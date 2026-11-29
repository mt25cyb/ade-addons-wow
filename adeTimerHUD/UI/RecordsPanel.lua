--[==[ adeTimerHUD / UI/RecordsPanel.lua — 记录面板

从原 Modules/TimerUI.lua（r039）拆分（r040）。20 行滚动列表、频道发送、改名、数据回调。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon
local L = ns.L or {}
local GOLD = UICommon.GOLD

local ROW_H = 20
local recordPanel, recordRows, recScroll, recContent, recEmpty, pendIdx
local whisperBox, renameBox
local UpdateScrollHeight

local function RefreshRecords()
    if not recordRows then return end
    local recs = ns.Stopwatch.GetRecords()
    local count = 0
    for i, rec in ipairs(recs) do
        if i <= 20 then
            local r = recordRows[i]
            r.frame:Show(); r.seq:SetText(i .. "."); r.date:SetText(rec.date or "")
            r.time:SetText(ns.DurationFormat.Text(rec.time, false, false)); r.label:SetText(rec.label)
            count = i
        end
    end
    for i = count + 1, 20 do recordRows[i].frame:Hide() end
    if recEmpty then recEmpty:SetShown(#recs == 0) end
    if UpdateScrollHeight then UpdateScrollHeight() end
    if recScroll then recScroll:SetVerticalScroll(0) end
    pendIdx = nil
end

local function CreateRecordRow(i)
    local row = CreateFrame("Frame", nil, recContent, "BackdropTemplate")
    row:SetPoint("TOPLEFT", recContent, "TOPLEFT", 0, -((i - 1) * ROW_H))
    row:SetPoint("TOPRIGHT", recContent, "TOPRIGHT", 0, -((i - 1) * ROW_H))
    row:SetHeight(ROW_H)
    row:EnableMouse(true)
    row:SetScript("OnMouseUp", function()
        pendIdx = i
        for j = 1, 20 do
            if recordRows[j] then
                recordRows[j].frame:SetBackdropBorderColor(j == i and GOLD[1] or 0, j == i and GOLD[2] or 0,
                    j == i and GOLD[3] or 0, j == i and 0.95 or 0)
            end
        end
    end)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8",
        tile = true, tileSize = 8, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    if i % 2 == 1 then row:SetBackdropColor(1, 1, 1, 0.07) else row:SetBackdropColor(0, 0, 0, 0.22) end
    row:SetBackdropBorderColor(0, 0, 0, 0)
    local function NewFS(x, width, color)
        local f = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f:SetPoint("LEFT", x, 0); f:SetWidth(width); f:SetJustifyH("LEFT")
        f:SetTextColor(color[1], color[2], color[3]); f:SetWordWrap(false)
        return f
    end
    local seq = NewFS(6, 28, { 0.75, 0.75, 0.75 })
    local dt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dt:SetPoint("LEFT", seq, "RIGHT", 4, 0); dt:SetWidth(92); dt:SetJustifyH("LEFT")  -- r048：四位年日期
    dt:SetTextColor(0.85, 0.85, 0.85); dt:SetWordWrap(false)
    local tm = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tm:SetPoint("LEFT", dt, "RIGHT", 8, 0); tm:SetJustifyH("LEFT")
    tm:SetTextColor(GOLD[1], GOLD[2], GOLD[3]); tm:SetWordWrap(false)
    local del = CreateFrame("Button", nil, row, "BackdropTemplate")
    del:SetSize(16, 16); del:SetPoint("RIGHT", -4, 0)
    del:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8",
        tile = true, tileSize = 8, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    del:SetBackdropColor(0.3, 0.08, 0.08, 0.85); del:SetBackdropBorderColor(1, 0.4, 0.4, 0.7)
    local x = del:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    x:SetPoint("CENTER", 0, -1); x:SetText("×"); x:SetTextColor(1, 0.6, 0.6)
    del:SetScript("OnClick", function() ns.Stopwatch.DeleteRecord(i); RefreshRecords() end)
    local lab = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lab:SetPoint("LEFT", tm, "RIGHT", 10, 0); lab:SetPoint("RIGHT", del, "LEFT", -6, 0)
    lab:SetJustifyH("LEFT"); lab:SetTextColor(1, 1, 1); lab:SetWordWrap(false)
    return { frame = row, seq = seq, label = lab, time = tm, date = dt }
end

local function SendRecord(idx, channel, target)
    local rec = ns.Stopwatch.GetRecords()[idx]
    if not rec then return end
    local line = string.format("%d. %s %s %s", idx, rec.date or "",
        ns.DurationFormat.Text(rec.time, false, false), rec.label or "")
    C_ChatInfo.SendChatMessage(line, channel, nil, target)
    pendIdx = nil
end

local function Build()
    recordPanel = CreateFrame("Frame", "AdeTimerHudRecordPanel", UIParent, "BackdropTemplate")
    -- r041：加宽至 560，容纳标题+空白+改名+其余按钮+关闭按钮同一行（对齐 MiniTimer）
    recordPanel:SetSize(560, 268)
    recordPanel:SetBackdrop(UICommon.DialogBackdrop())
    UICommon.ApplyPanelColors(recordPanel)
    recordPanel:SetFrameStrata("DIALOG")
    recordPanel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    recordPanel:SetMovable(true)
    recordPanel:EnableMouse(true)
    recordPanel:RegisterForDrag("LeftButton")
    recordPanel:SetScript("OnDragStart", function(self) ns.FramePosition.BeginDrag(self) end)
    recordPanel:SetScript("OnDragStop", function(self) ns.FramePosition.FinishDrag(self) end)
    recordPanel:Hide()

    -- r041：标题 + 空白 + 改名 + 其余按钮，全部同一行（对齐 MiniTimer recordsPanel 布局）
    local title = recordPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("TOPLEFT", 10, -8)
    title:SetFont("Fonts\\ARKai_T.TTF", 14, "OUTLINE")
    title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    title:SetText(L.RECENT or "Recent Records")

    -- 按钮从左到右：改名 → 说 → 喊 → 队伍 → 公会 → 密语 → 清空；关闭按钮固定最右
    local buttons = {
        { L.RENAME or "Rename", "RENAME" }, { L.SAY or "Say", "SAY" }, { L.YELL or "Yell", "YELL" },
        { L.PARTY or "Party", "PARTY" }, { L.GUILD or "Guild", "GUILD" }, { L.WHISPER or "Whisper", "WHISPER" },
    }
    local x = 104
    for _, def in ipairs(buttons) do
        local b = CreateFrame("Button", nil, recordPanel, "UIPanelButtonTemplate")
        b:SetSize(44, 20)
        b:SetPoint("TOPLEFT", recordPanel, "TOPLEFT", x, -6)
        b:SetText(def[1])  -- r042：r041 重构时漏设文本，六个按钮变空框
        x = x + 48
        local capture = def
        b:SetScript("OnClick", function()
            if not pendIdx then
                DEFAULT_CHAT_FRAME:AddMessage(L.NEED_SELECT or "Select a record first.")
                return
            end
            if capture[2] == "WHISPER" then
                whisperBox:Show(); whisperBox:SetFocus()
            elseif capture[2] == "RENAME" then
                renameBox:SetText(ns.Stopwatch.GetRecords()[pendIdx].label or "")
                renameBox:Show(); renameBox:SetFocus()
            else
                SendRecord(pendIdx, capture[2])
            end
        end)
    end
    local clear = CreateFrame("Button", nil, recordPanel, "UIPanelButtonTemplate")
    clear:SetSize(46, 20); clear:SetPoint("TOPLEFT", recordPanel, "TOPLEFT", x, -6)
    clear:SetText(L.CLEAR or "Clear")
    clear:SetScript("OnClick", function() ns.Stopwatch.ClearRecords(); RefreshRecords() end)
    UICommon.AddPanelCloseButton(recordPanel)

    local function MakeInput()
        local eb = CreateFrame("EditBox", nil, recordPanel, "InputBoxTemplate")
        eb:SetSize(190, 22); eb:SetPoint("BOTTOM", recordPanel, "TOP", 0, 4)
        eb:SetAutoFocus(false); eb:Hide()
        return eb
    end
    whisperBox = MakeInput()
    whisperBox:SetScript("OnEnterPressed", function(self)
        if pendIdx then SendRecord(pendIdx, "WHISPER", self:GetText()) end
        self:SetText(""); self:Hide()
    end)
    whisperBox:SetScript("OnEscapePressed", function(self) self:SetText(""); self:Hide() end)
    renameBox = MakeInput()
    renameBox:SetScript("OnEnterPressed", function(self)
        if pendIdx then ns.Stopwatch.RenameRecord(pendIdx, self:GetText()) end
        self:SetText(""); self:Hide(); RefreshRecords()
    end)
    renameBox:SetScript("OnEscapePressed", function(self) self:SetText(""); self:Hide() end)

    recScroll = CreateFrame("ScrollFrame", nil, recordPanel, "ScrollFrameTemplate", {
        scrollBarX = 8, scrollBarTopY = -2, scrollBarBottomY = 4, scrollBarHideIfUnscrollable = true,
    })
    recScroll:SetPoint("TOPLEFT", recordPanel, "TOPLEFT", 10, -30)
    recScroll:SetPoint("BOTTOMRIGHT", recordPanel, "BOTTOMRIGHT", -24, 6)
    ScrollUtil.InitScrollFrameWithScrollBar(recScroll, recScroll.ScrollBar)
    recContent = CreateFrame("Frame", nil, recScroll)
    recContent:SetWidth(recordPanel:GetWidth() - 40)
    recScroll:SetScrollChild(recContent)
    -- r042：内容高度按实际条目数动态——不超出可视区时滚动条自动隐藏
    UpdateScrollHeight = function()
        local visibleH = recScroll:GetHeight() or 200
        local count = math.min(20, #ns.Stopwatch.GetRecords())
        recContent:SetHeight(math.max(visibleH, count * ROW_H))
    end
    recScroll:SetScript("OnSizeChanged", UpdateScrollHeight)
    UpdateScrollHeight()
    recordRows = {}
    for i = 1, 20 do recordRows[i] = CreateRecordRow(i); recordRows[i].frame:Hide() end
    recEmpty = recordPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    recEmpty:SetPoint("CENTER", recordPanel, "CENTER", -8, -90)
    recEmpty:SetTextColor(0.6, 0.6, 0.6); recEmpty:SetText(L.EMPTY or "No records")

    ns.Stopwatch.SetRecordsChanged(RefreshRecords)
end

local M = {}
M.Build = Build
M.Refresh = RefreshRecords
function M.Toggle()
    if not recordPanel then return end
    if recordPanel:IsShown() then
        recordPanel:Hide()
    else
        RefreshRecords()
        local kit = ns.UIKit or (GetBlizzOptionsFrame and GetBlizzOptionsFrame("ade_UIKit", true))
        if kit and kit.HideContextMenu then kit.HideContextMenu() end
        recordPanel:Show()
    end
end
ns.UI_RecordsPanel = M
return M
