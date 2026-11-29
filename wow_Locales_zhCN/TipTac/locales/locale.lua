-- TipTac 多语言加载器（2026-11-26 多语言改造：key=英文原文，缺键回退原文，zhCN 生效）
TTL = TTL or {};
TTL.enUS = TTL.enUS or {};
TTL.zhCN = TTL.zhCN or {};
local L;
if (GetLocale() == "zhCN") then
	L = TTL.zhCN;
else
	L = TTL.enUS;
end
setmetatable(L, { __index = function(_, key) return key; end });
TTL.L = L;
