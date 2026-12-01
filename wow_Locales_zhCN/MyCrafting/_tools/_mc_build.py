#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MyCrafting 简体中文 E 类改造构建脚本（幂等）。

用法（在仓库根或任意目录执行）：
  python wow_Locales_zhCN/MyCrafting/_tools/_mc_build.py              # 生成成果目录（不写镜像）
  python wow_Locales_zhCN/MyCrafting/_tools/_mc_build.py --apply-mirror  # 同时覆盖镜像
  python wow_Locales_zhCN/MyCrafting/_tools/_mc_build.py --dry-run     # 只报告

数据源（唯一权威）：
  _mc_zh_data.py  —— 中英对照词条（key=英文原文，value=中文）
  _pristine/      —— 原始 8 个 Lua + TOC 快照（只读）

流程：读取快照 → 按 key 长度降序把 `"<英文>"` 包成 `L["<英文>"]` → 注入 `local L = NS.L`
      → 生成 Locale.lua（enUS/zhCN 选表，缺键回退原文）→ TOC 首位加载 Locale.lua。
"""
import argparse
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
PROJECT = TOOLS.parent
PRISTINE = TOOLS / "_pristine"
REPO_PLUGIN = PROJECT / "MyCrafting"
MIRROR = PROJECT.parents[1] / "z-ref_retail_Interface_AddOns/MyCrafting"

sys.path.insert(0, str(TOOLS))
from _mc_zh_data import ZH  # noqa: E402

LUA_FILES = ["Compat.lua", "VendorDB.lua", "GatheringDB.lua", "AuctionDB.lua",
             "Queue.lua", "UI.lua", "Options.lua", "Core.lua"]


def lua_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def gen_locale() -> str:
    lines = [
        "-- MyCrafting Locale.lua: 简体中文语言包（enUS 原文作 key，缺键回退原文）",
        "-- 由 wow_Locales_zhCN/MyCrafting/_tools/_mc_build.py 生成，请勿手工编辑。",
        "local ADDON_NAME, NS = ...",
        "",
        "local L = {}",
        "local ZH = {",
    ]
    for k, v in ZH.items():
        lines.append(f"    [{lua_str(k)}] = {lua_str(v)},")
    lines += [
        "}",
        "",
        'local zhCN = (GetLocale and GetLocale()) == "zhCN"',
        "setmetatable(L, {",
        "    __index = function(_, key)",
        "        if zhCN then return ZH[key] or key end",
        "        return key",
        "    end,",
        "})",
        "",
        "NS.L = L",
        "",
    ]
    return "\n".join(lines)


def wrap_file(text: str) -> str:
    for key in sorted(ZH, key=len, reverse=True):
        old = lua_str(key)
        new = "L[" + old + "]"
        if old not in text or text.count(old) == text.count(new):
            continue
        parts = text.split(old)
        rebuilt = parts[0]
        for seg in parts[1:]:
            rebuilt += (old if rebuilt.endswith("L[") else new) + seg
        text = rebuilt
    return text


def ensure_L_local(text: str) -> str:
    if "local L = NS.L" in text:
        return text
    anchor = "local ADDON_NAME, NS = ..."
    assert anchor in text, "未找到 NS 声明"
    return text.replace(anchor, anchor + "\nlocal L = NS.L", 1)


def patch_toc(text: str) -> str:
    lines = text.splitlines(keepends=True)
    if any("Locale.lua" in l for l in lines):
        return "".join(lines)
    insert_at = next((i for i, l in enumerate(lines) if l.strip() and not l.startswith("##")), len(lines))
    lines.insert(insert_at, "Locale.lua\n")
    return "".join(lines)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply-mirror", action="store_true", help="同时覆盖游戏镜像")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    generated = {"Locale.lua": gen_locale()}
    for fn in LUA_FILES:
        text = wrap_file((PRISTINE / fn).read_text(encoding="utf-8"))
        if "L[" in text:
            text = ensure_L_local(text)
        generated[fn] = text
    generated["MyCrafting.toc"] = patch_toc((PRISTINE / "MyCrafting.toc").read_text(encoding="utf-8"))

    if args.dry_run:
        for fn, content in generated.items():
            print(f"[DRY] {fn}: {len(content)} chars")
        return

    for fn, content in generated.items():
        p = REPO_PLUGIN / fn
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(content, encoding="utf-8", newline="\n")
    print(f"写入 {len(generated)} 文件到成果目录 {REPO_PLUGIN}")

    if args.apply_mirror:
        if not MIRROR.is_dir():
            print(f"[SKIP] 镜像目录不存在：{MIRROR}")
            return
        for fn, content in generated.items():
            (MIRROR / fn).write_text(content, encoding="utf-8", newline="\n")
        print(f"覆盖镜像 {MIRROR}")


if __name__ == "__main__":
    main()
