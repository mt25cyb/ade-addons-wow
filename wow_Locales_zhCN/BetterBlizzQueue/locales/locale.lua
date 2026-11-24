-- BetterBlizzQueue 多语言加载器（2026-11-24 多语言改造，仅 enUS/zhCN）
-- 语言文件先于本文件加载（见 TOC），此处按客户端语言选择并建立缺键回退 enUS。
BBQL = BBQL or {}

local locale = GetLocale()
local L = BBQL[locale]
if not L then
    L = BBQL.enUS
end
setmetatable(L, { __index = BBQL.enUS })
BBQL.L = L
