-- ChoreTracker_EventTimers 1.0.0 · 入口
-- 范式参考：z-ref_retail_Interface_AddOns/ChoreTracker_CaptainTokka/CaptainTokka.lua
local _, ns = ...

local Addon = ns.Addon

-- 1) 数据注入：按 ChoreTracker/Data/Timers/*.lua 的 category 契约挂进 Addon.data.timers
for _, category in ipairs(ns.categories) do
    Addon.data.timers[category.key] = category
end

-- 2) 注入 timer 名到 CT 的 L（Display.lua:579 / Options.lua:682 均读 Addon.L）
for _, category in ipairs(ns.categories) do
    for _, timer in ipairs(category.timers) do
        local key = 'timer:' .. timer.key
        ns.baseNames[timer.key] = ns.L[key]
        Addon.L[key] = ns.L[key]
    end
end

-- 依赖先加载，CT 的 OnInitialize 已跑完（AceAddon ADDON_LOADED，见 AceAddon-3.0.lua:613-619），
-- 因此按 CaptainTokka.lua:21-40 补 defaults 并重建选项表（保留根表 identity）。
if not Addon.db then
    error('ChoreTracker_EventTimers: ChoreTracker 数据库未就绪，请检查 Dependencies 声明')
end

local function clone(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == 'table' and clone(v) or v end
    return out
end

local defaults = clone(Addon.db.defaults)
for _, category in ipairs(ns.categories) do
    defaults.profile.timers[category.key] = {}
    for _, timer in ipairs(category.timers) do
        defaults.profile.timers[category.key][timer.key] = true
    end
end
Addon.db:RegisterDefaults(defaults)

local options = Addon:GetModule('Options')
local originalCreateOptions = options.CreateOptions
options.CreateOptions = function(self)
    originalCreateOptions(self)
    local timers = self.options and self.options.args and self.options.args.sectionTimers
    local args = timers and timers.args
    for _, category in ipairs(ns.categories) do
        if args then
            local group = self:GetTimerOptions(category)
            -- 每个条目名加 [•] 前缀（跟随 CT 的 L['timer:<key>'] 动态名刷新）
            for _, timer in ipairs(category.timers) do
                local opt = group.args[timer.key]
                if opt then
                    opt.name = function()
                        return '|cffFFFF00•|r' .. tostring(Addon.L['timer:' .. timer.key] or timer.key)
                    end
                end
            end
            args[category.key] = group
        end
    end
end

local oldOptions = options.options
options:CreateOptions()
local newOptions = options.options
for k in pairs(oldOptions) do oldOptions[k] = nil end
for k, v in pairs(newOptions) do oldOptions[k] = v end
options.options = oldOptions
LibStub('AceConfigRegistry-3.0'):NotifyChange('ChoreTracker')

-- 3) 相位换算：初次刷新 offset，并安装跨周重算 ticker
ns:RefreshOffsets()
ns:StartPhaseTicker()

-- 4) 名称增强 hook
ns:InstallNameHook()
