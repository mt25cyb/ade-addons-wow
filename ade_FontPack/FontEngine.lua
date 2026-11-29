--[==[==========================================================================
    ade_FontPack / FontEngine.lua — 原生界面字体应用引擎（v6-r003）

    写入面严格限定 SetFont / SetShadowColor / SetShadowOffset：不改尺寸、锚点、缩放或 CVar。
    算法实证：TextTools/Fonts.lua:50-63,84-114,299-315,330-384（安全读取、回退、恢复）
    与 FontManager.lua:205-297,692-828,837-882（快照、目标发现、按类别应用）。
    不安装全局 metatable 钩子，不做 SweepExisting 全量接管（高风险，非用户要求）。
==========================================================================]==]
local _, ns = ...
local Catalog = ns.Catalog
if not Catalog then return end

local Engine = {}
ns.FontEngine = Engine

local tracked = setmetatable({}, { __mode = "k" })
local ownerOf = setmetatable({}, { __mode = "k" })
local originalGlobals, wroteGlobal = {}, {}
local pending = false

for key in pairs(Catalog.GLOBAL_KEYS) do originalGlobals[key] = _G[key] end

local function Profile()
    return ns.GetProfile and ns.GetProfile() or nil
end

local function LockFor(cat)
    for _, def in ipairs(Catalog.CATEGORIES) do
        if def.key == cat then return def.locked or {} end
    end
    return {}
end

local function readFont(obj)
    local ok, path, size, flags = pcall(obj.GetFont, obj)
    if not ok or path == nil then return nil end
    if type(path) ~= "string" and type(path) ~= "number" then return nil end
    if type(size) ~= "number" or size <= 0 then return nil end
    return { path = path, size = size, flags = flags or "" }
end

local function sameFont(a, b)
    if not a or not b then return false end
    return a.path == b.path and math.abs(a.size - b.size) < 0.01 and (a.flags or "") == (b.flags or "")
end

local function readShadow(obj)
    local okColor, r, g, b, a = pcall(obj.GetShadowColor, obj)
    local okOffset, x, y = pcall(obj.GetShadowOffset, obj)
    if okColor and okOffset then return { r = r, g = g, b = b, a = a, x = x, y = y } end
    return nil
end

local function usable(obj)
    if type(obj) ~= "table" then return false end
    if type(obj.GetFont) ~= "function" or type(obj.SetFont) ~= "function" then return false end
    local ok, forbidden = pcall(obj.IsForbidden, obj)
    return ok and forbidden ~= true
end

local function AddonRoot(name)
    for _, def in ipairs(Catalog.CATEGORIES) do
        if def.key == name then return name end
    end
    return name
end

local function DetectOwner(obj)
    local p = Profile()
    local ex = p and p.excluded or nil
    local ok, loc = pcall(obj.GetSourceLocation, obj)
    if ok and type(loc) == "string" then
        local name = loc:match("AddOns[/\\]([^/\\]+)[/\\]")
        if name and name ~= "ade_FontPack" and not name:find("^Blizzard_") then return name end
    end
    if ex then
        local cur = obj
        for _ = 1, 20 do
            if type(cur.GetName) ~= "function" then break end
            local okName, name = pcall(cur.GetName, cur)
            if okName and type(name) == "string" then
                for addon, excluded in pairs(ex) do
                    if excluded and addon ~= "" and name:sub(1, #addon):lower() == addon:lower() then
                        return addon
                    end
                end
            end
            if type(cur.GetParent) ~= "function" then break end
            cur = cur:GetParent()
            if not cur then break end
        end
    end
    return false
end

local function IsExcluded(obj)
    if rawget(obj, "IgnoreFontPack") == true then return true end
    local p = Profile()
    local ex = p and p.excluded or nil
    if not ex then return false end
    local any = false
    for _, v in pairs(ex) do
        if v == true then any = true; break end
    end
    if not any then return false end
    local owner = ownerOf[obj]
    if owner == nil then
        owner = DetectOwner(obj)
        ownerOf[obj] = owner
    end
    if owner and (ex[owner] == true or ex[AddonRoot(owner)] == true) then return true end
    return false
end

local function Resolve(cat, depth)
    if (depth or 0) > 1 then return nil end
    local p = Profile()
    if not p or not p.enabled then return nil end
    local raw = p.fonts and p.fonts[cat]
    if not raw or raw == "DEFAULT" then return nil end
    if raw == "INHERIT" then
        if cat == "ui" then return nil end
        return Resolve("ui", (depth or 0) + 1)
    end
    local entry = Catalog.FindFont(raw)
    return entry and entry.path or nil
end

local function Track(obj, cat)
    if tracked[obj] then
        tracked[obj].cat = tracked[obj].cat or cat
        return
    end
    local original = readFont(obj)
    if not original then return end
    tracked[obj] = {
        cat = cat,
        original = original,
        baseSize = original.size,
        originalShadow = readShadow(obj),
    }
end

local seen
local function Visit(obj, cat)
    if not usable(obj) or seen[obj] then return end
    seen[obj] = true
    Track(obj, cat)
end

local function Discover()
    seen = {}
    for cat, names in pairs(Catalog.CATEGORY_OBJECTS) do
        for _, name in ipairs(names) do
            if _G[name] then Visit(_G[name], cat) end
        end
    end
    if type(GetFonts) == "function" then
        local ok, list = pcall(GetFonts)
        if ok and type(list) == "table" then
            for _, entry in ipairs(list) do
                Visit(type(entry) == "string" and _G[entry] or entry, "ui")
            end
        end
    else
        for _, obj in pairs(_G) do
            if type(obj) == "table" and type(obj.GetObjectType) == "function" then
                local ok, kind = pcall(obj.GetObjectType, obj)
                if ok and kind == "Font" then Visit(obj, "ui") end
            end
        end
    end
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        if _G["ChatFrame" .. i] then Visit(_G["ChatFrame" .. i], "chat") end
    end
    for _, name in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }) do
        local tip = _G[name]
        if tip and type(tip.GetNumLines) == "function" then
            local ok, count = pcall(tip.GetNumLines, tip)
            if ok then
                for i = 1, math.min(count or 0, 60) do
                    Visit(_G[name .. "TextLeft" .. i], "tooltips")
                    Visit(_G[name .. "TextRight" .. i], "tooltips")
                end
            end
        end
    end
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local ok, plates = pcall(C_NamePlate.GetNamePlates)
        if ok then
            for _, plate in ipairs(plates) do
                if plate and plate.UnitFrame then Visit(plate.UnitFrame.name, "names") end
            end
        end
    end
    seen = nil
end

local function ApplyShadow(obj, rec, choice)
    local original = rec.originalShadow
    if choice == "DEFAULT" or not original then
        if rec.appliedShadow and original then
            pcall(obj.SetShadowColor, obj, original.r, original.g, original.b, original.a)
            pcall(obj.SetShadowOffset, obj, original.x, original.y)
            rec.appliedShadow = nil
        end
        return
    end
    if choice == "NONE" then
        pcall(obj.SetShadowOffset, obj, 0, 0)
    elseif choice == "SHADOW" then
        pcall(obj.SetShadowColor, obj, 0, 0, 0, 1)
        pcall(obj.SetShadowOffset, obj, 1, -1)
    end
    rec.appliedShadow = true
end

local function ApplyTarget(obj)
    local rec = tracked[obj]
    local p = Profile()
    if not rec or not p or not p.enabled or IsExcluded(obj) then return end
    local cat = rec.cat or "ui"
    local lock = LockFor(cat)

    local path = Resolve(cat) or rec.original.path
    local scale = (p.sizes and p.sizes[cat]) or 1
    if lock.size then scale = 1 end
    local size = rec.baseSize * scale

    local outline = (p.outlines and p.outlines[cat]) or "DEFAULT"
    if lock.outline then outline = "DEFAULT" end
    local flags = rec.original.flags or ""
    if outline == "NONE" then flags = ""
    elseif outline == "OUTLINE" or outline == "THICKOUTLINE" then flags = outline end

    local want = { path = path, size = size, flags = flags }
    local current = readFont(obj)
    if rec.failedFont ~= path and not sameFont(current, want)
       and not (sameFont(current, rec.applied) and sameFont(want, rec.requested)) then
        local ok, result = pcall(obj.SetFont, obj, path, size, flags)
        if (not ok or result == false) and path ~= rec.original.path then
            rec.failedFont = path
            path = rec.original.path
            want.path = path
            ok, result = pcall(obj.SetFont, obj, path, size, flags)
        end
        if ok and result ~= false then
            rec.applied = readFont(obj)
            rec.requested = want
        end
    else
        rec.applied, rec.requested = current, want
    end

    local shadow = (p.shadows and p.shadows[cat]) or "DEFAULT"
    if lock.shadow then shadow = "DEFAULT" end
    ApplyShadow(obj, rec, shadow)
end

local function RestoreObj(obj)
    local rec = tracked[obj]
    if not rec then return end
    local current = readFont(obj)
    if rec.applied and sameFont(current, rec.applied) then
        pcall(obj.SetFont, obj, rec.original.path, rec.original.size, rec.original.flags)
    end
    if rec.appliedShadow and rec.originalShadow then
        local s = rec.originalShadow
        pcall(obj.SetShadowColor, obj, s.r, s.g, s.b, s.a)
        pcall(obj.SetShadowOffset, obj, s.x, s.y)
    end
    rec.applied, rec.requested, rec.appliedShadow = nil, nil, nil
end

function Engine.RestoreAll()
    for obj in pairs(tracked) do RestoreObj(obj) end
    for key in pairs(Catalog.GLOBAL_KEYS) do
        if wroteGlobal[key] and _G[key] == wroteGlobal[key] then
            _G[key] = originalGlobals[key]
        end
        wroteGlobal[key] = nil
    end
end

function Engine.Apply()
    if InCombatLockdown and InCombatLockdown() then
        pending = true
        return
    end
    pending = false
    local p = Profile()
    if not p or not p.enabled then
        Engine.RestoreAll()
        ns.Callbacks.Fire("FONT_APPLIED", false)
        return
    end
    Discover()
    for obj in pairs(tracked) do ApplyTarget(obj) end
    for key, cat in pairs(Catalog.GLOBAL_KEYS) do
        local path = Resolve(cat)
        if path then
            if _G[key] ~= path then
                wroteGlobal[key] = path
                _G[key] = path
            end
        elseif wroteGlobal[key] then
            if _G[key] == wroteGlobal[key] then _G[key] = originalGlobals[key] end
            wroteGlobal[key] = nil
        end
    end
    ns.Callbacks.Fire("FONT_APPLIED", true)
end

function Engine.OnCombatEnd()
    if pending then
        pending = false
        Engine.Apply()
    end
end

function Engine.IsPending()
    return pending
end

function Engine.TrackedCount()
    local n = 0
    for _ in pairs(tracked) do n = n + 1 end
    return n
end
