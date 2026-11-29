--[==[ adeTimerHUD / UI/DungeonPanel.lua — 副本自动计时 + 首领计时（绿条）

从原 Modules/TimerUI.lua（r039）拆分（r040）。读 Stopwatch 的 dungeon/boss 独立状态。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon
local PAD = UICommon.PAD

local greenBar, greenDungeonIcon, greenDungeonMain, greenDungeonMs
local greenBossIcon, greenBossMain, greenBossMs

local function Build()
    greenBar = CreateFrame("Frame", "AdeTimerHudGreenBar", UIParent, "BackdropTemplate")
    greenBar:SetBackdrop(UICommon.PanelBackdrop())
    greenDungeonIcon = greenBar:CreateTexture(nil, "ARTWORK")
    greenDungeonIcon:SetSize(22, 22)
    greenDungeonIcon:SetAtlas("poi-nzothvision")
    greenBossIcon = greenBar:CreateTexture(nil, "ARTWORK")
    greenBossIcon:SetSize(22, 22)
    greenBossIcon:SetAtlas("DungeonSkull")
    greenDungeonMain = greenBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    greenDungeonMs = greenBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    UICommon.AnchorMsToMain(greenDungeonMain, greenDungeonMs)
    greenBossMain = greenBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    greenBossMs = greenBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    UICommon.AnchorMsToMain(greenBossMain, greenBossMs)
    UICommon.ApplyDurationFont(greenDungeonMain, greenDungeonMs, "dungeon", 20)
    UICommon.ApplyDurationFont(greenBossMain, greenBossMs, "boss", 20)
    -- r042：绿条固定宽度，按最宽样本预留（图标 22 + gap 6 + 文本 + PAD*2）
    local oldD, oldDM = greenDungeonMain:GetText(), greenDungeonMs:GetText()
    local oldB, oldBM = greenBossMain:GetText(), greenBossMs:GetText()
    greenDungeonMain:SetText("00:00:00"); greenDungeonMs:SetText(".000")
    greenBossMain:SetText("00:00:00"); greenBossMs:SetText(".000")
    local sampleW = math.max(greenDungeonMain:GetStringWidth() + greenDungeonMs:GetStringWidth(),
        greenBossMain:GetStringWidth() + greenBossMs:GetStringWidth())
    UICommon.FixedWidth[greenBar] = math.max(150, 22 + 6 + sampleW + 2 + PAD * 2)
    greenBar:SetWidth(UICommon.FixedWidth[greenBar])
    greenDungeonMain:SetText(oldD); greenDungeonMs:SetText(oldDM)
    greenBossMain:SetText(oldB); greenBossMs:SetText(oldBM)
    UICommon.MakeDraggable(greenBar, "dungeon")
    UICommon.AddCloseButton(greenBar, "dungeon")
    greenBar:Hide()
    UICommon.Bars.dungeon = greenBar
    UICommon.ApplyBarPos(greenBar, "dungeon")

    UICommon.SetBarLayout("dungeon", function(_, inInstance)
        local showBoss = inInstance and UICommon.TimerSettings().autoBoss ~= false
        greenBossIcon:SetShown(showBoss)
        greenBossMain:SetShown(showBoss)
        greenBossMs:SetShown(showBoss)
        local rows = showBoss and 2 or 1
        local rowH = 26
        local gap = 6
        -- r042：宽度创建时已固定，这里只按显示行数调整高度
        local h = rows * rowH + PAD * 2
        greenBar:SetHeight(h)
        -- r066：文本锚到图标的 RIGHT（垂直中心），不能再加 ±rowH/2——
        -- 图标自身已相对条中心偏移 ±rowH/2，文本再偏一次会与图标错开一行。
        greenDungeonIcon:SetPoint("LEFT", greenBar, "LEFT", PAD, (rows == 2 and rowH / 2 or 0))
        greenDungeonMain:SetPoint("LEFT", greenDungeonIcon, "RIGHT", gap, 0)
        if showBoss then
            greenBossIcon:SetPoint("LEFT", greenBar, "LEFT", PAD, -rowH / 2)
            greenBossMain:SetPoint("LEFT", greenBossIcon, "RIGHT", gap, 0)
        end
    end)
end

local M = {}
function M.Build() Build() end
function M.ApplyFonts()
    if greenBar then
        UICommon.ApplyDurationFont(greenDungeonMain, greenDungeonMs, "dungeon", 20)
        UICommon.ApplyDurationFont(greenBossMain, greenBossMs, "boss", 20)
    end
end
function M.Update()
    if not (greenBar and greenBar:IsShown()) then return end
    UICommon.SetDuration(greenDungeonMain, greenDungeonMs, ns.Stopwatch.DungeonElapsed(), "dungeon")
    UICommon.SetDuration(greenBossMain, greenBossMs, ns.Stopwatch.BossElapsed(), "dungeon")
end
ns.UI_DungeonPanel = M
return M
