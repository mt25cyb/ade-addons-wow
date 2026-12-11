-- adeAchDateFormat — 格式适配层：把本插件设置翻译成内置 DateFormat 碎片调用。
-- 唯一格式出口在 Libs/adeUtilKit/Function/DateFormat.lua；本文件不再持有 strftime 实现。
local ADF = _G.adeAchDateFormat
if not ADF then return end
local DF = ADF.DateFormat

function ADF:GetFormatString()
    local preset = self:Get("dateFormat.preset")
    local fmt
    if preset == "custom" then
        local custom = self:Get("dateFormat.custom")
        if custom and custom ~= "" then
            fmt = custom
        else
            fmt = DF.DATE_CUSTOM_DEFAULT
        end
    else
        fmt = DF.DatePresetFormat(preset) or DF.DATE_CUSTOM_DEFAULT
    end
    -- hideTime（r006）：成就日期无时间，格式串里的 %R / %I:%M %p 会渲染成 00:00——
    -- 开启后剥掉时间 token（%c 整体不可拆，改用 %x 本地纯日期；FormatDate 最终走
    -- Lua date()，strftime 全集可用，见 Libs/adeUtilKit/Function/DateFormat.lua）
    if self:Get("dateFormat.hideTime") then
        fmt = fmt:gsub("%%R", ""):gsub("%%I:%%M%s*%%p", "")
        if fmt:find("%%c") then fmt = "%x" end
        fmt = fmt:gsub("%s+$", "")
    end
    return fmt
end

--- 与 Z 插件同签名：FormatDate(day, month, year) → string|nil。
function ADF.FormatDate(day, month, year)
    return DF.FormatDate(day, month, year, ADF:GetFormatString())
end

--- 成就链接 tooltip 的中文正则替换仍在本插件内（DateFormat 不做文本改写）。
function ADF.FormatAchievementString(head, m, d, y, tail)
    if not m then return nil end
    local text = DF.FormatDate(d, m, y, ADF:GetFormatString())
    if not text then return nil end
    return tostring(head or "") .. text .. tostring(tail or "")
end
