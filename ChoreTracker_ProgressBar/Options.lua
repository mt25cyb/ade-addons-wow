-- ChoreTracker_ProgressBar 1.0.0 · 设置页注入
local addonName, ns = ...

local Addon = (_G.ChoreTrackerProgressBarNS and _G.ChoreTrackerProgressBarNS.Addon) or ns.Addon
local L = (_G.ChoreTrackerProgressBarNS and _G.ChoreTrackerProgressBarNS.L) or ns.L

local WIDTH = 'double'
local LSM = LibStub('LibSharedMedia-3.0')

-- 选项改动后触发 CT Display 重绘（Display.lua:99 RegisterBucketMessage 0.5s）
local function RefreshBars()
    if Addon.SendMessage then Addon:SendMessage('ChoreTracker_Data_Updated', 'timers') end
end
local function PB()
    local profile = Addon.db and Addon.db.profile
    if not profile then return {} end
    profile.timers = profile.timers or {}
    profile.timers.progressBar = profile.timers.progressBar or {}
    return profile.timers.progressBar
end

-- 选项组已移到 general 页，CT 的 GetOption/SetOption 按首层 key 映射到 db 分区
-- （Options.lua:71-110,139 只认 sectionChores/sectionTimers 等），general 无法解析。
-- 因此每个选项自带 get/set，直接读写 profile.timers.progressBar。
local function Get(key)
    return PB()[key]
end
local function Set(key, value)
    PB()[key] = value
    RefreshBars()
end

function ns:BuildOptions()
    return {
        name = L['option:progressBar'],
        type = 'group',
        inline = true,
        order = 90,
        args = {
            enable = {
                name = L['option:progressBar:enable'],
                type = 'toggle',
                order = 1,
                width = WIDTH,
                get = function() return Get('enable') end,
                set = function(_, v) Set('enable', v) end,
            },
            height = {
                name = L['option:progressBar:height'],
                type = 'range',
                order = 2,
                width = WIDTH,
                min = 4,
                max = 12,
                step = 1,
                get = function() return Get('height') end,
                set = function(_, v) Set('height', v) end,
                disabled = function()
                    return not PB().enable
                end,
            },
            showWaiting = {
                name = L['option:progressBar:showWaiting'],
                type = 'toggle',
                order = 3,
                width = WIDTH,
                get = function() return Get('showWaiting') end,
                set = function(_, v) Set('showWaiting', v) end,
                disabled = function()
                    return not PB().enable
                end,
            },
            texture = {
                name = L['option:progressBar:texture'],
                type = 'select',
                dialogControl = 'LSM30_Statusbar',
                values = LSM and LSM:HashTable('statusbar') or {},
                order = 4,
                width = WIDTH,
                get = function() return Get('texture') end,
                set = function(_, v) Set('texture', v) end,
                disabled = function()
                    return not PB().enable
                end,
            },
            colorMode = {
                name = L['option:progressBar:colorMode'],
                desc = L['option:progressBar:colorModeDesc'],
                type = 'select',
                order = 5,
                width = WIDTH,
                values = {
                    dynamic = L['option:progressBar:dynamic'],
                    custom = L['option:progressBar:custom'],
                },
                get = function() return Get('colorMode') end,
                set = function(_, v) Set('colorMode', v) end,
                disabled = function()
                    return not PB().enable
                end,
            },
            customColor = {
                name = L['option:progressBar:customColor'],
                type = 'color',
                order = 6,
                width = WIDTH,
                hasAlpha = true,
                disabled = function()
                    local p = PB()
                    return not p.enable or p.colorMode ~= 'custom'
                end,
                set = function(_, r, g, b, a)
                    Set('customColor', { r, g, b, a })
                end,
                get = function()
                    local c = PB().customColor or { 0.2, 0.8, 1, 1 }
                    return c[1], c[2], c[3], c[4] or 1
                end,
            },
        },
    }
end

function ns:InstallOptions()
    local options = Addon:GetModule('Options')
    local originalCreateOptions = options.CreateOptions
    options.CreateOptions = function(self)
        originalCreateOptions(self)
        -- 放到「通用」页（self.options.args.general.args），后续扩展到其他计时区仍集中在通用页。
        local general = self.options and self.options.args and self.options.args.general
        if general and general.args then
            general.args.progressBar = ns:BuildOptions()
        end
    end

    -- 依赖先加载，CT 的 options 已构建；保留根表 identity 并广播变更
    local oldOptions = options.options
    options:CreateOptions()
    local newOptions = options.options
    for k in pairs(oldOptions) do oldOptions[k] = nil end
    for k, v in pairs(newOptions) do oldOptions[k] = v end
    options.options = oldOptions
    LibStub('AceConfigRegistry-3.0'):NotifyChange('ChoreTracker')
end
