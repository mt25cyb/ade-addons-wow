-- adeTimePanel_CNStyle / Modules/RepublicEra.lua — 共和国纪年（1949 年为元年，年数中文数字）
-- 从 Core.lua 抽出独立承载年份文本；农历月日后缀仍由 Core.LunarText 拼接。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local M = {}

local CN_DIGITS = { "零", "一", "二", "三", "四", "五", "六", "七", "八", "九" }

--- 正整数转中文数字（纪年用，覆盖 0–151，兼容 0 与负数）。
local function ChineseNumber(n)
    n = math.floor(tonumber(n) or 0)
    if n < 0 then return "负" .. ChineseNumber(-n) end
    if n < 10 then return CN_DIGITS[n + 1] end
    if n < 20 then return "十" .. (n % 10 == 0 and "" or CN_DIGITS[n % 10 + 1]) end
    if n < 100 then
        return CN_DIGITS[math.floor(n / 10) + 1] .. "十"
            .. (n % 10 == 0 and "" or CN_DIGITS[n % 10 + 1])
    end
    local hundreds, rest = math.floor(n / 100), n % 100
    if rest == 0 then return CN_DIGITS[hundreds + 1] .. "百" end
    if rest < 10 then return CN_DIGITS[hundreds + 1] .. "百零" .. CN_DIGITS[rest + 1] end
    return CN_DIGITS[hundreds + 1] .. "百" .. ChineseNumber(rest)
end

--- 共和国纪年年份文本：1949 年为元年（显示「元」），年数用中文数字。
---@param y number 公历年
---@return string 如「共和国元年」「共和国七十八年」
function M.YearText(y)
    local n = y - 1948
    return "共和国" .. (n == 1 and "元" or ChineseNumber(n)) .. "年"
end

ns.CNStyle_RepublicEra = M
return M
