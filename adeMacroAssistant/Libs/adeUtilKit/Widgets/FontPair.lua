-- adeUtilKit / Widgets/FontPair.lua — 字体双下拉组合（消费 Dropdown 原语）
-- 「<字体下拉> <描边下拉>」共用一列，占 FontRows 的 3 份宽。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local ROW_H = S.ROW_H
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW

function S.FontPair(spec)
    local row = RowFor(spec, ROW_H)
    local colX, colW = ColX(spec), ColW(spec)
    local gap = 8
    local eachW = math.floor((colW - gap) / 2)
    S._MakeDropdown(row, colX, eachW, spec.face, nil)
    S._MakeDropdown(row, colX + eachW + gap, colW - eachW - gap, spec.outline, nil)
end

return S
