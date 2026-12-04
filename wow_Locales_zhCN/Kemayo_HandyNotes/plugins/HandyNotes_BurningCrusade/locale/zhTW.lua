if GetLocale() ~= "zhTW" then return end
local _, ns = ...

-- Key 为英文原文，保留标记与占位符；译文由简体主档转换并复核。
ns.AddTranslations("zhTW", {
    ["Many spawn points, around Naga huts"] = "多個重新整理點，納迦小屋周圍",
    ["Patrols counterclockwise"] = "逆時針巡邏",
    ["Underwater"] = "水下",
    ["Up in the trees"] = "在樹上",
    ["Wanders the Bone Wastes"] = "在骨荒野遊蕩",
    ["Watch for red rocks being thrown up; you can't target it before it leaves the ground"] = "注意紅色石塊被拋起；在它離地前無法選中",
    ["{npc:6491:Spirit Healer}"] = "{npc:6491:靈魂醫者}",
})
