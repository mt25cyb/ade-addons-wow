if GetLocale() ~= "zhCN" then return end
local _, ns = ...

-- Key 为英文原文，保留标记与占位符；空串表示尚未确认。
ns.AddTranslations("zhCN", {
    ["{map:235}: {map.group:235}"] = "{map:235}: {map.group:235}",
    ["{map:235}: {map.group:236}"] = "{map:235}: {map.group:236}",
    ["{map:235}: {map.group:239}"] = "{map:235}: {map.group:239}",
    ["{npc:43220}, on surface"] = "{npc:43220}，在地面上",
    ["{npc:43225}, on boat"] = "{npc:43225}，在船上",
    ["{npc:43290}, on surface"] = "{npc:43290}，在地面上",
    ["{npc:43295}, on boat"] = "{npc:43295}，在船上",
})
