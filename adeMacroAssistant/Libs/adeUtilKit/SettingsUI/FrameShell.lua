-- adeUtilKit / SettingsUI/FrameShell.lua — 设置窗口外壳原语（单功能）
-- 只负责：建窗（尺寸/Backdrop/DIALOG/SetToplevel）、拖动、标题栏、关闭按钮。
-- 不负责滚动内容与页面生命周期（由 ScrollContent / Window 组合消费）。
-- 依据：SetToplevel 防多窗层级穿透 —— _temp/_Mili's_UI_Package/MiliUI/Libs/MiliUIWidgets/Widgets.lua:838-847；
--       Frame:SetToplevel —— _2-1_Widget_API.md:899。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local M = {}
S.FrameShell = M

local WIN_W, WIN_H = S.WIN_W, S.WIN_H
local TITLE_H = 30
M.TITLE_H = TITLE_H

--- 建窗外壳。
---@param spec table {name, addonName, onDragStart, onDragStop}
---@return Frame frame
function M.Create(spec)
    local frame = CreateFrame("Frame", spec.name, UIParent, "BackdropTemplate")
    frame:SetSize(WIN_W, WIN_H)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    frame:SetBackdropColor(0.08, 0.08, 0.08, 0.8)
    -- 整窗连子孙扁平化：多窗叠放时只按整窗前后，子控件不交错穿透。
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        if spec.onDragStart then spec.onDragStart(self) else self:StartMoving() end
    end)
    frame:SetScript("OnDragStop", function(self)
        if spec.onDragStop then spec.onDragStop(self) else self:StopMovingOrSizing() end
    end)

    -- 标题栏（统一规则）：白8x8 底 + 元数据图标/标题 + 关闭按钮。
    local titleBar = frame:CreateTexture(nil, "BACKGROUND")
    titleBar:SetTexture("Interface\\Buttons\\WHITE8X8")
    titleBar:SetVertexColor(0.03, 0.03, 0.03, 0.4)
    titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
    titleBar:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -4, -TITLE_H)

    if spec.addonName and ns.Metadata then
        local iconText, metaTitle = ns.Metadata.Title(spec.addonName)
        local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        title:SetPoint("LEFT", titleBar, "LEFT", 4, 0)
        title:SetText((iconText or "") .. (metaTitle or ""))
    end

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("RIGHT", titleBar, "RIGHT", 0, 0)
    close:SetScript("OnClick", function() frame:Hide() end)

    frame:Hide()
    tinsert(UISpecialFrames, frame:GetName())
    return frame
end

return M
