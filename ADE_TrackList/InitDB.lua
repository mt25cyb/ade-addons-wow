--[==[ ADE_TrackList / InitDB.lua — 零依赖默认存档（settings.*）
结构照 ADE_TimePanel/InitDB.lua:30-67；颜色若引入用 {red, green, blue}。
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
ns.L = ns.Loc and (ns.Loc[GetLocale()] or ns.Loc.enUS) or {}

local defaults = {
    settings = { -- 存档设置总表
        panel = { -- 主面板设置
            scale    = 1.0,      -- panel.scale：面板缩放
            width    = 320,      -- panel.width：面板宽度
            bgAlpha  = 0.3,      -- panel.bgAlpha：面板背景透明度
            rowAlpha = 0.25,     -- panel.rowAlpha：条目背景透明度
            locked   = false,    -- panel.locked：锁定面板
            autohide = false,    -- panel.autohide：自动隐藏
            hideInCombat = true, -- panel.hideInCombat：战斗中隐藏整个面板
            shown = true,        -- panel.shown：主面板显示状态
            position = { x = nil, y = nil }, -- panel.position：主面板位置（中心 X / 顶边 Y）
            font = {
                face = "Game Default",  -- panel.font.face：字体（Game Default 或字体 key）
                size = 12,              -- panel.font.size：字号（8–24）
                style = "THICKOUTLINE", -- panel.font.style：描边阴影（NONE/OUTLINE/THICKOUTLINE/SHADOW/OUTLINE_SHADOW/THICKOUTLINE_SHADOW）
            },
            groupColor = { red = 0.2314, green = 0.5098, blue = 0.9647 }, -- panel.groupColor：分组名称颜色
        },
        minimap = { -- 小地图按钮设置
            show = true, -- minimap.show：显示小地图图标
            angle = 200, -- minimap.angle：小地图图标角度
        },
        modules = { -- 追踪模块设置
            event = { -- 事件追踪模块设置
                enabled         = true,  -- modules.event.enabled：启用事件追踪
                expanded        = true,  -- modules.event.expanded：事件模块展开状态
                worldMapOverlay = true,  -- modules.event.worldMapOverlay：启用地图事件检测（世界地图叠加层）
                showBar         = true,  -- modules.event.showBar：显示倒计时条
                showCompleted   = false, -- modules.event.showCompleted：显示已完成的游戏活动
                displayMode = "mixed",   -- modules.event.displayMode：显示范围（mixed=即将开始+进行中，upcoming=仅即将开始，ongoing=仅进行中，all=全部事件）
            },
            profKnowledge = { -- 专业知识点模块设置
                enabled  = true,             -- modules.profKnowledge.enabled：启用专业知识点模块
                expanded = true,             -- modules.profKnowledge.expanded：专业知识点模块展开状态
                startExpanded  = false,      -- modules.profKnowledge.startExpanded：默认展开专业
                showFilledTree = true,       -- modules.profKnowledge.showFilledTree：显示已满天赋树
                showCatchUp    = true,       -- modules.profKnowledge.showCatchUp：显示追赶来源
                showFirstTimeGather = true,  -- modules.profKnowledge.showFirstTimeGather：显示首次采集
                showMaxedProfession = false, -- modules.profKnowledge.showMaxedProfession：显示已满专业
                showTreatise        = true,  -- modules.profKnowledge.showTreatise：显示知识专著
                showWeeklyQuests    = true,  -- modules.profKnowledge.showWeeklyQuests：显示周常任务
                showWeeklyTreasures = true,  -- modules.profKnowledge.showWeeklyTreasures：显示周常宝藏
                showUniqueBooks     = true,  -- modules.profKnowledge.showUniqueBooks：显示唯一书籍
                showUniqueTreasures = true,  -- modules.profKnowledge.showUniqueTreasures：显示唯一宝藏
                showDundun   = true,         -- modules.profKnowledge.showDundun：显示顿顿货币
                showWhenDone = true,         -- modules.profKnowledge.showWhenDone：显示已完成来源
                professions  = {},           -- modules.profKnowledge.professions：各专业展开状态存档
                colors = {                   -- modules.profKnowledge.colors：专业知识点颜色设置
                    weekly  = { red = 0.0000, green = 0.4353, blue = 0.8667 }, -- weekly：周常颜色
                    catchUp = { red = 0.1176, green = 1.0000, blue = 0.0000 }, -- catchUp：追赶颜色
                    unique  = { red = 0.6431, green = 0.2078, blue = 0.9333 }, -- unique：唯一颜色
                    missing = { red = 1.0000, green = 0.5020, blue = 0.0000 }, -- missing：缺失颜色
                    unspent = { red = 1.0000, green = 0.4275, blue = 0.8078 }, -- unspent：未花费颜色
                },
            },
        },
    },
}
defaults.settings.modules.profKnowledge.expansion = GetExpansionLevel() == Enum.ExpansionLevel.WarWithin
    and Enum.ExpansionLevel.WarWithin or Enum.ExpansionLevel.Midnight -- modules.profKnowledge.expansion：资料片筛选（地心之战或至暗之夜）
ns.defaults = defaults

local function CopyValue(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, sub in pairs(v) do out[k] = CopyValue(sub) end
    return out
end

--- 把默认值合并进存档，不覆盖已设值
local function Merge(dst, src)
    for key, value in pairs(src) do
        if dst[key] == nil then
            dst[key] = CopyValue(value)
        elseif type(dst[key]) == "table" and type(value) == "table" then
            Merge(dst[key], value)
        end
    end
    return dst
end

ns.MergeDefaults = Merge

function ns.InitDB()
    _G.ADEDB_TRACKLIST = type(_G.ADEDB_TRACKLIST) == "table" and _G.ADEDB_TRACKLIST or {}
    if type(_G.ADEDB_TRACKLIST.settings) ~= "table" then _G.ADEDB_TRACKLIST.settings = {} end
    local db = Merge(_G.ADEDB_TRACKLIST, CopyValue(defaults))
    local p = db.settings.panel
    p.scale = math.max(0.5, math.min(2.0, tonumber(p.scale) or 1.0))
    p.bgAlpha = math.max(0, math.min(1, tonumber(p.bgAlpha) or defaults.settings.panel.bgAlpha))
    p.rowAlpha = math.max(0, math.min(1, tonumber(p.rowAlpha) or defaults.settings.panel.rowAlpha))
    p.hideInCombat = p.hideInCombat == true
    p.font.size = math.max(8, math.min(24, math.floor(tonumber(p.font.size) or 13)))
    db.settings.minimap.angle = tonumber(db.settings.minimap.angle) or 200
    ns.db = db
    return db
end
