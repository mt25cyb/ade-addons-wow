-- adeUtilKit / MergeDefaults.lua — 存档默认值深合并，通用纯 Lua。
-- 碎片化单拷：从 v6 adeMapTab_Portal 抽出，按需逐行加载。
local ns = _G.adeMapTab_Portal or {}
function ns.MergeDefaults(dst, src)
    if type(dst) ~= "table" or type(src) ~= "table" then return dst end
    for key, value in pairs(src) do
        if type(value) == "table" then
            if type(dst[key]) ~= "table" then dst[key] = {} end
            ns.MergeDefaults(dst[key], value)
        elseif dst[key] == nil then
            dst[key] = value
        end
    end
    return dst
end
