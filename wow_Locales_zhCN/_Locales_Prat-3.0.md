# Prat-3.0 本地化维护

> 类型：A-② `PRAT_L` 全局共享表；基准版本：3.9.119。

## 机制

- `locales/enUS.lua` 建立 `local L = {}` 并挂 `PRAT_L` 全局表；其余语言文件使用 GetLocale 守卫 + 同表覆盖。
- `locales/includes.xml` 负责分发；上游 zhCN 为社区汉化底子（约 60.5KB），enUS 约 70.9KB。

## 当前状态

- 主档：`Prat-3.0_zhCN.lua`，在镜像 zhCN 基础上补齐 **119 条**，删除 1 条无源码调用的死条目。
- enUS 985 / zhCN 986，缺失 0；多余 1 条 `Substitutions/current-prompt` 是活翻译（`Substitutions.lua:94` 直接调用，enUS 跨行取值导致 diff 误判）。
- 同值保留 5 条：`prat`、`AltNames/.*[Aa]lts?$`、`AltNames/.*[Tt]wink.*$`、`CustomFilters/<string>`、`TellTarget//tt`。

## 术语与例外

- alt 马甲、main 本尊、Scrollback 回卷；模块名译中文（侧边标签/链接信息图标/提及/新人聊天/调试模块）。
- 时间戳格式串沿用「时:分 上午(12-小时)」；真实格式在 `DATE_FORMATS` 的 key 中，已核对 `Timestamps.lua:42-48`。
- Guide 导师、Newcomer 新人。

## 变更记录

- 2026-11-17：首次补齐 119 条并删 1 条死条目。
- 2026-11-26：升级 3.9.118，补 4 条新增键，并补完 `Substitutions/current-prompt` 尾部未译文本。
- 2026-11-30：升级 3.9.119，enUS 键集合未变；镜像重装仅剩 864 键，直接回同步主档 986 键，版本头 bump 至 3.9.119。
- 工具链：diff_keys、sync、check_versions；落点 `Prat-3.0/locales/zhCN.lua`；版本 3.9.119 MATCH。
