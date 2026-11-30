#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""从 _temp 源快照生成带 zhCN/zhTW 的 Kemayo HandyNotes 成果目录。"""
import json
import re
import shutil
from pathlib import Path

import _kemayo_extract as kx

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "_temp/_Map_Addons_Kemayo"
SUB = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes"
MASTER = SUB / "master"
PLUGINS = SUB / "plugins"

FAMILIES = {
    "HandyNotes_BattleForAzerothTreasures": "F1",
    "HandyNotes_MidnightTreasures": "F1",
    "HandyNotes_ClassicCataclysm": "F2",
    "HandyNotes_MistsOfPandariaTreasures": "F2",
    "HandyNotes_TreasureHunter": "F2",
    "HandyNotes_BurningCrusade": "F3",
    "HandyNotes_DragonflightTreasures": "F3",
    "HandyNotes_LegionTreasures": "F3",
    "HandyNotes_ShadowlandsTreasures": "F3",
    "HandyNotes_WarWithin": "F3",
    "HandyNotes_WrathOfTheLichKing": "F3",
    "HandyNotes_Directions": "F4",
}

OLD_RENDER = re.compile(r"local function render_string\(s, context\)\n.*?\nend\n", re.S)
QUOTED = re.compile(r'"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\'')

NEW_RENDER = '''local TOKEN = "{([%l.]+):([^:}]+):?([^}]*)}"
local text_variants = {gc = true}
local parsed = {}
local function parse_string(s)
    local fallbacks = {}
    local key = s:gsub(TOKEN, function(variant, id, fallback)
        if fallback == "" or text_variants[variant] then return end
        fallbacks[variant .. ":" .. id] = fallback
        return "{" .. variant .. ":" .. id .. "}"
    end)
    local translatable = key:gsub("{[%l.]+:[^:}]+}", ""):find("%S") ~= nil
    return {key = key, fallbacks = fallbacks, translatable = translatable}
end
local function render_translated(template, fallbacks)
    return (template:gsub(TOKEN, function(variant, id, fallback)
        if fallback == "" then fallback = fallbacks[variant .. ":" .. id] or "" end
        return safe_render_replacer(variant, id, fallback)
    end))
end
local function render_tokens(s)
    return (s:gsub(TOKEN, safe_render_replacer))
end
local function render_string(s, context)
    local cacheable = type(s) == "string"
    if type(s) == "function" then s = s(context) end
    if not s then return nil end
    if ns.translate then
        local raw = ns.translate(s)
        if raw then return render_tokens(raw) end
        local info = parsed[s]
        if not info then
            info = parse_string(s)
            if cacheable then parsed[s] = info end
        end
        local translation = info.translatable and ns.translate(info.key)
        if translation then return render_translated(translation, info.fallbacks) end
    end
    return render_tokens(s)
end
local function translation_key(s)
    local info = parsed[s] or parse_string(s)
    return info.translatable and info.key or nil
end
ns.translation_key = translation_key
'''


def read(path):
    return path.read_text(encoding="utf-8", errors="replace")


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def insert_after(text, anchor, addition):
    if addition.strip() in text:
        return text
    if anchor not in text:
        raise SystemExit(f"锚点不存在: {anchor!r}")
    return text.replace(anchor, anchor + "\n" + addition, 1)


def copy_masters(addon, dest):
    locale_dir = dest / "locale"
    locale_dir.mkdir(parents=True, exist_ok=True)
    for locale in ("zhCN", "zhTW"):
        src = MASTER / addon / (locale + ".lua")
        if src.exists():
            shutil.copy2(src, locale_dir / (locale + ".lua"))


def add_plugin_toc_lines(toc_path, family):
    text = read(toc_path)
    if "locale\\zhCN.lua" in text:
        return
    addition = "locale\\zhCN.lua\nlocale\\zhTW.lua"
    if family == "F1" and "locale\\frFR.lua" in text:
        anchor = "locale\\frFR.lua"
    else:
        anchor = "handler\\handler.xml"
    text = insert_after(text, anchor, addition)
    write(toc_path, text)


def patch_raw_lookup(fmt):
    text = read(fmt)
    if "local raw = ns.translate(s)" in text:
        return
    anchor = "    if ns.translate then\n        local info = parsed[s]\n"
    if anchor not in text:
        raise SystemExit(f"找不到 raw 查询锚点: {fmt}")
    text = text.replace(anchor,
                        "    if ns.translate then\n"
                        "        local raw = ns.translate(s)\n"
                        "        if raw then return render_tokens(raw) end\n"
                        "        local info = parsed[s]\n", 1)
    write(fmt, text)


def patch_f1(handler, dest):
    locale_dir = handler / "locale"
    locale_dir.mkdir(parents=True, exist_ok=True)
    for locale in ("zhCN", "zhTW"):
        shutil.copy2(MASTER / "interface" / (locale + ".lua"), locale_dir / (locale + ".lua"))
    xml = read(handler / "handler.xml")
    xml = insert_after(xml, '<Script file="locale\\frFR.lua"/>',
                       '<Script file="locale\\zhCN.lua"/>\n<Script file="locale\\zhTW.lua"/>')
    write(handler / "handler.xml", xml)
    patch_raw_lookup(handler / "systems/formatting.lua")


def patch_handler_translation(handler, systems):
    base = handler / "systems" if systems else handler
    shutil.copy2(ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_locale_template.lua",
                 base / "locale.lua")
    shutil.copy2(ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_localedump_template.lua",
                 handler / "localedump.lua")
    locale_dir = handler / "locale"
    locale_dir.mkdir(parents=True, exist_ok=True)
    for locale in ("zhCN", "zhTW"):
        shutil.copy2(MASTER / "interface" / (locale + ".lua"), locale_dir / (locale + ".lua"))

    fmt = base / "formatting.lua"
    text = read(fmt)
    if "ns.translation_key" not in text:
        if not OLD_RENDER.search(text):
            raise SystemExit(f"找不到 render_string: {fmt}")
        text = OLD_RENDER.sub(NEW_RENDER, text, count=1)
    write(fmt, text)

    systems_xml = handler / "systems/systems.xml"
    if systems_xml.exists():
        sx = read(systems_xml)
        sx = insert_after(sx, '<Script file="class.lua"/>', '<Script file="locale.lua"/>')
        write(systems_xml, sx)

    xml = read(handler / "handler.xml")
    if systems:
        anchor = '<Include file="systems\\systems.xml"/>'
        addition = '<Script file="locale\\zhCN.lua"/>\n<Script file="locale\\zhTW.lua"/>'
    else:
        anchor = '<Script file="lib\\Krowi_WorldMapButtons-1.4.lua"/>'
        addition = ('<Script file="locale.lua"/>\n'
                    '<Script file="locale\\zhCN.lua"/>\n'
                    '<Script file="locale\\zhTW.lua"/>')
    xml = insert_after(xml, anchor, addition)
    if "localedump.lua" not in xml:
        xml = xml.replace("</Ui>", '<Script file="localedump.lua"/>\n</Ui>', 1)
    write(handler / "handler.xml", xml)


DIRECTIONS_OPTION_KEYS = [
    "Directions",
    "These settings control the look and feel of the icon. Note that HandyNotes_Directions does not come with any precompiled data, when you ask a guard for directions, it will automatically add the data into your database.",
    "Icon Scale",
    "The scale of the icons",
    "Icon Alpha",
    "The alpha transparency of the icons",
    "Minimap",
    "Show on the minimap",
]


def patch_dynamic_literals(dest, addon):
    keys_path = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes/master/keys" / (addon + ".enUS.json")
    data = json.loads(read(keys_path))
    dynamic = set(data.get("dynamic", []))
    if not dynamic:
        return
    for f in sorted(dest.rglob("*.lua")):
        rel = f.relative_to(dest).as_posix()
        if rel.startswith("handler/") or rel.startswith("locale/") or "locale" in f.name.lower():
            continue
        lines = read(f).splitlines()
        out = list(lines)
        probe = kx.strip_comments("\n".join(lines)).splitlines()
        changed = 0
        i = 0
        while i < len(probe):
            if not kx.ASSIGN.search(probe[i]):
                i += 1
                continue
            span = kx.note_block(probe, i).count("\n") + 1
            for j in range(i, min(i + span, len(out))):
                masks = []

                def mask(m):
                    masks.append(m.group(0))
                    return f"__KEMAYO_MASK_{len(masks) - 1}__"

                masked = re.sub(r'L\["(?:[^"\\]|\\.)*"\]', mask, out[j])

                def repl(m):
                    nonlocal changed
                    raw = m.group(1) if m.group(1) is not None else m.group(2)
                    value = kx.unescape(raw)
                    key = kx.translation_key(value)
                    if key not in dynamic:
                        return m.group(0)
                    changed += 1
                    return "L[" + kx.lua_quote(key) + "]"

                new = QUOTED.sub(repl, masked)
                for n, original in enumerate(masks):
                    new = new.replace(f"__KEMAYO_MASK_{n}__", original)
                out[j] = new
            i += max(span, 1)
        if changed and not any(line.strip().startswith("local L = ns.L") for line in out[:8]):
            out.insert(1, "local L = ns.L")
        if changed:
            write(f, "\n".join(out) + "\n")


def replace_bag_filter_junk(dest):
    for f in sorted(dest.rglob("*.lua")):
        rel = f.relative_to(dest).as_posix()
        if "locale" in rel.lower():
            continue
        text = read(f)
        if not re.search(r"(?<![\w.])BAG_FILTER_JUNK(?![\w])", text):
            continue
        lines = text.splitlines()
        has_l = any(line.strip().startswith("local L = ns.L") for line in lines[:8])
        if not has_l:
            lines.insert(1, "local L = ns.L")
        out = [re.sub(r"(?<![\w.])BAG_FILTER_JUNK(?![\w])", 'L["Junk"]', line) for line in lines]
        write(f, "\n".join(out) + "\n")


def replace_glyphs_global(dest):
    for f in sorted(dest.rglob("*.lua")):
        rel = f.relative_to(dest).as_posix()
        if rel.startswith("handler/") or rel.startswith("locale/") or "locale" in f.name.lower():
            continue
        text = read(f)
        if not re.search(r"(?<![\w.])GLYPHS(?![\w])", text):
            continue
        lines = text.splitlines()
        has_l = any(line.strip().startswith("local L = ns.L") for line in lines[:5])
        if not has_l:
            lines.insert(1, "local L = ns.L")
        out = [re.sub(r"(?<![\w.])GLYPHS(?![\w])", 'L["Skyriding Glyphs"]', line) for line in lines]
        write(f, "\n".join(out) + "\n")


def patch_directions(dest):
    lua = dest / "Directions.lua"
    lines = read(lua).splitlines()
    in_options = False
    out = []
    for line in lines:
        if line.strip() == "local options = {":
            in_options = True
        elif in_options and line.strip() == "}":
            in_options = False
        if in_options:
            m = re.match(r"^(\s*(?:name|desc)\s*=\s*)\"((?:[^\"\\]|\\.)*)\"(\s*,?)$", line)
            if m and kx.unescape(m.group(2)) in DIRECTIONS_OPTION_KEYS:
                line = m.group(1) + 'L["' + m.group(2) + '"]' + m.group(3)
        out.append(line)
    write(lua, "\n".join(out) + "\n")

    enus = dest / "enUS.lua"
    text = read(enus)
    additions = []
    for key in DIRECTIONS_OPTION_KEYS:
        if f'L["{key}"]' not in text:
            additions.append("L[" + kx.lua_quote(key) + "] = true")
    if additions:
        write(enus, text.rstrip("\n") + "\n" + "\n".join(additions) + "\n")


def replace_group_global(handler):
    for f in sorted(handler.rglob("*.lua")):
        rel = f.relative_to(handler).as_posix()
        if rel.startswith("locale/") or f.name in {"locale.lua", "localedump.lua"}:
            continue
        lines = read(f).splitlines()
        out = []
        hit = 0
        has_l = False
        for line in lines:
            if line.strip().startswith("local L = ns.L"):
                has_l = True
            if line.strip().startswith("--"):
                out.append(line)
                continue
            if re.search(r"(?<![\w.])GROUP(?![\w])", line):
                hit += 1
                line = re.sub(r"(?<![\w.])GROUP(?![\w])", 'L["Group"]', line)
            out.append(line)
        if hit and not has_l:
            out.insert(1, "local L = ns.L")
        if hit:
            write(f, "\n".join(out) + "\n")


def wrap_interface(handler, interface):
    changed = []
    for f in sorted(handler.rglob("*.lua")):
        rel = f.relative_to(handler).as_posix()
        if rel.startswith("locale/") or f.name in {"locale.lua", "localedump.lua"}:
            continue
        lines = read(f).splitlines()
        out = []
        hit = 0
        has_l = False
        for line in lines:
            if line.strip().startswith("local L = ns.L"):
                has_l = True
            if line.strip().startswith("--"):
                out.append(line)
                continue
            def repl(m):
                nonlocal hit
                raw = m.group(1) if m.group(1) is not None else m.group(2)
                value = kx.unescape(raw)
                key = value.strip()
                if key not in interface:
                    return m.group(0)
                hit += 1
                lead = value[:len(value) - len(value.lstrip())]
                trail = value[len(value.rstrip()):]
                parts = []
                if lead:
                    parts.append(kx.lua_quote(lead) + " .. ")
                parts.append("L[" + kx.lua_quote(key) + "]")
                if trail:
                    parts.append(" .. " + kx.lua_quote(trail))
                return "".join(parts)
            replaced = QUOTED.sub(repl, line)
            group_hit = re.search(r"(?<![\w.])GROUP(?![\w])", replaced)
            if group_hit:
                hit += 1
                replaced = re.sub(r"(?<![\w.])GROUP(?![\w])", 'L["Group"]', replaced)
            out.append(replaced)
        if hit and not has_l:
            out.insert(1, "local L = ns.L")
        if hit:
            write(f, "\n".join(out) + "\n")
            changed.append((rel, hit))
    return changed


def build(addon):
    family = FAMILIES[addon]
    src = SRC / addon
    dest = PLUGINS / addon
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(src, dest)
    for f in dest.rglob("*.lua"):
        raw = f.read_bytes()
        if raw.startswith(b"\xef\xbb\xbf"):
            f.write_bytes(raw[3:])
    if family != "F4":
        copy_masters(addon, dest)
        add_plugin_toc_lines(dest / (addon + ".toc"), family)
    if family == "F1":
        patch_f1(dest / "handler", dest)
        replace_group_global(dest / "handler")
    elif family in ("F2", "F3"):
        patch_handler_translation(dest / "handler", family == "F2")
        interface = set(json.loads(read(MASTER / "keys/interface.enUS.json")))
        wrap_interface(dest / "handler", interface)
    elif family == "F4":
        patch_directions(dest)
        for locale in ("zhCN", "zhTW"):
            src_lua = MASTER / addon / (locale + ".lua")
            if src_lua.exists():
                shutil.copy2(src_lua, dest / (locale + ".lua"))
        toc = dest / (addon + ".toc")
        text = read(toc)
        if "zhTW.lua" not in text:
            text = text.replace("zhCN.lua", "zhCN.lua\nzhTW.lua", 1)
        write(toc, text)
    replace_glyphs_global(dest)
    replace_bag_filter_junk(dest)
    patch_dynamic_literals(dest, addon)
    print(f"生成 {addon} ({family})")


def main():
    PLUGINS.mkdir(parents=True, exist_ok=True)
    for addon in FAMILIES:
        build(addon)
    print("全部成果目录已生成")


if __name__ == "__main__":
    main()
