if GetLocale() ~= "zhTW" then return end
local _, ns = ...

-- Key 为英文原文，保留标记与占位符；译文由简体主档转换并复核。
ns.AddTranslations("zhTW", {
    ["Books spawn occasionally, and despawn shortly after someone reads them"] = "書冊會偶爾重新整理，有人閱讀後很快消失",
    ["By crates in the corner"] = "在角落的箱子旁",
    ["Downstairs; bookshelf on the left"] = "樓下；書架在左側",
    ["Downstairs; on empty bookshelf by stove"] = "樓下；在爐子旁的空書架上",
    ["On balcony, by crates"] = "在陽臺上，箱子旁",
    ["On ground between bookshelves"] = "在書架之間的地面上",
    ["On ground by bookshelf"] = "在書架旁的地面上",
    ["On ground by guild vendor"] = "在公會商人旁的地面上",
    ["Rare-spawn of {npc:32630}"] = "{npc:32630} 的稀有重新整理",
    ["Upstairs; on empty bookshelf"] = "樓上；在空書架上",
    ["{npc:6491:Spirit Healer}"] = "{npc:6491:靈魂醫者}",
})
