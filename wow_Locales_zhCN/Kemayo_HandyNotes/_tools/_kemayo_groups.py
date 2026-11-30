#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把 ns.groups 显示名补入简繁主档。"""
import json
import re
from pathlib import Path

import _kemayo_extract as kx

ROOT = Path(__file__).resolve().parents[3]
SUB = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes"
MASTER = SUB / "master"
KEYS = MASTER / "keys"

ENTRY = re.compile(r'^\s*\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)",\s*$')

ZH = {
    "Junk": "杂物",
    "Visions": "幻象",
    "Pepe": "佩佩",
    "Profession Knowledge": "专业知识点",
    "Daily Mounts": "每日坐骑",
    "Titan Chest": "泰坦宝箱",
    "War Supply Chest": "战争补给箱",
    "{achievement:16540:Hunt Master}": "{achievement:16540:狩猎大师}",
    "{item:200071:Sacred Tuskarr Totem}": "{item:200071:神圣海象人图腾}",
    "{npc:191905:Magic-Bound Chest}": "{npc:191905:魔缚宝箱}",
    "{spell:340561:Disturbed Dirt}": "{spell:340561:翻动的泥土}",
    "{spell:369968:Racing}": "{spell:369968:竞速}",
    "{spell:388272:Lost Expedition Scout Packs}": "{spell:388272:失落的远征军侦察包}",
    "{achievementname:11125:Now You're Thinking With Portals}": "{achievementname:11125:现在你学会用传送门了}",
    "{npc:111573:Kosumoth}": "{npc:111573:库苏莫斯}",
    "{questname:43943:Withered Army Training}": "{questname:43943:枯萎者军团训练}",
    "{spell:215159:Long Forgotten Hippogryph}": "{spell:215159:被遗忘已久的角鹰兽}",
    "{spell:223805:Advanced Dimensional Rifting}": "{spell:223805:高级维度裂隙}",
    "Caches of Creation": "造物宝箱",
    "Carriage Routes": "马车路线",
    "Coreless Automa": "无核自动体",
    "Dredbats": "掘地蝠",
    "Invasive Mawshrooms": "侵入性颚菇",
    "Lore Concordances": "知识索引",
    "Mawsworn Caches": "噬渊者宝箱",
    "Nests of Unusual Materials": "奇材巢穴",
    "Nilganihmaht": "尼甘尼玛特",
    "Playful Vulpin": "顽皮狐灵",
    "Relics": "遗物",
    "Rift Hidden Caches": "裂隙隐藏宝箱",
    "Rift Portals": "裂隙传送门",
    "Riftbound Caches": "裂隙束缚宝箱",
    "Schematics": "图纸",
    "Sinrunners": "罪奔者",
    "Soulshapes": "灵魂形态",
    "Spectral Keys": "幽灵钥匙",
    "Stolen Anima": "被窃取的心能",
    "Transportation": "交通",
    "{faction:2445:The Ember Court}": "{faction:2445:余烬法庭}",
    "{item:190239:Lost Ovoid}": "{item:190239:失落的卵形物}",
    "{item:129929}": "{item:129929:维度裂隙大师指南}",
    "{npc:207802:Beledar's Spawn}": "{npc:207802:贝力达的孳生物}",
    "{spell:131233:Shadowed}": "{spell:131233:暗影笼罩}",
    "{spell:431909:Snuffling}": "{spell:431909:嗅探}",
    "{spell:452526:Beledar's Influence}": "{spell:452526:贝力达的影响}",
    "{spell:463344:City Rumors}": "{spell:463344:城市传闻}",
}

REPLACEMENTS = {
    "Trade {item:191784} for Profession Knowledge": "将 {item:191784} 换成专业知识点",
}


def parse(path):
    out = []
    for line in path.read_text(encoding="utf-8").splitlines():
        m = ENTRY.match(line)
        if m:
            out.append((kx.unescape(m.group(1)), kx.unescape(m.group(2))))
    return out


def write(path, entries):
    lines = [
        'if GetLocale() ~= "zhCN" then return end',
        "local _, ns = ...",
        "",
        "-- Key 为英文原文，保留标记与占位符；空串表示尚未确认。",
        'ns.AddTranslations("zhCN", {',
    ]
    for key, text in entries:
        lines.append(f"    [{kx.lua_quote(key)}] = {kx.lua_quote(text)},")
    lines.append("})")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    missing = []
    total = 0
    for p in sorted(KEYS.glob("HandyNotes_*.enUS.json")):
        data = json.loads(p.read_text(encoding="utf-8"))
        groups = data.get("groups", [])
        if not groups:
            continue
        path = MASTER / data["addon"] / "zhCN.lua"
        entries = parse(path)
        existing = dict(entries)
        added = []
        for key in groups:
            if key in existing:
                continue
            if key not in ZH:
                missing.append(f"{data['addon']}: {key}")
                continue
            added.append((key, ZH[key]))
        if not added and not any(k in REPLACEMENTS for k, _ in entries):
            continue
        entries = [(k, REPLACEMENTS.get(k, v)) for k, v in entries] + added
        write(path, entries)
        total += len(added)
        print(f"{data['addon']}: 补入 {len(added)} 个分组显示名")
    if missing:
        print("缺少译文的分组：")
        for item in missing:
            print(" -", item)
        raise SystemExit(1)
    print(f"分组显示名补入完成，共 {total} 条")


if __name__ == "__main__":
    main()
