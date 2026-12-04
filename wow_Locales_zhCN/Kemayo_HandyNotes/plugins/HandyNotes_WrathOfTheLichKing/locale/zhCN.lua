if GetLocale() ~= "zhCN" then return end
local _, ns = ...

-- Key 为英文原文，保留标记与占位符；空串表示尚未确认。
ns.AddTranslations("zhCN", {
    ["Books spawn occasionally, and despawn shortly after someone reads them"] = "书册会偶尔刷新，有人阅读后很快消失",
    ["By crates in the corner"] = "在角落的箱子旁",
    ["Downstairs; bookshelf on the left"] = "楼下；书架在左侧",
    ["Downstairs; on empty bookshelf by stove"] = "楼下；在炉子旁的空书架上",
    ["On balcony, by crates"] = "在阳台上，箱子旁",
    ["On ground between bookshelves"] = "在书架之间的地面上",
    ["On ground by bookshelf"] = "在书架旁的地面上",
    ["On ground by guild vendor"] = "在公会商人旁的地面上",
    ["Rare-spawn of {npc:32630}"] = "{npc:32630} 的稀有刷新",
    ["Upstairs; on empty bookshelf"] = "楼上；在空书架上",
    ["{npc:6491:Spirit Healer}"] = "{npc:6491:灵魂医者}",
})
