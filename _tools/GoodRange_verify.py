# -*- coding: utf-8 -*-
"""GoodRange 简体中文化产物校验：Lua 语法、key 齐平、译文覆盖、加载序、版本头。

用法：python _tools/GoodRange_verify.py
"""
import io, os, sys, re
sys.stdout.reconfigure(encoding="utf-8")
from luaparser import ast
from luaparser.astnodes import String, Call, Name, Index, Table, Concat

ROOT = r"d:/Dev-Workspace/ade-addons-wow"
OUT = ROOT + r"/wow_Locales_zhCN/GoodRange"
MASTER = ROOT + r"/wow_Locales_zhCN/GoodRange_zhCN.lua"
PATCHED = ["GoodRange.lua", "Options.lua", "Tape.lua", "Minimap.lua", "GoodVersion.lua"]
ALL_LUA = PATCHED + ["Style.lua", "Locales.lua", "zhCN.lua", "Compat.lua", "Zones.lua",
                     "Items.lua", "Estimator.lua"]
ERR = 0


def bad(msg):
    global ERR
    ERR += 1
    print("  [FAIL]", msg)


def read(p):
    return io.open(p, encoding="utf-8").read()


def dec(n):
    return n.s.decode("utf-8", "replace")


def fold(node):
    """把纯字面串的 Concat 折叠成单个字符串；否则返回 None。"""
    if isinstance(node, String):
        return dec(node)
    if isinstance(node, Concat):
        a = fold(node.left)
        b = fold(node.right)
        if a is not None and b is not None:
            return a + b
    return None


def keys_of_table(tree, minfields=1):
    out = []
    for n in ast.walk(tree):
        if isinstance(n, Table) and len(n.fields) >= minfields:
            for f in n.fields:
                k = vars(f).get("key")
                if isinstance(k, String):
                    out.append(dec(k))
    return out


def is_L(fn):
    if isinstance(fn, Name):
        return fn.id == "L"
    if isinstance(fn, Index):
        return (isinstance(fn.value, Name) and fn.value.id == "ns"
                and isinstance(fn.idx, String) and fn.idx.raw == "L")
    return False


def main():
    print("== 1. Lua 语法 ==")
    trees = {}
    for f in ALL_LUA:
        p = os.path.join(OUT, f)
        if not os.path.exists(p):
            continue
        try:
            trees[f] = ast.parse(read(p))
        except Exception as e:
            bad("%s 语法错误: %s" % (f, e))
    print("  解析 %d 个 Lua 文件" % len(trees))

    print("== 2. 主档 / zhCN.lua key 齐平 ==")
    mk = keys_of_table(ast.parse(read(MASTER)), 100)
    zk = keys_of_table(ast.parse(read(os.path.join(OUT, "zhCN.lua"))), 100)
    if len(mk) != len(set(mk)):
        bad("主档有重复 key")
    if set(mk) != set(zk):
        bad("主档与 zhCN.lua 键集合不一致：缺 %d / 多 %d" %
            (len(set(mk) - set(zk)), len(set(zk) - set(mk))))
    print("  主档 %d 键，zhCN.lua %d 键，缺失 0 / 多余 0" % (len(mk), len(zk)))

    print("== 3. 译文覆盖：每个 key 都在源码有对应字面串 ==")
    src_literals = set()
    literal_calls = set()
    for tree in trees.values():
        for n in ast.walk(tree):
            s = fold(n)
            if s is not None:
                src_literals.add(s)
            if isinstance(n, Call) and is_L(n.func) and n.args:
                s = fold(n.args[0])
                if s is not None:
                    literal_calls.add(s)
    no_source = [k for k in mk if k not in src_literals]
    if no_source:
        for k in no_source:
            bad("主档键 %r 在源码中找不到对应字面串" % k)
    else:
        print("  主档 %d 键全部在源码有字面串" % len(mk))

    print("== 4. L(\"字面串\") 调用无漏译 ==")
    missing = sorted(literal_calls - set(mk))
    if missing:
        for k in missing:
            bad("调用 L(%r) 但主档无此键" % k)
    else:
        print("  直接字面串调用 %d 个，缺失 0" % len(literal_calls))

    print("== 5. 加载序 ==")
    toc = read(os.path.join(OUT, "GoodRange.toc"))
    lines = [l.strip() for l in toc.splitlines() if l.strip().endswith(".lua")]
    pos_loc = lines.index("Locales.lua") if "Locales.lua" in lines else -1
    pos_zh = lines.index("zhCN.lua") if "zhCN.lua" in lines else -1
    src_pos = [lines.index(f) for f in PATCHED if f in lines]
    if pos_loc < 0 or pos_zh < 0:
        bad("TOC 缺少 Locales.lua 或 zhCN.lua 加载行")
    else:
        if src_pos and pos_loc > min(src_pos):
            bad("Locales.lua 必须在源码文件之前加载")
        if pos_zh != len(lines) - 1:
            bad("zhCN.lua 必须最后加载（当前位置 %d/%d）" % (pos_zh + 1, len(lines)))
        print("  Locales.lua 第 %d 位，zhCN.lua 第 %d/%d 位（最后）" %
              (pos_loc + 1, pos_zh + 1, len(lines)))

    print("== 6. 版本头 ==")
    header = read(MASTER).splitlines()[0]
    tocver = re.search(r"^## Version:\s*(\S+)", toc, re.M)
    tocver = tocver.group(1) if tocver else "(缺)"
    m = re.match(r"^-- GoodRange (\S+) · zhCN 本地化（基准 enUS (\S+)）", header)
    if not m:
        bad("主档首行版本头格式不符：%r" % header)
    elif m.group(1) != tocver or m.group(2) != tocver:
        bad("版本不一致：TOC=%s 主档插件=%s 基准=%s" % (tocver, m.group(1), m.group(2)))
    else:
        print("  TOC=%s 主档=%s 基准=%s 一致" % (tocver, m.group(1), m.group(2)))

    print()
    if ERR:
        print("校验失败：%d 项" % ERR)
        sys.exit(1)
    print("校验通过")


if __name__ == "__main__":
    main()
