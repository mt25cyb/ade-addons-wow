--[==[ adeMacroAssistant / InitDB.lua — v7r2 默认存档（单一真源）
从 _backup/ADEv6-2026-12-01/adeMacroAssistant/InitDB.lua 迁入：结构 profile → settings，
键名与默认值逐字保留；ns.L 走 adeUtilKit/Locale.Pick()（v7r2 公约 §三.5）。
存档 ADEDB_MACROASSISTANT.settings.*，旧 ADEMA_DB.profile 不迁移（用户 2026-12-03 确认）。
]==]
local addonName = ...
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
ns.L = ns.Locale.Pick()
local L = ns.L
local tinsert = table.insert

-- 事件总线（自建，替代旧框架的 ADE.RegisterCallback / ADE.Fire）
local subscribers = {}
ns.Bus = {
    Fire = function(_, event, ...)
        local t = subscribers[event]
        if not t then return end
        for _, fn in ipairs(t) do fn(...) end
    end,
    Sub = function(_, event, fn)
        subscribers[event] = subscribers[event] or {}
        tinsert(subscribers[event], fn)
    end,
}

-- 局部深拷贝（v7 无共享 ADE:CopyTable）
local function CopyTable(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = CopyTable(v) end
    return c
end
ns.CopyTable = CopyTable

-- 重置子树：清空 node 后按 defaults 重建，移除多余字段。
local function ResetSubtree(node, defaults)
    wipe(node)
    for k, v in pairs(defaults) do node[k] = CopyTable(v) end
end
ns.ResetSubtree = ResetSubtree

ns.defaults = {
    settings = {
        macroresize = {
            enabled = true,
            layoutMode = "vertical",   -- "vertical" | "horizontal"
            addTextY = 40,
            vertical   = { buttonCols = 8, buttonRows = 4 },
            horizontal = { buttonCols = 6, buttonRows = 8 },
        },
        macrosearch = {
            enabled = true,
            includeBody = false,
        },
        automacro = {
            enabled = true,
            prefixEnabled = true,
            prefixChar = "'",
            cleanse = {
                enabled = true,
                base = L["DEFAULT_NAME_CLEANSE"],
                body = "#showtooltip\n/tar [@mouseover,help,nodead] [@target,help,nodead] [@targettarget,help,nodead] [@player]\n/use CLEANSE_SPELL\n/targetlasttarget",
            },
            purge = {
                enabled = true,
                base = L["DEFAULT_NAME_PURGE"],
                body = "#showtooltip PURGE_SPELL\n/use [@target,harm,nodead] [@targettarget,harm,nodead] PURGE_SPELL",
            },
            dispel = {
                enabled = true,
                base = L["DEFAULT_NAME_DISPEL"],
                body = "#showtooltip [@mouseover,help,nodead] CLEANSE_SPELL;PURGE_SPELL\n/use [@mouseover,help,nodead] CLEANSE_SPELL;[@target,harm,nodead] PURGE_SPELL; [@target,help,nodead] CLEANSE_SPELL",
            },
            interrupt = {
                enabled = true,
                base = L["DEFAULT_NAME_INTERRUPT"],
                body = "#showtooltip INTERRUPT_SPELL\n/stopcasting\n/use [@mouseover,harm,nodead][harm,nodead] INTERRUPT_SPELL",
            },
            resurrection = {
                enabled = true,
                base = L["DEFAULT_NAME_RESURRECTION"],
                body = "#showtooltip RESURRECTION_SPELL\n/stopcasting\n/use [@mouseover,help,dead][help,dead] RESURRECTION_SPELL",
            },
            sprint = {
                enabled = true,
                base = L["DEFAULT_NAME_SPRINT"],
                body = "#showtooltip SPRINT_SPELL\n/stopcasting\n/use SPRINT_SPELL",
            },
            taunt = {
                enabled = true,
                base = L["DEFAULT_NAME_TAUNT"],
                body = "#showtooltip TAUNT_SPELL\n/use [@mouseover,harm,nodead][harm,nodead] TAUNT_SPELL",
            },
        },
        uiScale = 1,
        -- 小地图图标（默认关闭；左键打开设置，右键无功能）
        minimapEnabled = false,
        minimapAngle = 225,
    },
}
