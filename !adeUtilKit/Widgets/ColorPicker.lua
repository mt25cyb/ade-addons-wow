-- adeUtilKit / Widgets/ColorPicker.lua — 12.x 原生取色器写入。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.ADE_TimePanel or {}
local S = ns.SettingsUI
local ReadPath, SetValue = S.ReadPath, S.SetValue

--- 12.x 取色契约：SetupColorPickerAndShow + swatchFunc/cancelFunc，写入 key。
function S._OpenColorPicker(key)
    local r, g, b, a = ns.Color.HexParts(ReadPath(key))
    ColorPickerFrame:SetupColorPickerAndShow({
        r = r / 255, g = g / 255, b = b / 255, opacity = a / 255, hasOpacity = true,
        swatchFunc = function()
            local nr, ng, nb = ColorPickerFrame:GetColorRGB()
            local na = ColorPickerFrame:GetColorAlpha()
            SetValue(key, ns.Color.ToHex(nr, ng, nb, na))
        end,
        cancelFunc = function()
            local orr, og, ob, oa = ns.Color.HexParts(ReadPath(key))
            SetValue(key, string.format("%02x%02x%02x%02x", oa, orr, og, ob))
        end,
    })
end
