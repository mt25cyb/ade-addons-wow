-- Settings: a small window you can drag around by its title (/goodrange, /grange), so the displays stay
-- visible while you tune them. Pages picked on the left: Nameplate and Unit frame (each display's
-- switch, place and look), When, Focus & mouseover, Zones, Share. While the window is open the
-- displays are unlocked (shown with a sample value without a target, and draggable in the game);
-- closing it locks them again. Options > AddOns > Good Range only opens this window.
-- The look comes from Style.lua (the same as the settings prototype).
local _, ns = ...
local L = ns.L

local UI = ns.UI
local W, NAV, TITLE = 640, 150, 45   -- the window's width, the page list's, the title bar's height
local PAD = 18                       -- a page's side margins
local CW = W - NAV - 2 * PAD         -- a page's width
local win

-- a wrapped text's height (the game's own once it has drawn it, else a guess from its length)
local function textHeight(fs, w)
  local h = fs:GetStringHeight()
  if type(h) == "number" and h > 1 then return math.ceil(h) end
  local chars = #(fs:GetText() or "")
  return math.max(1, math.ceil(chars * 6.4 / w)) * 17
end

-- a group's small upper-case title
local function groupTitle(parent, text, x, y)
  local t = UI.Text(parent, 10, true, "t3")
  t:SetPoint("TOPLEFT", x, y)
  t:SetText(text:upper())
  return t
end

-- get(): its value; set(v): after a click
local function check(parent, text, x, y, get, set, tooltip, size)
  local cb = UI.Check(parent, text, set, size)
  cb:SetPoint("TOPLEFT", x, y)
  if tooltip then UI.Tip(cb, text, tooltip) end
  cb.Refresh = function(self) self:SetChecked(get()) end
  return cb
end

-- A slider row w wide: its name, the slider, the value on the right.
-- apply(): what a change redraws (default: the layout); store(): the table the value is kept in
-- (default: the settings); show(v): the value's text
local LW, VW = 110, 46
local function sliderRow(parent, text, x, y, w, key, min, max, step, apply, store, show)
  store = store or function() return ns.db end
  show = show or function(v) return tostring(math.floor(v + 0.5)) end
  apply = apply or ns.ApplyLayout
  local name = UI.Text(parent, 12, false, "t2")
  name:SetPoint("LEFT", parent, "TOPLEFT", x, y - 9)
  name:SetText(text)
  local value = UI.Text(parent, 12, false, "t2")
  value:SetJustifyH("RIGHT")
  value:SetPoint("RIGHT", parent, "TOPLEFT", x + w, y - 9)
  local s = UI.Slider(parent, w - LW - VW - 20, min, max, step)
  s:SetPoint("LEFT", parent, "TOPLEFT", x + LW + 10, y - 9)
  s.onChange = function(v)
    v = math.floor(v / step + 0.5) * step
    value:SetText(show(v))
    if store()[key] ~= v then
      store()[key] = v
      apply()
    end
  end
  s.Refresh = function(self)
    self:SetValue(store()[key])
    value:SetText(show(store()[key]))
  end
  -- off: under the mouse, the whole row says why and what to use instead (SetActive's why)
  local hover = CreateFrame("Frame", nil, parent)
  hover:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y + 1)
  hover:SetSize(w, 20)
  hover:SetFrameLevel(s:GetFrameLevel() + 2)
  hover:EnableMouse(true)
  hover:SetScript("OnEnter", function(self)
    if not self.why then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(text, 1, 1, 1)
    GameTooltip:AddLine(self.why, nil, nil, nil, true)
    GameTooltip:Show()
  end)
  hover:SetScript("OnLeave", GameTooltip_Hide)
  hover:Hide()
  -- off: faint, and the slider doesn't move (a size the look doesn't use)
  s.SetActive = function(self, on, why)
    hover.why = not on and why or nil
    hover:SetShown(hover.why ~= nil)
    self:SetOff(not on)
    UI.SetTextColor(name, on and "t2" or "t3")
    UI.SetTextColor(value, on and "t2" or "t3")
    name:SetAlpha(on and 1 or 0.6)
    value:SetAlpha(on and 1 or 0.6)
  end
  return s
end

-- A frame over others that dims them and takes their clicks and mouse wheel while shown. A veil in
-- the panel's colour rather than alpha: faded layers would show through each other.
local function blocker(over)
  local b = CreateFrame("Frame", nil, over)
  b:SetPoint("TOPLEFT", -4, 4)
  b:SetPoint("BOTTOMRIGHT", 4, -4)
  b:SetFrameLevel(over:GetFrameLevel() + 20)
  local veil = b:CreateTexture(nil, "OVERLAY")
  veil:SetAllPoints()
  veil:SetColorTexture(UI.C.panel[1], UI.C.panel[2], UI.C.panel[3], 0.65)
  b:EnableMouse(true)
  b:EnableMouseWheel(true)
  b:SetScript("OnMouseWheel", function() end)
  b:Hide()
  return b
end

-- The game's colour picker on c ({ r, g, b }), live; Cancel puts the old colour back.
local function pickColor(c, set)
  local r, g, b = c[1], c[2], c[3]
  local function picked() set(ColorPickerFrame:GetColorRGB()) end
  local function cancelled() set(r, g, b) end
  if ColorPickerFrame.SetupColorPickerAndShow then
    ColorPickerFrame:SetupColorPickerAndShow({ r = r, g = g, b = b, swatchFunc = picked, cancelFunc = cancelled })
  else
    -- older clients: the picker's fields, then show it
    ColorPickerFrame:Hide()
    ColorPickerFrame.hasOpacity = false
    ColorPickerFrame.previousValues = { r = r, g = g, b = b }
    ColorPickerFrame.func, ColorPickerFrame.cancelFunc = picked, cancelled
    ColorPickerFrame:SetColorRGB(r, g, b)
    ColorPickerFrame:Show()
  end
  ColorPickerFrame:Raise()
end

local function fontName(path)
  if ns.IsCJK then return ns.Tape.FONTS[1][2] end
  for _, f in ipairs(ns.Tape.FONTS) do
    if f[1] == path then return f[2] end
  end
  return L("Custom")
end

local SHARE_URL = "https://www.curseforge.com/wow/addons/good-range-target-distance-range-finder"

-- the target's name when it is a friendly player, to whisper the link to
local function friendlyTarget()
  local ok, name = pcall(function()
    if UnitIsPlayer("target") and not UnitCanAttack("player", "target") then return GetUnitName("target", true) end
  end)
  if ok and type(name) == "string" and not (issecretvalue and issecretvalue(name)) then return name end
end

-- Whisper: ask for a name (the friendly target's to start with), then open the chat box with the
-- whisper written out; the player sends it with Enter.
local function whisperLink(name)
  name = name and strtrim(name) or ""
  local open = ChatFrame_OpenChat or (ChatFrameUtil and ChatFrameUtil.OpenChat)
  if name ~= "" and open then
    open("/w " .. name .. " " .. L("Good Range shows the exact distance to your target in yards: ") .. SHARE_URL)
  end
end

local function popupEditBox(dialog)
  return dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
end

StaticPopupDialogs.GOODRANGE_WHISPER = {
  text = "Whisper the Good Range link to:",
  button1 = ACCEPT or "Accept", button2 = CANCEL or "Cancel",
  hasEditBox = true,
  OnShow = function(self, name)
    local eb = popupEditBox(self)
    eb:SetText(name or "")
    eb:SetFocus()
  end,
  OnAccept = function(self) whisperLink(popupEditBox(self):GetText()) end,
  EditBoxOnEnterPressed = function(eb)
    whisperLink(eb:GetText())
    eb:GetParent():Hide()
  end,
  EditBoxOnEscapePressed = function(eb) eb:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}


local function build()
  local db = ns.db
  -- 密语弹窗文案在 build() 运行时取值（zhCN.lua 最后加载）
  StaticPopupDialogs.GOODRANGE_WHISPER.text = L("Whisper the Good Range link to:")
  win = CreateFrame("Frame", "GoodRangeOptions", UIParent)
  win:SetWidth(W)
  win:SetFrameStrata("DIALOG")
  win:SetToplevel(true)
  win:SetClampedToScreen(true)
  win:SetMovable(true)
  win:EnableMouse(true)
  if db.winPos then
    win:SetPoint(db.winPos[1], UIParent, db.winPos[2], db.winPos[3], db.winPos[4])
  else
    win:SetPoint("RIGHT", UIParent, "RIGHT", -60, 0)
  end
  -- the panel: dark, 90% opaque, a thin edge, a soft shadow
  local panel = UI.Surface(win, 8, "panel", "line2")
  panel:SetFill("panel", 0.9)
  UI.Shadow(win, 18, 8, 0.55)
  table.insert(UISpecialFrames, "GoodRangeOptions")   -- Esc closes it

  -- the title bar: the name in gold, the close button; dragging it moves the window
  local bar = CreateFrame("Frame", nil, win)
  bar:SetPoint("TOPLEFT")
  bar:SetPoint("TOPRIGHT")
  bar:SetHeight(TITLE - 1)
  bar:EnableMouse(true)
  bar:RegisterForDrag("LeftButton")
  bar:SetScript("OnDragStart", function() win:StartMoving() end)
  bar:SetScript("OnDragStop", function()
    win:StopMovingOrSizing()
    local point, _, rel, x, y = win:GetPoint()
    db.winPos = { point, rel, x, y }
  end)
  local titleText = UI.Text(bar, 14, true, "gold")
  titleText:SetPoint("LEFT", 16, 0)
  titleText:SetText("Good Range")
  local close = CreateFrame("Button", nil, bar)
  close:SetSize(24, 24)
  close:SetPoint("RIGHT", -12, 0)
  local closeBg = UI.Box(close, 5, "s3")
  closeBg:SetShown(false)
  local closeX = UI.Glyph(close, 14, "Close", "t3", "ARTWORK")
  closeX:SetPoint("CENTER")
  close:SetScript("OnEnter", function() closeBg:SetShown(true); UI.Tint(closeX, "t1") end)
  close:SetScript("OnLeave", function() closeBg:SetShown(false); UI.Tint(closeX, "t3") end)
  close:SetScript("OnClick", function() win:Hide() end)
  local line = UI.Flat(win, "line")
  line:SetPoint("TOPLEFT", 0, -(TITLE - 1))
  line:SetPoint("TOPRIGHT", 0, -(TITLE - 1))
  line:SetHeight(1)
  line = UI.Flat(win, "line")
  line:SetPoint("TOPLEFT", NAV, -TITLE)
  line:SetPoint("BOTTOMLEFT", NAV, 0)
  line:SetWidth(1)

  local controls = {}
  local function add(c)
    controls[#controls + 1] = c
    return c
  end
  local function refresh()
    for _, c in ipairs(controls) do c:Refresh() end
  end
  local TOP = -(TITLE + 14)   -- a page's top

  -- the pages, picked from the list on the left; the window keeps the tallest page's height
  local pages, navs = {}, {}
  local function showPage(name)
    db.page = name
    for n, pg in pairs(pages) do pg:SetShown(n == name) end
    for n, b in pairs(navs) do b:SetOn(n == name) end
    refresh()   -- the Zones page reads what Auto gives now
    ns.SetEditPage(name)
  end
  ns.ShowSettingsPage = function(name)
    if win:IsShown() and pages[name] and db.page ~= name then showPage(name) end
  end

  -- a page list entry: grey text; under the mouse a lighter row; the open page's row with a gold edge
  local NB = NAV - 16
  local navY = -(TITLE + 10)
  local function navButton(name, text)
    local b = CreateFrame("Button", nil, win)
    b:SetSize(NB, 30)
    b:SetPoint("TOPLEFT", 8, navY)
    navY = navY - 32
    local bg = UI.Box(b, 6, "s2")
    local edge = UI.Flat(b, "gold")
    edge:SetPoint("TOPLEFT", 0, -3)
    edge:SetPoint("BOTTOMLEFT", 0, 3)
    edge:SetWidth(2)
    local t = UI.Text(b, 12, false, "t2")
    t:SetPoint("LEFT", 10, 0)
    t:SetWidth(NB - 14)
    t:SetText(text)
    local function paint()
      bg:SetShown(b.on or b.hot or false)
      bg:SetColor(b.on and "s3" or "s2")
      edge:SetShown(b.on or false)
      UI.SetTextColor(t, b.on and "t1" or "t2")
    end
    function b:SetOn(on) self.on = on; paint() end
    b:SetScript("OnEnter", function() b.hot = true; paint() end)
    b:SetScript("OnLeave", function() b.hot = false; paint() end)
    b:SetScript("OnClick", function() showPage(name) end)
    paint()
    navs[name] = b
  end
  local function addPage(name, text)
    local pg = CreateFrame("Frame", nil, win)
    pg:SetPoint("TOPLEFT", NAV + PAD, TOP)
    pg:SetSize(CW, 10)
    pages[name] = pg
    if text then navButton(name, text) end
    return pg
  end

  -- under the list: the minimap button, Reset defaults, Share with a friend
  local share = UI.Button(win, L("Share with a friend"), NB, 26)
  share:SetPoint("BOTTOMLEFT", 8, 10)
  share:SetScript("OnClick", function() showPage("share") end)
  navs.share = share
  StaticPopupDialogs.GOODRANGE_RESET = {
    text = L("Reset this character's Good Range places, looks, colours and zones to the defaults?"),
    button1 = YES or "Yes", button2 = NO or "No",
    OnAccept = function() ns.ResetDefaults(); refresh() end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
  }
  local reset = UI.Button(win, L("Reset defaults"), NB, 26)
  reset:SetPoint("BOTTOMLEFT", share, "TOPLEFT", 0, 6)
  reset:SetScript("OnClick", function() StaticPopup_Show("GOODRANGE_RESET") end)
  local mm = add(check(win, L("Minimap button"), 0, 0,
    function() return not (db.minimap and db.minimap.hide) end,
    function(v) ns.ShowMinimapButton(v) end))
  mm:ClearAllPoints()
  mm:SetPoint("BOTTOMLEFT", reset, "TOPLEFT", 2, 8)
  line = UI.Flat(win, "line")
  line:SetPoint("BOTTOMLEFT", mm, "TOPLEFT", -2, 8)
  line:SetSize(NB, 1)
  local navFoot = 10 + 26 + 6 + 26 + 8 + 18 + 8 + 1 + 8

  -- a page's title (with a switch on its right, when given), its lead text, and the frame under
  -- them that holds the rest (pg.body; the builder sets pg.bodyH)
  local function heading(pg, text, note)
    local t = UI.Text(pg, 15, true, "t1")
    t:SetPoint("TOPLEFT", 0, 0)
    t:SetText(text)
    local lead = UI.Para(pg, 12, "t3", CW)
    lead:SetPoint("TOPLEFT", 0, -24)
    lead:SetText(note)
    local body = CreateFrame("Frame", nil, pg)
    body:SetPoint("TOPLEFT", lead, "BOTTOMLEFT", 0, -14)
    body:SetSize(CW, 10)
    pg.leadH = 24 + textHeight(lead, CW) + 14
    return body
  end

  -- A display's page: its switch, its place, its own look (previews to pick from, font, sizes).
  -- key: "plate" or "frame"; place(body, y): adds the place settings, returns the next y.
  local STYLES = { { "tape", "Tape" }, { "label", "Label + Number" }, { "badge", "Label" }, { "number", "Number" } }
  for _, m in ipairs(STYLES) do m[2] = L(m[2]) end
  local sample = { { 8, 35, "primary", "RANGED" }, { 0, 5, "secondary", "MELEE" } }   -- a hunter
  local function sampleZone(d) return ns.Zones.at(d, sample) end
  local TILE_FILL = { 0.046, 0.049, 0.061 }   -- black, 35%, over the panel
  local function displayPage(key, title, note, tip, place)
    local pg = addPage(key, title)
    local function t() return db[key] end
    local body = heading(pg, title, note)
    local dims = {}   -- what goes faint while the display is off
    local sw = UI.Switch(pg, function(on)
      t().on = on
      ns.ApplyLayout()
      refresh()
    end)
    sw:SetPoint("TOPRIGHT", 0, 0)
    UI.Tip(sw, title, tip)
    add({ Refresh = function()
      sw:SetOn(t().on)
      for _, d in ipairs(dims) do
        d.block:SetShown(not t().on)
      end
    end })
    local y = place(body, 0, dims)

    -- the look: previews, one row
    local look = CreateFrame("Frame", nil, body)
    look:SetPoint("TOPLEFT", 0, y)
    look:SetWidth(CW)
    look.block = blocker(look)
    dims[#dims + 1] = look
    groupTitle(look, L("Look"), 0, 0)
    local tiles = {}
    local function showLook()
      for mode, tile in pairs(tiles) do
        local sel = t().display == mode
        tile.ring:SetShown(sel)
        tile.fill:Layout(sel and 4 or 5, sel and 2 or 1)
        tile.edge:SetColor(sel and "gold" or "line2")
        UI.SetTextColor(tile.caption, sel and "gold" or "t3")
        tile.preview:SetLayout(mode == "tape" and 96 or 80, 22, (mode == "label" or mode == "badge") and 15 or 19, 16,
          t().font, mode, nil, t().showUnit, false, t().ydGap)
        tile.preview:Draw(21.4, "21")
        -- the label's badge hangs off the number's left: centre the pair, not the number
        local shift = mode == "label" and (tile.preview.badgeW + tile.preview.badgeGap) / 2 or 0
        tile.preview.root:ClearAllPoints()
        tile.preview.root:SetPoint("CENTER", tile, "CENTER", shift, 7)
      end
    end
    local tileW = (CW - 18) / 4
    for i, m in ipairs(STYLES) do
      local tile = CreateFrame("Button", nil, look)
      tile:SetSize(tileW, 58)
      tile:SetPoint("TOPLEFT", (i - 1) * (tileW + 6), -21)
      tile.edge = UI.Box(tile, 6, "line2", "BACKGROUND", -7)
      tile.ring = UI.Box(tile, 5, "gold", "BACKGROUND", -6)
      tile.ring:Layout(5, 1)
      tile.fill = UI.Box(tile, 5, TILE_FILL, "BACKGROUND", -5)
      tile.caption = UI.Text(tile, 11, false, "t3")
      tile.caption:SetPoint("BOTTOM", 0, 6)
      tile.caption:SetText(m[2])
      tile.preview = ns.Tape.New(tile)
      tile.preview:SetZones(sampleZone)
      tile.preview.root:Show()
      tile:SetScript("OnClick", function()
        t().display = m[1]
        ns.ApplyLayout()
        refresh()
      end)
      tiles[m[1]] = tile
    end
    add({ Refresh = showLook })
    local ly = -21 - 58 - 12

    -- font: step through the list with arrows
    local fl = UI.Text(look, 12, false, "t2")
    fl:SetPoint("LEFT", look, "TOPLEFT", 0, ly - 12)
    fl:SetText(L("Font"))
    local fontText = UI.Text(look, 12, false, "t1")
    fontText:SetJustifyH("CENTER")
    fontText:SetPoint("CENTER", look, "TOPLEFT", LW + 8 + (CW - LW - 8) / 2, ly - 12)
    local function stepFont(dir)
      local list, at = ns.Tape.FONTS, 1
      for i, f in ipairs(list) do
        if f[1] == t().font then at = i end
      end
      t().font = list[(at - 1 + dir) % #list + 1][1]
      ns.ApplyLayout()
      refresh()
    end
    for _, side in ipairs({ { "<", -1, LW + 8 }, { ">", 1, CW - 28 } }) do
      local b = UI.Button(look, side[1], 28, 24)
      b:SetPoint("TOPLEFT", side[3], ly)
      b:SetScript("OnClick", function() stepFont(side[2]) end)
    end
    add({ Refresh = function() fontText:SetText(fontName(t().font)) end })
    ly = ly - 24 - 8

    -- the number's alignment (Tape and Number looks): which end stays put as the number grows
    local al = UI.Text(look, 12, false, "t2")
    al:SetPoint("LEFT", look, "TOPLEFT", 0, ly - 12)
    al:SetText(L("Number align"))
    local aligns = {}
    local AW = (CW - LW - 8 - 12) / 3
    for i, a in ipairs({ { "left", "Left" }, { "center", "Center" }, { "right", "Right" } }) do
      local b = UI.Button(look, L(a[2]), AW, 24)
      b:SetPoint("TOPLEFT", LW + 8 + (i - 1) * (AW + 6), ly)
      b:SetScript("OnClick", function()
        t().align = a[1]
        ns.ApplyLayout()
        refresh()
      end)
      b.align = a[1]
      aligns[i] = b
    end
    UI.Tip(aligns[1], L("Number align"), L("Left or Right: that end of the text stays put while the "
      .. "number grows or shrinks. Center: the digits stay centred."))
    add({ Refresh = function()
      local on = t().display == "tape" or t().display == "number"
      for _, b in ipairs(aligns) do
        b:SetOn(on and t().align == b.align)
        b:SetEnabled(on)
      end
      al:SetAlpha(on and 1 or 0.35)
    end })
    ly = ly - 24 - 12

    -- sizes, one per row; a size the look doesn't use is off
    groupTitle(look, L("Sizes"), 0, ly)
    ly = ly - 21
    local TAPE, BADGE = { tape = true }, { label = true, badge = true }
    local NUMBER = { tape = true, label = true, number = true }
    local sizes = {
      { "Width", "width", 100, 1000, 10, TAPE }, { "Height", "height", 20, 160, 1, TAPE },
      { "Font size", "fontSize", 10, 96, 1 }, { "Ruler scale", "ppy", 10, 40, 1, TAPE },
      { "Label size", "badgeScale", 50, 200, 5, BADGE }, { L('Gap before "' .. ns.UNIT .. '"'), "ydGap", 0, 20, 1, NUMBER, true },
    }
    -- why a size is off, by the look picked: what it's for and what sizes this look instead
    local INSTEAD = {
      label = "For the Label + Number look, use Font size and Label size.",
      badge = "For the Label look, use Label size.",
      number = "For the Number look, use Font size.",
    }
    local function why(z)
      local d = t().display
      if z[6] == TAPE then return L("Only for the Tape look. ") .. (INSTEAD[d] and L(INSTEAD[d]) or "") end
      if z[6] == BADGE then return L("Only for the Label and Label + Number looks: the size of the label.") end
      if not NUMBER[d] then return L("The Label look shows no number.") end
      return L('Turn on Show "' .. ns.UNIT .. '" after the number first.')
    end
    for _, z in ipairs(sizes) do
      local row = add(sliderRow(look, L(z[1]), 0, ly, CW, z[2], z[3], z[4], z[5], function() ns.ApplyLayout(); showLook() end, t))
      if z[6] then
        add({ Refresh = function()
          row:SetActive(z[6][t().display] and (not z[7] or t().showUnit) or false, why(z))
        end })
      end
      ly = ly - 24
    end
    ly = ly - 4
    local unit = add(check(look, L('Show "' .. ns.UNIT .. '" after the number'), 0, ly,
      function() return t().showUnit end, function(v) t().showUnit = v; ns.ApplyLayout(); refresh() end))
    add({ Refresh = function() unit:SetActive(NUMBER[t().display] or false) end })
    ly = ly - 18 - 10
    -- how see-through the whole display is (also while the settings are open)
    add(sliderRow(look, L("Opacity"), 0, ly, CW, "opacity", 10, 100, 5, nil, t, function(v) return math.floor(v + 0.5) .. "%" end))
    ly = ly - 24 - 4

    -- the layer it draws in: under or over other frames (unit frames, WeakAuras, action bars)
    local sl = UI.Text(look, 12, false, "t2")
    sl:SetPoint("LEFT", look, "TOPLEFT", 0, ly - 12)
    sl:SetText(L("Layer"))
    local stratas = {}
    for i, a in ipairs(ns.STRATAS) do
      local b = UI.Button(look, L(a[2]), AW, 24)
      b:SetPoint("TOPLEFT", LW + 8 + (i - 1) * (AW + 6), ly)
      b:SetScript("OnClick", function()
        t().strata = a[1]
        ns.ApplyLayout()
        refresh()
      end)
      UI.Tip(b, L("Layer: ") .. L(a[2]), L(a[3]))
      b.strata = a[1]
      stratas[i] = b
    end
    add({ Refresh = function()
      for _, b in ipairs(stratas) do b:SetOn(t().strata == b.strata) end
    end })
    ly = ly - 24 - 4
    look:SetHeight(-ly)
    pg.bodyH = -y - ly
    return pg
  end

  displayPage("plate", L("Nameplate"),
    L("On your target's nameplate. Drag it in the game: it snaps to the nameplate's middle, and below "
      .. "the nameplate the number goes under the ruler. When the target has no nameplate, the Unit frame "
      .. "display shows instead."),
    L("Show on the nameplate: the display hangs on your target's nameplate and moves with it."),
    function(_, y) return y end)
  displayPage("frame", L("Unit frame"),
    L("Stays where you drag it in the game, for example under your target frame. Works with any unit frames."),
    L("Show on screen: the display stays where you put it. Off with the nameplate display on: it still "
      .. "shows while the target has no nameplate."),
    function(body, y, dims)
      -- the place: a card with the flip
      local card = CreateFrame("Frame", nil, body)
      card:SetPoint("TOPLEFT", 0, y)
      card:SetSize(CW, 38)
      UI.Surface(card, 8, "surface", "line2")
      card.block = blocker(card)
      dims[#dims + 1] = card
      local flip = add(check(card, L("Number under the ruler"), 12, -10,
        function() return db.frame.flip end, function(v) db.frame.flip = v; ns.ApplyLayout() end,
        L("Mirrors the tape: the ruler on top with its ticks hanging down, the number under it. "
          .. "For the Tape look.")))
      add({ Refresh = function() flip:SetActive(db.frame.display == "tape") end })
      return y - 38 - 12
    end)

  -- When: which targets and when, for both displays
  local page = addPage("when", L("When"))
  local body = heading(page, L("When"), L("Which targets get a range, and when. For both displays."))
  local COL = (CW - 18) / 2
  local function shownWhen(text, key, col, row)
    add(check(body, L(text), col * (COL + 18), -row * 26,
      function() return db[key] end, function(v) db[key] = v; ns.RefreshShown() end))
  end
  shownWhen("In combat", "inCombat", 0, 0)
  shownWhen("Out of combat", "outOfCombat", 1, 0)
  shownWhen("Enemy players", "enemyPlayers", 0, 1)
  shownWhen("Enemy NPCs", "enemyNPCs", 1, 1)
  shownWhen("Friendly players", "friendly", 0, 2)
  -- one or the other: both would hide them always
  add(check(body, L("Hide when out of range"), 0, -3 * 26 - 8,
    function() return db.hideFar end, function(v)
      db.hideFar = v
      if v then db.hideNear = false end
      ns.RefreshShown(); refresh()
    end,
    L("The displays and the focus and mouseover labels hide while the unit is past your zones "
      .. "(out of range), and come back once it is in range.")))
  add(check(body, L("Hide when in range"), 0, -4 * 26 - 8,
    function() return db.hideNear end, function(v)
      db.hideNear = v
      if v then db.hideFar = false end
      ns.RefreshShown(); refresh()
    end,
    L("The displays and the focus and mouseover labels hide while the unit is in your zones (in "
      .. "range), and show how far it is once it is past them.")))
  page.bodyH = 4 * 26 + 8 + 18

  -- Focus & mouseover: two small labels, each off by default, with its own size and place; a
  -- card each: its switch, what it does, its scale
  page = addPage("extra", L("Focus & mouseover"))
  body = heading(page, L("Focus & mouseover"), L("Small extra labels, each with its own size and place."))
  local function card(y, title, desc, key, scaleKey, opacityKey, rows)
    rows = rows or {}
    local c = CreateFrame("Frame", nil, body)
    c:SetPoint("TOPLEFT", 0, y)
    c:SetWidth(CW)
    local bg = UI.Surface(c, 8, "surface", "line2")
    local tt = UI.Text(c, 13, true, "t1")
    tt:SetPoint("LEFT", c, "TOPLEFT", 14, -22)
    tt:SetText(title)
    local ds = UI.Para(c, 12, "t3", CW - 28)
    ds:SetPoint("TOPLEFT", 14, -38)
    ds:SetText(desc)
    local dh = textHeight(ds, CW - 28)
    local more = CreateFrame("Frame", nil, c)
    more:SetPoint("TOPLEFT", 14, -38 - dh - 10)
    local mh = 53 + #rows * 24
    more:SetSize(CW - 28, mh)
    local sep = UI.Flat(more, "line")
    sep:SetPoint("TOPLEFT")
    sep:SetPoint("TOPRIGHT")
    sep:SetHeight(1)
    add(sliderRow(more, L("Scale"), 0, -11, CW - 28, scaleKey, 50, 200, 5))
    add(sliderRow(more, L("Opacity"), 0, -35, CW - 28, opacityKey, 10, 100, 5, nil, nil, function(v) return math.floor(v + 0.5) .. "%" end))
    for i, r in ipairs(rows) do
      add(sliderRow(more, r[1], 0, -35 - i * 24, CW - 28, r[2], r[3], r[4], r[5]))
    end
    local function paint()
      bg:SetFill(db[key] and "surface" or "panel")   -- off: no fill (solid: the edge lies under it)
      ds:SetAlpha(db[key] and 1 or 0.45)
      more:SetAlpha(db[key] and 1 or 0.45)
    end
    local sw = UI.Switch(c, function(on)
      db[key] = on
      ns.ApplyLayout()
      ns.RefreshShown()
      paint()
    end)
    sw:SetPoint("TOPRIGHT", -14, -12)
    add({ Refresh = function() sw:SetOn(db[key]); paint() end })
    local h = 38 + dh + 10 + mh + 12
    c:SetHeight(h)
    return y - h - 10
  end
  local ey = 0
  if ns.HAS_FOCUS then
    ey = card(ey, L("Show range to the focus target"),
      L("A small label with the distance to your focus, coloured by your zones. Drag it anywhere while "
        .. "this window is open."), "focus", "focusScale", "focusOpacity")
  end
  ey = card(ey, L("Show range under the cursor"),
    L("Beside the cursor, for units in the world or on unit frames, coloured by your zones. Not for "
      .. "your target, which the display shows. Left / right and up / down move it around the "
      .. "pointer: below zero, to its left or under it."), "mouseover", "mouseoverScale", "mouseoverOpacity",
    { { L("Left / right"), "mouseoverX", -60, 60, 1 }, { L("Up / down"), "mouseoverY", -60, 60, 1 } })
  page.bodyH = -ey

  -- Party & raid: a label on each member's frame; its look, size, opacity and place (dragged in
  -- the game, the same for every frame)
  page = addPage("group", L("Party & raid"))
  body = heading(page, L("Party & raid"), L("A small label on each party or raid member's frame: how far "
    .. "they are, in your zones' colours. For the game's party and raid frames and most unit frame "
    .. "addons. While this window is open, drag any label: they all move."))
  local gsw = UI.Switch(page, function(on)
    db.group = on
    ns.ApplyLayout()
    refresh()
  end)
  gsw:SetPoint("TOPRIGHT", 0, 0)
  UI.Tip(gsw, L("Party & raid"), L("Show the distance on your party and raid frames."))
  local gbox = CreateFrame("Frame", nil, body)
  gbox:SetPoint("TOPLEFT", 0, 0)
  gbox:SetWidth(CW)
  gbox.block = blocker(gbox)
  local gy = 0
  local gl = UI.Text(gbox, 12, false, "t2")
  gl:SetPoint("LEFT", gbox, "TOPLEFT", 0, gy - 12)
  gl:SetText(L("Look"))
  local glooks = {}
  local GW = (CW - LW - 8 - 6) / 2
  for i, a in ipairs({ { "number", "Number" }, { "label", "Label + Number" } }) do
    local b = UI.Button(gbox, L(a[2]), GW, 24)
    b:SetPoint("TOPLEFT", LW + 8 + (i - 1) * (GW + 6), gy)
    b:SetScript("OnClick", function()
      db.groupLook = a[1]
      ns.ApplyLayout()
      refresh()
    end)
    b.look = a[1]
    glooks[i] = b
  end
  UI.Tip(glooks[1], L("Number"), L("The distance alone, in the zone's colour."))
  UI.Tip(glooks[2], L("Label + Number"), L("The distance on a small label in the zone's colour, as under the cursor."))
  gy = gy - 24 - 8
  add(sliderRow(gbox, L("Scale"), 0, gy, CW, "groupScale", 50, 200, 5))
  gy = gy - 24
  add(sliderRow(gbox, L("Opacity"), 0, gy, CW, "groupOpacity", 10, 100, 5, nil, nil, function(v) return math.floor(v + 0.5) .. "%" end))
  gy = gy - 24 - 8
  local gReset = UI.Button(gbox, L("Reset place"), 120, 24)
  gReset:SetPoint("TOPLEFT", 0, gy)
  gReset:SetScript("OnClick", function()
    db.groupX, db.groupY = ns.DEFAULTS.groupX, ns.DEFAULTS.groupY
    ns.ApplyLayout()
  end)
  UI.Tip(gReset, L("Reset place"), L("Back inside the frame's right edge."))
  local gnote = UI.Para(gbox, 12, "t3", CW - 130)
  gnote:SetPoint("LEFT", gReset, "RIGHT", 10, 0)
  gy = gy - 24
  gbox:SetHeight(-gy)
  add({ Refresh = function()
    gsw:SetOn(db.group)
    gbox.block:SetShown(not db.group)
    for _, b in ipairs(glooks) do b:SetOn(db.groupLook == b.look) end
    local inGroup = IsInGroup and IsInGroup() or (GetNumGroupMembers and GetNumGroupMembers() > 0)
    gnote:SetText(inGroup and "" or L("Not in a group: the labels show on your party frames once you join one."))
  end })
  page.bodyH = -gy

  -- Share: the CurseForge link, copied from a box or whispered to a friend
  page = addPage("share")
  body = heading(page, L("Share with a friend"), L("Copy the link or whisper it."))
  local BW2 = 80
  local box = CreateFrame("Frame", nil, body)
  box:SetPoint("TOPLEFT", 0, 0)
  box:SetSize(CW - 2 * (BW2 + 8), 26)
  UI.Surface(box, 5, "s2", "line2")
  local link = CreateFrame("EditBox", nil, box)
  link:SetPoint("TOPLEFT", 8, 0)
  link:SetPoint("BOTTOMRIGHT", -8, 0)
  link:SetFontObject(UI.Font(12))
  link:SetTextColor(UI.C.t2[1], UI.C.t2[2], UI.C.t2[3])
  link:SetAutoFocus(false)
  link:SetText(SHARE_URL)
  link:SetCursorPosition(0)
  -- read only: any typing puts the link back
  link:SetScript("OnTextChanged", function(self, user)
    if user then self:SetText(SHARE_URL); self:HighlightText() end
  end)
  link:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  link:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  link:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  local hint = UI.Text(body, 11, false, "t3")
  hint:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -6)
  local copy = UI.Button(body, L("Copy"), BW2, 26)
  copy:SetPoint("LEFT", box, "RIGHT", 8, 0)
  copy:SetScript("OnClick", function()
    link:SetFocus()
    link:HighlightText()
    -- the game can't write to the clipboard: select the link for the player's own copy keys
    hint:SetText(((IsMacClient and IsMacClient()) and "Cmd" or "Ctrl") .. L("+C copies the link"))
  end)
  local whisper = UI.Button(body, L("Whisper"), BW2, 26)
  whisper:SetPoint("LEFT", copy, "RIGHT", 8, 0)
  whisper:SetScript("OnClick", function() StaticPopup_Show("GOODRANGE_WHISPER", nil, nil, friendlyTarget()) end)
  page.bodyH = 26 + 24

  -- the Zones page: Auto (zones from your class and spells), or your own zones on one bar (for
  -- enemies or for friendly targets); the zones' colours are yours either way. Zone edits are off
  -- while it is on
  page = addPage("zones", L("Zones"))
  body = heading(page, L("Zones"), L("For both displays."))
  local Zones = ns.Zones
  local MAX = Zones.SET_MAX
  local side = "enemy"   -- the targets the bar is for: "enemy" or "friendly"
  local OWN = { enemy = "list", friendly = "friendly" }   -- where db.zones keeps your own
  local autoLists, autoKey   -- what Auto gives now on each side, and a key to notice a change
  local function readAuto()
    autoLists = { enemy = ns.AutoZones(), friendly = ns.AutoZones(true) }
    local parts = {}
    for _, list in pairs(autoLists) do
      for _, z in ipairs(list) do parts[#parts + 1] = z.kind .. z.to .. tostring(z.show) end
    end
    local k = table.concat(parts, ";")
    local changed = k ~= autoKey
    autoKey = k
    return changed
  end
  -- your own zones on this side (settings from before the friendly bar start from Auto)
  local function ownList()
    local k = OWN[side]
    db.zones[k] = db.zones[k] or ns.AutoZones(side == "friendly")
    return db.zones[k]
  end
  local function zoneList()
    if not db.zones.auto then return ownList() end
    if not autoLists then readAuto() end
    return autoLists[side]
  end
  -- zone i's start, end
  local function span(list, i) return i > 1 and list[i - 1].to or 0, list[i].to end
  local drawZones   -- redraws the bar and the colour rows

  local auto = add(check(body, L("Auto"), 0, 0,
    function() return db.zones.auto end,
    function(v)
      if not v then
        -- your own start from what Auto gives now
        db.zones.list, db.zones.friendly = ns.AutoZones(), ns.AutoZones(true)
      end
      db.zones.auto = v
      ns.ApplyLayout()
      ns.OnZonesChanged()
      drawZones()
    end,
    L("On: the zones come from your class, spec, spells and talents, and change with them. Off: "
      .. "your own zones, starting from what Auto gives now. The colours are yours either way, "
      .. "the same for every character.")))
  local NX = auto:GetWidth() + 14
  local note = UI.Para(body, 11, "t3", CW - NX)
  note:SetPoint("TOPLEFT", NX, 0)
  note:SetText(L("Enemy and Friendly: your zones on enemies and on friendly players you can heal or "
    .. "buff. Drag a marker on the bar to move where the zone of its colour begins."))
  local zy = -math.max(18, textHeight(note, CW - NX)) - 10

  -- which targets the bar is for
  local sides = {}
  for i, s in ipairs({ { "enemy", "Enemy" }, { "friendly", "Friendly" } }) do
    local b = UI.Button(body, L(s[2]), 90, 24)
    b:SetPoint("TOPLEFT", (i - 1) * 96, zy)
    b:SetScript("OnClick", function()
      side = s[1]
      drawZones()
    end)
    b.side = s[1]
    sides[i] = b
  end
  zy = zy - 24 - 14

  -- the bar: 0 to MAX yd in the zones' colours, a marker where each zone begins (in its colour)
  -- with its yards above, a ruler below
  local BW = CW - 20
  local function px(v) return v / MAX * BW end
  local zbar = CreateFrame("Frame", nil, body)
  zbar:SetPoint("TOPLEFT", 10, zy)
  zbar:SetSize(BW, 56)
  local segs, marks = {}, {}
  for i = 1, 4 do
    segs[i] = zbar:CreateTexture(nil, "ARTWORK")
    segs[i]:SetHeight(12)
  end
  for j = 1, 3 do
    -- a later marker draws over an earlier one at the same place
    local m = {}
    m.edge = zbar:CreateTexture(nil, "OVERLAY", nil, 2 * j)
    m.edge:SetSize(8, 22)
    m.edge:SetColorTexture(0, 0, 0, 1)
    m.fill = zbar:CreateTexture(nil, "OVERLAY", nil, 2 * j + 1)
    m.fill:SetSize(6, 20)
    m.value = UI.Text(zbar, 10, false, "t1")
    m.value:SetJustifyH("CENTER")
    marks[j] = m
  end
  for v = 0, MAX, 5 do
    local tick = zbar:CreateTexture(nil, "BACKGROUND")
    tick:SetColorTexture(0.63, 0.63, 0.63, 0.8)
    tick:SetSize(1, 4)
    tick:SetPoint("TOP", zbar, "TOPLEFT", px(v), -38)
    local fs = UI.Text(zbar, 9, false, "t3")
    fs:SetJustifyH("CENTER")
    fs:SetPoint("TOP", zbar, "TOPLEFT", px(v), -43)
    fs:SetText(v == MAX and v .. " " .. ns.UNIT or tostring(v))
  end
  local function drawBar()
    local list, C = zoneList(), ns.Tape.COLORS
    local function color(z) return z and z.show and C[z.kind] or C.far end
    local from = 0
    for i, seg in ipairs(segs) do
      local to = list[i] and list[i].to or MAX
      if to > from then
        local c = color(list[i])
        seg:SetColorTexture(c[1], c[2], c[3], 1)
        seg:SetPoint("TOPLEFT", px(from), -18)
        seg:SetWidth(px(to - from))
        seg:Show()
      else
        seg:Hide()
      end
      from = math.max(from, to)
    end
    for j, m in ipairs(marks) do
      m.edge:SetShown(list[j] ~= nil)
      m.fill:SetShown(list[j] ~= nil)
      m.value:SetShown(list[j] ~= nil)
      if not list[j] then break end
      local v, c = list[j].to, color(list[j + 1])
      m.fill:SetColorTexture(c[1], c[2], c[3], 1)
      m.edge:SetPoint("CENTER", zbar, "TOPLEFT", px(v), -24)
      m.fill:SetPoint("CENTER", zbar, "TOPLEFT", px(v), -24)
      m.value:SetPoint("TOP", zbar, "TOPLEFT", px(v), 0)
      m.value:SetText(v)
      m.value:SetShown(not (list[j + 1] and list[j + 1].to == v))   -- one number per place
    end
    zbar:SetAlpha(db.zones.auto and 0.5 or 1)
    for _, b in ipairs(sides) do b:SetOn(b.side == side) end
  end

  -- dragging: the marker nearest the cursor; of several at one place, the one that can go the
  -- way the cursor moves
  local drag
  local function cursorYd()
    local x = GetCursorPosition() / zbar:GetEffectiveScale() - (zbar:GetLeft() or 0)
    return math.floor(x / BW * MAX + 0.5)
  end
  zbar:EnableMouse(true)
  zbar:SetScript("OnMouseDown", function(_, button)
    if button ~= "LeftButton" or db.zones.auto then return end
    local list = ownList()
    local x = px(cursorYd())
    local best, bestD
    for j = 1, #list do
      local d = math.abs(px(list[j].to) - x)
      if not bestD or d < bestD then best, bestD = j, d end
    end
    if not bestD or bestD > 12 then return end
    local tied = {}
    for j = 1, #list do
      if list[j].to == list[best].to then tied[#tied + 1] = j end
    end
    drag = { at = list[best].to, tied = tied, j = #tied == 1 and best or nil }
  end)
  zbar:SetScript("OnMouseUp", function() drag = nil end)
  zbar:SetScript("OnHide", function() drag = nil end)
  local wait = 0
  zbar:SetScript("OnUpdate", function(_, elapsed)
    if drag and not db.zones.auto then
      local list, v = ownList(), cursorYd()
      if not drag.j then
        if v == drag.at then return end
        drag.j = v > drag.at and drag.tied[#drag.tied] or drag.tied[1]
      end
      local j = drag.j
      v = math.max(span(list, j), math.min(list[j + 1] and list[j + 1].to or MAX, v))
      if v ~= list[j].to then
        list[j].to = v
        drawZones()
        ns.OnZonesChanged()
      end
    elseif db.zones.auto then
      -- Auto follows your form, rage and cooldowns: keep the bar up to date
      wait = wait + elapsed
      if wait > 0.5 then
        wait = 0
        if readAuto() then drawZones() end
      end
    end
  end)
  UI.Tip(zbar, L("Zones"))
  zbar:HookScript("OnEnter", function()
    GameTooltip:AddLine(db.zones.auto and L("What Auto gives now. Turn Auto off to set your own.")
      or L("Drag a marker to move where the zone of its colour begins."), nil, nil, nil, true)
    GameTooltip:Show()
  end)
  zy = zy - 56 - 10

  -- colours: each zone's colour, its yards, and Show (off: drawn grey, like out of range)
  groupTitle(body, L("Colours"), 0, zy)
  zy = zy - 21
  local rows = {}
  local NAMES = { primary = "Your range", secondary = "Other range", dead = "Dead zone", far = "Out of range" }
  for k in pairs(NAMES) do NAMES[k] = L(NAMES[k]) end
  for i, kind in ipairs({ "primary", "secondary", "dead", "far" }) do
    local x, cy = (i % 2 == 1) and 0 or COL + 18, zy - math.floor((i - 1) / 2) * 32
    local row = {}
    local sw = CreateFrame("Button", nil, body)
    sw:SetSize(18, 18)
    sw:SetPoint("TOPLEFT", x, cy - 4)
    local edge = sw:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    edge:SetColorTexture(0.8, 0.8, 0.8, 1)
    row.fill = sw:CreateTexture(nil, "ARTWORK")
    row.fill:SetPoint("TOPLEFT", 1, -1)
    row.fill:SetPoint("BOTTOMRIGHT", -1, 1)
    row.fill:SetColorTexture(1, 1, 1, 1)
    sw:SetScript("OnClick", function()
      pickColor(ns.Tape.COLORS[kind], function(r, g, b)
        db.colors[kind] = { r, g, b }
        ns.ApplyLayout()
        drawZones()
      end)
    end)
    UI.Tip(sw, L("Click to pick the colour"), kind == "far" and L("Also friendly players you can't heal or buff.") or nil)
    row.swatch = sw
    row.name = UI.Text(body, 11, true, "gold")
    row.name:SetPoint("LEFT", sw, "RIGHT", 6, 0)
    row.name:SetText(NAMES[kind])
    row.yards = UI.Text(body, 11, false, "t2")
    row.yards:SetPoint("LEFT", sw, "RIGHT", 6 + 86 + 6, 0)
    if kind ~= "far" then
      local function at()
        for k, z in ipairs(ownList()) do
          if z.kind == kind then return k, z end
        end
      end
      row.show = check(body, L("Show"), 0, 0,
        function()
          for k, z in ipairs(zoneList()) do
            if z.kind == kind then
              local from, to = span(zoneList(), k)
              return z.show and to > from
            end
          end
        end,
        function(v)
          local k, z = at()
          if not z then return end
          z.show = v
          if v then Zones.widen(ownList(), k) end
          drawZones()
          ns.OnZonesChanged()
        end,
        L("Off: the zone keeps its place and its label, drawn grey like out of range."), 11)
      row.show:ClearAllPoints()
      row.show:SetPoint("RIGHT", body, "TOPLEFT", x + COL, cy - 13)
    end
    row.kind = kind
    rows[#rows + 1] = row
  end
  zy = zy - 32 - 26

  drawZones = function()
    drawBar()
    local list, isAuto = zoneList(), db.zones.auto
    for _, row in ipairs(rows) do
      local c = ns.Tape.COLORS[row.kind]
      row.fill:SetVertexColor(c[1], c[2], c[3])
      -- colours: yours on Auto too (one set for every character, class and spec)
      UI.SetTextColor(row.name, isAuto and "t3" or "gold")
      local text, here = L("%d+ %s"):format(list[#list] and list[#list].to or 0, ns.UNIT), false
      for k, z in ipairs(list) do
        if z.kind == row.kind then
          local from, to = span(list, k)
          text, here = to > from and L("%d-%d %s"):format(from, to, ns.UNIT) or L("none"), true
        end
      end
      if row.kind ~= "far" and not here then text = "-" end   -- not a zone on this side
      row.yards:SetText(text)
      if row.show then
        row.show:Refresh()
        row.show:SetActive(not isAuto and here)
      end
    end
  end
  add({ Refresh = function() readAuto(); drawZones() end })
  page.bodyH = -zy

  -- Profiles: every character's settings; this one uses its own or another's, and a change to
  -- another's makes them its own (ns.UseProfile, ns.CheckProfile)
  page = addPage("profiles", L("Profiles"))
  body = heading(page, L("Profiles"), L("Each character has its own settings. Pick another character to "
    .. "use theirs here, as they have them. Change anything and they become this character's own."))
  local status = UI.Para(body, 12, "t2", CW)
  status:SetPoint("TOPLEFT", 0, 0)
  local list = ns.Profiles()
  local cols = #list > 6 and 2 or 1
  local RW = cols == 2 and (CW - 8) / 2 or CW
  local profileRows = {}
  for i, key in ipairs(list) do
    local r = UI.Button(body, key, RW, 26)
    r:SetPoint("TOPLEFT", ((i - 1) % cols) * (RW + 8), -40 - math.floor((i - 1) / cols) * 30)
    r:SetScript("OnClick", function() ns.UseProfile(key); refresh() end)
    r.key = key
    profileRows[i] = r
  end
  add({ Refresh = function()
    local _, me, using = ns.Profiles()
    for _, r in ipairs(profileRows) do
      r.text:SetText(r.key == me and r.key .. L(" (this character)") or r.key)
      r:SetOn(r.key == using)
    end
    status:SetText(using == me and L("This character uses its own settings.")
      or L("This character uses %s's settings. Change anything to make them its own."):format(using))
  end })
  page.bodyH = 40 + math.ceil(#list / cols) * 30

  -- your spec changed under the open window: its zones are another spec's now
  function ns.RefreshOptions()
    if win:IsShown() then refresh() end
  end
  -- the displays are unlocked exactly while this window is open
  win:SetScript("OnShow", function()
    refresh()
    db.unlocked = true
    ns.SetEditPage(db.page)
    ns.ApplyLayout()
  end)
  win:SetScript("OnHide", function()
    db.unlocked = false
    ns.SetEditPage(nil)
    ns.ApplyLayout()
  end)
  -- the window: as tall as the tallest page, whichever is shown, and room for the page list
  local tallest = 0
  for _, pg in pairs(pages) do
    pg:SetHeight((pg.leadH or 0) + (pg.bodyH or 0))
    tallest = math.max(tallest, pg:GetHeight())
  end
  win:SetHeight(math.max(TITLE + 14 + tallest + PAD, -navY + navFoot + 10))
  showPage(pages[db.page] and db.page or "plate")
  win:Hide()
end


function ns.CreateOptions()
  -- Options > AddOns > Good Range: a plain panel with a button to the window (clients with the new
  -- Settings UI). A canvas, not a list of settings: the Options search reads every list entry,
  -- and reading one made by an addon taints the search, so the game then blocked Blizzard's own
  -- settings it found (typing "nameplates") and blamed Good Range.
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then
    return
  end
  local panel = CreateFrame("Frame")
  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Good Range")
  local note = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  note:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  note:SetText(L("A small window you can move, so the display stays in view while you tune it."))
  local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  open:SetSize(180, 24)
  open:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -12)
  open:SetText(L("Open settings window"))
  open:SetScript("OnClick", function()
    if SettingsPanel then HideUIPanel(SettingsPanel) end
    ns.OpenOptions()
  end)
  Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, "Good Range"))
end

function ns.OpenOptions()
  if not win then build() end
  win:Show()
  win:Raise()
end

function ns.ToggleOptions()
  if win and win:IsShown() then win:Hide() else ns.OpenOptions() end
end
