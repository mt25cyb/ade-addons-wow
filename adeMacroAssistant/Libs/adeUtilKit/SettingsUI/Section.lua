-- adeUtilKit / SettingsUI/Section.lua — 分组标题与说明行（单功能）
-- 只负责：Subheading（大标题+1px 线）、Note（说明文字，支持函数动态文本）。
-- 依赖 Row 原语（S.AddRow / S.AddRefresh / S.MakeLabel）。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local M = {}
local ROW_H, SUBH_H, NOTE_H = S.ROW_H, S.SUBH_H, S.NOTE_H
local LEFT, RIGHT = S.LEFT, S.RIGHT

function S.Subheading(text)
    local row = S.AddRow(SUBH_H)
    local fs = S.MakeLabel(row, text, LEFT)
    fs:SetFontObject(GameFontNormalLarge)
    fs:SetTextColor(1, 1, 1, 1)
    local line = row:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 0.25)
    line:SetHeight(1)
    line:SetPoint("LEFT", row, "LEFT", LEFT, -10)
    line:SetPoint("RIGHT", row, "RIGHT", -RIGHT, -10)
end

function S.Note(text)
    local row = S.AddRow(NOTE_H)
    local resolved = type(text) == "function" and (text() or "") or text
    local fs = S.MakeLabel(row, resolved, LEFT)
    fs:SetFontObject(GameFontNormalSmall)
    fs:SetTextColor(0.82, 0.82, 0.82, 1)
    fs:SetJustifyV("TOP")
    fs:SetSpacing(2)
    if type(text) == "function" then
        S.AddRefresh(row, function() fs:SetText(text() or "") end)
    end
end

return M
