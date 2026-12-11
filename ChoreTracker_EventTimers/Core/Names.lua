-- ChoreTracker_EventTimers 1.0.0 · 轮转 / 当前事件名称增强
local _, ns = ...

ns.baseNames = {}

-- ChoreTracker/Modules/Display.lua:579 渲染时读 L['timer:' .. key]，
-- 且 Display 的 local L 与 Addon.L 是同一张表，因此渲染前刷新该键即可改显示名。
function ns:RefreshDynamicNames()
    for key, resolver in pairs(self.nameResolvers) do
        local timer = self:FindTimer(key)
        if timer then
            self.CT_L['timer:' .. key] = resolver(self, self.baseNames[key]) or self.baseNames[key]
        end
    end
end

-- 将名称刷新挂到 Display:AddTimers 之前（CaptainTokka 式原方法包装，不动 CT 源码）
function ns:InstallNameHook()
    local display = self.Addon:GetModule('Display')
    local originalAdd = display.AddTimers

    display.AddTimers = function(selfDisplay, changed, children, seen, section)
        ns:RefreshDynamicNames()
        return originalAdd(selfDisplay, changed, children, seen, section)
    end
end
