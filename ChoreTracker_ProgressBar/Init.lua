-- ChoreTracker_ProgressBar 1.0.0 · 入口
-- 初始化延后到 PLAYER_LOGIN：此时父插件 ChoreTracker 的 AceAddon 对象与 db 均已就绪，
-- 避免子插件文件加载期 db 未建导致的时序报错。
local addonName, ns = ...

local function clone(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == 'table' and clone(v) or v end
    return out
end

local function Initialize()
    local G = _G.ChoreTrackerProgressBarNS or {}
    local Addon = G.Addon or ns.Addon
    if not Addon then
        error('ChoreTracker_ProgressBar: ChoreTracker 未加载，请检查 Dependencies 声明')
    end
    if not Addon.db then
        error('ChoreTracker_ProgressBar: ChoreTracker 数据库未就绪，请检查 Dependencies 声明')
    end

    -- 选项路径 sectionTimers.progressBar.* 映射 Addon.db.profile.timers.progressBar.*
    local defaults = clone(Addon.db.defaults)
    defaults.profile.timers.progressBar = {
        enable = true,
        height = ns.DEFAULT_HEIGHT or G.DEFAULT_HEIGHT or 7,
        showWaiting = true,
        texture = 'Solid',
        colorMode = 'dynamic',
        customColor = { 0.2, 0.8, 1, 1 },
    }
    Addon.db:RegisterDefaults(defaults)

    ns:InstallOptions()
    ns:InstallHooks()
end

local events = CreateFrame('Frame')
events:RegisterEvent('PLAYER_LOGIN')
events:SetScript('OnEvent', function(self, event)
    if event == 'PLAYER_LOGIN' then
        self:UnregisterEvent(event)
        Initialize()
    end
end)
