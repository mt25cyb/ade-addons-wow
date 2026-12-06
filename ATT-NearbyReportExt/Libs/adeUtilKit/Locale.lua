-- adeUtilKit / Locale.lua — 多语言注册表 API（碎片化单拷）
-- 语言文件通过 Locale.Register(locale, entries) 注册文案；宿主通过 Locale.Pick() 取当前语言表。
-- Pick 返回 registry 中的表引用（不拷贝），因此后加载的扩展子插件追加的键对已取到的 ns.L 同样可见。
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns

local Locale = {}
ns.Locale = Locale

local registry = {}
Locale.registry = registry

--- 注册一种语言的文案；同名 key 后注册覆盖先注册（扩展子插件可补键）。
---@param locale string 语言代码（enUS / zhCN / zhTW ...）
---@param entries table { KEY = "文案", ... }
function Locale.Register(locale, entries)
    if type(locale) ~= "string" or type(entries) ~= "table" then return end
    local tbl = registry[locale]
    if not tbl then
        tbl = {}
        registry[locale] = tbl
    end
    for key, value in pairs(entries) do tbl[key] = value end
end

--- 按客户端语言取文案表；无对应语言时回退 enUS。
--- 返回表引用而非拷贝，保证后续 Register 到同一语言的键同步可见。
---@return table
function Locale.Pick()
    return registry[GetLocale()] or registry.enUS or {}
end

return Locale
