-- adeUtilKit / SettingsUI/Row.lua — 行创建、刷新登记与分组标题/说明行。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local S = _G.ADE_TimePanel.SettingsUI
local ROW_H, SUBH_H, NOTE_H = S.ROW_H, S.SUBH_H, S.NOTE_H
local LEFT, RIGHT = S.LEFT, S.RIGHT

function S.AddRow(height)
    local row = CreateFrame("Frame", nil, S.content)
    row:SetHeight(height or ROW_H)
    row.Refreshes = {}
    S.rows[#S.rows + 1] = row
    return row
end

--- 把控件刷新回调登记到行（同行多控件时逐个累加，不互相覆盖）。
function S.AddRefresh(row, fn)
    row.Refreshes[#row.Refreshes + 1] = fn
end

--- 行内布局：layout = { row = frame, x = 起点, w = 宽度 }；缺省时独占一行。
function S.RowFor(spec, height)
    if spec.layout and spec.layout.row then return spec.layout.row end
    return S.AddRow(height)
end

function S.ColX(spec) return spec.layout and spec.layout.x or LEFT end

function S.ColW(spec)
    if spec.layout and spec.layout.w then return spec.layout.w end
    return S.WIN_W - 28 - LEFT - RIGHT
end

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
    local fs = S.MakeLabel(row, text, LEFT)
    fs:SetFontObject(GameFontNormalSmall)
    fs:SetTextColor(0.82, 0.82, 0.82, 1)
    fs:SetJustifyV("TOP")
    fs:SetSpacing(2)
end
