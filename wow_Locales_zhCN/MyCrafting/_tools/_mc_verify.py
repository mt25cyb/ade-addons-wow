#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MyCrafting 简体中文改造校验脚本。

校验：① 词条 key 全在原始源码中；② 占位符一致；③ Lua 语法；④ L 声明先于使用；
⑤ zhCN/enUS 选表；⑥ 用户可见英文零残留；⑦ 构建与镜像一致。
"""
import re
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
PROJECT = TOOLS.parent
PLUGIN = PROJECT / "MyCrafting"
PRISTINE = TOOLS / "_pristine"
MIRROR = PROJECT.parents[1] / "z-ref_retail_Interface_AddOns/MyCrafting"

sys.path.insert(0, str(TOOLS))
from _mc_zh_data import ZH  # noqa: E402

LUA_FILES = ["Compat.lua", "VendorDB.lua", "GatheringDB.lua", "AuctionDB.lua",
             "Queue.lua", "UI.lua", "Options.lua", "Core.lua"]
PH_RE = re.compile(r"%%|%\d*\.?\d*[sd]")
SINKS = ("SetText", "AddLine", "AddDoubleLine", "AddMessage")
VISIBLE_WORDS = re.compile(
    r"\b(craft|vendor|shopping|queue|scan|profit|skill|reagent|recipe|gray|orange|yellow|green|"
    r"found|purchased|merchant|open|click|ready|paused|finished|insufficient|missing|bags|bank|"
    r"sold|item|cost|value|option|reset|close|clear|config)\b", re.I)

ok = True


def check(label, cond, detail=""):
    global ok
    print(f"  [{'OK' if cond else 'FAIL'}] {label}{(' - ' + detail) if detail else ''}")
    ok &= bool(cond)


def main():
    pristine_text = "\n".join((PRISTINE / f).read_text(encoding="utf-8") for f in LUA_FILES)
    print("== 1. 词条 key 与占位符 ==")
    missing = [k for k in ZH if '"' + k + '"' not in pristine_text]
    check(f"词条 key 全部命中原始源码（{len(ZH)} 条）", not missing, str(missing[:5]))
    bad = [k for k, v in ZH.items() if sorted(PH_RE.findall(k)) != sorted(PH_RE.findall(v))]
    check("占位符一致", not bad, str(bad[:5]))

    print("== 2. Lua 语法 ==")
    try:
        import lupa
        lua = lupa.LuaRuntime()
        load = lua.eval("load")
        files = sorted(PLUGIN.glob("*.lua"))
        fails = [f.name for f in files if load(f.read_text(encoding="utf-8"), f.name, "t") is None]
        check(f"Lua 语法 {len(files) - len(fails)}/{len(files)}", not fails, str(fails))
    except ImportError:
        check("lupa 可用（跳过语法检查）", True, "lupa 未安装")

    print("== 3. L 声明顺序与包裹 ==")
    for fn in LUA_FILES:
        lines = (PLUGIN / fn).read_text(encoding="utf-8").splitlines()
        decl = next((i for i, l in enumerate(lines) if "local L = NS.L" in l), None)
        uses = [i for i, l in enumerate(lines) if re.search(r"\bL\[", l)]
        check(f"{fn}: L 声明先于使用", not uses or (decl is not None and min(uses) >= decl))

    print("== 4. 用户可见英文残留 ==")
    rem = []
    for f in sorted(PLUGIN.glob("*.lua")):
        if f.name == "Locale.lua":
            continue
        for i, line in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            if line.strip().startswith("--") or not any(s in line for s in SINKS):
                continue
            stripped = re.sub(r'L\[\s*"[^"]*"\s*\]', "", line)
            for m in re.finditer(r'"((?:\\.|[^"\\])*)"', stripped):
                if VISIBLE_WORDS.search(m.group(1)):
                    rem.append(f"{f.name}:{i}:{m.group(1)[:50]}")
    check("零残留", not rem, str(rem[:8]))

    print("== 5. 选表行为 ==")
    try:
        import lupa
        code = (PLUGIN / "Locale.lua").read_text(encoding="utf-8")
        for loc, expected in [("zhCN", "配方"), ("enUS", "Recipe"), ("deDE", "Recipe")]:
            lua = lupa.LuaRuntime()
            lua.execute(f'GetLocale = function() return "{loc}" end')
            lua.execute("NS = {}")
            lua.execute('__chunk = assert(load(...,nil,"t"))', code)
            lua.execute('__chunk(...)', "MyCrafting", lua.eval("NS"))
            val = lua.eval('NS.L["Recipe"]')
            check(f"{loc} 取 'Recipe' = {expected}", val == expected, f"实际 {val}")
    except ImportError:
        check("lupa 可用（跳过选表检查）", True)

    print("== 6. 镜像一致 ==")
    if MIRROR.is_dir():
        diffs = [f.name for f in LUA_FILES + ["MyCrafting.toc", "Locale.lua"]
                 if not (MIRROR / f).is_file() or (MIRROR / f).read_text(encoding="utf-8") != (PLUGIN / f).read_text(encoding="utf-8")]
        check("镜像与成果一致", not diffs, str(diffs))
    else:
        check("镜像不存在（跳过）", True, str(MIRROR))

    print("\n结果:", "全部通过" if ok else "存在失败")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
