-- ATT-NearbyReportExt / Data.lua — ATT link 解析、group 查询、忽略名单、Pin
-- 依据：AllTheThings/src/Commands.lua:85-112（Linkify / WaypointLink / GetLinkReference）
--       src/Modules/Vignette.lua:35-68,292-325（waypoint / 聊天输出）
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
local D = {}
ns.Data = D

local pairs, type, tonumber = pairs, type, tonumber

--- 解析 ATT 的 link 字符串，产出弹窗/清单共享的 entry。
--- 输入样例：|cffffff00|Hworldmap:map:x*10000:y*10000|h[...]|h|r |A:...|a|Haddon:ATT:search:npc:12345|h|cCOLOR[名称]|r|h +进度
function D.ParseLink(link)
    if type(link) ~= "string" then return nil end

    local operation, label = link:match("|Haddon:ATT:search:([^|]+)|h|c[^%[]*%[([^%]]+)%]")
    local kind, id
    if operation then kind, id = operation:match("^(%a+):(%d+)$") end
    if not label then
        label = link:match("|Hworldmap:[^|]+|h%[[^%]]*|a([^%]]+)%]")
    end
    local name = label and label:gsub("%s+", " ") or nil
    if not name or name == "" then return nil end

    local summary
    local tail = link:match("|r|h%s*(.-)%s*$")
    if tail then
        summary = tail:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                      :gsub("|H[^|]+|h", ""):gsub("|h", "")
                      :gsub("|A[^|]+|a", ""):gsub("%s+", " ")
        summary = summary:gsub("^%s+", ""):gsub("%s+$", "")
        if summary == "" then summary = nil end
    end

    local mapID, wx, wy = link:match("|Hworldmap:(%d+):(%d+):(%d+)|h")

    local key = kind and id and (kind .. ":" .. id) or name
    return {
        key = key,
        -- 复合标识：同一目标在不同时间/坐标发现应各自成一条（用户要求）
        uid = string.format("%s|%s|%s|%s", key, name, mapID or "-", wx and wx or wy or "-") .. "|" .. time(),
        name = name,
        text = (link:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                    :gsub("|H[^|]+|h", ""):gsub("|h", ""):gsub("|A[^|]+|a", "")
                    :gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")),
        status = summary,
        mapID = mapID and tonumber(mapID) or nil,
        worldX = wx and tonumber(wx) / 10000 or nil,
        worldY = wy and tonumber(wy) / 10000 or nil,
        kind = kind or "npc",
        id = id,
        link = link,
        searchLink = operation,           -- "npc:12345"，用于 app.GetLinkReference
        icon = nil,
        time = time(),
    }
end

--- 从 ATT 拿 group 补充图标（GetLinkReference 公开给外部插件用，Commands.lua:101-112）。
function D.Enrich(entry)
    if not entry or entry.icon then return entry end
    local app = _G.ATTC
    if not app or type(app.GetLinkReference) ~= "function" or not entry.searchLink then
        return entry
    end
    local ok, group = pcall(app.GetLinkReference, app, entry.searchLink)
    if ok and type(group) == "table" then
        entry.icon = group.icon or nil
        entry.group = group
    end
    return entry
end

--- Pin：原生 waypoint + 超级追踪（ATT Vignette.lua:35-40 同款）。
function D.Pin(entry)
    if not entry or not entry.mapID or not entry.worldX or not entry.worldY then return false end
    if not C_Map or not UiMapPoint then return false end
    if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(entry.mapID) then
        return false
    end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(entry.mapID, entry.worldX, entry.worldY))
    if C_SuperTrack then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
    return true
end

--- 打开 ATT 的 group 小窗：复刻聊天蓝色链接的 SetItemRef hook 内部逻辑
---（Commands.lua:51-62）。关键：用 IgnoreCache=true 重新查询拿完整 parent/hash/g，
--- 不能用 GetLinkReference 的 ShortCache group（缺 parent 链致窗口空白）。
--- 注意不能在 Shift 按下时调 SetItemRef——hook 会走「插入聊天链接」分支不开窗。
function D.OpenInATT(entry)
    local app = _G.ATTC
    if not app or not entry then return false end
    local cmd = entry.searchLink or entry.key
    if not cmd then return false end
    if type(app.GetCachedSearchResults) ~= "function" or type(app.SearchForLink) ~= "function"
        or type(app.CreateMiniListForGroup) ~= "function" then
        return false
    end
    if type(app.SetSkipLevel) == "function" then app.SetSkipLevel(2) end
    local ok, group = pcall(app.GetCachedSearchResults, app.SearchForLink, cmd, nil, { IgnoreCache = true })
    if type(app.SetSkipLevel) == "function" then app.SetSkipLevel(0) end
    if not ok or type(group) ~= "table" then return false end
    app:CreateMiniListForGroup(group)
    return true
end

--- 字体描边：none / outline（细）/ thick（粗，THICKOUTLINE 原生 flag）
function D.ApplyFontOutline(fs, key)
    if not fs or not fs.GetFont then return end
    local font, size = fs:GetFont()
    if not font or not size then return end
    local mode = ns.Setting and ns.Setting(key)
    local flag = ""
    if mode == "outline" then
        flag = "OUTLINE"
    elseif mode == "thick" then
        flag = "THICKOUTLINE"
    end
    fs:SetFont(font, size, flag)
end

--------------------------------------------------------------------------------
-- 显示格式化：进度动态色（ATT Modules.Color.GetProgressColor/Colorize，Color.lua:78-80,194,201）
--              坐标常规值（SD History/module.lua:735-737 用 x*100 保留 1 位）
--------------------------------------------------------------------------------
--- 解析 entry.status 的 "36 / 86 (41.86%)"，取 progress/total 供 ATT 上色。
function D.StatusText(entry)
    if not entry then return nil end
    local raw = entry.status
    if not raw or raw == "" then return nil end
    local app = _G.ATTC
    local color = app and app.Modules and app.Modules.Color
    local progress, total = raw:match("^(%d+)%s*/%s*(%d+)")
    if color and progress and total and type(color.GetProgressColor) == "function"
        and type(color.Colorize) == "function" then
        progress, total = tonumber(progress), tonumber(total)
        if total and total > 0 then
            local ok, rgb = pcall(color.GetProgressColor, math.min(1, progress / total))
            if ok and rgb then
                local ok2, colored = pcall(color.Colorize, raw, rgb)
                if ok2 and colored then return colored end
            end
        end
    end
    return raw
end

--- 坐标文本：<地图名称> [#<地图ID>] <x*100,y*100>（1 位小数），地图 ID 受设置控制。
function D.CoordText(entry)
    if not entry then return nil end
    local L = ns.L
    if not (entry.mapID and entry.worldX and entry.worldY) then
        return L.LIST_NO_COORDS
    end
    local mapName = ""
    if C_Map and type(C_Map.GetMapInfo) == "function" then
        local info = C_Map.GetMapInfo(entry.mapID)
        mapName = info and info.name or ""
    end
    local x, y = entry.worldX * 100, entry.worldY * 100
    if ns.Setting and ns.Setting("showMapID") then
        return string.format(L.TT_COORDS_ID, mapName, entry.mapID, x, y)
    end
    return string.format(L.TT_COORDS, mapName, x, y)
end

--------------------------------------------------------------------------------
-- Tooltip 信息（三段式）
-- 第一段：ATT 首行项信息（来源 / 随补丁添加 / ID / 物体类型 / 包含）
-- 第二段：Pin 坐标 <地图名称>(<地图ID>) x,y
-- 第三段：仅目标信息面板的按钮操作说明（每项一行）
-- 依据：ATT Interface - Information.lua:1330-1341(awp) / 1615(__type) /
--       1375-1376,1421(ID) / AllTheThings.lua:333-343(g 包含) / Search.lua:276(SourceSearcher)
--------------------------------------------------------------------------------
local function AddLine(tooltip, text)
    if text == nil or text == "" then return end
    tooltip:AddLine(text, 1, 0.82, 0)
end

local function ColorizePatch(patch)
    local app = _G.ATTC
    if app and app.Modules and app.Modules.Color and type(app.Modules.Color.GetPatchString) == "function" then
        local ok, text = pcall(app.Modules.Color.GetPatchString, patch)
        if ok and text then return text end
    end
    return tostring(patch)
end

local function SourceOf(group)
    local app = _G.ATTC
    if not app or type(app.SourceSearcher) ~= "table" or not group then return nil end
    local key = group.key or (group.npcID and "npcID" or group.objectID and "objectID")
    local id = group.npcID or group.objectID or group.itemID
    if not key or not id then return nil end
    local searcher = app.SourceSearcher[key]
    if type(searcher) ~= "function" then return nil end
    local ok, source = pcall(searcher, key, id)
    if ok and type(source) == "table" then
        return source.text or source.name or nil
    end
    return nil
end

local function ContainsOf(group)
    if not group or type(group.g) ~= "table" then return nil end
    local names, count = {}, 0
    for _, child in pairs(group.g) do
        if type(child) == "table" and (child.name or child.text) then
            count = count + 1
            if count <= 4 then names[#names + 1] = child.name or child.text end
        end
    end
    if count == 0 then return nil end
    local text = table.concat(names, ", ")
    if count > 4 then text = text .. string.format(" +%d", count - 4) end
    return text
end

--- 生成 tooltip 内容。mode="popup" 追加面板操作；mode="list" 追加清单操作。
function D.SetTooltip(tooltip, entry, mode)
    if not tooltip or not entry then return end
    local L = ns.L
    local group = entry.group

    -- 第一部分：ATT 首行项信息
    if group then
        local patch = group.awp
        if patch then AddLine(tooltip, L.TT_PATCH:format(ColorizePatch(patch)), nil) end
        local id = group.npcID or group.objectID or group.itemID or entry.id
        if id then AddLine(tooltip, L.TT_ID:format(tostring(id)), nil) end
        if group.__type then AddLine(tooltip, L.TT_TYPE:format(tostring(group.__type)), nil) end
        local source = SourceOf(group)
        if source then AddLine(tooltip, L.TT_SOURCE:format(source), nil) end
        local contains = ContainsOf(group)
        if contains then AddLine(tooltip, L.TT_CONTAINS:format(contains), nil) end
    end

    -- 第二部分：Pin 坐标（常规值 + 地图 ID 开关）
    AddLine(tooltip, D.CoordText(entry))

    -- 第三部分：按上下文追加操作提示（每项一行）
    tooltip:AddLine(" ", 1, 1, 1)
    if mode == "popup" then
        tooltip:AddLine(L.TT_OP_TARGET, 1, 1, 1)
        tooltip:AddLine(L.TT_OP_CLOSE, 1, 1, 1)
        tooltip:AddLine(L.TT_OP_PIN, 1, 1, 1)
        tooltip:AddLine(L.TT_OP_ATT, 1, 1, 1)
        -- Alt 拖动已删除；关闭按钮信息已移到关闭按钮自身 tooltip
    elseif mode == "list" then
        tooltip:AddLine(L.TT_OP_LIST_PIN, 1, 1, 1)
        tooltip:AddLine(L.TT_OP_LIST_TARGET, 1, 1, 1)
        tooltip:AddLine(L.TT_OP_LIST_LINK, 1, 1, 1)
        tooltip:AddLine(L.TT_OP_LIST_REMOVE, 1, 1, 1)
    end
end

--- 忽略名单（自建存档，ATT 的 Ignored 表是 local 无公开 API）。
local ignored
local function EnsureIgnored()
    if ignored then return ignored end
    if not ns.db then return nil end
    if type(ns.db.ignored) ~= "table" then ns.db.ignored = {} end
    ignored = ns.db.ignored
    return ignored
end

function D.IsIgnored(key)
    local t = EnsureIgnored()
    return t and t[key] == true or false
end

function D.SetIgnored(key, value, name)
    local t = EnsureIgnored()
    if not t or not key then return end
    t[key] = value and true or nil
    -- 忽略清单自登记名称：不依赖持久化清单（清单清空后仍能显示名称）
    if ns.db then
        if type(ns.db.ignoredNames) ~= "table" then ns.db.ignoredNames = {} end
        if value and name then
            ns.db.ignoredNames[key] = name
        elseif not value then
            ns.db.ignoredNames[key] = nil
        end
    end
end

function D.GetIgnored()
    local t = EnsureIgnored()
    return t or {}
end

--- 按 key 查名称：从忽略清单自登记的 db.ignoredNames 读取。
function D.GetIgnoredName(key)
    if not key or not ns.db or type(ns.db.ignoredNames) ~= "table" then return nil end
    return ns.db.ignoredNames[key]
end

return D
