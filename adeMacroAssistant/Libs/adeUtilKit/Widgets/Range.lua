-- adeUtilKit / Widgets/Range.lua — 原生 MinimalSliderWithSteppersTemplate 滑动条。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local ROW_H, SLIDER_H = S.ROW_H, S.SLIDER_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRow, AddRefresh = S.AddRow, S.AddRefresh
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW
local FormatValue = S.FormatValue

--- 滑动条：默认「标题 + 滑动条 + 编辑框」同一行；sliderLayout="stacked" 保留两行。
function S.Range(spec)
    local inline = spec.sliderLayout ~= "stacked"
    local row = RowFor(spec, inline and ROW_H or SLIDER_H)
    local colX, colW = ColX(spec), ColW(spec)
    local label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetJustifyH("LEFT")
    label:SetText(spec.label or "")

    local slider = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
    slider:SetHeight(20)
    local box = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    box:SetSize(36, 20)
    box:SetAutoFocus(false)
    box:SetJustifyH("CENTER")
    box:SetMaxLetters(8)
    -- 值编辑框字号 12→10（NumberFont_Shadow_Small 无更小 FontObject，
    -- 用 SetFont 保留 ARIALN 字体；阴影换 OUTLINE，SetFont 不支持阴影）。
    box:SetFont("Fonts\\ARIALN.TTF", 10, "OUTLINE")

    if inline then
        local labelW = math.min(96, math.floor(colW * 0.34))
        label:SetPoint("LEFT", row, "LEFT", colX, 0)
        label:SetWidth(labelW)
        slider:SetPoint("LEFT", row, "LEFT", colX + labelW + 6, 0)
        slider:SetPoint("RIGHT", row, "LEFT", colX + colW - 44, 0)
        box:SetPoint("LEFT", row, "LEFT", colX + colW - 36, 0)
    else
        label:SetPoint("TOPLEFT", row, "TOPLEFT", colX, -2)
        label:SetPoint("TOPRIGHT", row, "TOPLEFT", colX + colW, -2)
        slider:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", colX + 4, 4)
        slider:SetPoint("RIGHT", row, "LEFT", colX + colW - 36, 0)
        box:SetPoint("LEFT", slider, "RIGHT", 10, 0)
    end

    local function Current()
        local v
        if spec.get ~= nil then v = spec.get() else v = ReadPath(spec.key) end
        return tonumber(v) or spec.min
    end
    local function Write(v)
        local value = math.max(spec.min, math.min(spec.max, tonumber(v) or spec.min))
        if spec.set then spec.set(value) else SetValue(spec.key, value) end
    end
    local steps = math.max(1, math.floor((spec.max - spec.min) / spec.step))
    slider:Init(Current(), spec.min, spec.max, steps)
    slider:RegisterCallback("OnValueChanged", function(_, newValue)
        local value = tonumber(newValue) or spec.min
        if not box:HasFocus() then box:SetText(FormatValue(value, spec.step)) end
        Write(value)
    end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self)
        self:SetText(FormatValue(Current(), spec.step))
        self:ClearFocus()
    end)
    box:SetScript("OnEditFocusLost", function(self)
        local raw = tonumber(self:GetText())
        if raw then Write(raw) end
        self:SetText(FormatValue(Current(), spec.step))
    end)
    AddRefresh(row, function()
        local disabled = spec.disabled and spec.disabled() == true
        slider:SetEnabled(not disabled)
        box:SetEnabled(not disabled)
        label:SetFontObject(disabled and GameFontDisable or GameFontNormal)
        box:SetText(FormatValue(Current(), spec.step))
    end)
end
