-- adeUtilKit / Widgets/SideBySide.lua — 多控件同行并排布局。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local AddRow = S.AddRow
local ROW_H, SLIDER_H = S.ROW_H, S.SLIDER_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W

--- 多控件同行并排：spec.kind → 工厂；weights 缺省时等分。
local FACTORIES = {
    Toggle = S.Toggle,
    Select = S.Select,
    FontPair = S.FontPair,
    Range = S.Range,
    Edit = S.Edit,
    Color = S.Color,
    ToggleColor = S.ToggleColor,
}

--- 同行按钮：S.Execute 会自建行，不能并排；这里用 layout row + _MakeButton。
local function SideExecute(spec)
    local btn = S._MakeButton(spec.layout.row, spec.label, spec.layout.x, spec.layout.w)
    btn:SetScript("OnClick", function() if spec.onClick then spec.onClick() end end)
end
FACTORIES.Execute = SideExecute

function S.SideBySide(specs, weights)
    local n = #specs
    local gap = 28
    local avail = WIN_W - 28 - LEFT - RIGHT - gap * (n - 1)
    local total = 0
    for _, w in ipairs(weights or {}) do total = total + w end
    if total == 0 then weights = {}; for i = 1, n do weights[i] = 1 end; total = n end
    local row = AddRow(SLIDER_H)
    local x = LEFT
    for i, spec in ipairs(specs) do
        local w = math.floor(avail * (weights[i] or 1) / total)
        spec.layout = { row = row, x = x, w = w }
        local factory = FACTORIES[spec.kind]
        if factory then factory(spec) end
        spec.layout = nil
        x = x + w + gap
    end
    local h = ROW_H
    for _, spec in ipairs(specs) do
        if spec.kind == "Range" and spec.sliderLayout == "stacked" then h = SLIDER_H end
    end
    row:SetHeight(h)
end
