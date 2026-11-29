# -*- coding: utf-8 -*-
# RecipeRecorder E 类源码改造：主档 -> RecipeRecorderLocale.lua + XML 登记 + 6 处 L["原文"] 包裹
# 幂等：已包裹时跳过；上游行文变化导致锚点不命中时直接报错。
import argparse
import io
import re
import shutil
import sys
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")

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


def read_text(path):
    return io.open(path, encoding="utf-8", newline="").read()


def write_text(path, text):
    io.open(path, "w", encoding="utf-8", newline="").write(text)


def detect_nl(text):
    return "\r\n" if "\r\n" in text else "\n"


def ensure(text, old, new, label):
    n_old = text.count(old)
    n_new = text.count(new)
    if n_old == 1 and n_new == 0:
        return text.replace(old, new, 1)
    if n_old == 0 and n_new == 1:
        return text
    raise AssertionError(f"{label}: 原锚点命中 {n_old} 次、已包裹命中 {n_new} 次（期望 1/0 或 0/1）")


def load_master():
    master = io.open(MASTER, encoding="utf-8-sig").read()
    body = master[master.index("return {") + 8 : master.rindex("}")]
    pairs = re.findall(r'\[\s*"((?:\\.|[^"\\])*)"\s*\]\s*=\s*"((?:\\.|[^"\\])*)"', body)
    keys = [k for k, _ in pairs]
    assert len(keys) == len(set(keys)), "主档存在重复 key"
    missing = [k for k in EXPECTED_KEYS if k not in keys]
    assert not missing, f"主档缺少词条: {missing}"
    print(f"主档词条: {len(pairs)}")
    return pairs


def generate_locale(pairs):
    lines = ["\t[\"%s\"] = \"%s\"," % (k, v) for k, v in pairs]
    content = (
        "-- RecipeRecorderLocale.lua · zhCN 语言表（E 类：源码级自建多语言改造）\n"
        "-- 由 _tools/_recipe_recorder_build.py 从 _Locales_RecipeRecorder_zhCN.lua（唯一权威）生成。\n"
        "-- key = 英文原文；缺键回退英文原文；非 zhCN 客户端全部回退（行为与原版一致）。\n"
        "-- RecipeRecorder.xml 中须位于 modules\\main.lua 之前。\n\n"
        "local _, ns = ...\n\n"
        "local zhCN = {\n" + "\n".join(lines) + "\n}\n\n"
        "if GetLocale() == \"zhCN\" then\n"
        "\tns.L = setmetatable(zhCN, { __index = function(_, key) return key end })\n"
        "else\n"
        "\tns.L = setmetatable({}, { __index = function(_, key) return key end })\n"
        "end\n"
    )
    out = PRODUCT / "RecipeRecorderLocale.lua"
    io.open(out, "w", encoding="utf-8", newline="\n").write(content)
    print(f"RecipeRecorderLocale.lua 生成: {len(pairs)} 条")


def patch_xml():
    path = PRODUCT / "RecipeRecorder.xml"
    text = read_text(path)
    if "RecipeRecorderLocale.lua" in text:
        print("RecipeRecorder.xml: 语言文件已登记，跳过")
        return
    nl = detect_nl(text)
    old = '  <Include file="modules\\main.lua"/>'
    new = '  <Include file="RecipeRecorderLocale.lua"/>' + nl + old
    assert text.count(old) == 1, f"RecipeRecorder.xml: main.lua 锚点命中 {text.count(old)} 次（期望 1）"
    write_text(path, text.replace(old, new, 1))
    print("RecipeRecorder.xml: 语言文件登记完成")


def patch_main():
    path = PRODUCT / "modules" / "main.lua"
    text = read_text(path)
    nl = detect_nl(text)

    def with_nl(s):
        return s.replace("\n", nl)

    text = ensure(
        text,
        "local addonName = ...;",
        with_nl(
            "local addonName, ns = ...;\n\n"
            "-- zhCN：插件私有语言表（key=英文原文，缺键回退），由 RecipeRecorderLocale.lua 提供\n"
            "local L = ns.L;"
        ),
        "modules/main.lua 头部",
    )

    repls = [
        ('print("Updating items...");', 'print(L["Updating items..."]);'),
        ('print("Updating completed.");', 'print(L["Updating completed."]);'),
        ('print("Update failed.");', 'print(L["Update failed."]);'),
        ('text = " none";', 'text = L[" none"];'),
        (
            'text = format("%s and %d more", text, count - maxAlts);',
            'text = format(L["%s and %d more"], text, count - maxAlts);',
        ),
        (
            'tooltip:AddLine("|cff00ccffKnown alts:|r"..text, 1, 1, 1);',
            'tooltip:AddLine(L["|cff00ccffKnown alts:|r"]..text, 1, 1, 1);',
        ),
    ]
    for old, new in repls:
        text = ensure(text, old, new, f"modules/main.lua {old[:36]}")
    write_text(path, text)
    print(f"modules/main.lua: {len(repls)} 处包裹完成")


def apply_mirror():
    assert MIRROR.is_dir(), f"镜像目录不存在: {MIRROR}"
    count = 0
    for src in sorted(PRODUCT.rglob("*")):
        if not src.is_file():
            continue
        dst = MIRROR / src.relative_to(PRODUCT)
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        count += 1
    print(f"镜像同步完成: {count} 个文件 -> {MIRROR}")


def main():
    parser = argparse.ArgumentParser(description="RecipeRecorder E 类本地化构建")
    parser.add_argument("--apply-mirror", action="store_true", help="构建后把成果目录覆盖到 z-ref 镜像")
    args = parser.parse_args()

    assert MASTER.is_file(), f"主档不存在: {MASTER}"
    assert PRODUCT.is_dir(), f"成果目录不存在: {PRODUCT}"
    pairs = load_master()
    generate_locale(pairs)
    patch_xml()
    patch_main()
    if args.apply_mirror:
        apply_mirror()
    print("RecipeRecorder 构建完成")


if __name__ == "__main__":
    main()
