-- adeUtilKit / SettingsUI/Row.lua — 行原语（单功能）
-- 只负责：AddRow / AddRefresh / RowFor / ColX / ColW；分组标题与说明行见 Section.lua。
local S = _G.adeMacroAssistant.SettingsUI
local ROW_H = S.ROW_H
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
