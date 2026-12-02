-- ADE_TimePanel / Modules/Clock/Fonts.lua — 时钟字体与文字颜色应用
-- 拆分自 Modules/Clock.lua；依赖 ns.Media / ns.Color / Game API（全局）。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local F = {}
ns.ClockFonts = F

local EXTRA_BASE_SIZE = 20

--- 子字体基准 20，按 childFontOffset（-8..8）微调。
function F.ExtraFontSize(offset)
    local v = tonumber(offset) or 0
    if v < -8 then v = -8 elseif v > 8 then v = 8 end
    return EXTRA_BASE_SIZE + v
end

--- 按字体配置（face/outline/useClassColor/color）应用到 FontString。
function F.ApplyTo(target, group, size)
    if not target or type(group) ~= "table" then return end
    target:SetFont(ns.Media.FontPath(group.face), size, ns.Media.OutlineFlags(group.outline))
    if group.useClassColor == true then
        local _, class = UnitClass("player")
        local r, g, b = GetClassColor(class)
        if r then target:SetTextColor(r, g, b, 1); return end
    end
    if group.color ~= nil then
        target:SetTextColor(ns.Color.HexToRGBA(group.color))
    end
end

--- 仅应用颜色（用于冒号跟随时段标记配色）。
function F.ApplyColor(target, group)
    if not target or type(group) ~= "table" then return end
    if group.useClassColor == true then
        local _, class = UnitClass("player")
        local r, g, b = GetClassColor(class)
        if r then target:SetTextColor(r, g, b, 1); return end
    end
    if group.color ~= nil then
        target:SetTextColor(ns.Color.HexToRGBA(group.color))
    end
end
