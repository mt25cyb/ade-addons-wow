#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Kemayo HandyNotes 子项目统一校验。"""
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

from luaparser import ast

import _kemayo_extract as kx

ROOT = Path(__file__).resolve().parents[3]
SUB = ROOT / "wow_Locales_zhCN/Kemayo_HandyNotes"
MASTER = SUB / "master"
PLUGINS = SUB / "plugins"
KEYS = MASTER / "keys"
HASH_FILE = MASTER / "source-hashes.txt"

FAMILIES = kx.FAMILIES
ENTRY = re.compile(r'^\s*\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)",\s*$')
ACE = re.compile(r'^L\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)"\s*$')
PLACE = re.compile(r"%(?:\d+\$)?[sd]")


def parse_entries(path):
    out = []
    for line in path.read_text(encoding="utf-8").splitlines():
        m = ENTRY.match(line) or ACE.match(line)
        if m:
            out.append((kx.unescape(m.group(1)), kx.unescape(m.group(2))))
    return out


def marker_sig(s):
    return Counter((m.group(1), m.group(2)) for m in kx.TOKEN.finditer(s))


def expect_keys(addon):
    data = json.loads((KEYS / (addon + ".enUS.json")).read_text(encoding="utf-8"))
    return list(dict.fromkeys(data["notes"] + data.get("groups", []) + data.get("dynamic", [])))


def check_source_hashes(errors):
    if not HASH_FILE.exists():
        errors.append("缺少源码哈希基线")
        return
    actual = []
    for line in sorted(HASH_FILE.read_text(encoding="utf-8").splitlines()):
        h, rel = line.split("  ", 1)
        tag, _, rest = rel.partition("/")
        if tag not in ("mirror", "snapshot"):
            errors.append(f"哈希基线来源标记无效: {rel}")
            continue
        addon, _, sub = rest.partition("/")
        base = kx.MIRROR if tag == "mirror" else kx.SRC
        f = base / addon / sub
        if not f.exists():
            errors.append(f"源码缺失: {rel}")
            continue
        now = hashlib.sha256(f.read_bytes()).hexdigest()
        if now != h:
            # 镜像已同步我方成果时放行；其他差异一律视为上游变更。
            built = PLUGINS / addon / sub
            if tag != "mirror" or not built.exists() or built.read_bytes() != f.read_bytes():
                errors.append(f"源码被改动: {rel}")
        actual.append(rel)
    if len(actual) < 400:
        errors.append(f"哈希基线条目过少: {len(actual)}")


def check_master(addon, locale, errors):
    path = MASTER / addon / (locale + ".lua")
    if not path.exists():
        errors.append(f"{addon}/{locale}: 主档缺失")
        return
    try:
        ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        errors.append(f"{addon}/{locale}: Lua 语法错误 {exc}")
        return
    entries = parse_entries(path)
    got = [k for k, _ in entries]
    exp = expect_keys(addon)
    if got != exp:
        errors.append(f"{addon}/{locale}: 键序不一致 {len(got)}/{len(exp)}")
    for key, text in entries:
        if not text:
            errors.append(f"{addon}/{locale}: 空译文 {key[:60]!r}")
            continue
        if marker_sig(key) != marker_sig(text):
            errors.append(f"{addon}/{locale}: 标记不一致 {key[:60]!r}")
        if sorted(PLACE.findall(key)) != sorted(PLACE.findall(text)):
            errors.append(f"{addon}/{locale}: 占位符不一致 {key[:60]!r}")


def check_interface(errors):
    interface = json.loads((KEYS / "interface.enUS.json").read_text(encoding="utf-8"))
    for locale in ("zhCN", "zhTW"):
        path = MASTER / "interface" / (locale + ".lua")
        if not path.exists():
            errors.append(f"interface/{locale}: 主档缺失")
            continue
        ast.parse(path.read_text(encoding="utf-8"))
        entries = parse_entries(path)
        if [k for k, _ in entries] != interface:
            errors.append(f"interface/{locale}: 键序不一致")
        for key, text in entries:
            if not text:
                errors.append(f"interface/{locale}: 空译文 {key[:60]!r}")
            if sorted(PLACE.findall(key)) != sorted(PLACE.findall(text)):
                errors.append(f"interface/{locale}: 占位符不一致 {key[:60]!r}")


def check_plugin(addon, errors):
    family = FAMILIES[addon]
    dest = PLUGINS / addon
    if not dest.is_dir():
        errors.append(f"{addon}: 成果目录缺失")
        return
    dynamic = json.loads((KEYS / (addon + ".enUS.json")).read_text(encoding="utf-8")).get("dynamic", [])
    all_text = "\n".join(f.read_text(encoding="utf-8", errors="replace") for f in dest.rglob("*.lua"))
    for key in dynamic:
        if "L[" + kx.lua_quote(key) + "]" not in all_text:
            errors.append(f"{addon}: 动态文本未包裹 {key[:60]!r}")
    for f in dest.rglob("*.lua"):
        text = f.read_text(encoding="utf-8", errors="replace")
        try:
            ast.parse(text)
        except Exception as exc:
            errors.append(f"{addon}: Lua 语法错误 {f.relative_to(dest)}: {exc}")
        if re.search(r"(?<![\w.])GLYPHS(?![\w])", text):
            errors.append(f"{addon}: {f.relative_to(dest)} 仍有裸 GLYPHS 全局文本")
        if re.search(r"(?<![\w.])BAG_FILTER_JUNK(?![\w])", text):
            errors.append(f"{addon}: {f.relative_to(dest)} 仍有裸 BAG_FILTER_JUNK 全局文本")
        if "L[L[" in text:
            errors.append(f"{addon}: {f.relative_to(dest)} 存在重复包裹 L[L[...]")

    toc = dest / (addon + ".toc")
    if not toc.exists():
        errors.append(f"{addon}: TOC 缺失")
    else:
        text = toc.read_text(encoding="utf-8")
        for locale in ("zhCN.lua", "zhTW.lua"):
            if locale not in text:
                errors.append(f"{addon}: TOC 未登记 {locale}")

    for locale in ("zhCN.lua", "zhTW.lua"):
        if not (dest / "locale" / locale).exists():
            errors.append(f"{addon}: 缺少 locale/{locale}")
        if not (dest / "handler/locale" / locale).exists():
            errors.append(f"{addon}: 缺少 handler/locale/{locale}")

    xml = (dest / "handler/handler.xml").read_text(encoding="utf-8")
    for locale in ("zhCN.lua", "zhTW.lua"):
        if locale not in xml:
            errors.append(f"{addon}: handler.xml 未登记 {locale}")

    for f in (dest / "handler").rglob("*.lua"):
        rel = f.relative_to(dest / "handler").as_posix()
        if rel.startswith("locale/") or f.name in {"locale.lua", "localedump.lua"}:
            continue
        text = f.read_text(encoding="utf-8")
        if re.search(r"\bL\[", text) and "local L = ns.L" not in text:
            errors.append(f"{addon}: {rel} 使用 L[...] 但缺少 local L = ns.L")
        if re.search(r"(?<![\w.])GROUP(?![\w])", text):
            errors.append(f"{addon}: {rel} 仍有裸 GROUP 全局文本")

    if family == "NATIVE":
        if not (dest / "handler/systems/locale.lua").exists():
            errors.append(f"{addon}: 官方原生 handler 缺少 systems/locale.lua")
        if not (dest / "handler/localedump.lua").exists():
            errors.append(f"{addon}: 官方原生 handler 缺少 localedump.lua")
        fmt = (dest / "handler/systems/formatting.lua").read_text(encoding="utf-8")
        if "local raw = ns.translate(s)" not in fmt:
            errors.append(f"{addon}: formatting.lua 缺少原文直查")
        if "ns.translation_key" not in fmt:
            errors.append(f"{addon}: formatting.lua 缺少翻译钩子")
    else:
        if not (dest / "handler/locale.lua").exists():
            errors.append(f"{addon}: 缺少 handler/locale.lua")
        if "ns.translation_key" not in (dest / "handler/formatting.lua").read_text(encoding="utf-8"):
            errors.append(f"{addon}: formatting.lua 缺少翻译钩子")
        if "localedump.lua" not in xml:
            errors.append(f"{addon}: handler.xml 未登记 localedump.lua")
        if '<Script file="locale.lua"/>' not in xml:
            errors.append(f"{addon}: handler.xml 未登记 locale.lua")


def main():
    errors = []
    check_source_hashes(errors)
    check_interface(errors)
    for addon in sorted(FAMILIES):
        for locale in ("zhCN", "zhTW"):
            check_master(addon, locale, errors)
        check_plugin(addon, errors)
    if errors:
        print(f"校验失败：{len(errors)} 项")
        for e in errors[:100]:
            print(" -", e)
        raise SystemExit(1)
    print(f"校验通过：{len(FAMILIES)} 个插件，简繁主档齐平，成果目录完整，Lua 语法全部通过")


if __name__ == "__main__":
    main()
