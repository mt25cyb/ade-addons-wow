-- adeUtilKit / Function/DeepCopy.lua — 递归深拷贝（单功能碎片）。
-- 从历史工具函数抽出，供宿主存档装配使用。
local ns = _G.adeStatPlus or {}

function ns.DeepCopy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do
        o[k] = type(v) == "table" and ns.DeepCopy(v) or v
    end
    return o
end
