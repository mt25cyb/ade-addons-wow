#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Kemayo HandyNotes 子项目 P0 提取器。

从 _temp/_Map_Addons_Kemayo 抽取 note/label 与 handler 界面文本键，
从 _temp/_Map_Addons_Zarillion 抽取 enUS↔zhCN/zhTW 参考译文，输出可复核的 JSON。
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "_temp/_Map_Addons_Kemayo"
MIRROR = ROOT / "z-ref_retail_Interface_AddOns"
REF = ROOT / "_temp/_Map_Addons_Zarillion"
OUT = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes/master/keys"
HASH_OUT = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes/master/source-hashes.txt"

# 2026-12-04 上游更新：8 个插件的 handler 已原生支持翻译；WotLK 镜像沿用此前注入版本。
MIRROR_SOURCES = {
    "HandyNotes_BattleForAzerothTreasures",
    "HandyNotes_BurningCrusade",
    "HandyNotes_ClassicCataclysm",
    "HandyNotes_DragonflightTreasures",
    "HandyNotes_LegionTreasures",
    "HandyNotes_MistsOfPandariaTreasures",
    "HandyNotes_ShadowlandsTreasures",
    "HandyNotes_TreasureHunter",
    "HandyNotes_WrathOfTheLichKing",
}

# NATIVE = 官方 handler 已自带 ns.AddTranslations / ns.translate / localedump
# LEGACY = 旧扁平 handler，仍需注入翻译机制（WarWithin、WotLK）
FAMILIES = {
    "HandyNotes_BattleForAzerothTreasures": "NATIVE",
    "HandyNotes_MidnightTreasures": "NATIVE",
    "HandyNotes_BurningCrusade": "NATIVE",
    "HandyNotes_ClassicCataclysm": "NATIVE",
    "HandyNotes_DragonflightTreasures": "NATIVE",
    "HandyNotes_LegionTreasures": "NATIVE",
    "HandyNotes_MistsOfPandariaTreasures": "NATIVE",
    "HandyNotes_ShadowlandsTreasures": "NATIVE",
    "HandyNotes_TreasureHunter": "NATIVE",
    "HandyNotes_WarWithin": "LEGACY",
    "HandyNotes_WrathOfTheLichKing": "LEGACY",
}

# 纯标记条目的 fallback 名称本由客户端替换，不进键表；个别 NPC 在中文客户端
# 未正确本地化时，按用户确认保留原文键并只译 fallback 文本（标记结构不变）。
EXTRA_KEYS = {
    "HandyNotes_BurningCrusade": ["{npc:6491:Spirit Healer}"],
    "HandyNotes_WrathOfTheLichKing": ["{npc:6491:Spirit Healer}"],
}


def source_dir(addon: str) -> Path:
    """按插件返回权威源码根：升级版取镜像，其余取 _temp 快照。"""
    return MIRROR if addon in MIRROR_SOURCES else SRC


def source_tag(addon: str) -> str:
    return "mirror" if addon in MIRROR_SOURCES else "snapshot"


TOKEN = re.compile(r"\{([a-z.]+):([^:}]+):?([^}]*)\}")
ASSIGN = re.compile(r"\b(note|label)\s*=\s*")
GROUP_ASSIGN = re.compile(r"ns\.groups\[[^\]]+\]\s*=\s*|(?<![\w.])group\s*=\s*")
LKEY = re.compile(r'L\["((?:[^"\\]|\\.)*)"\]|L\[\'((?:[^\'\\]|\\.)*)\'\]')
DYN_STRING = re.compile(r'"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\'')
DYN_WHITELIST = {"Alliance", "Horde", "Neutral", "Honored", "Revered", "Exalted", "Friendly", "Unfriendly", "Hostile"}


def keep_dynamic(key: str) -> bool:
    s = key.strip()
    if len(s) < 3:
        return False
    if s in DYN_WHITELIST:
        return True
    if s.isupper() and s.isalpha():
        return False
    if "{" not in key and re.fullmatch(r"[a-z0-9_.:-]+", s):
        return False
    return "{" in key or " " in key or "\n" in key or "%" in key


def note_block(lines, start: int) -> str:
    indent = len(lines[start]) - len(lines[start].lstrip())
    if "function" not in lines[start]:
        buf = [lines[start]]
        while buf[-1].rstrip().endswith("..") and len(buf) < 12:
            nxt = start + len(buf)
            if nxt >= len(lines):
                break
            buf.append(lines[nxt])
        return "\n".join(buf)
    buf = [lines[start]]
    for i in range(start + 1, len(lines)):
        buf.append(lines[i])
        cur = len(lines[i]) - len(lines[i].lstrip())
        if lines[i].strip().startswith("end") and cur <= indent:
            break
    return "\n".join(buf)


def extract_dynamic(addon: Path):
    found = set()
    for f in sorted(addon.rglob("*.lua")):
        rel = f.relative_to(addon).as_posix().lower()
        if rel.startswith("handler/") or rel.startswith("locale/") or "locale" in f.name.lower():
            continue
        lines = strip_comments(f.read_text(encoding="utf-8", errors="replace")).splitlines()
        for i, line in enumerate(lines):
            if not ASSIGN.search(line):
                continue
            clean = re.sub(r'L\["(?:[^"\\]|\\.)*"\]', "", note_block(lines, i))
            for m in DYN_STRING.finditer(clean):
                raw = m.group(1) if m.group(1) is not None else m.group(2)
                key = translation_key(unescape(raw))
                if key and keep_dynamic(key):
                    found.add(key)
    return found


def unescape(s: str) -> str:
    out = []
    i = 0
    simple = {"n": "\n", "t": "\t", "r": "\r", "\\": "\\", '"': '"', "'": "'", "z": ""}
    while i < len(s):
        c = s[i]
        if c != "\\" or i + 1 >= len(s):
            out.append(c)
            i += 1
            continue
        nxt = s[i + 1]
        if nxt in simple:
            out.append(simple[nxt])
            i += 2
        elif nxt.isdigit():
            j = i + 1
            while j < len(s) and j < i + 4 and s[j].isdigit():
                j += 1
            out.append(chr(int(s[i + 1:j])))
            i = j
        else:
            out.append(nxt)
            i += 2
    return "".join(out)


def read_lua_string(text: str, i: int):
    while i < len(text) and text[i].isspace():
        i += 1
    if i >= len(text):
        return None, i
    m = re.match(r"\[(=*)\[", text[i:])
    if m:
        eq = m.group(1)
        start = i + len(m.group(0))
        end = text.find("]" + eq + "]", start)
        if end < 0:
            return None, i
        return text[start:end], end + len(eq) + 2
    if text[i] not in "\"'":
        return None, i
    quote = text[i]
    j = i + 1
    buf = []
    while j < len(text):
        c = text[j]
        if c == "\\":
            k = j + 1
            while k < len(text) and k < j + 4 and text[k].isdigit():
                k += 1
            buf.append(text[j:k])
            j = k
            continue
        if c == quote:
            return unescape("".join(buf)), j + 1
        buf.append(c)
        j += 1
    return None, i


def strip_comments(text: str) -> str:
    return "\n".join(line.split("--", 1)[0] for line in text.splitlines())


def translation_key(s: str):
    def repl(m):
        variant, _id, fallback = m.group(1), m.group(2), m.group(3)
        if fallback == "" or variant == "gc":
            return m.group(0)
        return "{" + variant + ":" + _id + "}"
    key = TOKEN.sub(repl, s)
    stripped = re.sub(r"\{[a-z.]+:[^:}]+\}", "", key)
    return key if stripped.strip() else None


def loose_key(s: str) -> str:
    def repl(m):
        variant, _id, fallback = m.group(1), m.group(2), m.group(3)
        if variant == "gc" or _id.isdigit():
            return m.group(0)
        return "{" + variant + ":*" + ((":" + fallback) if fallback else "") + "}"
    return TOKEN.sub(repl, s)


def align_tokens(target: str, translation: str) -> str:
    target_tokens = [m.group(0) for m in TOKEN.finditer(target)]
    trans_tokens = [m.group(0) for m in TOKEN.finditer(translation)]
    if not target_tokens or len(target_tokens) != len(trans_tokens):
        return translation
    out = translation
    for src, dst in zip(trans_tokens, target_tokens):
        variant = TOKEN.match(dst).group(1)
        if variant == "gc":
            continue
        out = out.replace(dst if dst in out else src, dst, 1) if src != dst else out
    return out


def evaluate_expr(expr: str, locals_: dict):
    parts = [p.strip() for p in expr.rstrip(",").split("..")]
    values = []
    for part in parts:
        if part in locals_:
            values.append(locals_[part])
            continue
        val, _ = read_lua_string(part, 0)
        values.append(val if val is not None else "")
    return "".join(v or "" for v in values)


def parse_locale(path: Path):
    result = {}
    locals_ = {}
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if not line or line.startswith("--"):
            continue
        m = re.match(r"local\s+(\w+)\s*=\s*(.+)$", line)
        if m:
            locals_[m.group(1)] = evaluate_expr(m.group(2), locals_)
            continue
        m = re.match(r"L\[['\"](.+?)['\"]\]\s*=\s*(.+)$", line)
        if m:
            result[m.group(1)] = evaluate_expr(m.group(2), locals_)
    return result


def extract_kemayo(addon: Path):
    notes = set()
    groups = set()
    functions = []
    for f in sorted(addon.rglob("*.lua")):
        rel = f.relative_to(addon).as_posix().lower()
        if rel.startswith("handler/") or rel.startswith("locale/") or "locale" in f.name.lower():
            continue
        text = strip_comments(f.read_text(encoding="utf-8", errors="replace"))
        for m in ASSIGN.finditer(text):
            val, _ = read_lua_string(text, m.end())
            if val is not None:
                key = translation_key(val)
                if key:
                    notes.add(key)
                continue
            tail = text[m.end():m.end() + 500]
            fm = re.search(r"return\s+", tail)
            if fm:
                val2, _ = read_lua_string(tail, fm.end())
                if val2 is not None:
                    key = translation_key(val2)
                    if key:
                        notes.add(key)
                    continue
            functions.append(f"{rel}:{text[:m.start()].count(chr(10)) + 1}")
        for m in GROUP_ASSIGN.finditer(text):
            val, _ = read_lua_string(text, m.end())
            if val and not re.fullmatch(r"[a-z0-9_]+", val):
                groups.add(val)

    interface = set()
    handler = addon / "handler"
    if handler.exists():
        for f in sorted(handler.rglob("*.lua")):
            text = strip_comments(f.read_text(encoding="utf-8", errors="replace"))
            interface.update(unescape(m.group(1) if m.group(1) is not None else m.group(2))
                             for m in LKEY.finditer(text))
    interface.add("Group")
    interface.add("Skyriding Glyphs")
    interface.add("Junk")
    notes.update(EXTRA_KEYS.get(addon.name, []))
    return {
        "addon": addon.name,
        "family": FAMILIES.get(addon.name, "?"),
        "notes": sorted(notes),
        "groups": sorted(groups),
        "dynamic": sorted(extract_dynamic(addon) - set(notes) - set(groups)),
        "function_candidates": functions,
        "interface": sorted(interface),
    }


def build_reference():
    maps = {"zhCN": {}, "zhTW": {}}
    for addon in sorted(p for p in REF.iterdir() if p.is_dir()):
        base = addon / "localization"
        if not base.exists():
            continue
        en = parse_locale(base / "enUS.lua")
        for locale in ("zhCN", "zhTW"):
            path = base / (locale + ".lua")
            if not path.exists():
                continue
            target = parse_locale(path)
            for key, text in en.items():
                if not text or key not in target or not target[key]:
                    continue
                canon = translation_key(text)
                if not canon:
                    continue
                exact = maps[locale].setdefault(canon, {"text": target[key], "source": f"{addon.name}:{key}"})
                loose = maps[locale].setdefault(loose_key(canon), {"text": target[key], "source": f"{addon.name}:{key}"})
                if locale == "zhCN":
                    _ = exact, loose
    return maps


def lua_quote(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def write_file(path: Path, locale: str, entries):
    lines = [
        f'if GetLocale() ~= "{locale}" then return end',
        "local _, ns = ...",
        "",
        "-- Key 为英文原文，保留标记与占位符；空串表示尚未确认。",
        f'ns.AddTranslations("{locale}", {{',
    ]
    for key, text in entries:
        lines.append(f"    [{lua_quote(key)}] = {lua_quote(text)},")
    lines.append("})")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def write_skeletons():
    refs = {}
    for locale in ("zhCN", "zhTW"):
        path = OUT / ("reference." + locale + ".json")
        refs[locale] = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}

    master = OUT.parent
    for p in sorted(OUT.glob("HandyNotes_*.enUS.json")):
        data = json.loads(p.read_text(encoding="utf-8"))
        for locale in ("zhCN", "zhTW"):
            entries = []
            for key in data["notes"]:
                hit = refs[locale].get(key) or refs[locale].get(loose_key(key))
                text = align_tokens(key, hit["text"]) if hit else ""
                entries.append((key, text))
            write_file(master / data["addon"] / (locale + ".lua"), locale, entries)

    interface = json.loads((OUT / "interface.enUS.json").read_text(encoding="utf-8"))
    for locale in ("zhCN", "zhTW"):
        hit_count = sum(1 for k in interface if k in refs[locale])
        write_file(master / "interface" / (locale + ".lua"), locale, [(k, "") for k in interface])
        print(f"界面文本骨架 {locale}: {len(interface)} 键，参考命中 {hit_count}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--extract", action="store_true", help="抽取 Kemayo 键并写 JSON")
    ap.add_argument("--reference", action="store_true", help="构建 Zarillion 参考映射")
    ap.add_argument("--skeletons", action="store_true", help="生成 zhCN/zhTW 主档骨架")
    args = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)

    if args.extract:
        canonical_interface = set()
        for name in FAMILIES:
            addon = source_dir(name) / name
            if not addon.exists():
                raise SystemExit(f"缺少源码目录: {addon}")
            data = extract_kemayo(addon)
            canonical_interface.update(data["interface"])
            (OUT / (name + ".enUS.json")).write_text(
                json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
        interface_path = OUT / "interface.enUS.json"
        interface_path.write_text(json.dumps(sorted(canonical_interface), ensure_ascii=False, indent=2), encoding="utf-8")

        lines = []
        for name in sorted(FAMILIES):
            base = source_dir(name)
            for f in sorted((base / name).rglob("*")):
                if f.is_file():
                    h = hashlib.sha256(f.read_bytes()).hexdigest()
                    lines.append(f"{h}  {source_tag(name)}/{name}/{f.relative_to(base / name).as_posix()}")
        HASH_OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
        print(f"提取完成：{len(FAMILIES)} 个插件，界面文本 {len(canonical_interface)} 键，哈希 {len(lines)} 条")

    if args.reference:
        maps = build_reference()
        for locale, mapping in maps.items():
            (OUT / ("reference." + locale + ".json")).write_text(
                json.dumps(mapping, ensure_ascii=False, indent=2), encoding="utf-8")
            print(f"参考映射 {locale}: {len(mapping)} 条")

    if args.skeletons:
        write_skeletons()
        print("主档骨架已生成")


if __name__ == "__main__":
    main()
