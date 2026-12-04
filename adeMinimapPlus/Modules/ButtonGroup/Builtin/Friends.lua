-- adeMinimapPlus / Modules/ButtonGroup/Builtin/Friends.lua — 自建按钮：好友在线
-- 通过额外按钮 API 注册自己；tooltip 内容由本按钮提供，外观走 Modules/Tooltip/Template。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local mod = {}
ns.Modules.BuiltinFriends = mod

local CLASS_COLORS = RAID_CLASS_COLORS or {}

local function ShortName(fullName)
    return fullName and fullName:match("^([^%-]+)") or fullName
end

local function Gather()
    local guild, favorites, friends = {}, {}, {}
    local myName = UnitName("player")
    if IsInGuild() then
        for i = 1, GetNumGuildMembers() do
            local name, _, _, level, zone, _, _, note, online, _, classFile = GetGuildRosterInfo(i)
            if online and name then
                local short = ShortName(name)
                if short ~= myName then
                    guild[#guild+1] = { name = short, full = name, level = level, zone = zone,
                        note = note, class = classFile, kind = "guild" }
                end
            end
        end
    end
    local seen = {}
    if BNGetNumFriends then
        for i = 1, BNGetNumFriends() do
            local info = C_BattleNet.GetFriendAccountInfo(i)
            if info and info.gameInfo and info.gameInfo.isOnline and info.gameInfo.clientProgram == "WoW" then
                local gi = info.gameInfo
                local charName = gi.characterName or gi.name
                if charName then
                    local class = gi.classFilename
                    if not class and gi.classID then
                        local ci = C_CreatureInfo and C_CreatureInfo.GetClassInfo(gi.classID)
                        class = ci and ci.classFile
                    end
                    local entry = { name = charName, full = charName .. (gi.realmName and ("-" .. gi.realmName) or ""),
                        level = gi.characterLevel, zone = gi.areaName, class = class,
                        bnetName = info.battleTag or info.accountName, bnetID = info.bnetAccountID,
                        isFavorite = info.isFavorite, note = info.note or info.publicNote, kind = "bnet" }
                    seen[charName] = true
                    if entry.isFavorite then favorites[#favorites+1] = entry else friends[#friends+1] = entry end
                end
            end
        end
    end
    if C_FriendList and C_FriendList.GetNumFriends then
        for i = 1, C_FriendList.GetNumFriends() do
            local info = C_FriendList.GetFriendInfoByIndex(i)
            if info and info.connected and not seen[info.name] then
                friends[#friends+1] = { name = info.name, full = info.name, level = info.level,
                    zone = info.area, class = nil, note = info.notes, kind = "char" }
                seen[info.name] = true
            end
        end
    end
    local guildSet = {}
    for _, e in ipairs(guild) do guildSet[e.name] = true end
    for _, list in ipairs({ favorites, friends }) do
        for i = #list, 1, -1 do if guildSet[list[i].name] then table.remove(list, i) end end
    end
    local function byZone(a, b)
        if not a.zone or a.zone == "" then return false end
        if not b.zone or b.zone == "" then return true end
        if a.zone ~= b.zone then return a.zone < b.zone end
        return a.name < b.name
    end
    local function byTag(a, b)
        return (a.bnetName or a.name):lower() < (b.bnetName or b.name):lower()
    end
    table.sort(guild, byZone)
    table.sort(favorites, byTag)
    table.sort(friends, byTag)
    return guild, favorites, friends
end

--- tooltip 内容（外观由模板负责；数据一比一复刻 Tooltips.lua:27-634）。
function mod.Tooltip(anchor)
    local T = ns.Tooltip
    if not T then return end
    local guild, fav, friends = Gather()
    local s = ns.db and ns.db.settings
    local maxRows = tonumber(s and s.friendsMaxRows) or 0
    if maxRows < 0 then maxRows = 0 end
    if maxRows == 0 or maxRows > 30 then maxRows = 30 end
    local showNotes = s and s.friendsShowNotes

    local tt = T.Begin(anchor)
    T.Title(tt, ns.L and ns.L.SECTION_FRIENDS or "Friends Online", 0.9, 0.9, 0.9)

    local sections = {
        { title = "Favorites", list = fav },
        { title = "Guild", list = guild },
        { title = "Friends", list = friends },
    }
    local any = false
    for _, sec in ipairs(sections) do
        if #sec.list > 0 then
            any = true
            T.Line(tt, string.format("%s (%d)", sec.title, #sec.list), 1, 1, 1, false)
            local n = math.min(#sec.list, maxRows)
            for i = 1, n do
                local e = sec.list[i]
                local label = e.name or "?"
                if e.bnetName then label = "|cffffd100" .. e.bnetName .. "|r (" .. label .. ")" end
                if e.class and CLASS_COLORS[e.class] then
                    local c = CLASS_COLORS[e.class]
                    label = "|cff" .. string.format("%02x%02x%02x", math.floor(c.r*255), math.floor(c.g*255), math.floor(c.b*255)) .. label .. "|r"
                end
                if e.level then label = label .. " |cffb0b0b0" .. e.level .. "|r" end
                local zone = e.zone or ""
                if showNotes and e.note and e.note ~= "" then zone = zone .. " |cffbfbfbf" .. e.note .. "|r" end
                T.DoubleLine(tt, label, zone, 1, 1, 1, 0.75, 0.75, 0.75, false)
            end
            if #sec.list > n then
                T.Line(tt, string.format("...and %d more", #sec.list - n), 0.7, 0.7, 0.7, false)
            end
        end
    end
    if not any then T.Line(tt, "No friends online", 0.7, 0.7, 0.7, false) end
    T.Finish(tt)
end

local function OnClick()
    if InCombatLockdown() then
        UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1, 0.3, 0.3, 1)
        return
    end
    ToggleFriendsFrame()
end

function mod.Init()
    if not ns.RegisterExtraButton then return end
    ns.RegisterExtraButton({
        key = "friendsOnline", atlas = "housefinder_neighborhood-friends-icon", order = 20, addon = "adeMinimapPlus",
        onClick = OnClick, tooltip = mod.Tooltip,
    })
end
function mod.Apply() end

return mod
