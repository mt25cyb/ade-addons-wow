-- The settings window's look: colours, the Inter font, rounded shapes and the few widgets the
-- window is built from (switch, check box, slider, button). The same look as Good Addons; all art
-- is our own (media/).
local _, ns = ...

local MEDIA = "Interface\\AddOns\\GoodRange\\media\\"
local UI = {}
ns.UI = UI

UI.C = {
  panel = { 0.071, 0.075, 0.094 },
  surface = { 0.09, 0.098, 0.122 },
  s2 = { 0.118, 0.129, 0.161 },
  s3 = { 0.157, 0.173, 0.212 },
  btnHi = { 0.204, 0.224, 0.278 },
  sideOn = { 0.239, 0.263, 0.322 },
  switchOff = { 0.227, 0.243, 0.282 },
  line = { 1, 1, 1, 0.07 },
  line2 = { 1, 1, 1, 0.14 },
  t1 = { 0.941, 0.937, 0.925 },
  t2 = { 0.765, 0.761, 0.718 },
  t3 = { 0.545, 0.541, 0.51 },
  gold = { 0.949, 0.757, 0.306 },
  well = { 0.05, 0.053, 0.066 },   -- black, 30%, over the panel
  goldOff = { 0.26, 0.23, 0.16 },   -- gold, faint, already mixed over the panel
  ink = { 0.114, 0.086, 0 },
  white = { 1, 1, 1 },
  black = { 0, 0, 0 },
}
local C = UI.C

local function color(key) return type(key) == "table" and key or C[key] end
local function tint(t, key, a)
  local c = color(key)
  t:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1)
end
UI.Tint = tint

-- ---------- fonts ----------
local FONT = { [false] = MEDIA .. "Inter-Regular.ttf", [true] = MEDIA .. "Inter-SemiBold.ttf" }
-- CJK clients: the shipped Inter has no Chinese glyphs, so zhCN.lua sets ns.IsCJK and we swap
-- in the game's own font (resolved lazily: Style.lua loads before zhCN.lua).
local cjkFont
local fonts = {}
function UI.Font(size, bold)
  bold = bold and true or false
  local key = (bold and "B" or "R") .. math.floor(size * 10 + 0.5)
  if not fonts[key] then
    local o = CreateFont("GoodRangeUIFont" .. key)
    local path = FONT[bold]
    if ns.IsCJK then
      if not cjkFont then cjkFont = GameFontNormal and GameFontNormal:GetFont() or path end
      path = cjkFont
    end
    -- a new font file needs a full client restart; until then the game's font
    if o:SetFont(path, size, "") == false then o:CopyFontObject(GameFontHighlightSmall) end
    o:SetTextColor(1, 1, 1)
    fonts[key] = o
  end
  return fonts[key]
end

function UI.Text(parent, size, bold, key, layer)
  local t = parent:CreateFontString(nil, layer or "OVERLAY")
  t:SetFontObject(UI.Font(size, bold))
  t:SetJustifyH("LEFT")
  t:SetWordWrap(false)
  UI.SetTextColor(t, key or "t1")
  return t
end

function UI.SetTextColor(t, key)
  local c = color(key)
  t:SetTextColor(c[1], c[2], c[3])
end

-- A wrapping paragraph, width w.
function UI.Para(parent, size, key, w)
  local t = UI.Text(parent, size, false, key)
  t:SetWordWrap(true)
  t:SetWidth(w)
  t:SetSpacing(2)
  return t
end

-- A flat texture in a colour.
function UI.Flat(parent, key, layer, sub)
  local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
  t:SetColorTexture(1, 1, 1, 1)
  tint(t, key)
  return t
end

-- ---------- rounded rectangles: a disc cut into a 9-slice ----------
local E = 1 / 128
local COORDS = {
  { 0, 0.5, 0, 0.5 }, { 0.5 - E, 0.5 + E, 0, 0.5 }, { 0.5, 1, 0, 0.5 },
  { 0, 0.5, 0.5 - E, 0.5 + E }, { 0.5 - E, 0.5 + E, 0.5 - E, 0.5 + E }, { 0.5, 1, 0.5 - E, 0.5 + E },
  { 0, 0.5, 0.5, 1 }, { 0.5 - E, 0.5 + E, 0.5, 1 }, { 0.5, 1, 0.5, 1 },
}
local Box = {}
Box.__index = Box

-- tex: "Circle" (crisp) or "Soft" (shadows); owner: the frame that draws the textures, when it
-- isn't the one giving the shape (a slider's track drawn under its knob)
function UI.Box(frame, radius, key, layer, sub, tex, owner)
  local b = setmetatable({ frame = frame }, Box)
  for i = 1, 9 do
    local t = (owner or frame):CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
    t:SetTexture(MEDIA .. (tex or "Circle"))
    t:SetTexCoord(unpack(COORDS[i]))
    b[i] = t
  end
  b:Layout(radius)
  if key then b:SetColor(key) end
  return b
end

-- inset > 0 shrinks the shape inside its frame, < 0 grows it; dy moves it down
function Box:Layout(r, inset, dy)
  local f, o, y = self.frame, inset or 0, dy or 0
  for _, i in ipairs({ 1, 3, 7, 9 }) do
    self[i]:SetSize(r, r)
    self[i]:ClearAllPoints()
  end
  self[1]:SetPoint("TOPLEFT", f, "TOPLEFT", o, -o - y)
  self[3]:SetPoint("TOPRIGHT", f, "TOPRIGHT", -o, -o - y)
  self[7]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", o, o - y)
  self[9]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -o, o - y)
  local function span(i, a, pa, b, pb)
    self[i]:ClearAllPoints()
    self[i]:SetPoint("TOPLEFT", self[a], pa)
    self[i]:SetPoint("BOTTOMRIGHT", self[b], pb)
  end
  span(2, 1, "TOPRIGHT", 3, "BOTTOMLEFT")
  span(4, 1, "BOTTOMLEFT", 7, "TOPRIGHT")
  span(5, 1, "BOTTOMRIGHT", 9, "TOPLEFT")
  span(6, 3, "BOTTOMLEFT", 9, "TOPRIGHT")
  span(8, 7, "TOPRIGHT", 9, "BOTTOMLEFT")
end

function Box:SetColor(key, a)
  for i = 1, 9 do tint(self[i], key, a) end
end

function Box:SetShown(on)
  for i = 1, 9 do self[i]:SetShown(on) end
end

-- A rounded shape with a 1 px edge (edge: a colour, or nil for none).
-- The fill is cut out of the edge, so a see-through fill doesn't show the edge under it.
function UI.Surface(frame, radius, fill, edge)
  local s = {}
  s.edge = UI.Box(frame, radius, edge or "line2", "BACKGROUND", -7)
  s.fill = UI.Box(frame, radius - 1, fill, "BACKGROUND", -6)
  s.fill:Layout(radius - 1, 1)
  s.edge:SetShown(edge ~= nil)
  function s:SetFill(k, a) self.fill:SetColor(k, a) end
  function s:SetEdge(k, a)
    if k then self.edge:SetColor(k, a) end
    self.edge:SetShown(k ~= nil)
  end
  return s
end

-- Soft shadow under a rounded window.
function UI.Shadow(frame, spread, dy, alpha)
  local b = UI.Box(frame, spread * 2, "black", "BACKGROUND", -8, "Soft")
  b:SetColor("black", alpha or 0.5)
  b:Layout(spread * 2, -spread, dy)
  return b
end

function UI.Glyph(parent, size, name, key, layer)
  local t = parent:CreateTexture(nil, layer or "OVERLAY")
  t:SetTexture(MEDIA .. name)
  t:SetSize(size, size)
  tint(t, key or "t1")
  return t
end

-- tooltip on a frame: a title and a wrapped line
function UI.Tip(frame, title, text)
  frame:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(title, 1, 1, 1)
    if text then GameTooltip:AddLine(text, nil, nil, nil, true) end
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", GameTooltip_Hide)
end

-- ---------- widgets ----------

-- Small button: grey, lighter under the mouse; SetOn(true) lights it as the picked one.
function UI.Button(parent, label, w, h, size)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h or 24)
  b.bg = UI.Surface(b, 5, "s3")
  b.text = UI.Text(b, size or 12, false, "t1")
  b.text:SetPoint("CENTER")
  b.text:SetText(label)
  local function paint(self)
    self.bg:SetFill(self.on and "sideOn" or (self.hot and "btnHi" or "s3"))
    self.bg:SetEdge(self.on and "gold" or nil)
  end
  function b:SetOn(on) self.on = on; paint(self) end
  b:SetScript("OnEnter", function(self) self.hot = self:IsEnabled(); paint(self) end)
  b:SetScript("OnLeave", function(self) self.hot = false; paint(self) end)
  -- off: faint text on the plain fill (alpha would show the window through the fill)
  b:SetScript("OnDisable", function(self)
    self.hot = false
    paint(self)
    UI.SetTextColor(self.text, "t3")
    self.text:SetAlpha(0.6)
  end)
  b:SetScript("OnEnable", function(self)
    UI.SetTextColor(self.text, "t1")
    self.text:SetAlpha(1)
  end)
  paint(b)
  return b
end

-- On/off switch, 36 x 20: grey off, gold on. onToggle(on) after a click.
function UI.Switch(parent, onToggle)
  local s = CreateFrame("Button", nil, parent)
  s:SetSize(36, 20)
  s.bg = UI.Box(s, 10, nil, "BACKGROUND", -5)
  s.knob = s:CreateTexture(nil, "ARTWORK")
  s.knob:SetTexture(MEDIA .. "Circle")
  s.knob:SetSize(16, 16)
  tint(s.knob, "white")
  function s:SetOn(on)
    self.on = on and true or false
    self.bg:SetColor(self.on and "gold" or "switchOff")
    self.knob:ClearAllPoints()
    self.knob:SetPoint("LEFT", self.on and 18 or 2, 0)
  end
  s:SetScript("OnClick", function(self)
    self:SetOn(not self.on)
    if onToggle then onToggle(self.on) end
  end)
  s:SetOn(false)
  return s
end

-- Check box with its text, both clickable: a gold box with a dark tick when on.
-- onToggle(on) after a click; SetActive(false) dims it and stops clicks.
function UI.Check(parent, text, onToggle, size)
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(18)
  local box = CreateFrame("Frame", nil, b)
  box:SetSize(14, 14)
  box:SetPoint("LEFT")
  b.box = UI.Surface(box, 3, "black", "t3")
  b.tick = UI.Glyph(box, 14, "Check", "ink", "ARTWORK")
  b.tick:SetPoint("CENTER")
  b.text = UI.Text(b, size or 12, false, "t2")
  b.text:SetPoint("LEFT", box, "RIGHT", 8, 0)
  b.text:SetText(text)
  b:SetWidth(22 + math.max(20, b.text:GetStringWidth() or 0))
  -- solid colours only: the fill sits on the edge's shape, a see-through one would show it
  function b:SetChecked(on)
    self.checked = on and true or false
    local off = self.inactive
    self.box:SetFill(self.checked and (off and "goldOff" or "gold") or "well")
    self.box:SetEdge(self.checked and (off and "goldOff" or "gold") or (off and "s3" or "t3"))
    self.tick:SetShown(self.checked)
    UI.SetTextColor(self.text, off and "t3" or "t2")
    self.text:SetAlpha(off and 0.6 or 1)
  end
  function b:GetChecked() return self.checked end
  function b:SetActive(on)
    self.inactive = not on
    self:EnableMouse(on)
    self:SetChecked(self.checked)
  end
  b:SetScript("OnEnter", function(self) if not self.checked then self.box:SetEdge("t2") end end)
  b:SetScript("OnLeave", function(self) self:SetChecked(self.checked) end)
  b:SetScript("OnClick", function(self)
    self:SetChecked(not self.checked)
    if onToggle then onToggle(self.checked) end
  end)
  b:SetChecked(false)
  return b
end

-- Slider, w wide: a thin track, gold up to the value, a gold knob. s.onChange(value) on a change.
function UI.Slider(parent, w, lo, hi, step)
  local s = CreateFrame("Slider", nil, parent)
  s:SetOrientation("HORIZONTAL")
  s:SetSize(w, 16)
  s:SetMinMaxValues(lo, hi)
  s:SetValueStep(step)
  if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
  s:SetHitRectInsets(0, 0, -4, -4)
  local K = 14   -- the knob
  local track = CreateFrame("Frame", nil, s)
  track:SetPoint("LEFT", 0, 0)
  track:SetPoint("RIGHT", 0, 0)
  track:SetHeight(4)
  UI.Box(track, 2, "switchOff", "BACKGROUND", -4, nil, s)
  local fill = CreateFrame("Frame", nil, s)
  fill:SetPoint("LEFT", track, "LEFT")
  fill:SetHeight(4)
  local fillBox = UI.Box(fill, 2, "gold", "BACKGROUND", -3, nil, s)
  local thumb = s:CreateTexture(nil, "OVERLAY")
  thumb:SetTexture(MEDIA .. "Circle")
  thumb:SetSize(K, K)
  tint(thumb, "gold")
  s:SetThumbTexture(thumb)
  local function paintFill(v)
    fill:SetWidth(math.max(2, (v - lo) / (hi - lo) * (w - K) + K / 2))
  end
  s:SetScript("OnValueChanged", function(self, v)
    paintFill(v)
    if self.onChange then self.onChange(v) end
  end)
  s:EnableMouseWheel(true)
  s:SetScript("OnMouseWheel", function(self, d)
    if self.off then return end
    self:SetValue(math.max(lo, math.min(hi, self:GetValue() + d * step)))
  end)
  paintFill(lo)
  -- off: no clicks, drags or wheel, and drawn in solid dim colours (see-through layers would show
  -- the track through the knob)
  function s:SetOff(off)
    self.off = off
    self:EnableMouse(not off)
    fillBox:SetColor(off and "goldOff" or "gold")
    tint(thumb, off and "goldOff" or "gold")
  end
  return s
end
