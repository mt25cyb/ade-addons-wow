-- adeUtilKit / Color.lua — 存档颜色（aarrggbb hex）解析
-- Clock 与设置窗共用；返回 0-1 浮点或 0-255 整数两种口径。
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns

local Color = {}
ns.Color = Color

--- hex → r,g,b,a（0-1），供 SetTextColor / SetBackdropColor。
function Color.HexToRGBA(hex)
    hex = tostring(hex or ""):gsub("#", "")
    if #hex == 6 then hex = "ff" .. hex end
    if #hex ~= 8 then return 0, 0, 0, 1 end
    local a = (tonumber(hex:sub(1, 2), 16) or 255) / 255
    local r = (tonumber(hex:sub(3, 4), 16) or 0) / 255
    local g = (tonumber(hex:sub(5, 6), 16) or 0) / 255
    local b = (tonumber(hex:sub(7, 8), 16) or 0) / 255
    return r, g, b, a
end

--- hex → a,r,g,b（0-255），供 ColorPickerFrame 与 8 位 hex 写回。
function Color.HexParts(hex)
    if type(hex) == "table" then
        local function byte(v) return math.max(0, math.min(255, math.floor((tonumber(v) or 0) * 255 + 0.5))) end
        return byte(hex.red), byte(hex.green), byte(hex.blue), 255
    end
    hex = tostring(hex or "ffffffff")
    return tonumber(hex:sub(3, 4), 16) or 255,
           tonumber(hex:sub(5, 6), 16) or 255,
           tonumber(hex:sub(7, 8), 16) or 255,
           tonumber(hex:sub(1, 2), 16) or 255
end

--- 0-255 → 8 位 hex（aarrggbb）。
function Color.ToHex(r, g, b, a)
    local byte = function(v) return math.max(0, math.min(255, math.floor((tonumber(v) or 0) * 255 + 0.5))) end
    return string.format("%02x%02x%02x%02x", byte(a), byte(r), byte(g), byte(b))
end
