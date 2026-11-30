#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""从已校验简体主档生成繁体主档，优先使用 Zarillion 繁体参考命中项。"""
import json
import re
from collections import Counter
from pathlib import Path

import _kemayo_extract as kx
from opencc import OpenCC

ROOT = Path(__file__).resolve().parents[3]
MASTER = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes/master"
KEYS = MASTER / "keys"
CC = OpenCC("s2twp")

ENTRY = re.compile(r'^\s*\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)",\s*$')
ACE = re.compile(r'^L\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)"\s*$')

OVERRIDES = {
    "恶疾": "惡疾",
    "无限": "無限",
    "战团": "戰團",
    "坐骑": "坐騎",
    "宠物": "寵物",
    "饰品": "飾品",
    "外观": "外觀",
    "专业": "專業",
    "声望": "聲望",
    "任务": "任務",
    "宝箱": "寶箱",
    "炉石": "爐石",
    "联盟": "聯盟",
    "巨龙": "巨龍",
    "图钉": "圖釘",
    "馭空術魔符": "天空騎術雕紋",
    "驭空术魔符": "天空騎術雕紋",
    "驭空术": "馭空術",
}


def lua_quote(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def apply_overrides(text: str) -> str:
    out = text
    for zh, tw in OVERRIDES.items():
        out = out.replace(zh, tw)
    return out


def convert(text: str) -> str:
    return apply_overrides(CC.convert(text))


def marker_sig(s: str):
    return Counter((m.group(1), m.group(2)) for m in kx.TOKEN.finditer(s))


def compatible(key: str, text: str) -> bool:
    return marker_sig(key) == marker_sig(text)


def parse_entries(path: Path):
    out = []
    for line in path.read_text(encoding="utf-8").splitlines():
        m = ENTRY.match(line)
        if m:
            out.append((kx.unescape(m.group(1)), kx.unescape(m.group(2))))
            continue
        m = ACE.match(line)
        if m:
            out.append((kx.unescape(m.group(1)), kx.unescape(m.group(2))))
    return out


def write_translations(path: Path, locale: str, entries):
    lines = [
        f'if GetLocale() ~= "{locale}" then return end',
        "local _, ns = ...",
        "",
        "-- Key 为英文原文，保留标记与占位符；译文由简体主档转换并复核。",
        f'ns.AddTranslations("{locale}", {{',
    ]
    for key, text in entries:
        lines.append(f"    [{lua_quote(key)}] = {lua_quote(text)},")
    lines.append("})")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def write_directions(path: Path, entries):
    lines = [
        "-- HandyNotes_Directions v28 · zhTW 本地化（基准 enUS v28）",
        'local L = LibStub("AceLocale-3.0"):NewLocale("HandyNotes_Directions", "zhTW")',
        "if not L then return end",
        "",
    ]
    for key, text in entries:
        lines.append(f"L[{lua_quote(key)}] = {lua_quote(text)}")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    ref = json.loads((KEYS / "reference.zhTW.json").read_text(encoding="utf-8"))
    count = 0
    for src in sorted(MASTER.glob("*/zhCN.lua")):
        addon = src.parent.name
        entries = parse_entries(src)
        converted = []
        hits = 0
        for key, text in entries:
            hit = ref.get(key) or ref.get(kx.loose_key(key))
            if hit and compatible(key, hit["text"]):
                hits += 1
                target = apply_overrides(kx.align_tokens(key, hit["text"]))
            else:
                target = convert(text)
            converted.append((key, target))
        dst = src.parent / "zhTW.lua"
        if addon == "HandyNotes_Directions":
            write_directions(dst, converted)
        else:
            write_translations(dst, "zhTW", converted)
        count += len(converted)
        print(f"{addon:45s} {len(converted):4d} 条，繁体参考命中 {hits:4d}")
    print(f"繁体主档生成完成，共 {count} 条")


if __name__ == "__main__":
    main()
