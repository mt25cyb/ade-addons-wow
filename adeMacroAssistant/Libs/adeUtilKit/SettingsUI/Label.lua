-- adeUtilKit / SettingsUI/Label.lua — 行内标签文本工厂。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local S = _G.adeMacroAssistant.SettingsUI
local LEFT, RIGHT = S.LEFT, S.RIGHT

function S.MakeLabel(row, text, x, width)
    local fs = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs:SetPoint("LEFT", row, "LEFT", x or LEFT, 0)
    if width then fs:SetWidth(width) else fs:SetPoint("RIGHT", row, "RIGHT", -RIGHT, 0) end
    fs:SetJustifyH("LEFT")
    fs:SetText(text or "")
    return fs
end
