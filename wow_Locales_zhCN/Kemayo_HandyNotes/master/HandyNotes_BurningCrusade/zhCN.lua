if GetLocale() ~= "zhCN" then return end
local _, ns = ...

-- Key 为英文原文，保留标记与占位符；空串表示尚未确认。
ns.AddTranslations("zhCN", {
    ["Many spawn points, around Naga huts"] = "多个刷新点，纳迦小屋周围",
    ["Patrols counterclockwise"] = "逆时针巡逻",
    ["Underwater"] = "水下",
    ["Up in the trees"] = "在树上",
    ["Wanders the Bone Wastes"] = "在骨荒野游荡",
    ["Watch for red rocks being thrown up; you can't target it before it leaves the ground"] = "注意红色石块被抛起；在它离地前无法选中",
    ["{npc:6491:Spirit Healer}"] = "{npc:6491:灵魂医者}",
})
