# -*- coding: utf-8 -*-
"""GoodRange 简体中文 E 类源码级改造的构建脚本。

从镜像里的上游 v0.13.0 源码出发，逐条按锚点插入 L() 包裹与 CJK 字体逻辑，
生成 wow_Locales_zhCN/GoodRange/ 完整成果目录。每条替换断言命中数，上游行文
变化会立即报错并指出锚点。主档 GoodRange_zhCN.lua 是词条唯一权威。

用法：
  python _tools/GoodRange_build.py            从纯净上游快照重建成果目录
  python _tools/GoodRange_build.py --snapshot 从当前成果目录反推并保存纯净上游快照（首次建立 / 升级基线时用）
"""
import io, os, sys, shutil
sys.stdout.reconfigure(encoding="utf-8")
from luaparser import ast

ROOT = r"d:/Dev-Workspace/ade-addons-wow"
MIRROR = ROOT + r"/z-ref_retail_Interface_AddOns/GoodRange"   # 游戏端镜像（已本地化，勿作构建源）
UP = ROOT + r"/wow_Locales_zhCN/_gr_upstream_v0.13.0"         # 纯净上游快照（构建唯一权威源）
OUT = ROOT + r"/wow_Locales_zhCN/GoodRange"
MASTER = ROOT + r"/wow_Locales_zhCN/GoodRange_zhCN.lua"
MODE = "unbuild" if "--snapshot" in sys.argv else "build"

# 整体复制（不改内容）的文件与目录
COPY_FILES = ["CHANGELOG.md", "Compat.lua", "Items.lua", "Zones.lua", "Estimator.lua",
              "LICENSE", "addon_version.txt"]
COPY_DIRS = ["libs", "media"]
# 需要逐锚点改造的文件
PATCHED = ["GoodRange.lua", "Options.lua", "Style.lua", "Tape.lua", "Minimap.lua",
           "GoodVersion.lua", "GoodRange.toc"]


class Editor:
    def __init__(self, name, text):
        self.name = name
        self.text = text
        self.n = 0

    def rep(self, old, new, count=1):
        # unbuild 模式：从已本地化文本反推纯净上游（交换 old/new）
        a, b = (new, old) if MODE == "unbuild" else (old, new)
        found = self.text.count(a)
        assert found == count, "%s: 锚点命中 %d 次（期望 %d）: %r" % (self.name, found, count, a[:90])
        self.text = self.text.replace(a, b)
        self.n += 1

    def delete(self, line, anchor_after):
        """删除一整行（build）/ 在锚点行后恢复（unbuild）。需给出后面的锚点行以可逆。"""
        if MODE == "build":
            old = line + anchor_after
            assert self.text.count(old) == 1, "%s: delete 锚点 %r" % (self.name, line[:60])
            self.text = self.text.replace(old, anchor_after)
        else:
            assert self.text.count(anchor_after) == 1, "%s: unbuild delete 锚点 %r" % (self.name, anchor_after[:60])
            self.text = self.text.replace(anchor_after, line + anchor_after)
        self.n += 1

    def done(self):
        dest = UP if MODE == "unbuild" else OUT
        io.open(os.path.join(dest, self.name), "w", encoding="utf-8", newline="\n").write(self.text)
        print("  %-18s %2d 条锚点" % (self.name, self.n))


def read(p):
    return io.open(p, encoding="utf-8").read()


def master_body():
    """取主档的表格体（local zhCN = { ... }），用于生成 zhCN.lua。"""
    src = read(MASTER)
    start = src.index("local zhCN = {")
    end = src.index("\n}\n\nreturn zhCN", start)
    return src[start:end + 2]   # 含结尾的 } 行


def build_goodrange(e):
    e.rep("local issecret = issecretvalue or function() return false end\nlocal API = ns.API",
          "local issecret = issecretvalue or function() return false end\nlocal L = ns.L\nlocal API = ns.API")
    # 三条拖拽提示
    for s in ["Not shown for this target: friendly NPCs and the Show settings skip it.",
              "Shown while the target has no nameplate. Drag to move.",
              "Drag it: it snaps to the nameplate's middle, and turns over below it."]:
        e.rep('SetText("%s")' % s, 'SetText(L("%s"))' % s)
    # /grange stats
    e.rep('say("no measured crossings yet. Run at a target until its bracket changes twice.")',
          'say(L("no measured crossings yet. Run at a target until its bracket changes twice."))')
    e.rep('say(("%d crossings. Mean error: middle of bracket %.2f, A %.2f, B %.2f yd. Worst: A %.1f, B %.1f.")',
          'say(L("%d crossings. Mean error: middle of bracket %.2f, A %.2f, B %.2f yd. Worst: A %.1f, B %.1f.")')
    # /grange list
    e.rep('say(("%d range steps. Secret results so far: spell %d, item %d, speed %d. Own position: %s.")',
          'say(L("%d range steps. Secret results so far: spell %d, item %d, speed %d. Own position: %s.")')
    e.rep('playerPos() and "yes" or "hidden"))',
          'playerPos() and L("yes") or L("hidden")))')
    e.rep('zoneParts[#zoneParts + 1] = ("%s %g-%g (%s)"):format(',
          'zoneParts[#zoneParts + 1] = L("%s %g-%g (%s)"):format(')
    e.rep('say(("%s%s%s, zones of %s, %d spells in the spellbook, %s target. Zones: %s"):format(',
          'say(L("%s%s%s, zones of %s, %d spells in the spellbook, %s target. Zones: %s"):format(')
    e.rep('d.form and (" in " .. d.form .. " form") or "", d.mainTree and (", talent tree " .. d.mainTree) or "",',
          'd.form and L(" in %s form"):format(L(d.form)) or "", d.mainTree and L(", talent tree %s"):format(L(d.mainTree)) or "",')
    e.rep('(ns.zoneKey or "?") .. (db.zones.auto and " (Auto)" or " (own)"), count,',
          '(ns.zoneKey or "?") .. (db.zones.auto and L(" (Auto)") or L(" (own)")), count,')
    e.rep('hostileTarget and "enemy" or "friendly", #zoneParts > 0 and table.concat(zoneParts, ", ") or "none"))',
          'hostileTarget and L("enemy") or L("friendly"), #zoneParts > 0 and table.concat(zoneParts, ", ") or L("none")))')
    e.rep('k[5] and "" or " (default)",', 'k[5] and "" or L(" (default)"),')
    e.rep('k[6] == false and " (not usable now)" or "")', 'k[6] == false and L(" (not usable now)") or "")')
    e.rep('say("Class spells: " .. (#keys > 0 and table.concat(keys, ", ") or "none found"))',
          'say(L("Class spells: ") .. (#keys > 0 and table.concat(keys, ", ") or L("none found")))')
    for s in ["harm item ", "friend item ", "interact "]:
        e.rep('parts[#parts + 1] = "%s" ..' % s, 'parts[#parts + 1] = L("%s") ..' % s)
    e.rep('parts[#parts + 1] = #g.spells .. " spells"', 'parts[#parts + 1] = #g.spells .. L(" spells")')
    e.rep('print(("  %3d yd  %s  %s  %s"):format(',
          'print(L("  %3d yd  %s  %s  %s"):format(')
    e.rep('say("stats cleared")', 'say(L("stats cleared"))')
    e.rep('say("/goodrange (or /grange) opens the options.  /grange stats | reset | list | party")',
          'say(L("/goodrange (or /grange) opens the options.  /grange stats | reset | list | party"))')
    # /grange party 调试输出
    e.rep('say(("party & raid: %s, %d frames found"):format(db.group and "on" or "off", #groupFrames))',
          'say(L("party & raid: %s, %d frames found"):format(db.group and L("on") or L("off"), #groupFrames))')
    e.rep('(f:IsVisible() and "" or " (hidden)")', '(f:IsVisible() and "" or L(" (hidden)"))')
    e.rep('local pos = y2 == nil and "hidden" or issecret(y2) and "secret" or "given"',
          'local pos = y2 == nil and L("hidden") or issecret(y2) and L("secret") or L("given")')
    e.rep('say(("%s %s: position %s, exact %s, UnitInRange %s/%s, shows %s"):format(',
          'say(L("%s %s: position %s, exact %s, UnitInRange %s/%s, shows %s"):format(')
    e.rep('ok and (issecret(inR) and "secret" or tostring(inR)) or "-", ok and (issecret(checked) and "secret" or tostring(checked)) or "-",',
          'ok and (issecret(inR) and L("secret") or tostring(inR)) or "-", ok and (issecret(checked) and L("secret") or tostring(checked)) or "-",')
    # Profiles 提示
    e.rep('print(("|cffffd100Good Range|r: you changed the settings from %s, so they are this character\'s own now.")',
          'print(L("|cffffd100Good Range|r: you changed the settings from %s, so they are this character\'s own now.")')
    e.done()


def build_options(e):
    e.rep("local _, ns = ...\n\nlocal UI = ns.UI",
          "local _, ns = ...\nlocal L = ns.L\n\nlocal UI = ns.UI")
    # fontName：CJK 时用游戏字体名
    e.rep('''local function fontName(path)
  for _, f in ipairs(ns.Tape.FONTS) do
    if f[1] == path then return f[2] end
  end
  return "Custom"
end''',
          '''local function fontName(path)
  if ns.IsCJK then return ns.Tape.FONTS[1][2] end
  for _, f in ipairs(ns.Tape.FONTS) do
    if f[1] == path then return f[2] end
  end
  return L("Custom")
end''')
    # 分享文案改到调用时取值（zhCN.lua 最后加载）
    e.delete('local SHARE_TEXT = "Good Range shows the exact distance to your target in yards: " .. SHARE_URL\n',
             '\n-- the target\'s name when it is a friendly player, to whisper the link to')
    e.rep('if name ~= "" and open then open("/w " .. name .. " " .. SHARE_TEXT) end',
          'if name ~= "" and open then\n    open("/w " .. name .. " " .. L("Good Range shows the exact distance to your target in yards: ") .. SHARE_URL)\n  end')
    # 密语弹窗文案在 build() 里赋值（运行时 L）
    e.rep('''local function build()
  local db = ns.db
''',
          '''local function build()
  local db = ns.db
  -- 密语弹窗文案在 build() 运行时取值（zhCN.lua 最后加载）
  StaticPopupDialogs.GOODRANGE_WHISPER.text = L("Whisper the Good Range link to:")
''')
    # 底部按钮与重置弹窗
    e.rep('UI.Button(win, "Share with a friend", NB, 26)', 'UI.Button(win, L("Share with a friend"), NB, 26)')
    e.rep('text = "Reset this character\'s Good Range places, looks, colours and zones to the defaults?",',
          'text = L("Reset this character\'s Good Range places, looks, colours and zones to the defaults?"),')
    e.rep('UI.Button(win, "Reset defaults", NB, 26)', 'UI.Button(win, L("Reset defaults"), NB, 26)')
    e.rep('check(win, "Minimap button", 0, 0,', 'check(win, L("Minimap button"), 0, 0,')
    # 外观预设
    e.rep('''  local STYLES = { { "tape", "Tape" }, { "label", "Label + Number" }, { "badge", "Label" }, { "number", "Number" } }
''',
          '''  local STYLES = { { "tape", "Tape" }, { "label", "Label + Number" }, { "badge", "Label" }, { "number", "Number" } }
  for _, m in ipairs(STYLES) do m[2] = L(m[2]) end
''')
    # 外观页
    e.rep('groupTitle(look, "Look", 0, 0)', 'groupTitle(look, L("Look"), 0, 0)')
    e.rep('fl:SetText("Font")', 'fl:SetText(L("Font"))')
    e.rep('al:SetText("Number align")', 'al:SetText(L("Number align"))')
    e.rep('UI.Button(look, a[2], AW, 24)', 'UI.Button(look, L(a[2]), AW, 24)', 2)
    e.rep('''UI.Tip(aligns[1], "Number align", "Left or Right: that end of the text stays put while the "
      .. "number grows or shrinks. Center: the digits stay centred.")''',
          '''UI.Tip(aligns[1], L("Number align"), L("Left or Right: that end of the text stays put while the "
      .. "number grows or shrinks. Center: the digits stay centred."))''')
    e.rep('groupTitle(look, "Sizes", 0, ly)', 'groupTitle(look, L("Sizes"), 0, ly)')
    e.rep('{ "Label size", "badgeScale", 50, 200, 5, BADGE }, { \'Gap before "\' .. ns.UNIT .. \'"\', "ydGap", 0, 20, 1, NUMBER, true },',
          '{ "Label size", "badgeScale", 50, 200, 5, BADGE }, { L(\'Gap before "\' .. ns.UNIT .. \'"\'), "ydGap", 0, 20, 1, NUMBER, true },')
    e.rep('if z[6] == TAPE then return "Only for the Tape look. " .. (INSTEAD[d] or "") end',
          'if z[6] == TAPE then return L("Only for the Tape look. ") .. (INSTEAD[d] and L(INSTEAD[d]) or "") end')
    e.rep('if z[6] == BADGE then return "Only for the Label and Label + Number looks: the size of the label." end',
          'if z[6] == BADGE then return L("Only for the Label and Label + Number looks: the size of the label.") end')
    e.rep('if not NUMBER[d] then return "The Label look shows no number." end',
          'if not NUMBER[d] then return L("The Label look shows no number.") end')
    e.rep('return \'Turn on Show "\' .. ns.UNIT .. \'" after the number first.\'',
          'return L(\'Turn on Show "\' .. ns.UNIT .. \'" after the number first.\')')
    e.rep('local row = add(sliderRow(look, z[1], 0, ly,', 'local row = add(sliderRow(look, L(z[1]), 0, ly,')
    e.rep('check(look, \'Show "\' .. ns.UNIT .. \'" after the number\', 0, ly,',
          'check(look, L(\'Show "\' .. ns.UNIT .. \'" after the number\'), 0, ly,')
    e.rep('add(sliderRow(look, "Opacity", 0, ly, CW, "opacity",', 'add(sliderRow(look, L("Opacity"), 0, ly, CW, "opacity",')
    e.rep('sl:SetText("Layer")', 'sl:SetText(L("Layer"))')
    e.rep('UI.Tip(b, "Layer: " .. a[2], a[3])', 'UI.Tip(b, L("Layer: ") .. L(a[2]), L(a[3]))')
    # 姓名板/单位框体页
    e.rep('displayPage("plate", "Nameplate",', 'displayPage("plate", L("Nameplate"),')
    e.rep('''    "On your target's nameplate. Drag it in the game: it snaps to the nameplate's middle, and below "
      .. "the nameplate the number goes under the ruler. When the target has no nameplate, the Unit frame "
      .. "display shows instead.",
    "Show on the nameplate: the display hangs on your target's nameplate and moves with it.",''',
          '''    L("On your target's nameplate. Drag it in the game: it snaps to the nameplate's middle, and below "
      .. "the nameplate the number goes under the ruler. When the target has no nameplate, the Unit frame "
      .. "display shows instead."),
    L("Show on the nameplate: the display hangs on your target's nameplate and moves with it."),''')
    e.rep('displayPage("frame", "Unit frame",', 'displayPage("frame", L("Unit frame"),')
    e.rep('''    "Stays where you drag it in the game, for example under your target frame. Works with any unit frames.",
    "Show on screen: the display stays where you put it. Off with the nameplate display on: it still "
      .. "shows while the target has no nameplate.",''',
          '''    L("Stays where you drag it in the game, for example under your target frame. Works with any unit frames."),
    L("Show on screen: the display stays where you put it. Off with the nameplate display on: it still "
      .. "shows while the target has no nameplate."),''')
    e.rep('check(card, "Number under the ruler", 12, -10,', 'check(card, L("Number under the ruler"), 12, -10,')
    e.rep('''        "Mirrors the tape: the ruler on top with its ticks hanging down, the number under it. "
          .. "For the Tape look."))''',
          '''        L("Mirrors the tape: the ruler on top with its ticks hanging down, the number under it. "
          .. "For the Tape look.")))''')
    # 时机页
    e.rep('local page = addPage("when", "When")', 'local page = addPage("when", L("When"))')
    e.rep('local body = heading(page, "When", "Which targets get a range, and when. For both displays.")',
          'local body = heading(page, L("When"), L("Which targets get a range, and when. For both displays."))')
    e.rep('add(check(body, text, col * (COL + 18), -row * 26,', 'add(check(body, L(text), col * (COL + 18), -row * 26,')
    e.rep('add(check(body, "Hide when out of range", 0, -3 * 26 - 8,', 'add(check(body, L("Hide when out of range"), 0, -3 * 26 - 8,')
    e.rep('''    "The displays and the focus and mouseover labels hide while the unit is past your zones "
      .. "(out of range), and come back once it is in range."))''',
          '''    L("The displays and the focus and mouseover labels hide while the unit is past your zones "
      .. "(out of range), and come back once it is in range.")))''')
    e.rep('add(check(body, "Hide when in range", 0, -4 * 26 - 8,', 'add(check(body, L("Hide when in range"), 0, -4 * 26 - 8,')
    e.rep('''    "The displays and the focus and mouseover labels hide while the unit is in your zones (in "
      .. "range), and show how far it is once it is past them."))''',
          '''    L("The displays and the focus and mouseover labels hide while the unit is in your zones (in "
      .. "range), and show how far it is once it is past them.")))''')
    # 焦点与鼠标指向
    e.rep('page = addPage("extra", "Focus & mouseover")', 'page = addPage("extra", L("Focus & mouseover"))')
    e.rep('body = heading(page, "Focus & mouseover", "Small extra labels, each with its own size and place.")',
          'body = heading(page, L("Focus & mouseover"), L("Small extra labels, each with its own size and place."))')
    e.rep('add(sliderRow(more, "Scale", 0, -11, CW - 28, scaleKey, 50, 200, 5))',
          'add(sliderRow(more, L("Scale"), 0, -11, CW - 28, scaleKey, 50, 200, 5))')
    e.rep('add(sliderRow(more, "Opacity", 0, -35, CW - 28, opacityKey, 10, 100, 5, nil, nil, function(v) return math.floor(v + 0.5) .. "%" end))',
          'add(sliderRow(more, L("Opacity"), 0, -35, CW - 28, opacityKey, 10, 100, 5, nil, nil, function(v) return math.floor(v + 0.5) .. "%" end))')
    e.rep('ey = card(ey, "Show range to the focus target",', 'ey = card(ey, L("Show range to the focus target"),')
    e.rep('''      "A small label with the distance to your focus, coloured by your zones. Drag it anywhere while "
        .. "this window is open.", "focus", "focusScale", "focusOpacity")''',
          '''      L("A small label with the distance to your focus, coloured by your zones. Drag it anywhere while "
        .. "this window is open."), "focus", "focusScale", "focusOpacity")''')
    e.rep('ey = card(ey, "Show range under the cursor",', 'ey = card(ey, L("Show range under the cursor"),')
    e.rep('''    "Beside the cursor, for units in the world or on unit frames, coloured by your zones. Not for "
      .. "your target, which the display shows. Left / right and up / down move it around the "
      .. "pointer: below zero, to its left or under it.", "mouseover", "mouseoverScale", "mouseoverOpacity",
    { { "Left / right", "mouseoverX", -60, 60, 1 }, { "Up / down", "mouseoverY", -60, 60, 1 } })''',
          '''    L("Beside the cursor, for units in the world or on unit frames, coloured by your zones. Not for "
      .. "your target, which the display shows. Left / right and up / down move it around the "
      .. "pointer: below zero, to its left or under it."), "mouseover", "mouseoverScale", "mouseoverOpacity",
    { { L("Left / right"), "mouseoverX", -60, 60, 1 }, { L("Up / down"), "mouseoverY", -60, 60, 1 } })''')
    # 小队与团队页
    e.rep('page = addPage("group", "Party & raid")', 'page = addPage("group", L("Party & raid"))')
    e.rep('''body = heading(page, "Party & raid", "A small label on each party or raid member's frame: how far "
    .. "they are, in your zones' colours. For the game's party and raid frames and most unit frame "
    .. "addons. While this window is open, drag any label: they all move.")''',
          '''body = heading(page, L("Party & raid"), L("A small label on each party or raid member's frame: how far "
    .. "they are, in your zones' colours. For the game's party and raid frames and most unit frame "
    .. "addons. While this window is open, drag any label: they all move."))''')
    e.rep('UI.Tip(gsw, "Party & raid", "Show the distance on your party and raid frames.")',
          'UI.Tip(gsw, L("Party & raid"), L("Show the distance on your party and raid frames."))')
    e.rep('gl:SetText("Look")', 'gl:SetText(L("Look"))')
    e.rep('local b = UI.Button(gbox, a[2], GW, 24)', 'local b = UI.Button(gbox, L(a[2]), GW, 24)')
    e.rep('UI.Tip(glooks[1], "Number", "The distance alone, in the zone\'s colour.")',
          'UI.Tip(glooks[1], L("Number"), L("The distance alone, in the zone\'s colour."))')
    e.rep('UI.Tip(glooks[2], "Label + Number", "The distance on a small label in the zone\'s colour, as under the cursor.")',
          'UI.Tip(glooks[2], L("Label + Number"), L("The distance on a small label in the zone\'s colour, as under the cursor."))')
    e.rep('add(sliderRow(gbox, "Scale", 0, gy, CW, "groupScale", 50, 200, 5))',
          'add(sliderRow(gbox, L("Scale"), 0, gy, CW, "groupScale", 50, 200, 5))')
    e.rep('add(sliderRow(gbox, "Opacity", 0, gy, CW, "groupOpacity", 10, 100, 5, nil, nil, function(v) return math.floor(v + 0.5) .. "%" end))',
          'add(sliderRow(gbox, L("Opacity"), 0, gy, CW, "groupOpacity", 10, 100, 5, nil, nil, function(v) return math.floor(v + 0.5) .. "%" end))')
    e.rep('local gReset = UI.Button(gbox, "Reset place", 120, 24)', 'local gReset = UI.Button(gbox, L("Reset place"), 120, 24)')
    e.rep('UI.Tip(gReset, "Reset place", "Back inside the frame\'s right edge.")',
          'UI.Tip(gReset, L("Reset place"), L("Back inside the frame\'s right edge."))')
    e.rep('gnote:SetText(inGroup and "" or "Not in a group: the labels show on your party frames once you join one.")',
          'gnote:SetText(inGroup and "" or L("Not in a group: the labels show on your party frames once you join one."))')
    # 分享页
    e.rep('body = heading(page, "Share with a friend", "Copy the link or whisper it.")',
          'body = heading(page, L("Share with a friend"), L("Copy the link or whisper it."))')
    e.rep('local copy = UI.Button(body, "Copy", BW2, 26)', 'local copy = UI.Button(body, L("Copy"), BW2, 26)')
    e.rep('.. "+C copies the link")', '.. L("+C copies the link"))')
    e.rep('local whisper = UI.Button(body, "Whisper", BW2, 26)', 'local whisper = UI.Button(body, L("Whisper"), BW2, 26)')
    # 分区页
    e.rep('page = addPage("zones", "Zones")', 'page = addPage("zones", L("Zones"))')
    e.rep('body = heading(page, "Zones", "For both displays.")', 'body = heading(page, L("Zones"), L("For both displays."))')
    e.rep('local auto = add(check(body, "Auto", 0, 0,', 'local auto = add(check(body, L("Auto"), 0, 0,')
    e.rep('''    "On: the zones come from your class, spec, spells and talents, and change with them. Off: "
      .. "your own zones, starting from what Auto gives now. The colours are yours either way, "
      .. "the same for every character."))''',
          '''    L("On: the zones come from your class, spec, spells and talents, and change with them. Off: "
      .. "your own zones, starting from what Auto gives now. The colours are yours either way, "
      .. "the same for every character.")))''')
    e.rep('''  note:SetText("Enemy and Friendly: your zones on enemies and on friendly players you can heal or "
    .. "buff. Drag a marker on the bar to move where the zone of its colour begins.")''',
          '''  note:SetText(L("Enemy and Friendly: your zones on enemies and on friendly players you can heal or "
    .. "buff. Drag a marker on the bar to move where the zone of its colour begins."))''')
    e.rep('local b = UI.Button(body, s[2], 90, 24)', 'local b = UI.Button(body, L(s[2]), 90, 24)')
    e.rep('UI.Tip(zbar, "Zones")', 'UI.Tip(zbar, L("Zones"))')
    e.rep('''    GameTooltip:AddLine(db.zones.auto and "What Auto gives now. Turn Auto off to set your own."
      or "Drag a marker to move where the zone of its colour begins.", nil, nil, nil, true)''',
          '''    GameTooltip:AddLine(db.zones.auto and L("What Auto gives now. Turn Auto off to set your own.")
      or L("Drag a marker to move where the zone of its colour begins."), nil, nil, nil, true)''')
    e.rep('groupTitle(body, "Colours", 0, zy)', 'groupTitle(body, L("Colours"), 0, zy)')
    e.rep('''  local NAMES = { primary = "Your range", secondary = "Other range", dead = "Dead zone", far = "Out of range" }
''',
          '''  local NAMES = { primary = "Your range", secondary = "Other range", dead = "Dead zone", far = "Out of range" }
  for k in pairs(NAMES) do NAMES[k] = L(NAMES[k]) end
''')
    e.rep('UI.Tip(sw, "Click to pick the colour", kind == "far" and "Also friendly players you can\'t heal or buff." or nil)',
          'UI.Tip(sw, L("Click to pick the colour"), kind == "far" and L("Also friendly players you can\'t heal or buff.") or nil)')
    e.rep('row.show = check(body, "Show", 0, 0,', 'row.show = check(body, L("Show"), 0, 0,')
    e.rep('''        "Off: the zone keeps its place and its label, drawn grey like out of range.", 11)''',
          '''        L("Off: the zone keeps its place and its label, drawn grey like out of range."), 11)''')
    e.rep('local text, here = ("%d+ %s"):format(', 'local text, here = L("%d+ %s"):format(')
    e.rep('text, here = to > from and ("%d-%d %s"):format(from, to, ns.UNIT) or "none", true',
          'text, here = to > from and L("%d-%d %s"):format(from, to, ns.UNIT) or L("none"), true')
    # 配置文件页
    e.rep('page = addPage("profiles", "Profiles")', 'page = addPage("profiles", L("Profiles"))')
    e.rep('''body = heading(page, "Profiles", "Each character has its own settings. Pick another character to "
    .. "use theirs here, as they have them. Change anything and they become this character's own.")''',
          '''body = heading(page, L("Profiles"), L("Each character has its own settings. Pick another character to "
    .. "use theirs here, as they have them. Change anything and they become this character's own."))''')
    e.rep('r.text:SetText(r.key == me and r.key .. " (this character)" or r.key)',
          'r.text:SetText(r.key == me and r.key .. L(" (this character)") or r.key)')
    e.rep('''    status:SetText(using == me and "This character uses its own settings."
      or "This character uses " .. using .. "'s settings. Change anything to make them its own.")''',
          '''    status:SetText(using == me and L("This character uses its own settings.")
      or L("This character uses %s's settings. Change anything to make them its own."):format(using))''')
    # 设置面板入口
    e.rep('note:SetText("A small window you can move, so the display stays in view while you tune it.")',
          'note:SetText(L("A small window you can move, so the display stays in view while you tune it."))')
    e.rep('open:SetText("Open settings window")', 'open:SetText(L("Open settings window"))')
    e.done()


def build_style(e):
    e.rep('''local FONT = { [false] = MEDIA .. "Inter-Regular.ttf", [true] = MEDIA .. "Inter-SemiBold.ttf" }
local fonts = {}''',
          '''local FONT = { [false] = MEDIA .. "Inter-Regular.ttf", [true] = MEDIA .. "Inter-SemiBold.ttf" }
-- CJK clients: the shipped Inter has no Chinese glyphs, so zhCN.lua sets ns.IsCJK and we swap
-- in the game's own font (resolved lazily: Style.lua loads before zhCN.lua).
local cjkFont
local fonts = {}''')
    e.rep('''    local o = CreateFont("GoodRangeUIFont" .. key)
    -- a new font file needs a full client restart; until then the game's font
    if o:SetFont(FONT[bold], size, "") == false then o:CopyFontObject(GameFontHighlightSmall) end''',
          '''    local o = CreateFont("GoodRangeUIFont" .. key)
    local path = FONT[bold]
    if ns.IsCJK then
      if not cjkFont then cjkFont = GameFontNormal and GameFontNormal:GetFont() or path end
      path = cjkFont
    end
    -- a new font file needs a full client restart; until then the game's font
    if o:SetFont(path, size, "") == false then o:CopyFontObject(GameFontHighlightSmall) end''')
    e.done()


def build_tape(e):
    e.rep("local _, ns = ...\n\nlocal Tape = {}", "local _, ns = ...\nlocal L = ns.L\n\nlocal Tape = {}")
    e.rep('''local function setFont(fs, font, size, flags)
  if not fs:SetFont(font, size, flags) then fs:SetFont(FALLBACK_FONT, size, flags) end
end''',
          '''-- CJK clients: the shipped fonts (Changa, Inter) have no Chinese glyphs, so zhCN.lua sets
-- ns.IsCJK and we swap in the game's own font (always present, always in the client language).
local gameFont
local function setFont(fs, font, size, flags)
  if ns.IsCJK then
    if not gameFont then gameFont = GameFontNormal and GameFontNormal:GetFont() or FALLBACK_FONT end
    font = gameFont
  end
  if not fs:SetFont(font, size, flags) then fs:SetFont(FALLBACK_FONT, size, flags) end
end''')
    e.rep('self.badgeText:SetText(text)', 'self.badgeText:SetText(L(text))')
    e.rep('''    and "Drag the number or the badge. Closing Good Range settings locks them."
    or "Drag to move. Closing Good Range settings locks it.")''',
          '''    and L("Drag the number or the badge. Closing Good Range settings locks them.")
    or L("Drag to move. Closing Good Range settings locks it."))''')
    e.rep('self.number:SetText(self.showBadge and "" or "no data")',
          'self.number:SetText(self.showBadge and "" or L("no data"))')
    e.rep('self.badgeText:SetText("NO DATA")', 'self.badgeText:SetText(L("NO DATA"))')
    e.rep('self.badgeText:SetText(badge)', 'self.badgeText:SetText(L(badge))')
    e.rep('self.hint:SetText("Focus")', 'self.hint:SetText(L("Focus"))')
    e.done()


def build_minimap(e):
    e.rep('tip:AddLine("Click: settings \\194\\183 Drag: move", 0.6, 0.6, 0.6)',
          'tip:AddLine(ns.L("Click: settings \\194\\183 Drag: move"), 0.6, 0.6, 0.6)')
    e.done()


def build_goodversion(e):
    e.rep('say(("%s %s is out (seen with %s). Update it in the CurseForge app or on Wago."):format(TITLE, v, who))',
          'say(((ns.L or function(s) return s end)("%s %s is out (seen with %s). Update it in the CurseForge app or on Wago.")):format(TITLE, v, who))')
    e.done()


def build_toc(e):
    e.rep("libs\\LibDBIcon-1.0\\LibDBIcon-1.0.lua\n\nCompat.lua",
          "libs\\LibDBIcon-1.0\\LibDBIcon-1.0.lua\n\nLocales.lua\nCompat.lua")
    if MODE == "build":
        assert not e.text.endswith("zhCN.lua\n"), "TOC 已含 zhCN.lua（上游快照？）"
        e.text = e.text.rstrip("\n") + "\nzhCN.lua\n"
    else:
        assert e.text.endswith("\nzhCN.lua\n"), "成果 TOC 末尾缺 zhCN.lua 行"
        e.text = e.text[:-len("\nzhCN.lua\n")] + "\n"
    e.n += 1
    e.done()


def write_locale_files():
    io.open(os.path.join(OUT, "Locales.lua"), "w", encoding="utf-8", newline="\n").write(
        """-- Localization plumbing for Good Range.
-- ns.L(key) looks the key up in the merged locale table; missing keys fall back to the key
-- itself (the English source text). Locale files call ns.MergeLocale(table) to add their
-- translations; zhCN.lua is loaded last (see GoodRange.toc).
local _, ns = ...

local strings = {}

function ns.MergeLocale(t)
\tfor k, v in pairs(t) do strings[k] = v end
end

function ns.L(key)
\treturn strings[key] or key
end
""")
    zh = (
        "-- GoodRange v0.13.0 · zhCN 本地化（基准 enUS v0.13.0）\n"
        "-- 由主档 GoodRange_zhCN.lua 生成；本文件最后加载，见 GoodRange.toc。\n"
        "local _, ns = ...\n\n"
        "if GetLocale() ~= \"zhCN\" then return end\n\n"
        "-- CJK sentinel: the fonts we ship (Changa, Inter) and every built-in font on the list are\n"
        "-- Latin-only, so Style.lua (UI.Font) and Tape.lua (setFont) swap in the game's own font.\n"
        "ns.IsCJK = true\n"
        "ns.Tape.FONTS = { { GameFontNormal:GetFont(), \"游戏默认\" } }\n\n"
        + master_body() + "\n\nns.MergeLocale(zhCN)\n"
    )
    io.open(os.path.join(OUT, "zhCN.lua"), "w", encoding="utf-8", newline="\n").write(zh)
    print("  Locales.lua / zhCN.lua 已生成")


def main():
    src, dest = (OUT, UP) if MODE == "unbuild" else (UP, OUT)
    assert os.path.isdir(src), src
    if os.path.isdir(dest):
        shutil.rmtree(dest)
    os.makedirs(dest)
    for f in COPY_FILES:
        p = os.path.join(src, f)
        if os.path.exists(p):
            shutil.copy2(p, os.path.join(dest, f))
    for d in COPY_DIRS:
        shutil.copytree(os.path.join(src, d), os.path.join(dest, d))
    print("复制未改造文件：%s -> %s" % (src, dest))

    builders = {"GoodRange.lua": build_goodrange, "Options.lua": build_options,
                "Style.lua": build_style, "Tape.lua": build_tape,
                "Minimap.lua": build_minimap, "GoodVersion.lua": build_goodversion,
                "GoodRange.toc": build_toc}
    for name in PATCHED:
        builders[name](Editor(name, read(os.path.join(src, name))))

    if MODE == "build":
        write_locale_files()
        # 语法自检（.toc 不是 Lua）
        for name in [n for n in PATCHED if n.endswith(".lua")] + ["Locales.lua", "zhCN.lua"]:
            ast.parse(read(os.path.join(dest, name)))
        print("全部 Lua 语法 OK；成果目录：", OUT)
    else:
        print("纯净上游快照已保存：", UP)


if __name__ == "__main__":
    main()
