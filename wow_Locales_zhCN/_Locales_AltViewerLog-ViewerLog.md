# AltViewerLog / ViewerLog 两系本地化维护

> 类型：A 类自建注册表 + 1 个 E 类；基准：各插件 1.0.0。

## 范围

- 18 个目录中 14 个需处理：
  - AltViewerLog 系 6 个：核心 + Graph / GuildeLog / Inventory / Professions / Reput。
  - ViewerLog 系 7 个：核心 + Guild / Housing / Monnaie / Professions / Recette / Reminder。
  - ViewerLog_Reput 2 键为 E 类源码内嵌。
- 共 **516 键**。
- 无需独立语言包：ViewerLog_CharState / ViewerLog_Items（纯数据采集无文案）、ViewerLog_Tooltip（借核心 9 个 `TT_*`，已含在核心 89 键内）。

## 机制

- 两系统一为 A 类自建注册表：`ns.locales["enUS"] = { KEY = "value" }`（表构造、固定大写 key、值才是英文原文）。
- `frFR.lua` 定义 `L(key)` 查找函数并先加载；`enUS.lua` 后加载只填表。
- TOC 无条件同时加载 frFR 与 enUS，无 GetLocale 加载守卫；`GetLang()` 运行时按 `settings.lang` 或 `GetLocale()` 选表。
- 无缺键回退元表，回退靠 `or key` / `or "[TAG:KEY]"` 标记；**GuildeLog / Professions / Reput 的 zhCN 必须全量覆盖**，缺键会露出 `[GL:/PROF:/REPUT:KEY]`。

## 落地

- 每插件主档：`AltViewerLog/{插件}_zhCN.lua`，版本头 `-- <插件> 1.0.0 · zhCN 本地化（基准 enUS 1.0.0）` + `ns.locales["zhCN"] = {...}`。
- 同步至镜像 `<插件>/locales/Locales_zhCN.lua`；各 TOC 在 `Locales_enUS.lua` 后追加一行 `Locales_zhCN.lua`（A-① 加载清单改动，插件重装后需重打）。
- **ViewerLog_Reput（E 类）**：`ui/BlizzReputTooltip.lua:7-10` 内嵌 `local LOCALES = { frFR=..., enUS=... }`，加 `zhCN = { BEST_CHAR = "进度最高：", CHAR = "%s（%s）" }`；主档 `AltViewerLog/ViewerLog_Reput_zhCN.lua` 存 `--@@` 补丁段供重装后手动重打（2 键，未登记 TABLE_INJECT，因为该机制要求整块表替换，与本例「表内加一行」不符）。

## 工具与校验

- 13 个 A 类插件登记进 zhcn_sync `ADDONS`、zhcn_diff_keys `ADDONS`（`"enus_mode": "bare"`，bare 模式 enUS 路径须带 `z-ref_retail_Interface_AddOns/` 前缀）、zhcn_check_versions `HEADER_FILES`。
- 13 插件各 enUS = zhCN（160 / 24 / 20 / 104 / 22 / 37 / 89 / 1 / 33 / 2 / 10 / 6 / 8），缺失 0、多余 0。
- 28 个 Lua 文件语法通过；check_versions 全 MATCH；sync dry-run 全 EQUAL。
- 值相同项均为合理保留：Discord、Blizzard、命令前缀 `ViewerLog-Event` / `-Mail`、调试命令串、`THEME_HYBRID` / `THEME_BLIZZARD` 主题名、`GOLD_ABBR` 等。

## 术语

- Warband 战团、Housing 家宅、Expansion 资料片、Profession 专业、Renown 名望、Paragon 巅峰、Reagent 施法材料、Glyph 铭文。
- 职业名用官译（潜行者 / 死亡骑士 / 萨满祭司 / 恶魔猎手 / 唤魔师等）。
- 家宅木材名按游戏内物品名直译（铁木 / 奥莱巴木 / 寒风 / 影月 / 幽暗 / 龙牙 / 萨拉斯木材等）。
