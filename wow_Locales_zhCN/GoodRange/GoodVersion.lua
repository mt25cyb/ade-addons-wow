-- Version notes between players: each of our addons tells the guild and the group which version it
-- runs, and says once in chat when someone has a newer release. Good Addons reads the same notes
-- (its Discover > Guild list and its update marks), so players without it hear about updates too.
--
-- Drop-in: the same file works in any of our addons, unchanged. Add it to the TOC and call, once
-- the SavedVariables are loaded (PLAYER_LOGIN or later):
--   ns.GoodVersion:Init(MyAddonDB)   -- keeps its notes in MyAddonDB.goodVersion
--
-- Protocol (Good Addons listens to it, keep the format): addon message prefix "GoodVer",
-- text "1|<addon folder>|<version>", e.g. "1|GoodRange|0.9.1".
local ADDON, ns = ...

local PREFIX = "GoodVer"
local RESEND = 10 * 60     -- s; at most one note per channel in this time
local GROUP_DELAY = 8      -- s after the group changes
local GUILD_DELAY = 30     -- s after login, plus up to another 30

local GV = { sent = {}, pending = {} }
ns.GoodVersion = GV

local sv = {}              -- the SavedVariables part (Init), a throwaway table until then

local function meta(field)
  local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if not get then return nil end
  local ok, v = pcall(get, ADDON, field)
  return ok and type(v) == "string" and v or nil
end

local RAW = meta("Version")
-- What we send: the TOC version without a leading "v"; nothing while it's an unpackaged copy.
local MINE = RAW and not RAW:find("@", 1, true) and RAW:gsub("^[vV]", "") or nil
if MINE and (MINE == "" or #MINE > 24 or MINE:find("[;=:|%s]")) then MINE = nil end
-- What we compare with: the release part ("0.9.1" of a git build "0.9.1-3-gabc123").
local BASE = MINE and MINE:match("^(%d+[%d%.]*%d)") or (MINE and MINE:match("^%d+$"))
local TITLE = (meta("Title") or ADDON):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")

-- "1.6.31" -> { 1, 6, 31 }
local function parts(v)
  local t = {}
  for n in tostring(v):gmatch("%d+") do t[#t + 1] = tonumber(n) end
  return t
end

-- Is version a newer than b? Only when both look like version numbers of the same shape
-- (as Share.IsNewer in Good Addons).
function GV.IsNewer(a, b)
  local x, y = parts(a), parts(b)
  if #x == 0 or #y == 0 or (#x == 1) ~= (#y == 1) or math.abs(#x - #y) > 1 then return false end
  if (x[1] >= 1000) ~= (y[1] >= 1000) then return false end
  for i = 1, math.max(#x, #y) do
    local p, q = x[i] or 0, y[i] or 0
    if p ~= q then return p > q end
  end
  return false
end

-- A test build: alpha, beta, "2.1b3" or a git build ("1.2-4-gabc123"). Never told as an update.
function GV.IsTest(v)
  v = tostring(v):lower()
  return v:find("alpha", 1, true) ~= nil or v:find("beta", 1, true) ~= nil or v:find("%d[ab]%d*$") ~= nil
    or v:find("[%-%s_][ab]%d*$") ~= nil or v:find("%-g%x%x%x%x") ~= nil
end

local function major(v) return tonumber(tostring(v):match("%d+")) end

---------------------------------------------------------------------------------------------------
-- Sending

-- Midnight-engine clients (Retail, Forever) restrict addon messages inside instances.
local function restricted()
  return (WOW_PROJECT_MAINLINE and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE) or issecretvalue ~= nil
end

local function groupChannel()
  if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
  if IsInRaid() then return "RAID" end
  if IsInGroup() then return "PARTY" end
end

local function busy()
  if InCombatLockdown() then return true end
  local lock = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
  return lock and lock() == true or false
end

-- kind: "guild" or "group"
function GV:Send(kind)
  if not MINE or not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
  local channel
  if kind == "guild" then
    channel = IsInGuild() and "GUILD" or nil
  else
    channel = groupChannel()
    if channel and restricted() and IsInInstance() then channel = nil end
  end
  if not channel then return end
  if self.sent[channel] and GetTime() - self.sent[channel] < RESEND then return end
  if busy() then
    self.pending[kind] = true   -- after the fight (PLAYER_REGEN_ENABLED)
    return
  end
  self.sent[channel] = GetTime()
  C_ChatInfo.SendAddonMessage(PREFIX, ("1|%s|%s"):format(ADDON, MINE), channel)
end

local function later(delay, kind)
  C_Timer.After(delay, function() pcall(GV.Send, GV, kind) end)
end

---------------------------------------------------------------------------------------------------
-- Receiving

local function say(text)
  local chat = DEFAULT_CHAT_FRAME
  if chat then chat:AddMessage("|cffffd100" .. text .. "|r") else print(text) end
end

-- Anyone can send any number, so a version is believed when it is at most one major number above
-- ours, or once two different players had it (the first one's word is kept in sv.heard).
local function trusted(v, who)
  local m, b = major(v), major(BASE)
  if m and b and m - b <= 1 then return true end
  local h = sv.heard
  if not h or h.v ~= v then
    sv.heard = { v = v, by = who }
    return false
  end
  if h.by == who then return false end
  sv.heard = nil
  return true
end

local function receive(text, sender)
  if issecretvalue and (issecretvalue(text) or issecretvalue(sender)) then return end
  if type(text) ~= "string" or type(sender) ~= "string" then return end
  local who = Ambiguate(sender, "none")
  if who == UnitName("player") then return end
  local folder, v = text:match("^1|([^|]+)|([^|]+)$")
  if folder ~= ADDON or not BASE or #v > 24 or GV.IsTest(v) or not GV.IsNewer(v, BASE) then return end
  if sv.told and not GV.IsNewer(v, sv.told) then return end   -- told already (this one or newer)
  if not trusted(v, who) then return end
  sv.told = v
  say(((ns.L or function(s) return s end)("%s %s is out (seen with %s). Update it in the CurseForge app or on Wago.")):format(TITLE, v, who))
end

---------------------------------------------------------------------------------------------------

-- db: the addon's SavedVariables table; the notes go in db.goodVersion.
function GV:Init(db)   -- luacheck: no unused args
  if type(db) ~= "table" then return end
  db.goodVersion = type(db.goodVersion) == "table" and db.goodVersion or {}
  sv = db.goodVersion
end

local function login()
  later(GUILD_DELAY + math.random() * 30, "guild")
end

local groupTimer = false
local handlers = {
  PLAYER_LOGIN = login,
  GROUP_ROSTER_UPDATE = function()
    if groupTimer or not IsInGroup() then return end
    groupTimer = true
    C_Timer.After(GROUP_DELAY, function()
      groupTimer = false
      pcall(GV.Send, GV, "group")
    end)
  end,
  PLAYER_REGEN_ENABLED = function()
    for kind in pairs(GV.pending) do
      GV.pending[kind] = nil
      later(2 + math.random() * 3, kind)
    end
  end,
  CHAT_MSG_ADDON = function(prefix, text, _, sender)
    if issecretvalue and issecretvalue(prefix) then return end
    if prefix == PREFIX then receive(text, sender) end
  end,
}

pcall(function()
  local register = (C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) or RegisterAddonMessagePrefix
  if register then register(PREFIX) end
  local f = CreateFrame("Frame")
  for event in pairs(handlers) do f:RegisterEvent(event) end
  f:SetScript("OnEvent", function(_, event, ...) pcall(handlers[event], ...) end)
  if IsLoggedIn and IsLoggedIn() then login() end   -- loaded on demand, after login
end)
