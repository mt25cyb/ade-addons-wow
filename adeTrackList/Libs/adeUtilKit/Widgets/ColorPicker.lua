-- adeUtilKit / Widgets/ColorPicker.lua — 12.x 原生取色器写入。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.ADE_TrackList or {}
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
            -- adeTrackList 存档颜色为 {red,green,blue} 表，写回同格式。
            SetValue(key, { red = nr, green = ng, blue = nb })
        end,
        cancelFunc = function()
            local orr, og, ob = ns.Color.HexParts(ReadPath(key))
            SetValue(key, { red = orr / 255, green = og / 255, blue = ob / 255 })
        end,
    })
end
