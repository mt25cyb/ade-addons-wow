-- RecipeRecorderLocale.lua · zhCN 语言表（E 类：源码级自建多语言改造）
-- 由 _tools/_recipe_recorder_build.py 从 _Locales_RecipeRecorder_zhCN.lua（唯一权威）生成。
-- key = 英文原文；缺键回退英文原文；非 zhCN 客户端全部回退（行为与原版一致）。
-- RecipeRecorder.xml 中须位于 modules\main.lua 之前。

local _, ns = ...

local zhCN = {
	["Updating items..."] = "正在更新物品……",
	["Updating completed."] = "更新完成。",
	["Update failed."] = "更新失败。",
	[" none"] = " 无",
	["%s and %d more"] = "%s，另有 %d 个",
	["|cff00ccffKnown alts:|r"] = "|cff00ccff已学会的小号：|r",
}

if GetLocale() == "zhCN" then
	ns.L = setmetatable(zhCN, { __index = function(_, key) return key end })
else
	ns.L = setmetatable({}, { __index = function(_, key) return key end })
end
