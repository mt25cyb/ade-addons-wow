#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""从混合源码基线生成带 zhCN/zhTW 的 Kemayo HandyNotes 成果目录。

2026-12-04 上游更新后，9 个插件的 handler 已原生支持翻译（NATIVE），
只需注入语言文件与加载行；WarWithin / WotLK 仍是旧扁平 handler（LEGACY），
保留翻译机制注入。--sync 把本地化改动同步回游戏镜像。
"""
import argparse
import json
import re
import shutil
from pathlib import Path

import _kemayo_extract as kx

ROOT = Path(__file__).resolve().parents[3]
SUB = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes"
MASTER = SUB / "master"
PLUGINS = SUB / "plugins"
MIRROR = kx.MIRROR

FAMILIES = kx.FAMILIES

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
    if "locale\\frFR.lua" in text:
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
            masks = []

            def mask(m):
                masks.append(m.group(0))
                return f"__KEMAYO_MASK_{len(masks) - 1}__"

            masked = re.sub(r'L\["(?:[^"\\]|\\.)*"\]', mask, line)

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
            replaced = QUOTED.sub(repl, masked)
            for n, original in enumerate(masks):
                replaced = replaced.replace(f"__KEMAYO_MASK_{n}__", original)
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


def patch_native(handler):
    """原生 handler 已自带 locale.lua / localedump / 接口包裹，仅登记语言文件并补原文直查。"""
    locale_dir = handler / "locale"
    locale_dir.mkdir(parents=True, exist_ok=True)
    for locale in ("zhCN", "zhTW"):
        shutil.copy2(MASTER / "interface" / (locale + ".lua"), locale_dir / (locale + ".lua"))
    xml = read(handler / "handler.xml")
    xml = insert_after(xml, '<Script file="locale\\frFR.lua"/>',
                       '<Script file="locale\\zhCN.lua"/>\n<Script file="locale\\zhTW.lua"/>')
    write(handler / "handler.xml", xml)
    patch_raw_lookup(handler / "systems/formatting.lua")


def changed_files(src, dest):
    """返回成果目录相对源码新增或内容不同的文件（相对路径）。"""
    out = []
    for f in sorted(dest.rglob("*")):
        if not f.is_file():
            continue
        rel = f.relative_to(dest).as_posix()
        other = src / rel
        if not other.exists() or other.read_bytes() != f.read_bytes():
            out.append(rel)
    return out


def sync_mirror(addon, changed):
    target = MIRROR / addon
    if not target.is_dir():
        print(f"镜像同步 {addon}: 目录不存在，跳过")
        return
    for rel in changed:
        dst = target / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(PLUGINS / addon / rel, dst)
    print(f"镜像同步 {addon}: {len(changed)} 个文件")


def build(addon, do_sync=False):
    family = FAMILIES[addon]
    src = kx.source_dir(addon) / addon
    dest = PLUGINS / addon
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(src, dest)
    for f in dest.rglob("*.lua"):
        raw = f.read_bytes()
        if raw.startswith(b"\xef\xbb\xbf"):
            f.write_bytes(raw[3:])
    copy_masters(addon, dest)
    add_plugin_toc_lines(dest / (addon + ".toc"), family)
    if family == "NATIVE":
        patch_native(dest / "handler")
        replace_group_global(dest / "handler")
    else:
        patch_handler_translation(dest / "handler", False)
        interface = set(json.loads(read(MASTER / "keys/interface.enUS.json")))
        wrap_interface(dest / "handler", interface)
    replace_glyphs_global(dest)
    replace_bag_filter_junk(dest)
    patch_dynamic_literals(dest, addon)
    if do_sync:
        sync_mirror(addon, changed_files(src, dest))
    print(f"生成 {addon} ({family})")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sync", action="store_true", help="把本地化改动同步回游戏镜像")
    args = ap.parse_args()
    PLUGINS.mkdir(parents=True, exist_ok=True)
    for addon in FAMILIES:
        build(addon, args.sync)
    print("全部成果目录已生成")


if __name__ == "__main__":
    main()
