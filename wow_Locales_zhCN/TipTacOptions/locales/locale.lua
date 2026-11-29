-- TipTacOptions 多语言加载器（2026-11-26 多语言改造：key=英文原文，缺键回退原文，zhCN 生效）
TTOL = TTOL or {};
TTOL.enUS = TTOL.enUS or {};
TTOL.zhCN = TTOL.zhCN or {};
local L;
if (GetLocale() == "zhCN") then
	L = TTOL.zhCN;
else
	L = TTOL.enUS;
end
setmetatable(L, { __index = function(_, key) return key; end });
TTOL.L = L;
