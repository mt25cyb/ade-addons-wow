-- adeUtilKit / SettingsUI/Format.lua — 数值格式化与表转 items（纯 Lua）。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local S = _G.adeMacroAssistant.SettingsUI

--- 按 step 推导小数位，避免 tostring(0.3) 受浮点累积影响显示成 0.300000。
function S.FormatValue(value, step)
    local decimals = 0
    local s = tonumber(step) or 1
    while s < 1 and decimals < 6 do
        s = s * 10
        decimals = decimals + 1
    end
    local text = string.format("%." .. decimals .. "f", tonumber(value) or 0):gsub("0+$", ""):gsub("%.$", "")
    if text == "" or text == "-" then text = "0" end
    return text
end

function S.Items(tbl)
    local out = {}
    for value, text in pairs(tbl) do out[#out + 1] = { value = value, text = text } end
    return out
end
