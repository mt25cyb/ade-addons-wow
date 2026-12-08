"""CraftThis Data.lua zhCN 数据构建（E 类源码改造）。
从镜像 Data.lua（只读）生成 wow_Locales_zhCN/CraftThis/Data.lua 主档：
- RankUpgrades 增加 zhCN 分支
- TrainerLocations 每条 text/short/zone 追加 zh 字段
- GuideBrackets 每条追加 recipeZH/sourceZH/matsZH
NPC 专名在 DB2/damijing/wowhead 均无 zhCN 数据，保留英文（禁止臆造）。
"""
from pathlib import Path
import csv, re, sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _zh_dict import MATS, SOURCE_WORDS, ZONE_WORDS, RECIPE_NOID

ROOT = Path(__file__).resolve().parents[2]
DB2 = ROOT / "_temp/craftthis_db2"
SRC = ROOT / "z-ref_retail_Interface_AddOns/CraftThis/Data.lua"
OUT = Path(__file__).resolve().parent / "Data.lua"

def load_csv(path, col):
    d = {}
    with open(path, encoding="utf-8-sig", newline="") as f:
        for r in csv.DictReader(f):
            d[r["ID"]] = r.get(col, "")
    return d

item_zh = load_csv(DB2 / "ItemSparse_zhCN.csv", "Display_lang")
area_en = load_csv(DB2 / "AreaTable_enUS.csv", "AreaName_lang")
area_zh = load_csv(DB2 / "AreaTable_zhCN.csv", "AreaName_lang")
area_map = {}
for iid, en in area_en.items():
    zh = area_zh.get(iid, "")
    if en and zh and en not in area_map:
        area_map[en] = zh
area_map.update(ZONE_WORDS)

def item_name(iid):
    return item_zh.get(str(iid), "")

def trans_mats(fr):
    """法文材料串 -> 中文（保留数量与分隔符）"""
    def one(part):
        m = re.match(r'^(\d+x\s*)?(.*)$', part.strip())
        qty, name = m.group(1) or "", m.group(2)
        zh = MATS.get(name)
        if zh is None:
            # 复合如 "Barre de fer + 1x Charbon"
            zh = name
        return qty + zh
    return ", ".join(one(p) for p in fr.split(","))

def trans_source(fr):
    """法文来源串 -> 中文（类别词 + 地名官译，NPC 名保留）"""
    out = fr
    # 先替换法文地名（长词优先）
    for k in sorted(ZONE_WORDS, key=len, reverse=True):
        out = out.replace(k, ZONE_WORDS[k])
    for k in sorted(area_map, key=len, reverse=True):
        out = out.replace(k, area_map[k])
    # 类别词（长词优先）
    for k in sorted(SOURCE_WORDS, key=len, reverse=True):
        out = out.replace(k, SOURCE_WORDS[k])
    # 法文虚词（避免误伤：用词边界）
    out = re.sub(r'\bou\b', '或', out)
    out = re.sub(r'\bà\b', '在', out)
    return out

def trans_zone(fr):
    return ZONE_WORDS.get(fr, area_map.get(fr, fr))

def trans_text(fr):
    """训练师完整/短位置串：法文地名 + 类别词 -> 中文，NPC 名保留"""
    out = fr
    for k in sorted(ZONE_WORDS, key=len, reverse=True):
        out = out.replace(k, ZONE_WORDS[k])
    for k in sorted(area_map, key=len, reverse=True):
        out = out.replace(k, area_map[k])
    return out

src = SRC.read_text(encoding="utf-8")

# 幂等：若镜像已是改造后版本（含 zh 字段），说明无新上游数据，直接退出。
if "recipeZH" in src or "textZH" in src:
    print("镜像 Data.lua 已含 zhCN 字段，无需重建（上游更新后请先恢复原始镜像再跑本脚本）")
    raise SystemExit(0)

# ---------- 1. RankUpgrades 三分支 ----------
old_rank = '''CT.RankUpgrades = CT.isFR and {
    { maxCap = 75,  learnAt = 50,  nextRank = "Compagnon (75-150)", hint = "Parle à un Maître de métier dans n'importe quelle capitale." },
    { maxCap = 150, learnAt = 125, nextRank = "Expert (150-225)",    hint = "Parle à un Maître Expert (ou achète le manuel Expert selon le métier)." },
    { maxCap = 225, learnAt = 200, nextRank = "Artisan (225-300)",   hint = "Parle au Maître Artisan spécialisé ou accomplis la quête d'Artisan." }
} or {
    { maxCap = 75,  learnAt = 50,  nextRank = "Journeyman (75-150)", hint = "Speak to a profession trainer in any capital city." },
    { maxCap = 150, learnAt = 125, nextRank = "Expert (150-225)",    hint = "Visit an Expert trainer (or buy the Expert manual for Cooking/First Aid)." },
    { maxCap = 225, learnAt = 200, nextRank = "Artisan (225-300)",   hint = "Visit the specialized Artisan trainer or complete the Artisan quest." }
}'''
new_rank = '''CT.RankUpgrades = CT.isFR and {
    { maxCap = 75,  learnAt = 50,  nextRank = "Compagnon (75-150)", hint = "Parle à un Maître de métier dans n'importe quelle capitale." },
    { maxCap = 150, learnAt = 125, nextRank = "Expert (150-225)",    hint = "Parle à un Maître Expert (ou achète le manuel Expert selon le métier)." },
    { maxCap = 225, learnAt = 200, nextRank = "Artisan (225-300)",   hint = "Parle au Maître Artisan spécialisé ou accomplis la quête d'Artisan." }
} or (CT.isZH and {
    { maxCap = 75,  learnAt = 50,  nextRank = "初级 (75-150)",  hint = "在任意主城找专业训练师。" },
    { maxCap = 150, learnAt = 125, nextRank = "中级 (150-225)", hint = "找中级训练师（或购买中级手册，烹饪/急救适用）。" },
    { maxCap = 225, learnAt = 200, nextRank = "高级 (225-300)", hint = "找专精的高级训练师，或完成高级任务。" }
} or {
    { maxCap = 75,  learnAt = 50,  nextRank = "Journeyman (75-150)", hint = "Speak to a profession trainer in any capital city." },
    { maxCap = 150, learnAt = 125, nextRank = "Expert (150-225)",    hint = "Visit an Expert trainer (or buy the Expert manual for Cooking/First Aid)." },
    { maxCap = 225, learnAt = 200, nextRank = "Artisan (225-300)",   hint = "Visit the specialized Artisan trainer or complete the Artisan quest." }
})'''
assert old_rank in src, "RankUpgrades 未匹配"
src = src.replace(old_rank, new_rank, 1)

# ---------- 2. TrainerLocations 行追加 zh 字段 ----------
# 逐行处理：遇到 textFR/textEN/shortFR/shortEN/zoneFR/zoneEN 行时，在其后插入 zh 行
lines = src.splitlines()
out_lines = []
stats = {"textZH": 0, "shortZH": 0, "zoneZH": 0}
for line in lines:
    out_lines.append(line)
    stripped = line.strip()
    # textFR = "..." 行 -> 在下一行（textEN）之后插 textZH；这里先在 textEN 行后插
    m = re.match(r'^(textEN|shortEN)\s*=\s*"(.*)",\s*$', stripped)
    if m:
        field, val = m.group(1), m.group(2)
        zhfield = "textZH" if field == "textEN" else "shortZH"
        zhval = trans_text(val).replace('"', '\\"')
        indent = line[:len(line)-len(line.lstrip())]
        out_lines.append(f'{indent}{zhfield} = "{zhval}",')
        stats[zhfield] += 1
        continue
    m = re.search(r'zoneEN\s*=\s*"([^"]*)"', line)
    if m:
        val = m.group(1)
        zhval = trans_text(val).replace('"', '\\"')
        # 在 zoneEN 值之后插入 zoneZH（保留该行后续分隔符）
        pos = m.end()
        line = line[:pos] + f', zoneZH = "{zhval}"' + line[pos:]
        out_lines[-1] = line
        stats["zoneZH"] += 1
src = "\n".join(out_lines)

# ---------- 3. GuideBrackets 行追加 zh ----------
def trans_guide_line(line):
    m = re.search(r'itemID\s*=\s*(\d+)', line)
    iid = int(m.group(1)) if m else None
    recipe_zh = item_name(iid) if iid else ""
    alt = re.search(r'alt\s*=\s*"([^"]*)"', line)
    if not recipe_zh and alt:
        recipe_zh = RECIPE_NOID.get(alt.group(1), "")
    src_fr = re.search(r'source\s*=\s*"([^"]*)"', line)
    mats_fr = re.search(r'mats\s*=\s*"([^"]*)"', line)
    src_zh = trans_source(src_fr.group(1)) if src_fr else ""
    mats_zh = trans_mats(mats_fr.group(1)) if mats_fr else ""
    parts = []
    if recipe_zh: parts.append(f'recipeZH = "{recipe_zh}"')
    if src_zh: parts.append(f'sourceZH = "{src_zh}"')
    if mats_zh: parts.append(f'matsZH = "{mats_zh}"')
    if not parts: return line
    # 插到行尾 } 之前
    idx = line.rfind("}")
    return line[:idx] + ", " + ", ".join(parts) + " " + line[idx:]

gb_start = src.index("CT.GuideBrackets = {")
gb_end = src.index("CT.GuideBrackets[\"Leatherworking\"]")
gb = src[gb_start:gb_end]
new_gb = []
for line in gb.splitlines():
    if line.strip().startswith("{ min =") and "recipe" in line:
        new_gb.append(trans_guide_line(line))
    else:
        new_gb.append(line)
src = src[:gb_start] + "\n".join(new_gb) + src[gb_end:]

# ---------- 4. 首行版本头 ----------
header = "-- CraftThis 0.1.4 · zhCN 数据（E 类源码改造；基准 Data.lua 0.1.4）\n"
if not src.startswith("-- CraftThis"):
    src = header + src

OUT.write_text(src, encoding="utf-8", newline="\n")
print(f"生成: {OUT.relative_to(ROOT)}")
print("统计:", stats)
print("未译材料:", sorted({k for k,v in MATS.items() if not v})[:10])
# 抽查
for key in ["recipeZH", "sourceZH", "matsZH", "textZH", "shortZH", "zoneZH"]:
    print(key, src.count(key))
