--[==[ adeMapTab_Portal / Core\Database.lua
v6.5 兼容层：addon.db 由 Core.lua 装配后挂到 profile（UIKit MergeDefaults 补缺失键）。
扁平默认值来自 InitDB.lua；嵌套表用 rawget 判定后显式建表（避免共享 defaults 里的表）。
v4 的四段老档迁移逻辑逐行保留 —— 虽然新 SV 名不读旧档，
这段折算逻辑仍作用于插件内部旧键，不能删（用户 2026-10-29 的「设置改不动」修复）。 ]==]
local addon = _G.adeMapTab_Portal
local MapTab = LibStub("AdeMapTab-1.0")

-- 扁平默认值已由 InitDB.lua 的 ns.defaults.settings 提供，这里只补显式键。
function addon.Database.SetDefault(key, value)
    if rawget(addon.db, key) == nil then addon.db[key] = value end
end

function addon.Database.Initialize()
    for key, value in pairs(addon.defaults.settings) do
        addon.Database.SetDefault(key, value)
    end

    -- 偏好炉石 / 折叠态 / 收藏 / 类型筛选 / 布局偏移 / 最近使用：按 nestedDefaults
    -- 深拷贝建独立表。rawget 判定避免读到 AceDB metatable 回落的共享 defaults 表。
    for key, template in pairs(addon.nestedDefaults) do
        if rawget(addon.db, key) == nil then
            addon.db[key] = MapTab.CopyTable(template)
        end
    end
end
