-- adeMinimapPlus / Modules/ButtonGroup/ExtraButtonAPI.lua — 额外按钮注册 API（单功能）
-- 供插件内复用、外挂子插件、第三方插件为 adeMinimapPlus 提供额外按钮。
-- 用法：ns.RegisterExtraButton({ key="myBtn", atlas="...", over="...", down="...", onClick=fn, order=100 })
--   或第三方：_G.ADEMinimapPlusAPI.RegisterExtraButton(spec)
-- spec 字段：
--   key       string  必填，唯一标识（决定存档 hideExtraBtns[key] 与排序）
--   atlas     string  必填，常态 atlas
--   over/down string  可选，悬停/按下 atlas
--   onClick   function 可选，点击回调 function(self)
--   tooltip   function 可选，悬停回调 function(self, GameTooltip)；不填则不显示 tooltip
--   order     number  可选，排序权重（越小越靠前；默认 100）
--   addon     string  可选，来源插件名（用于外部插件标识）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local BR = ns.ButtonGroup or {}
ns.ButtonGroup = BR

BR.extraSpecs = BR.extraSpecs or {}
local registered = BR.extraSpecs

local DEFAULT_ORDER = 100

--- 注册额外按钮。重复 key 覆盖（后注册者优先），返回 true/nil,err。
function ns.RegisterExtraButton(spec)
    if type(spec) ~= "table" then return nil, "spec must be a table" end
    if type(spec.key) ~= "string" or spec.key == "" then return nil, "spec.key required" end
    if type(spec.atlas) ~= "string" or spec.atlas == "" then return nil, "spec.atlas required" end
    registered[spec.key] = {
        key = spec.key,
        atlas = spec.atlas,
        over = spec.over,
        down = spec.down,
        onClick = spec.onClick,
        tooltip = spec.tooltip,
        order = tonumber(spec.order) or DEFAULT_ORDER,
        addon = spec.addon,
    }
    -- 若已初始化，立即刷新布局。
    if ns.db and ns.ApplyAll then ns.ApplyAll() end
    return true
end

function ns.UnregisterExtraButton(key)
    if not key then return end
    registered[key] = nil
    local btn = BR.buttons and BR.buttons[key]
    if btn then btn:Hide() end
    if ns.db and ns.ApplyAll then ns.ApplyAll() end
end

--- 返回按 order 排序的 spec 数组（稳定：order 相同按 key 字母序）。
function BR.SortedExtraSpecs()
    local out = {}
    for _, spec in pairs(registered) do out[#out + 1] = spec end
    table.sort(out, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.key < b.key
    end)
    return out
end

--- 第三方插件入口（不依赖 ns 是否已 Init；注册请求先存，Init 后自动生效）。
local API = {}
function API.RegisterExtraButton(spec) return ns.RegisterExtraButton(spec) end
function API.UnregisterExtraButton(key) return ns.UnregisterExtraButton(key) end
_G.ADEMinimapPlusAPI = API

return API
