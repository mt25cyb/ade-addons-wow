# MouseoverActionSettings 本地化维护

> 类型：A-①；原 zhCN 为空壳，全量自译；TOC 无版本号。

## 机制

- 语言文件位置：`Locales/zhCN.lua`；根目录 `locales.xml` 已登记，无需改动。
- A 类；`local addonName = ...` 取模块名。
- 原 zhCN 为纯空壳（0 条译文）。

## 当前状态

- 主档：`MouseoverActionSettings_zhCN.lua`，全量自译 **188 键**，同步至镜像 `Locales/zhCN.lua`。
- enUS 的 `create_module_info_field` 等值使用 `\124cFF..\124r`（`\124` = `|`），已按约定转为常规 `|cFF..|r`。
- `HUD` 保留不译；部分 `*_update_desc` 键 enUS 本身为空串，照留空。
- 该插件 TOC **没有 `## Version:`**，版本头按特殊写法登记。

## 变更记录

- 2026-11-30：镜像 zhCN 被上游重装成 5 行空壳；补译新增 4 键（`DamageMeter`、`weapon_drawn_update_delay_timer_name/name/desc`）后回同步，188/188 齐平。
- 2026-12-07：TOC 仍无版本号，镜像 zhCN 再次被覆盖；188/188 键集合不变，已回同步主档。
