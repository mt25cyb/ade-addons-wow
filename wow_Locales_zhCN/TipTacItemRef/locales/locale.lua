-- TipTacItemRef 多语言加载器（2026-11-26 多语言改造：key=英文原文，缺键回退原文，zhCN 生效）
TTIRL = TTIRL or {};
TTIRL.enUS = TTIRL.enUS or {};
TTIRL.zhCN = TTIRL.zhCN or {};
local L;
if (GetLocale() == "zhCN") then
	L = TTIRL.zhCN;
else
	L = TTIRL.enUS;
end
setmetatable(L, { __index = function(_, key) return key; end });
TTIRL.L = L;
