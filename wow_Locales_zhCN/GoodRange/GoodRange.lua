-- Good Range: distance to the target from range checks, shown on a sliding range tape or as a
-- number with a zone badge. Colours come from your class zones: blue melee, green shoot / cast /
-- heal, red dead zone, grey out of range.
local _, ns = ...

local issecret = issecretvalue or function() return false end
local L = ns.L
local API = ns.API
-- ~30 ticks a second (10 while nobody moves, see IDLE_TICK): each checks only the two steps
-- around the distance (see measure), so a crossing is timed to a tick; the display carries the
-- estimate on between ticks.
local TICK = 0.03
local MELEE = ns.Zones.MELEE
local Estimator = ns.Estimator
-- Some spells reach "anywhere" (50000 yd); as a range step they would put a far target in a
-- 100-50000 yd bracket and show its middle. No attack or heal reaches past the longest item step.
local MAX_STEP = 100

-- Range items: Classic Era and WoW: Forever (interface 1xxxx) prefer the Era list, the rest the
-- modern one; each falls back on the other, and only items the client knows are used.
local interface = select(4, GetBuildInfo())
local CLASSIC_RULES = interface < 20000
local RETAIL = interface >= 100000
local _, playerClass = UnitClass("player")

local function itemLists(a, b)
  local out = {}
  for _, list in ipairs({ a, b }) do
    for range, ids in pairs(list) do
      out[range] = out[range] or {}
      for _, id in ipairs(ids) do table.insert(out[range], id) end
    end
  end
  return out
end

ns.DEFAULTS = {
  inCombat = true, outOfCombat = true, friendly = true, enemyPlayers = true, enemyNPCs = true,
  hideFar = false,   -- hide a display or label while its unit is out of range (past your zones)
  hideNear = false,  -- or while it is in range (in your zones)
  mouseover = false, mouseoverScale = 100, mouseoverOpacity = 100,
  mouseoverX = 14, mouseoverY = 4,   -- from the pointer's tip to the label's nearest edge
  -- Party & raid: a label on each member's frame; "number" or "label" (the focus label's look);
  -- its right edge from the frame's right edge
  group = false, groupLook = "number", groupScale = 100, groupOpacity = 100, groupX = -4, groupY = 0,
  unlocked = false, focus = false, focusScale = 100, focusOpacity = 100,
}
-- Each display's look (db.frame, db.plate): every display has its own.
ns.LOOK = {
  display = "tape", width = 130, height = 31, fontSize = 32, ppy = 20, badgeScale = 100,
  font = "Interface\\AddOns\\GoodRange\\media\\Changa-Bold.ttf", showUnit = true, ydGap = 2,
  align = "center", opacity = 100, strata = "MEDIUM",
}
-- The layers a display can draw in (frame strata), for its Layer setting: value, name, what it does
ns.STRATAS = {
  { "LOW", "Low", "Under other addons' frames: unit frames, WeakAuras and cast bars draw over it." },
  { "MEDIUM", "Medium", "Over most unit frames, such as the game's target frame. As before v0.11.2." },
  { "HIGH", "High", "Over nearly every frame, action bars and most addons included." },
}
-- The two displays: the unit frame one (on the screen where you put it, for example under your
-- target frame) and the nameplate one. x / y: the nameplate display's centre from the nameplate's
-- (y nil: not placed yet, gap px above the nameplate, see plateY).
ns.DISPLAYS = {
  frame = { on = true, flip = false },
  plate = { on = false, x = 0, gap = 2 },
}
-- The focus came with TBC; a client without it gets no focus option.
ns.HAS_FOCUS = FocusFrame ~= nil or interface >= 20000

local db
local used   -- while this character uses another's settings (Profiles): them as applied
local function deepCopy(v)
  if type(v) ~= "table" then return v end
  local t = {}
  for k, x in pairs(v) do t[k] = deepCopy(x) end
  return t
end
local groups = {}        -- ascending by range: { range, harmItem, friendItem, interact, spells }
local spellbook = { known = {}, generic = { harm = {}, help = {} } }   -- filled by build()
local spans, spanKey = {}, ""   -- the zones for the current target (see Zones.build)
local secrets = { spell = 0, item = 0, speed = 0 }

local function say(msg) print("|cff66ccffGood Range|r " .. msg) end

-- Checkers --------------------------------------------------------------------------------

local function group(range)
  for _, g in ipairs(groups) do
    if g.range == range then return g end
  end
  local g = { range = range, spells = {} }
  groups[#groups + 1] = g
  return g
end

local function itemReady(id)
  local getInfo = C_Item.GetItemInfo or GetItemInfo
  return C_Item.IsItemDataCachedByID(id) and getInfo(id) ~= nil
end

local function pickItem(ids)
  for _, id in ipairs(ids) do
    if itemReady(id) then return id end
    C_Item.RequestLoadItemDataByID(id)
  end
end

local INTERACT = { [3] = 8, [4] = 28 }
local INTERACT_RACE = { Tauren = { [3] = 6, [4] = 25 }, Scourge = { [3] = 7, [4] = 27 } }

local function build()
  wipe(groups)
  API.ForgetSpells()
  local harmItems = CLASSIC_RULES and itemLists(ns.ERA_HARM_ITEMS, ns.HARM_ITEMS)
    or itemLists(ns.HARM_ITEMS, ns.ERA_HARM_ITEMS)
  local friendItems = CLASSIC_RULES and itemLists(ns.ERA_FRIEND_ITEMS, ns.FRIEND_ITEMS)
    or itemLists(ns.FRIEND_ITEMS, ns.ERA_FRIEND_ITEMS)
  for range, ids in pairs(harmItems) do group(range).harmItem = pickItem(ids) end
  for range, ids in pairs(friendItems) do group(range).friendItem = pickItem(ids) end
  local _, race = UnitRace("player")
  for index, range in pairs(INTERACT_RACE[race] or INTERACT) do group(range).interact = index end

  local harmWork, helpWork, known, helpIds = {}, {}, {}, {}
  for _, id in ipairs(API.Spellbook()) do
    local info = API.GetSpellInfo(id)
    if info then
      known[info.name] = id
      local min, max = info.minRange or 0, info.maxRange or 0
      if max > MAX_STEP then max = 0 end
      -- A spell with a minimum range says "false" up close too, so it can't bound the bracket by
      -- its reach; its minimum is a step of its own (a hunter's dead zone ends where Auto Shot
      -- says it can fire, see check).
      if max > 0 and min == 0 then table.insert(group(max).spells, id) end
      if max > min and min > MELEE then
        local g = group(min)
        g.minSpells = g.minSpells or {}
        table.insert(g.minSpells, { id, max })
      end
      -- Fallback zones for classes / clients the list in Zones.lua does not cover.
      local harmful, helpful = API.IsSpellHarmful(id), API.IsSpellHelpful(id)
      if harmful and max > MELEE then
        harmWork[#harmWork + 1] = { min, max }
      elseif helpful and max > 0 then
        helpWork[#helpWork + 1] = { min, max }
        helpIds[#helpIds + 1] = id
      end
    end
  end
  spellbook.known = known
  spellbook.generic = { harm = ns.Zones.merge(harmWork), help = ns.Zones.merge(helpWork) }
  spellbook.helpIds = helpIds
  -- talents and spec change only with the spells (a rebuild); the form is read each time
  spellbook.mainTree = (playerClass == "SHAMAN" or playerClass == "PALADIN") and API.MainTree() or nil
  spellbook.role = RETAIL and API.SpecRole() or nil
  -- a new spec has its own zones (see ns.UseZones)
  if db and ns.UseZones() then
    ns.ApplyLayout()
    if ns.RefreshOptions then ns.RefreshOptions() end
  end

  for i = #groups, 1, -1 do
    local g = groups[i]
    if not g.harmItem and not g.friendItem and not g.interact and #g.spells == 0 and not g.minSpells then
      table.remove(groups, i)
    end
  end
  table.sort(groups, function(a, b) return a.range < b.range end)
  if ns.ForgetBracket then ns.ForgetBracket() end
  if ns.OnZonesChanged then ns.OnZonesChanged() end
end

local rebuildPending
local function rebuildSoon()
  if rebuildPending then return end
  rebuildPending = true
  C_Timer.After(1, function() rebuildPending = false; build() end)
end

-- true / false / nil (unknown) for one range step, and what gave the answer and its ID (for /grange
-- list; no strings are built here, it runs many times a second).
local check

-- Is an enemy within max yd by any step above g? (Out of a min-range spell's range can be either
-- side of it.)
local function within(g, max, unit, restricted)
  for _, o in ipairs(groups) do
    if o.range > g.range and o.range <= max and check(o, unit, true, restricted) == true then return true end
  end
  return false
end

function check(g, unit, hostile, restricted)
  -- a min-range spell answers first at its minimum, so the dead zone ends exactly where it
  -- can fire: in range = past the minimum; out of range = inside it, if a step up to its reach
  -- says the enemy is that close
  if hostile and g.minSpells then
    for _, m in ipairs(g.minSpells) do
      local v = API.IsSpellInRange(m[1], unit)
      if issecret(v) then
        secrets.spell = secrets.spell + 1
      elseif v == true then
        return false, "min", m[1]
      elseif v == false and within(g, m[2], unit, restricted) then
        return true, "min-", m[1]
      end
    end
  end
  local item = hostile and g.harmItem or g.friendItem
  if item and not restricted then
    local v = API.IsItemInRange(item, unit)
    if issecret(v) then
      secrets.item = secrets.item + 1
    else
      local inRange = v == true or v == 1
      return inRange, inRange and "item" or "item-"
    end
  end
  if g.interact and not restricted then
    local v = CheckInteractDistance(unit, g.interact)
    if not issecret(v) then
      return v and true or false, v and "interact" or "interact-"
    end
  end
  for _, id in ipairs(g.spells) do
    local v = API.IsSpellInRange(id, unit)
    if issecret(v) then
      secrets.spell = secrets.spell + 1
    elseif v ~= nil then
      return v, v and "spell" or "spell-", id
    end
  end
  return nil
end

-- A tracker follows one unit (the target, the focus): its last bracket, when its steps were last
-- scanned, and its distance estimate.
local function newTracker(unit)
  return { unit = unit, est = Estimator.new(), res = {}, lastLo = 0 }
end
local T, F, M = newTracker("target"), newTracker("focus"), newTracker("mouseover")
local ticking = { T, F, M }

-- lo: the largest step reported out (below hi), hi: the smallest step reported in.
local function scan(tr, hostile, restricted, from, to)
  local hi, hiI
  local res = tr.res
  for i = from, to do
    local g = groups[i]
    local r, why, id = check(g, tr.unit, hostile, restricted)
    res[i] = r
    if tr == T then g.result, g.last, g.lastId = r, why, id end   -- what /grange list shows
    if r == true and not hi then hi, hiI = g.range, i end
  end
  local lo, loI = 0, nil
  for i = from, to do
    local g = groups[i]
    if res[i] == false and (not hi or g.range < hi) and g.range > lo then lo, loI = g.range, i end
  end
  return lo, hi, loI, hiI
end

-- Checking every step is the expensive part. Each tick only the two steps bounding the last
-- bracket (its edges) are checked, so a crossing is timed to the frame. The steps around them are
-- scanned as soon as an edge changes and every WINDOW_EVERY s; all steps every FULL_EVERY s, on a
-- new target, and whenever the answer could lie outside that window. No scan comes sooner than
-- SCAN_MIN s after the last one, so steps that give no answer can't make it scan every frame.
local WINDOW_EVERY, FULL_EVERY, SCAN_MIN = 0.2, 0.5, 0.05
-- While you and every unit followed stand still (see the driver), no step can be crossed: the
-- range is checked every IDLE_TICK s then, and the steps around it scanned IDLE_SLOW times as
-- rarely.
local IDLE_TICK, IDLE_SLOW = 0.1, 4
local idle = false

-- tr: the tracker to forget, or nil for both (the steps changed)
function ns.ForgetBracket(tr)
  for _, t in ipairs(tr and { tr } or ticking) do
    t.nextWindow, t.nextFull, t.lastScan, t.loIdx, t.hiIdx = 0, 0, -1, nil, nil
  end
end
ns.ForgetBracket()

-- the steps around the last bracket, or all of them
local function rescan(tr, hostile, restricted, now)
  local n = #groups
  local lo, hi, loI, hiI
  if now < tr.nextFull and (tr.loIdx or tr.hiIdx) then
    local from = math.max(1, (tr.loIdx or 1) - 1)
    local to = math.min(n, (tr.hiIdx or n) + 1)
    lo, hi, loI, hiI = scan(tr, hostile, restricted, from, to)
    local outside = (not hi and to < n) or (hiI == from and from > 1) or (not loI and from > 1)
    if not outside then
      tr.loIdx, tr.hiIdx = loI, hiI
      return lo, hi
    end
  end
  lo, hi, loI, hiI = scan(tr, hostile, restricted, 1, n)
  tr.loIdx, tr.hiIdx = loI, hiI
  tr.nextFull = now + FULL_EVERY * (idle and IDLE_SLOW or 1)
  return lo, hi
end

local function measure(tr, hostile, now)
  local restricted = InCombatLockdown() and not hostile
  local loIdx, hiIdx = tr.loIdx, tr.hiIdx
  if (loIdx or hiIdx) and now < tr.nextWindow
      and (not loIdx or check(groups[loIdx], tr.unit, hostile, restricted) == false)
      and (not hiIdx or check(groups[hiIdx], tr.unit, hostile, restricted) == true) then
    return tr.lastLo, tr.lastHi   -- both edges as they were
  end
  if now - tr.lastScan < SCAN_MIN then return tr.lastLo, tr.lastHi end
  tr.lastScan, tr.nextWindow = now, now + WINDOW_EVERY * (idle and IDLE_SLOW or 1)
  tr.lastLo, tr.lastHi = rescan(tr, hostile, restricted, now)
  return tr.lastLo, tr.lastHi
end

local function speedOf(unit)
  local v = GetUnitSpeed(unit)
  if v == nil then return nil end
  if issecret(v) then
    secrets.speed = secrets.speed + 1
    return nil
  end
  return v
end

-- Used when the game gives it (open world); in dungeons it is hidden and B works from rates.
local function playerPos()
  local y, x = UnitPosition("player")
  if not y or issecret(y) or issecret(x) then return nil end
  return x, y
end

-- Zones -------------------------------------------------------------------------------------

local hostileTarget = true


-- Can one of your heals or buffs go on this unit? (A spell that can't target it, like Mend Pet
-- on a player, gives no range answer at all.) Checked once per target / focus.
local helpable = {}
local function canHelp(unit)
  if helpable[unit] == nil then
    helpable[unit] = false
    for _, id in ipairs(spellbook.helpIds or {}) do
      local v = API.IsSpellInRange(id, unit)
      if not issecret(v) and v ~= nil then
        helpable[unit] = true
        break
      end
    end
  end
  return helpable[unit]
end

-- A friendly player none of your heals or buffs can reach: the distance in grey all the way
-- (green and blue mean you can act from there).
local FRIEND_ONLY = { { 0, math.huge, "far", "FRIENDLY" } }

-- The zones from what you can use right now (form, rage / mana, cooldowns, weapon, combat)
-- against an enemy or a friend (unit: whose heal / buff reach to check; nil: any you can help).
-- auto: as Auto gives them, without the ranges set in Settings > Zones
local ctx = { class = playerClass, getInfo = API.GetSpellInfo, usable = API.IsUsable, ready = API.IsReady }
local function zonesFor(hostile, unit, auto)
  ctx.hostile, ctx.known, ctx.generic = hostile, spellbook.known, spellbook.generic
  ctx.form = playerClass == "DRUID" and API.Form() or nil
  ctx.mainTree, ctx.primaryRole = spellbook.mainTree, spellbook.role
  if not hostile and unit and not canHelp(unit) then return FRIEND_ONLY, {}, ctx end
  local new, diag = ns.Zones.build(ctx)
  local own = db and not auto and not db.zones.auto and db.zones[hostile and "list" or "friendly"]
  if own then new = ns.Zones.fromList(own) end
  return new, diag, ctx
end

-- What Auto gives right now (your class, spec, spells and talents, form) on enemies, or on
-- friendly targets you can heal or buff, as the zones in a row (see Zones.partition)
function ns.AutoZones(friendly)
  return ns.Zones.partition((zonesFor(not friendly, nil, true)), friendly)
end

-- Rebuilds the target's zones; true if they changed.
local function refreshZones()
  local new, diag, c = zonesFor(hostileTarget, "target")
  ns.diag = { class = playerClass, form = c.form, mainTree = c.mainTree, spells = diag }
  local parts = {}
  for _, sp in ipairs(new) do parts[#parts + 1] = table.concat(sp, ",") end
  local key = table.concat(parts, ";")
  if key == spanKey then return false end
  spans, spanKey = new, key
  return true
end

-- d in yd -> kind, badge text
local function zoneAt(d)
  return ns.Zones.at(d, spans)
end

-- UI ----------------------------------------------------------------------------------------
-- Two displays, each with its own look: the unit frame one, where you put it on the screen (db.frame),
-- and the nameplate one, on the target's nameplate (db.plate). With only the nameplate one on, the
-- unit frame one stands in while the target has no nameplate.

local tape = ns.Tape.New(UIParent, "GoodRangeTape")   -- the unit frame display
local root = tape.root
root:SetMovable(true)
root:SetClampedToScreen(true)
root:RegisterForDrag("LeftButton")
local plateTape = ns.Tape.New(UIParent, "GoodRangePlate")   -- the nameplate display
local plateRoot = plateTape.root
plateRoot:Hide()
local plate, anchor   -- the target's nameplate the nameplate display is on, and the part it's placed by
local plateFlip       -- the nameplate display is below the nameplate, turned over
local focusPlate   -- the focus's nameplate the focus label hangs over, if any (see placeFocus)
local targetOn, focusOn, mouseOn = false, false, false   -- which units are followed (see RefreshShown)
local farTarget = false   -- the target is hidden by Hide when out of range / in range
local editPage   -- the settings page open now ("plate", "frame" ...), nil while closed
-- After hanging on a nameplate, the game can hand the frame back no longer movable (Retail 12.x):
-- make it movable again before each drag, and never let a refusal raise an error.
local function drag(self)
  if not self:IsMovable() then pcall(self.SetMovable, self, true) end
  pcall(self.StartMoving, self)
end
root:SetScript("OnDragStart", function(self)
  if ns.ShowSettingsPage then ns.ShowSettingsPage("frame") end
  drag(self)
end)
root:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local point, _, rel, x, y = self:GetPoint()
  if x and not issecret(x) and not issecret(y) then db.frame.pos = { point, rel, x, y } end
end)
root:Hide()

-- the label's badge drags on its own; once dragged it stays where it was put, wherever the number goes
local badge = tape.badge
badge:SetMovable(true)
badge:SetClampedToScreen(true)
badge:RegisterForDrag("LeftButton")
badge:SetScript("OnDragStart", drag)
badge:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local point, _, rel, x, y = self:GetPoint()
  if x and not issecret(x) and not issecret(y) then db.frame.badgePos = { point, rel, x, y } end
end)

-- The nameplate frame is taller than what it draws: go by its health bar, or by the name when
-- that sits above the bar. Nameplate addons (Plater) draw their own frame; it is used when shown.
local function plateAnchor(p)
  local uf = p.unitFrame and p.unitFrame:IsShown() and p.unitFrame or p.UnitFrame
  local bar = uf and uf.healthBar
  if not bar then return p end
  local name = uf.name
  if name and name:IsShown() then
    local bottom, top = name:GetBottom(), bar:GetTop()
    if bottom and top and not issecret(bottom) and not issecret(top) and bottom >= top - 1 then return name end
  end
  return bar
end

local function plateOf(unit)
  return C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit) or nil
end

local function layoutDisplay(tp, t, flip)
  tp:SetLayout(t.width, t.height, t.fontSize, t.ppy, t.font, t.display, t.badgeScale / 100, t.showUnit, flip, t.ydGap, t.align)
end
-- below the nameplate the nameplate display turns over: the ruler by the nameplate, the number under it
local function layoutPlate()
  plateFlip = (db.plate.y or 1) < 0
  layoutDisplay(plateTape, db.plate, plateFlip)
end

-- The nameplate display's centre from the anchor's: db.plate.x / y. Not placed yet (a new install,
-- or v0.9, which kept the gap between the nameplate and the display's bottom): from that gap, once
-- both sizes are known.
local function plateY()
  local t = db.plate
  if not t.y then
    local ah, as, rs = anchor:GetHeight(), anchor:GetEffectiveScale(), plateRoot:GetEffectiveScale()
    if not ah or issecret(ah) or not as or issecret(as) then ah, as = 10, rs end
    t.y = math.floor(ah * as / rs / 2 + (t.gap or 2) + plateRoot:GetHeight() / 2 + 0.5)
    t.gap = nil
  end
  return t.y
end

-- Which display shows: the nameplate one while the target has a nameplate; the unit frame one
-- when it's on, or standing in for a missing nameplate. While the settings are open they show
-- without a target too (a sample), and the unit frame one shows faded on its page when it's off.
local function showDisplays()
  local live = targetOn and not farTarget or db.unlocked
  local onPlate = live and db.plate.on and plate ~= nil
  local onFrame = live and (db.frame.on or db.plate.on and not plate)
  local faded = not onFrame and db.unlocked and editPage == "frame"
  plateRoot:SetShown(onPlate)
  root:SetShown(onFrame or faded)
  if faded then tape:SetAlpha(0.4) elseif not tape.noData then tape:SetAlpha(1) end
end

-- The unit frame display where it was put on the screen; the nameplate one on the target's
-- nameplate when it's on and the target has one. A target the display is not shown for (see
-- RefreshShown) gets no plate, so the settings' sample stays put.
local function place()
  plate = targetOn and db.plate.on and plateOf("target") or nil
  anchor = nil
  if plate then
    local ok, a = pcall(plateAnchor, plate)
    anchor = ok and a or plate
  end
  local f = db.frame
  root:ClearAllPoints()
  if f.pos then
    root:SetPoint(f.pos[1], UIParent, f.pos[2], f.pos[3], f.pos[4])
  else
    root:SetPoint("CENTER", UIParent, "CENTER", 0, 110)   -- roughly above the character
  end
  -- a dragged badge stays where it was put
  if f.display == "label" then
    badge:ClearAllPoints()
    if f.badgePos then
      badge:SetPoint(f.badgePos[1], UIParent, f.badgePos[2], f.badgePos[3], f.badgePos[4])
    else
      badge:SetPoint("RIGHT", root, "LEFT", -tape.badgeGap, 0)
    end
  end
  tape:SetUnlocked(db.unlocked)
  if db.unlocked and UnitExists("target") and not targetOn then
    tape.hint:SetText(L("Not shown for this target: friendly NPCs and the Show settings skip it."))
  elseif db.unlocked and db.plate.on and not db.frame.on then
    tape.hint:SetText(L("Shown while the target has no nameplate. Drag to move."))
  end
  plateTape:SetUnlocked(db.unlocked)
  plateTape.badge:EnableMouse(false)   -- the badge goes with the number here
  if anchor then
    local y = plateY()
    if (y < 0) ~= plateFlip then layoutPlate() end
    -- the label's badge hangs off the number's left: centre the pair, not the number
    local shift = db.plate.display == "label" and (plateTape.badgeW + plateTape.badgeGap) / 2 or 0
    plateRoot:ClearAllPoints()
    plateRoot:SetPoint("CENTER", anchor, "CENTER", db.plate.x + shift, y)
    plateTape.hint:SetText(L("Drag it: it snaps to the nameplate's middle, and turns over below it."))
  end
  showDisplays()
end

-- Dragging the nameplate display: by its offsets from the nameplate, so it snaps to the
-- nameplate's middle and turns over once below it.
local SNAP = 10   -- px from the middle that snap to it
local dragging    -- where the drag started: offsets and cursor
local function cursor()
  local x, y = GetCursorPosition()
  local s = plateRoot:GetEffectiveScale()
  return x / s, y / s
end
plateRoot:SetScript("OnMouseDown", function(_, button)
  if button ~= "LeftButton" or not anchor or not db.unlocked then return end
  if ns.ShowSettingsPage then ns.ShowSettingsPage("plate") end
  local cx, cy = cursor()
  dragging = { x = db.plate.x, y = plateY(), cx = cx, cy = cy }
end)
plateRoot:SetScript("OnMouseUp", function() dragging = nil end)
plateRoot:SetScript("OnHide", function() dragging = nil end)
plateRoot:SetScript("OnUpdate", function()
  if not dragging then return end
  local cx, cy = cursor()
  local x = math.floor(dragging.x + cx - dragging.cx + 0.5)
  if math.abs(x) < SNAP then x = 0 end
  local y = math.floor(dragging.y + cy - dragging.cy + 0.5)
  if x ~= db.plate.x or y ~= db.plate.y then
    db.plate.x, db.plate.y = x, y
    place()
  end
end)

-- The focus label: one look whatever the display, dragged on its own while the settings are open.
local focusLabel = ns.Tape.Focus.New(UIParent, "GoodRangeFocus")
local focusRoot = focusLabel.root
focusRoot:SetMovable(true)
focusRoot:SetClampedToScreen(true)
focusRoot:RegisterForDrag("LeftButton")
focusRoot:SetScript("OnDragStart", function(self)
  if not focusPlate then drag(self) end
end)
focusRoot:SetScript("OnDragStop", function(self)
  if focusPlate then return end
  self:StopMovingOrSizing()
  local point, _, rel, x, y = self:GetPoint()
  if x and not issecret(x) and not issecret(y) then db.focusPos = { point, rel, x, y } end
end)
focusRoot:Hide()

-- The mouseover label: the focus label's look, beside the cursor while a unit is under it (not
-- your target, which the display shows already).
local mouseLabel = ns.Tape.Focus.New(UIParent, "GoodRangeMouseover")
local mouseRoot = mouseLabel.root
mouseRoot:SetFrameStrata("TOOLTIP")
mouseRoot:Hide()
local cursorX, cursorY
mouseRoot:SetScript("OnUpdate", function(self)
  if not UnitExists("mouseover") then
    ns.RefreshShown()
    return
  end
  local x, y = GetCursorPosition()
  if x == cursorX and y == cursorY then return end
  cursorX, cursorY = x, y
  local scale = UIParent:GetEffectiveScale()
  self:ClearAllPoints()
  -- right of the pointer's tip and above it by default, clear of the arrow; the offsets are from
  -- the tip to the label's nearest edge (left or right of it, above or below)
  local ox, oy = db.mouseoverX or 14, db.mouseoverY or 4
  self:SetPoint((oy < 0 and "TOP" or "BOTTOM") .. (ox < 0 and "RIGHT" or "LEFT"), UIParent, "BOTTOMLEFT",
    x / scale + ox, y / scale + oy)
end)
mouseRoot:SetScript("OnShow", function() cursorX = nil end)

-- Over the focus's nameplate with the same offsets as the display (just above the display when
-- the focus is the target too); otherwise where it was put on the screen.
local function placeFocus()
  focusPlate = focusOn and db.plate.on and plateOf("focus") or nil
  focusRoot:ClearAllPoints()
  local below = (db.plate.y or 1) < 0
  if focusPlate and focusPlate == plate then
    if below then
      focusRoot:SetPoint("TOP", plateRoot, "BOTTOM", 0, -2)
    else
      focusRoot:SetPoint("BOTTOM", plateRoot, "TOP", 0, 2)
    end
  elseif focusPlate then
    local ok, a = pcall(plateAnchor, focusPlate)
    a = ok and a or focusPlate
    if below then
      focusRoot:SetPoint("TOP", a, "BOTTOM", db.plate.x, -2)
    else
      focusRoot:SetPoint("BOTTOM", a, "TOP", db.plate.x, 2)
    end
  elseif db.focusPos then
    focusRoot:SetPoint(db.focusPos[1], UIParent, db.focusPos[2], db.focusPos[3], db.focusPos[4])
  else
    focusRoot:SetPoint("CENTER", UIParent, "CENTER", 0, 66)   -- just under the display
  end
  focusLabel:SetUnlocked(db.unlocked)
end

-- nameplates come and go as the target walks in and out of view: place again once they settle
local placePending
local function placeSoon()
  if placePending then return end
  placePending = true
  C_Timer.After(0, function() placePending = false; place(); placeFocus() end)
end

local function setZones()
  tape:SetZones(zoneAt)
  plateTape:SetZones(zoneAt)
end
setZones()
function ns.OnZonesChanged()
  refreshZones()
  setZones()
  ns.CheckProfile()
end

function ns.ApplyLayout()
  if not db then return end
  ns.Tape.SetColors(db.colors)   -- yours on Auto too, and for every class and spec
  layoutDisplay(tape, db.frame, db.frame.flip)
  layoutPlate()
  focusLabel:SetLayout(db.focusScale / 100, ns.LOOK.font)
  mouseLabel:SetLayout(db.mouseoverScale / 100, ns.LOOK.font)
  tape:SetOpacity(db.frame.opacity / 100)
  plateTape:SetOpacity(db.plate.opacity / 100)
  for tp, t in pairs({ [tape] = db.frame, [plateTape] = db.plate }) do
    local ok = false
    for _, s in ipairs(ns.STRATAS) do ok = ok or s[1] == t.strata end
    if not ok then t.strata = ns.LOOK.strata end
    tp.root:SetFrameStrata(t.strata)
  end
  focusLabel:SetOpacity(db.focusOpacity / 100)
  mouseLabel:SetOpacity(db.mouseoverOpacity / 100)
  if db.group then ns.GroupScanSoon() end
  ns.LayoutGroup()
  ns.RefreshShown()
  place()
  placeFocus()
  ns.CheckProfile()
end

-- the settings page open now (nil: closed); the unit frame display shows faded on its page when off
function ns.SetEditPage(page)
  editPage = page
  if db then showDisplays() end
end

-- Tick: estimation at ~30 Hz (10 Hz standing still) on a hidden driver frame -------------------

local goal, goalLabel        -- what the tape slides towards (display units) and its label
local goalRate, goalLo, goalHi, sinceTick = 0, 0, nil, 0   -- how goal moves on between ticks
local noData = false         -- no range check answered (the game hides them, e.g. secret values)
local shown                  -- what the tape shows now
local acc, clock = 0, 0
-- What you can use (rage, form, cooldowns ...) is checked again when the game says it changed
-- (zoneGen counts those events), at most every ZONE_EVERY s, and every ZONE_IDLE s in any case.
local ZONE_EVERY, ZONE_IDLE = 0.25, 2
local zoneGen = 0
local zoneClock, zoneSeen = 0, -1
-- the small labels (focus, mouseover): each with its tracker and its own zones (the unit can be a
-- friend while the target is an enemy); show: shown on its first value (the mouseover label)
local function newLabel(tr, label, show)
  return { tr = tr, label = label, show = show, spans = {}, clock = 0, seen = -1 }
end
local focusL, mouseL = newLabel(F, focusLabel), newLabel(M, mouseLabel, true)
local function forgetLabel(L)
  L.tr.est:reset()
  helpable[L.tr.unit], L.hostile, L.far = nil, nil, false
  ns.ForgetBracket(L.tr)
  L.label:Clear()
end

-- One tick of a tracker: its bracket, then its estimate. dt: the time moved since the last tick,
-- ps: your speed, px / py: your position.
local function follow(tr, hostile, dt, ps, px, py)
  local lo, hi = measure(tr, hostile, clock)
  local ts = speedOf(tr.unit)
  -- combined speed; nil (unknown) unless both are known, or you move and the unit's is hidden
  -- (counted as standing then, as before). Standing with the unit's hidden is unknown: the
  -- estimate then moves only once a crossing shows the unit does.
  local sp = ps and ts and ps + ts or ps and ps > 0.05 and ps or nil
  -- An unknown unit speed counts as standing; the next crossing corrects a wrong guess.
  local crossed = tr.est:update(clock, dt, lo, hi, sp, px, py, not ts or ts < 0.1, ps)
  -- inside a min-range spell's minimum (the dead zone): just under its edge at most, where the
  -- zones already turn green
  local g = hi and tr.hiIdx and groups[tr.hiIdx]
  if g and g.minSpells and g.range == hi then hi = hi - 0.05 end
  return lo, hi, tr.est:valueB(lo, hi), crossed
end

-- One tick of a small label: its zones now and then, its distance (the estimate; the middle of
-- the bracket until a crossing). dt: since the last tick, moveDt: moved since then (see the driver)
local function followLabel(L, dt, moveDt, ps, px, py)
  local unit = L.tr.unit
  if not UnitExists(unit) or UnitIsDeadOrGhost(unit) then return end
  local hostile = UnitCanAttack("player", unit)
  if issecret(hostile) then hostile = true end
  L.clock = L.clock + dt
  if hostile ~= L.hostile or L.clock >= ZONE_EVERY and (L.seen ~= zoneGen or L.clock >= ZONE_IDLE) then
    L.hostile, L.clock, L.seen = hostile, 0, zoneGen
    L.spans = zonesFor(hostile, unit)
  end
  local lo, hi, b = follow(L.tr, hostile, moveDt, ps, px, py)
  if not hi and lo == 0 then
    L.label:SetNoData()
  else
    local d = b or lo
    -- whole yards, "+" past the last step that answered, never wider than "99+"
    local text = d >= 99 and "99+" or b and tostring(math.floor(b)) or math.floor(lo) .. "+"
    L.label:Set(text, (ns.Zones.at(d, L.spans)))
    -- only a lower bound: at least lo, so at the last zone's end it is already past it
    local out = ns.Zones.at(hi and b or lo + 0.01, L.spans) == "far"
    local far = not db.unlocked and (db.hideFar and out or db.hideNear and not out) or false
    if far ~= L.far then
      L.far = far
      if not L.show then ns.RefreshShown() end
    end
  end
  if L.show then L.label.root:SetShown(not L.far) end
end

-- Party & raid -------------------------------------------------------------------------------
-- A small label on each party or raid member's frame (the game's or another addon's, found by
-- the unit it shows), the distance to that member in your zones' colours. Off by default
-- (db.group). One label per frame; the distance per unit, shared by every frame that shows it.
-- In the open world the game gives group members' positions: the distance is exact then.
-- Elsewhere it comes from the range checks (as for a friendly target), GROUP_PER_TICK units a tick.
local GROUP_UNIT = {}
for i = 1, 4 do GROUP_UNIT["party" .. i] = true end
for i = 1, 40 do GROUP_UNIT["raid" .. i] = true end
local GROUP_PER_TICK = 4
local GROUP_SAMPLE = { "28", "primary" }
local function isMe(u)
  local v = UnitIsUnit(u, "player")
  return not issecret(v) and v and true or false
end
local groupOn = false
local groupFrames = {}   -- frames seen showing a group unit (or you), in the order found
local groupLabels = {}   -- frame -> its label (ns.Tape.Focus)
local members = {}       -- unit -> { tr, spans, clock, seen, last, text, kind, out }
local memberList, memberAt = {}, 0   -- this tick's round of units

local function frameUnit(f)
  local u = f.unit
  if type(u) ~= "string" and f.GetAttribute then u = f:GetAttribute("unit") end
  if type(u) ~= "string" or issecret(u) then return nil end
  return u
end

local function member(unit)
  local m = members[unit]
  if not m then
    m = { tr = newTracker(unit), spans = {}, clock = 0, seen = -1, last = 0 }
    ticking[#ticking + 1] = m.tr
    ns.ForgetBracket(m.tr)
    members[unit] = m
  end
  return m
end

-- Exact, from the positions the game gives for group members (open world only), or nil.
local function posDistance(unit, px, py)
  if not px then return nil end
  local y, x, _, inst = UnitPosition(unit)
  if not y or issecret(y) or issecret(x) or issecret(inst) then return nil end
  local _, _, _, mine = UnitPosition("player")
  if issecret(mine) or inst ~= mine then return nil end
  return math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
end

-- One member: its zones now and then, its distance, what its labels show
-- The group changed: a unit may be someone else now
local function forgetMembers()
  for u, m in pairs(members) do
    m.tr.est:reset()
    ns.ForgetBracket(m.tr)
    m.text, m.seen = nil, -1
    helpable[u] = nil
  end
  memberAt = #memberList
end

local function followMember(m, ps, px, py)
  local unit = m.tr.unit
  local dt = clock - m.last
  m.last = clock
  local connected = UnitIsConnected(unit)
  if not UnitExists(unit) or UnitIsDeadOrGhost(unit) or (not issecret(connected) and not connected) then
    m.text = nil
    return
  end
  m.clock = m.clock + dt
  if m.clock >= ZONE_EVERY and (m.seen ~= zoneGen or m.clock >= ZONE_IDLE) or m.seen < 0 then
    m.clock, m.seen = 0, zoneGen
    m.spans = zonesFor(false, unit)
  end
  local lo, hi, b
  local d = posDistance(unit, px, py)
  if d then
    lo, hi, b = d, d, d
  else
    lo, hi, b = follow(m.tr, false, dt, ps, px, py)
  end
  if not hi and lo == 0 then
    m.text, m.kind, m.out = "?", "far", false
  else
    local v = b or lo
    m.text = v >= 99 and "99+" or b and tostring(math.floor(b)) or math.floor(lo) .. "+"
    m.kind = ns.Zones.at(v, m.spans)
    m.out = ns.Zones.at(hi and b or lo + 0.01, m.spans) == "far"
  end
end

-- Where a label goes: its right edge on its frame's right edge, moved by the offsets
-- Over the frame: in the High layer at least (party and raid frames, and the boxes other addons
-- draw over them, are lower), or in the frame's own layer if that is higher, above it.
local STRATA_ORDER = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6,
  FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
local function placeGroupLabel(f, lbl)
  lbl.root:ClearAllPoints()
  lbl.root:SetPoint("RIGHT", f, "RIGHT", db.groupX or 0, db.groupY or 0)
  local strata, level = "HIGH", 100
  local ok, fs, fl = pcall(function() return f:GetFrameStrata(), f:GetFrameLevel() end)
  if ok and fs and fl and not issecret(fs) and not issecret(fl) and (STRATA_ORDER[fs] or 0) >= STRATA_ORDER.HIGH then
    strata, level = fs, math.min(fl + 100, 9000)
  end
  lbl.root:SetFrameStrata(strata)
  lbl.root:SetFrameLevel(level)
end

-- Dragging any label moves them all (one place for every member's frame)
local groupDrag
local function groupDragStart()
  if not db.unlocked then return end
  if ns.ShowSettingsPage then ns.ShowSettingsPage("group") end
  local cx, cy = cursor()
  groupDrag = { x = db.groupX or 0, y = db.groupY or 0, cx = cx, cy = cy }
end
local function groupDragMove()
  if not groupDrag then return end
  local cx, cy = cursor()
  local x = math.floor(groupDrag.x + cx - groupDrag.cx + 0.5)
  local y = math.floor(groupDrag.y + cy - groupDrag.cy + 0.5)
  if x ~= db.groupX or y ~= db.groupY then
    db.groupX, db.groupY = x, y
    for f, lbl in pairs(groupLabels) do placeGroupLabel(f, lbl) end
  end
end

local function groupLabelFor(f)
  local lbl = groupLabels[f]
  if lbl then return lbl end
  lbl = ns.Tape.Focus.New(UIParent)
  lbl.hint:SetText("")
  lbl.root:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then groupDragStart() end end)
  lbl.root:SetScript("OnMouseUp", function() groupDrag = nil end)
  lbl.root:SetScript("OnUpdate", groupDragMove)
  lbl.root:Hide()
  groupLabels[f] = lbl
  lbl:SetLayout((db.groupScale or 100) / 100, ns.LOOK.font, db.groupLook ~= "label")
  lbl:SetOpacity((db.groupOpacity or 100) / 100)
  placeGroupLabel(f, lbl)
  return lbl
end

-- Every frame that shows a group member (or you, in the party frames): the game's party and raid
-- frames and other addons' (ElvUI, Cell, Grid2, VuhDo ...), which keep the unit in .unit or in
-- the "unit" attribute. Looked for when the group changes; frames are never taken away, so the
-- list only grows.
local function scanGroupFrames()
  if not db or not (db.group or db.unlocked) then return end
  local seen = {}
  for _, f in ipairs(groupFrames) do seen[f] = true end
  local f = EnumerateFrames()
  while f do
    if not seen[f] then
      local ok, u = pcall(function()
        if f:IsForbidden() or not f:IsObjectType("Button") then return nil end
        return frameUnit(f)
      end)
      if ok and u and (GROUP_UNIT[u] or u == "player") then
        groupFrames[#groupFrames + 1] = f
        seen[f] = true
        groupLabelFor(f)
      end
    end
    f = EnumerateFrames(f)
  end
end
local scanPending
function ns.GroupScanSoon()
  if scanPending then return end
  scanPending = true
  -- frames come a little after the roster: look twice
  C_Timer.After(0.5, function() scanGroupFrames() end)
  C_Timer.After(2, function() scanPending = false; scanGroupFrames() end)
end

-- The labels' size, look and place (from ApplyLayout)
local function layoutGroup()
  for f, lbl in pairs(groupLabels) do
    lbl:SetLayout((db.groupScale or 100) / 100, ns.LOOK.font, db.groupLook ~= "label")
    lbl:SetOpacity((db.groupOpacity or 100) / 100)
    lbl:SetUnlocked(db.unlocked and db.group)
    placeGroupLabel(f, lbl)
  end
end

ns.LayoutGroup = layoutGroup

-- /grange party: the frames found and, for each member, where its distance comes from
function ns.GroupProbe()
  scanGroupFrames()
  say(L("party & raid: %s, %d frames found"):format(db.group and L("on") or L("off"), #groupFrames))
  local names = {}
  for _, f in ipairs(groupFrames) do
    local ok, n = pcall(f.GetName, f)
    names[#names + 1] = (ok and n or "?") .. "=" .. tostring(frameUnit(f)) .. (f:IsVisible() and "" or L(" (hidden)"))
  end
  if #names > 0 then say(table.concat(names, ", ")) end
  local px, py
  local y, x = UnitPosition("player")
  if y and not issecret(y) and not issecret(x) then px, py = x, y end
  for _, u in ipairs({ "party1", "party2", "party3", "party4", "raid1", "raid2" }) do
    if UnitExists(u) then
      local y2 = UnitPosition(u)
      local pos = y2 == nil and L("hidden") or issecret(y2) and L("secret") or L("given")
      local ok, inR, checked = pcall(UnitInRange, u)
      local m = members[u]
      say(L("%s %s: position %s, exact %s, UnitInRange %s/%s, shows %s"):format(u, tostring(UnitName(u)), pos,
        tostring(posDistance(u, px, py) and math.floor(posDistance(u, px, py)) or "-"),
        ok and (issecret(inR) and L("secret") or tostring(inR)) or "-", ok and (issecret(checked) and L("secret") or tostring(checked)) or "-",
        tostring(m and m.text)))
    end
  end
end

-- Every label from its member's distance (or a sample while the settings are open)
local function drawGroup()
  for f, lbl in pairs(groupLabels) do
    local u = frameUnit(f)
    local show = false
    if f:IsVisible() and u then
      if db.unlocked and db.group then
        show = true
        lbl:Set(GROUP_SAMPLE[1], GROUP_SAMPLE[2])
      elseif groupOn and GROUP_UNIT[u] and not isMe(u) then
        local m = members[u]
        if m and m.text then
          local hide = m.text ~= "?" and (db.hideFar and m.out or db.hideNear and not m.out)
          show = not hide
          if m.text == "?" then lbl:SetNoData() else lbl:Set(m.text, m.kind) end
        end
      end
    end
    lbl.root:SetShown(show)
  end
end

-- One tick: the next units of the round, then every label
local function tickGroup(ps, px, py)
  if memberAt >= #memberList then
    wipe(memberList)
    local have = {}
    for f in pairs(groupLabels) do
      local u = frameUnit(f)
      if u and GROUP_UNIT[u] and not have[u] and f:IsVisible() and not isMe(u) then
        have[u] = true
        memberList[#memberList + 1] = u
      end
    end
    memberAt = 0
  end
  for _ = 1, GROUP_PER_TICK do
    memberAt = memberAt + 1
    local u = memberList[memberAt]
    if not u then break end
    followMember(member(u), ps, px, py)
  end
  drawGroup()
end

-- Standing still (see IDLE_TICK), a speed check each frame wakes the ticks as soon as one moves.
-- A hidden or unknown speed counts as moving.
local function standing(unit)
  local v = GetUnitSpeed(unit)
  return v ~= nil and not issecret(v) and v == 0
end

local driver = CreateFrame("Frame")
driver:Hide()
driver:SetScript("OnUpdate", function(_, elapsed)
  acc = acc + elapsed
  if acc < TICK then return end
  local wasIdle = idle
  idle = standing("player") and (not targetOn or standing("target")) and (not focusOn or standing("focus"))
    and (not mouseOn or standing("mouseover"))
  if wasIdle and idle and acc < IDLE_TICK then return end
  local dt = acc
  acc = 0
  clock = clock + dt
  -- woken by a move: it began since the last speed check, not over the whole idle wait
  local moveDt = wasIdle and not idle and math.min(dt, TICK) or dt
  if wasIdle and not idle then
    -- scan on the usual schedule again
    for _, tr in ipairs(ticking) do
      tr.nextWindow = math.min(tr.nextWindow, clock + WINDOW_EVERY)
      tr.nextFull = math.min(tr.nextFull, clock + FULL_EVERY)
    end
  end
  local ps = speedOf("player")
  if ps == nil and IsPlayerMoving then
    -- the game hides speeds in dungeons: moving or not is enough to start and stop the estimate
    local m = IsPlayerMoving()
    if not issecret(m) then ps = m and Estimator.RUN or 0 end
  end
  local px, py = playerPos()
  if focusOn then followLabel(focusL, dt, moveDt, ps, px, py) end
  if mouseOn then followLabel(mouseL, dt, moveDt, ps, px, py) end
  if groupOn then tickGroup(ps, px, py) end

  local unit = "target"
  if not targetOn or not UnitExists(unit) or UnitIsDeadOrGhost(unit) then return end
  local hostile = UnitCanAttack("player", unit)
  if issecret(hostile) then hostile = true end
  zoneClock = zoneClock + dt
  if hostile ~= hostileTarget or zoneClock >= ZONE_EVERY and (zoneSeen ~= zoneGen or zoneClock >= ZONE_IDLE) then
    hostileTarget = hostile
    zoneClock, zoneSeen = 0, zoneGen
    if refreshZones() then setZones() end
  end

  local was = goal
  local lo, hi, b, crossed = follow(T, hostile, moveDt, ps, px, py)

  -- nothing said in or out: "0+" would look like a reading, so say there is no data
  noData = not hi and lo == 0
  if noData then
    shown = nil
  elseif b then
    goal = b
    goalLabel = tostring(math.floor(goal))
  else
    goal = lo
    goalLabel = math.floor(goal) .. "+"
  end
  -- two digits at most, so the number never gets wider: 99 yd and beyond read "99+"
  if not noData and goal >= 99 then goalLabel = "99+" end
  -- Hide when out of range: past your zones (only a lower bound: at least lo, so at the last
  -- zone's end it is already past it); Hide when in range: in them
  local out = not noData and zoneAt(hi and b or lo + 0.01) == "far"
  local far = not noData and (db.hideFar and out or db.hideNear and not out) or false
  if far ~= farTarget then
    farTarget = far
    if far then shown = nil end   -- back in range: start from the new distance, not glide to it
    showDisplays()
  end
  -- how fast the estimate moves now, so the display can carry it on until the next tick (not
  -- across a crossing, where it jumps)
  goalRate = b and was and b == goal and not crossed and (goal - was) / dt or 0
  goalLo, goalHi, sinceTick = lo, hi, 0
end)

-- Drawing: every frame, the tape glides towards the latest estimate, on both displays.
local drawer = CreateFrame("Frame")
drawer:SetScript("OnUpdate", function(_, elapsed)
  if not db or not (root:IsShown() or plateRoot:IsShown()) then return end
  if noData ~= (tape.noData or false) then tape:SetNoData(noData) end
  if noData ~= (plateTape.noData or false) then plateTape:SetNoData(noData) end
  if noData then return end
  if not goal then
    if not db.unlocked then return end
    goal, goalLabel = 21.4, "21"   -- sample while unlocked
  end
  local aim = goal
  if goalRate ~= 0 then
    sinceTick = sinceTick + elapsed
    aim = math.max(goalLo, goal + goalRate * math.min(sinceTick, 2 * TICK))
    if goalHi and aim > goalHi then aim = goalHi end
  end
  if shown == aim then return end
  shown = shown and shown + (aim - shown) * math.min(1, elapsed * 14) or aim
  if math.abs(aim - shown) < 0.002 then shown = aim end
  local label = goalLabel ~= tostring(math.floor(goal)) and goalLabel or tostring(math.floor(shown))
  tape:Draw(shown, label)
  plateTape:Draw(shown, label)
end)

-- unit is other (secret: no)
local function same(unit, other)
  local v = UnitIsUnit(unit, other)
  return not issecret(v) and v and true or false
end

-- Followed if living and the options allow it in this state (combat, unit kind: enemy players,
-- enemy NPCs including critters, friendly players). Never friendly NPCs; friendly players in grey
-- unless you can heal or buff them (see zonesFor).
local function wanted(unit)
  -- not yourself: the distance would always be 0
  local has = UnitExists(unit) and not UnitIsDeadOrGhost(unit) and not same(unit, "player")
  if has and db then
    local fighting = UnitAffectingCombat("player")
    local hostile = UnitCanAttack("player", unit)
    if issecret(hostile) then hostile = true end
    local player = UnitIsPlayer(unit)
    if issecret(player) then player = true end
    if fighting and not db.inCombat or not fighting and not db.outOfCombat
        or hostile and player and not db.enemyPlayers or hostile and not player and not db.enemyNPCs
        or not hostile and not db.friendly
        or not hostile and not player then
      has = false
    end
  end
  return has
end

function ns.RefreshShown()
  local was, wasFocus = targetOn, focusOn
  targetOn = wanted("target")
  focusOn = ns.HAS_FOCUS and db and db.focus and wanted("focus") or false
  local wasMouse = mouseOn
  mouseOn = db and db.mouseover and not same("mouseover", "target") and not same("mouseover", "player")
    and wanted("mouseover") or false
  if not mouseOn then mouseRoot:Hide() elseif not wasMouse then forgetLabel(mouseL) end
  -- a unit shown or hidden now (combat, a heal learned ...) may gain or lose its nameplate spot
  if db and db.plate.on and (was ~= targetOn or wasFocus ~= focusOn) then placeSoon() end
  local fighting = UnitAffectingCombat("player")
  groupOn = db and db.group and not db.unlocked and (IsInGroup and IsInGroup() or GetNumGroupMembers() > 0)
    and (fighting and db.inCombat or not fighting and db.outOfCombat) or false
  if not groupOn and db then drawGroup() end   -- hidden, or the samples while the settings are open
  driver:SetShown(targetOn or focusOn or mouseOn or groupOn)
  if db then showDisplays() end
  -- while the settings are open the label shows (a sample without a focus) so it can be moved
  focusRoot:SetShown(focusOn and not focusL.far or (ns.HAS_FOCUS and db and db.focus and db.unlocked) or false)
end

-- Commands ----------------------------------------------------------------------------------

local function printStats()
  local s = T.est.stats
  if s.n == 0 then
    say(L("no measured crossings yet. Run at a target until its bracket changes twice."))
    return
  end
  say(L("%d crossings. Mean error: middle of bracket %.2f, A %.2f, B %.2f yd. Worst: A %.1f, B %.1f.")
    :format(s.n, s.midn > 0 and s.mid / s.midn or 0, s.a / s.n, s.b / s.n, s.amax, s.bmax))
end

local function printList()
  refreshZones()
  say(L("%d range steps. Secret results so far: spell %d, item %d, speed %d. Own position: %s.")
    :format(#groups, secrets.spell, secrets.item, secrets.speed, playerPos() and L("yes") or L("hidden")))
  local zoneParts = {}
  for _, sp in ipairs(spans) do
    zoneParts[#zoneParts + 1] = L("%s %g-%g (%s)"):format(sp[4], sp[1], sp[2], sp[3])
  end
  local d = ns.diag or {}
  local count = 0
  for _ in pairs(spellbook.known) do count = count + 1 end
  say(L("%s%s%s, zones of %s, %d spells in the spellbook, %s target. Zones: %s"):format(d.class or "?",
    d.form and L(" in %s form"):format(L(d.form)) or "", d.mainTree and L(", talent tree %s"):format(L(d.mainTree)) or "",
    (ns.zoneKey or "?") .. (db.zones.auto and L(" (Auto)") or L(" (own)")), count,
    hostileTarget and L("enemy") or L("friendly"), #zoneParts > 0 and table.concat(zoneParts, ", ") or L("none")))
  local keys = {}
  for _, k in ipairs(d.spells or {}) do
    keys[#keys + 1] = ("%s %g-%g%s%s"):format(k[1], k[3], k[4], k[5] and "" or L(" (default)"),
      k[6] == false and L(" (not usable now)") or "")
  end
  say(L("Class spells: ") .. (#keys > 0 and table.concat(keys, ", ") or L("none found")))
  for _, g in ipairs(groups) do
    local parts = {}
    if g.harmItem then parts[#parts + 1] = L("harm item ") .. g.harmItem end
    if g.friendItem then parts[#parts + 1] = L("friend item ") .. g.friendItem end
    if g.interact then parts[#parts + 1] = L("interact ") .. g.interact end
    if #g.spells > 0 then parts[#parts + 1] = #g.spells .. L(" spells") end
    local r = g.result == true and "|cff4dff59in|r" or g.result == false and "|cffff4433out|r" or "-"
    local why = g.last and (g.lastId and g.last .. " " .. g.lastId or g.last) or ""
    print(L("  %3d yd  %s  %s  %s"):format(g.range, r, table.concat(parts, ", "), why))
  end
end

SLASH_GOODRANGE1 = "/goodrange"
-- not /gr: that is party chat on French and Italian clients
SLASH_GOODRANGE2 = "/grange"
SlashCmdList.GOODRANGE = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "stats" then
    printStats()
  elseif msg == "reset" then
    T.est:resetStats()
    say(L("stats cleared"))
  elseif msg == "list" then
    printList()
  elseif msg == "party" or msg == "raid" then
    ns.GroupProbe()
  elseif msg == "" or msg == "config" or msg == "options" then
    ns.OpenOptions()
  else
    say(L("/goodrange (or /grange) opens the options.  /grange stats | reset | list | party"))
  end
end

-- Settings > Zones: on Auto the zones come from your class and spells, as
-- before; off, your own zones in a row (list, see Zones.partition) and colours
local function zoneSettings(z)
  if type(z) ~= "table" or z.auto == nil or (not z.auto and type(z.list) ~= "table") then
    return { auto = true }   -- also a test build's settings, one per zone
  end
  return z
end

-- Your own zones are your spec's: db.zonesBy[key], with db.zones the current one (not saved itself,
-- see PLAYER_LOGOUT). Retail: class-specID, nil until the game knows your spec. Dual spec on
-- Forever and Classic: the class for the first talent group (as before dual spec counted),
-- class#2 for the second.
local function zoneKey()
  if not RETAIL then
    local g = API.TalentGroup()
    return (g and g > 1) and playerClass .. "#" .. g or playerClass
  end
  local spec = API.SpecID()
  return spec and playerClass .. "-" .. spec
end
-- Points db.zones at your class's or spec's zones; true if that changed.
function ns.UseZones()
  local key = zoneKey()
  ns.zoneKey = key   -- for /grange list
  local was = db.zones
  if key then
    -- the zones v0.8 kept for every character go to the first class (or spec) to log in
    if db.zonesBy[key] == nil and db.zonesOld then db.zonesBy[key], db.zonesOld = db.zonesOld, nil end
    db.zonesBy[key] = zoneSettings(db.zonesBy[key])
    db.zones = db.zonesBy[key]
    if used and used.zonesBy and used.zonesBy[key] == nil then used.zonesBy[key] = deepCopy(db.zones) end
  elseif not db.zones then
    db.zones = zoneSettings()   -- Auto until the spec is known, not saved
  end
  return was ~= db.zones
end

-- Settings ------------------------------------------------------------------------------------
-- GoodRangeDB (the account's): chars["Name - Realm"] = each character's settings, shared = the
-- settings from before they were per character (v0.12), where each character starts;
-- goodVersion = the version notes (GoodVersion.lua).

local function text(v)
  return type(v) == "string" and not (issecretvalue and issecretvalue(v)) and v ~= "" and v or nil
end

-- "Name - Realm". WoW: Forever has no realm name: its rulesets give each character a second
-- name instead (Artand Forever, Artand Vl), so the key is "Name Ruleset" there.
local function charKey()
  local name, second
  if UnitFullName then name, second = UnitFullName("player") end
  name = text(name) or text(UnitName("player")) or "?"
  local realm = text(GetRealmName and GetRealmName())
  if realm then return name .. " - " .. realm end
  second = text(second)
  if second then return name .. " " .. second end
  local guid = text(UnitGUID and UnitGUID("player"))
  return guid and name .. " - " .. guid or name
end

-- Older settings (any version) brought up to date, missing ones from the defaults.
local function migrate(d)
  if (d.layoutVersion or 1) < 2 then
    -- v2: 20% smaller tape, placed above the character
    d.width, d.height, d.fontSize, d.ppy, d.pos = nil, nil, nil, nil, nil
    d.layoutVersion = 2
  end
  if d.layoutVersion < 3 then
    d.font = nil   -- v3: Changa Bold by default
    d.layoutVersion = 3
  end
  if d.layoutVersion < 5 then
    -- v5: one display switch; the zone strip and the testing switches are gone
    if d.tape == false then d.display = "label" end
    d.tape, d.strip, d.details, d.log = nil, nil, nil, nil
  end
  if d.layoutVersion < 4 then
    -- v4: Andrii's sizes as the defaults; metres and the position switch are gone
    d.width, d.height, d.fontSize, d.ppy = nil, nil, nil, nil
    d.meters, d.noPos = nil, nil
  end
  d.layoutVersion = 5
  if d.enemy ~= nil then
    -- v0.8: one switch for every enemy, now players and NPCs apart
    d.enemyPlayers, d.enemyNPCs, d.enemy = d.enemy, d.enemy, nil
  end
  ns.MigrateDisplays(d)
  for k, v in pairs(ns.DEFAULTS) do
    if d[k] == nil then d[k] = v end
  end
  d.colors = d.colors or {}   -- zone colours you picked, { kind = { r, g, b } }
  if not d.zonesBy then d.zonesBy, d.zonesOld = {}, d.zones end   -- v0.8: one set for all
  d.maxRange = nil   -- an unreleased test build's setting, now the zones' To
end

-- Profiles: a character can use another character's settings (GoodRangeDB.using[me] = that
-- character's key), as that character has them at each login. The first change makes them this
-- character's own, replacing its own so far. Each character's either way: the minimap button,
-- the settings window's place and page.
local PERSONAL = { minimap = true, winPos = true, page = true, unlocked = true }

-- The settings to use: this character's own, or (first login since v0.12, or a new character) a
-- copy of the shared ones from before, or empty (the defaults); or a copy of another character's
-- (and true) while it uses theirs.
function ns.CharacterSettings()
  GoodRangeDB = GoodRangeDB or {}
  local top = GoodRangeDB
  ns.GoodVersion:Init(top)   -- version notes with other players (GoodVersion.lua)
  if type(top.chars) ~= "table" then
    -- v0.12: settings per character; the shared ones so far are where each one starts
    local old = {}
    for k, v in pairs(top) do
      if k ~= "goodVersion" then old[k], top[k] = v, nil end
    end
    top.chars = {}
    if next(old) then top.shared = old end
  end
  for k in pairs(top.chars) do
    -- a test build's key with no realm (Forever): one set for every ruleset, so dropped
    if type(k) == "string" and k:sub(-3) == " - " then top.chars[k] = nil end
  end
  local me = charKey()
  if type(top.chars[me]) ~= "table" then top.chars[me] = deepCopy(top.shared) or {} end
  local own = top.chars[me]
  local key = type(top.using) == "table" and top.using[me]
  if key and (key == me or type(top.chars[key]) ~= "table") then top.using[me], key = nil, nil end
  if not key then return own end
  local d = deepCopy(top.chars[key])
  for k in pairs(PERSONAL) do d[k] = own[k] end
  return d, true
end

-- Every character with Good Range settings (sorted), this one's key, and whose settings it uses.
function ns.Profiles()
  local me, out = charKey(), {}
  for k, v in pairs(GoodRangeDB.chars) do
    if type(v) == "table" then out[#out + 1] = k end
  end
  table.sort(out)
  return out, me, GoodRangeDB.using and GoodRangeDB.using[me] or me
end

local function sameSettings(a, b, top)
  if type(a) ~= "table" or type(b) ~= "table" then return a == b end
  for k, v in pairs(a) do
    if not (top and (PERSONAL[k] or k == "zones")) and not sameSettings(v, b[k]) then return false end
  end
  for k in pairs(b) do
    if a[k] == nil and not (top and (PERSONAL[k] or k == "zones")) then return false end
  end
  return true
end

-- Use a character's settings: another's, or this one's own (key = this character's). In place:
-- the settings window holds this table.
function ns.UseProfile(key)
  local top, me = GoodRangeDB, charKey()
  local using = top.using and top.using[me]
  if (using or me) == key or (key ~= me and type(top.chars[key]) ~= "table") then return end
  local keep = {}
  for k in pairs(PERSONAL) do keep[k] = db[k] end
  local src = top.chars[key]
  if key == me then
    top.using[me] = nil
  else
    if not using then
      top.chars[me] = deepCopy(db)   -- this character's own, kept while it uses another's
      top.chars[me].zones = nil
    end
    top.using = top.using or {}
    top.using[me] = key
  end
  used = nil
  wipe(db)
  for k, v in pairs(deepCopy(src)) do db[k] = v end
  for k, v in pairs(keep) do db[k] = v end
  if key == me then top.chars[me] = db end
  migrate(db)   -- that character may not have logged in since an update
  db.zones = nil
  ns.UseZones()
  ns.OnZonesChanged()
  ns.ApplyLayout()
  if key ~= me then used = deepCopy(db) end
end

-- A change to another character's settings in use: they are this character's own now.
function ns.CheckProfile()
  if not used or sameSettings(db, used, true) then return end
  local top, me = GoodRangeDB, charKey()
  print(L("|cffffd100Good Range|r: you changed the settings from %s, so they are this character's own now.")
    :format(tostring(top.using[me])))
  top.chars[me], top.using[me], used = db, nil, nil
  if ns.RefreshOptions then ns.RefreshOptions() end
end

-- Reset Defaults: where the displays are (screen, badge, nameplate), their looks, the focus
-- label's place and size, colours and zones. Which displays are on stays.
function ns.ResetDefaults()
  for key, t in pairs({ frame = db.frame, plate = db.plate }) do
    for k, v in pairs(ns.LOOK) do t[k] = v end
    for k, v in pairs(ns.DISPLAYS[key]) do
      if k ~= "on" then t[k] = v end
    end
  end
  db.frame.pos, db.frame.badgePos, db.plate.y = nil, nil, nil
  db.focusPos, db.focusScale, db.focusOpacity = nil, ns.DEFAULTS.focusScale, ns.DEFAULTS.focusOpacity
  db.mouseoverX, db.mouseoverY = ns.DEFAULTS.mouseoverX, ns.DEFAULTS.mouseoverY
  for _, k in ipairs({ "groupLook", "groupScale", "groupOpacity", "groupX", "groupY" }) do db[k] = ns.DEFAULTS[k] end
  db.colors = {}
  local key = zoneKey()
  if key then db.zonesBy[key] = nil end
  db.zones, db.zonesOld = nil, nil
  ns.UseZones()
  ns.OnZonesChanged()
  ns.ApplyLayout()
end

-- v0.10: two displays, each with its own look (db.frame, db.plate). The one display of before goes
-- to both with its look; with Nameplate attach on, the nameplate one is on and the unit frame
-- one stands in where the display stood without a nameplate, as before. Then any missing setting
-- gets its default.
function ns.MigrateDisplays(d)
  if not d.frame then
    local look = {}
    for k in pairs(ns.LOOK) do look[k], d[k] = d[k], nil end
    d.frame = { on = not d.nameplate, flip = d.flip, pos = d.pos, badgePos = d.badgePos }
    d.plate = { on = d.nameplate and true or false, x = d.plateX, gap = d.plateY }
    for k, v in pairs(look) do d.frame[k], d.plate[k] = v, v end
    d.nameplate, d.flip, d.pos, d.badgePos, d.plateX, d.plateY, d.plateBelow = nil, nil, nil, nil, nil, nil, nil
  end
  d.plate = d.plate or {}
  for key, t in pairs({ frame = d.frame, plate = d.plate }) do
    for k, v in pairs(ns.LOOK) do
      if t[k] == nil then t[k] = v end
    end
    for k, v in pairs(ns.DISPLAYS[key]) do
      if t[k] == nil and not (k == "gap" and t.y) then t[k] = v end
    end
    t.ppy = math.min(40, math.max(10, t.ppy))   -- the ruler scale runs 10-40 now (was 15-100)
    t.fontSize = math.min(96, math.max(10, t.fontSize))
  end
end

-- Events ------------------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_TARGET_CHANGED")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
-- talents and gear can change spell ranges: rebuild the zones then (and once the world is in,
-- when the talents are surely known)
for _, e in ipairs({ "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "TRAIT_CONFIG_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED",
                    "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_FOCUS_CHANGED",
                    "SPELL_UPDATE_USABLE", "ACTIONBAR_UPDATE_USABLE", "SPELL_UPDATE_COOLDOWN",
                    "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD", "UPDATE_MOUSEOVER_UNIT",
                    "PLAYER_LOGOUT", "GROUP_ROSTER_UPDATE" }) do
  pcall(events.RegisterEvent, events, e)   -- not every client has every event
end
-- what you can use may have changed: the zones are checked again on the next tick (see zoneGen)
local USABLE = { SPELL_UPDATE_USABLE = true, ACTIONBAR_UPDATE_USABLE = true, SPELL_UPDATE_COOLDOWN = true,
  UPDATE_SHAPESHIFT_FORM = true, PLAYER_REGEN_DISABLED = true, PLAYER_REGEN_ENABLED = true }
events:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
events:SetScript("OnEvent", function(_, event)
  if USABLE[event] then
    zoneGen = zoneGen + 1
    if event ~= "PLAYER_REGEN_DISABLED" and event ~= "PLAYER_REGEN_ENABLED" then return end
  end
  if event == "PLAYER_LOGIN" then
    local other
    db, other = ns.CharacterSettings()
    migrate(db)
    db.zones = nil
    ns.UseZones()
    ns.db = db
    db.unlocked = false   -- the tape is only unlocked while the settings window is open
    build()
    ns.CreateOptions()
    ns.InitMinimap(db)
    ns.ApplyLayout()
    if other then used = deepCopy(db) end
  elseif not db then
    return
  elseif event == "PLAYER_TARGET_CHANGED" then
    T.est:reset()
    goal, shown, noData, goalRate, farTarget = nil, nil, false, 0, false
    helpable.target = nil
    ns.ForgetBracket(T)
    if UnitExists("target") then
      local hostile = UnitCanAttack("player", "target")
      hostileTarget = issecret(hostile) or hostile
      refreshZones()
      setZones()
    end
    ns.RefreshShown()
    place()
    placeFocus()
  elseif event == "PLAYER_FOCUS_CHANGED" then
    forgetLabel(focusL)
    ns.RefreshShown()
    if db.plate.on then placeFocus() end
  elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
    ns.RefreshShown()
  elseif event == "UPDATE_MOUSEOVER_UNIT" then
    -- a new unit under the mouse: start over
    if mouseOn then
      mouseRoot:Hide()
      forgetLabel(mouseL)
    end
    ns.RefreshShown()
  elseif event == "PLAYER_LOGOUT" then
    ns.CheckProfile()
    if used then   -- this character's own place for its minimap button and settings window
      local own = GoodRangeDB.chars[charKey()]
      for k in pairs(PERSONAL) do own[k] = db[k] end
    end
    db.zones = nil   -- only the current class's entry in zonesBy, which is saved
  elseif event == "GROUP_ROSTER_UPDATE" then
    forgetMembers()
    ns.GroupScanSoon()
    ns.RefreshShown()
  elseif event == "NAME_PLATE_UNIT_ADDED" or event == "NAME_PLATE_UNIT_REMOVED" then
    if db.plate.on then placeSoon() end
  else
    if event == "PLAYER_ENTERING_WORLD" then ns.GroupScanSoon() end
    rebuildSoon()
  end
end)

-- A target that dies stays targeted; hide the tape then.
-- A change that doesn't lay out again (the When page) still makes another's settings yours.
C_Timer.NewTicker(0.5, function() if db then ns.RefreshShown(); ns.CheckProfile() end end)
