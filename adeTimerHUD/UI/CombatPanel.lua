--[==[ adeTimerHUD / UI/CombatPanel.lua — 战斗计时横条（红条，r045；r046 加图标；r047 由蓝改红）

计时机制见 Modules/Stopwatch.lua 的 combat 状态（参考 Combatter：进战斗从 0 开始、脱战定格）。
外观照绿/黄/蓝三横条：固定宽、拖动、悬停关闭按钮，颜色由 font.combat
与 UICommon.ApplyBarAppearance 的 combat 红色表提供。r046：时间文本左侧加
AdventureMapIcon-MissionCombat 图标，锚点/间距照副本计时面板绿条（22px + 6px）。无详情面板。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon

local bar, icon, mainFS, msFS
local ICON_SIZE, ICON_GAP = 22, 6

local function BuildBar()
    bar = CreateFrame("Frame", "AdeTimerHudCombatBar", UIParent, "BackdropTemplate")
    bar:SetBackdrop(UICommon.PanelBackdrop())
    icon = bar:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetAtlas("AdventureMapIcon-MissionCombat")
    mainFS = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    msFS = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    UICommon.AnchorMsToMain(mainFS, msFS)
    UICommon.ApplyDurationFont(mainFS, msFS, "combat", 20)
    -- 固定宽高：最宽样本 + 图标/间距（与绿条同款预留），数字变化不再调宽
    UICommon.FixBarWidth(bar, mainFS, msFS, "00:00:00", ".000", 150)
    UICommon.FixedWidth[bar] = UICommon.FixedWidth[bar] + ICON_SIZE + ICON_GAP
    bar:SetWidth(UICommon.FixedWidth[bar])
    bar:SetScript("OnMouseUp", function(self)
        if self.__wasDragged then self.__wasDragged = false end
    end)
    UICommon.MakeDraggable(bar, "combat")
    UICommon.AddCloseButton(bar, "combat")
    bar:Hide()
    UICommon.Bars.combat = bar
    UICommon.ApplyBarPos(bar, "combat")

    UICommon.SetBarLayout("combat", function()
        icon:ClearAllPoints()
        icon:SetPoint("LEFT", bar, "LEFT", UICommon.PAD, 0)
        mainFS:ClearAllPoints()
        mainFS:SetPoint("LEFT", icon, "RIGHT", ICON_GAP, 0)
    end)
end

local M = {}
function M.Build() BuildBar() end

function M.ApplyFonts()
    if bar then UICommon.ApplyDurationFont(mainFS, msFS, "combat", 20) end
end

function M.Update()
    if not bar or not bar:IsShown() then return end
    UICommon.SetDuration(mainFS, msFS, ns.Stopwatch.CombatElapsed(), "combat")
end

ns.UI_CombatPanel = M
return M
