-- adeUtilKit / Function/DeepCopy.lua — 递归深拷贝（单功能碎片）。
-- 从 v6 ade_UIKit/Function/Util.lua:153-159 抽出，供 adeBagPack 存档装配使用。
local ns = _G.ADE_TimePanel or {}

function ns.DeepCopy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do
        o[k] = type(v) == "table" and ns.DeepCopy(v) or v
    end
    return o
end
