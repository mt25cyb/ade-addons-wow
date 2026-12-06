--[==[ ADE_TrackList / Modules/ProfKnowledge_Env.lua — 原版插件 0.9.0 宿主兼容层
把原版 ProfKnowledge_env.db / charDb / L / colors / trackedItem 代理到 ADE_TrackList 的
settings.* 与 Locales，避免改写近 2000 行数据源码。加载顺序：Core.lua → 本文件 →
ProfKnowledge_Utils → ProfKnowledge_Item → ProfKnowledge_Profession → ProfKnowledge_Currency → ProfKnowledge_Requirement →
ProfKnowledge_Data → 原版插件主逻辑.lua。零 LibStub / AceDB / LDB 依赖。
]==]
local addonName = ...
local ns = _G.ADE_TrackList
local env = ns.ProfKnowledge

local function Get(key)
    return ns.Setting(key)
end

local function Set(key, value)
    ns.WriteSetting(key, value)
end

function env.IsSecret(value)
    return (issecretvalue and issecretvalue(value)) or (issecurevalue and issecurevalue(value))
end

env.GetSetting = Get
env.SetSetting = Set
env.RefreshAll = function() if ns.RefreshAll then ns.RefreshAll() end end
env.Print = function(msg) if ns.Print then ns.Print(msg) end end

local COLOR_PATH = "modules.profKnowledge.colors."
local function ColorHex(key)
    local c = Get(COLOR_PATH .. key)
    if not c then return nil end
    local function byte(v) return math.max(0, math.min(255, math.floor((tonumber(v) or 0) * 255 + 0.5))) end
    return string.format("FF%02x%02x%02x", byte(c.red), byte(c.green), byte(c.blue))
end

local function SetColorHex(key, hex)
    hex = tostring(hex or "FFFFFF")
    Set(COLOR_PATH .. key, {
        red = (tonumber(hex:sub(3, 4), 16) or 255) / 255,
        green = (tonumber(hex:sub(5, 6), 16) or 255) / 255,
        blue = (tonumber(hex:sub(7, 8), 16) or 255) / 255,
    })
end

local colors = setmetatable({}, {
    __index = function(_, key) return ColorHex(key) end,
    __newindex = function(_, key, value) SetColorHex(key, value) end,
})

local dbConfig = setmetatable({}, {
    __index = function(_, key)
        if key == "professionsStartExpanded" then return Get("modules.profKnowledge.startExpanded") end
        if key == "professionsShowFilledTree" then return Get("modules.profKnowledge.showFilledTree") end
        return Get("modules.profKnowledge." .. key)
    end,
    __newindex = function(_, key, value) Set("modules.profKnowledge." .. key, value) end,
})

local dbUI = setmetatable({}, {
    __index = function(_, key)
        if key == "colors" then return colors end
        if key == "hideInCombat" then return Get("panel.hideInCombat") end
        if key == "scale" then return Get("panel.scale") end
        if key == "autohide" then return Get("panel.autohide") end
        if key == "lockWindow" then return Get("panel.locked") end
        return nil
    end,
    __newindex = function(_, key, value)
        if key == "hideInCombat" then Set("panel.hideInCombat", value) end
    end,
})

env.db = setmetatable({}, {
    __index = function(_, key)
        if key == "config" then return dbConfig end
        if key == "ui" then return dbUI end
        return nil
    end,
})

local charState = setmetatable({}, {
    __index = function(_, key)
        if key == "expansion" then return Get("modules.profKnowledge.expansion") end
        if key == "show" then return Get("panel.shown") end
        return nil
    end,
    __newindex = function(_, key, value)
        if key == "expansion" then Set("modules.profKnowledge.expansion", value) end
        if key == "show" then Set("panel.shown", value) end
    end,
})

local charConfig = setmetatable({}, {
    __index = function(_, key)
        if key == "professionsStartExpanded" then return Get("modules.profKnowledge.startExpanded") end
        if key == "professionsShowFilledTree" then return Get("modules.profKnowledge.showFilledTree") end
        return nil
    end,
    __newindex = function(_, key, value)
        if key == "professionsStartExpanded" then Set("modules.profKnowledge.startExpanded", value) end
        if key == "professionsShowFilledTree" then Set("modules.profKnowledge.showFilledTree", value) end
    end,
})

env.charDb = setmetatable({}, {
    __index = function(_, key)
        if key == "state" then return charState end
        if key == "config" then return charConfig end
        return nil
    end,
})

env.L = setmetatable({}, { __index = function(_, key) return ns.L[key] end })
