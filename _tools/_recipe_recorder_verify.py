# -*- coding: utf-8 -*-
# RecipeRecorder E 类改造产物校验：语法、词条、包裹、占位符、颜色码、镜像一致性
import filecmp
import io
import re
import sys
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
from luaparser import ast

ROOT = Path(__file__).resolve().parent.parent
MASTER = ROOT / "wow_Locales_zhCN" / "_Locales_RecipeRecorder_zhCN.lua"
PRODUCT = ROOT / "wow_Locales_zhCN" / "RecipeRecorder"
MIRROR = ROOT / "z-ref_retail_Interface_AddOns" / "RecipeRecorder"

EXPECTED_KEYS = [
    "Updating items...",
    "Updating completed.",
    "Update failed.",
    " none",
    "%s and %d more",
    "|cff00ccffKnown alts:|r",
]
PAIR_RE = re.compile(r'\[\s*"((?:\\.|[^"\\])*)"\s*\]\s*=\s*"((?:\\.|[^"\\])*)"')


def read_text(path):
    return io.open(path, encoding="utf-8", newline="").read()


def pairs_of(text):
    body = text[text.index("return {") + 8 : text.rindex("}")] if "return {" in text else text
    return PAIR_RE.findall(body)


master_pairs = pairs_of(io.open(MASTER, encoding="utf-8-sig").read())
master = dict(master_pairs)
assert len(master_pairs) == len(master), "主档存在重复 key"
assert [k for k, _ in master_pairs] == EXPECTED_KEYS, "主档 key/顺序与规划不一致"
print(f"主档: {len(master_pairs)} 条")

for label, base in (("成果目录", PRODUCT), ("镜像", MIRROR)):
    # Lua 语法
    for rel in ("RecipeRecorderLocale.lua", "modules/main.lua"):
        src = read_text(base / rel).lstrip("\ufeff")
        ast.parse(src)
    print(f"{label}: Lua 语法 OK")

    # 语言表与主档逐条一致
    locale_pairs = pairs_of(read_text(base / "RecipeRecorderLocale.lua"))
    assert locale_pairs == master_pairs, f"{label}: RecipeRecorderLocale.lua 与主档不一致"

    # L 引用与未包裹残留
    main_src = read_text(base / "modules" / "main.lua")
    used = re.findall(r'L\["((?:\\.|[^"\\])*)"\]', main_src)
    assert used == EXPECTED_KEYS, f"{label}: L 引用 key/顺序异常: {used}"
    for key in EXPECTED_KEYS:
        raw = '"' + key + '"'
        wrapped = 'L["' + key + '"]'
        assert main_src.count(raw) == main_src.count(wrapped), f"{label}: 未包裹残留 {key!r}"

    # 占位符与颜色码
    assert master["%s and %d more"].count("%s") == 1
    assert master["%s and %d more"].count("%d") == 1
    assert master["|cff00ccffKnown alts:|r"].startswith("|cff00ccff")
    assert master["|cff00ccffKnown alts:|r"].endswith("|r")

    # 加载顺序
    xml = read_text(base / "RecipeRecorder.xml")
    assert xml.index("RecipeRecorderLocale.lua") < xml.index("modules\\main.lua"), f"{label}: XML 加载顺序错误"

    # TOC 保持原样
    toc = read_text(base / "RecipeRecorder.toc")
    assert "Notes-zhCN" not in toc and "Title-zhCN" not in toc, f"{label}: TOC 不应追加本地化元数据"

    print(f"{label}: 6 词条一致、6 处包裹、占位符/颜色码/加载顺序 OK")

for rel in ("RecipeRecorder.toc", "RecipeRecorder.xml", "RecipeRecorderLocale.lua", "modules/main.lua", "icon.blp"):
    assert filecmp.cmp(PRODUCT / rel, MIRROR / rel, shallow=False), f"成果目录与镜像不一致: {rel}"
print("成果目录与镜像: 5 个文件一致")
print("RecipeRecorder 校验通过")
