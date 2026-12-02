-- adeUtilKit / Widgets/Button.lua — 原生按钮与按钮行。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.ADE_TimePanel or {}
local S = ns.SettingsUI
local AddRow = S.AddRow
local ROW_H = S.ROW_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W

function S._MakeButton(row, label, x, width)
    local btn = CreateFrame("Button", nil, row, "UIPanelButtonNoTooltipTemplate")
    btn:SetSize(width, 24)
    btn:SetPoint("LEFT", row, "LEFT", x, 0)
    btn:SetText(label or "")
    return btn
end

function S.Execute(spec)
    local row = AddRow(ROW_H)
    local btn = S._MakeButton(row, spec.label, LEFT, 240)
    btn:SetScript("OnClick", function() if spec.onClick then spec.onClick() end end)
end

--- 多个执行按钮同行并排等宽。
function S.ExecuteRow(specs)
    local row = AddRow(ROW_H)
    local n = #specs
    local gap = 16
    local avail = (WIN_W - 28) - LEFT - RIGHT * 2
    local btnW = math.floor((avail - gap * (n - 1)) / n)
    local x = LEFT
    for _, spec in ipairs(specs) do
        local btn = S._MakeButton(row, spec.label, x, btnW)
        btn:SetScript("OnClick", function() if spec.onClick then spec.onClick() end end)
        x = x + btnW + gap
    end
end
