# CooldownManagerCentered 本地化维护

> 类型：A-② AceLocale 覆盖层；基准版本：6.1.0。

## 机制

- 语言文件位置：`locales/zhCN.lua`（小写 `locales/`）；根目录 `local.xml` 已登记，无需改动。
- enUS 通过 `NewLocale(..., "enUS", true)` 作为默认表；zhCN 为覆盖层，缺 key 回退 enUS。

## 当前状态

- 主档：`CooldownManagerCentered_zhCN.lua`，版本头 6.1.0，同步至镜像 `locales/zhCN.lua`。
- **527 键齐平**，缺失 0、多余 0。
- 同值保留 1 条：`Slug`（自定义字体 flag 名，各语言版本均同值）。
- 译文底子为社区汉化（基于 5.12.1，510 条），沿用其半角标点、`%s` 紧贴中文的风格，未做全局标点重排。

## 术语与新增

- 5.12.2 新增 5 条：编辑模式锚定 / 暴雪可见性设置冲突提示（`core/anchoring.lua` + `modules/visibility.lua`），均为 `%s` 格式串；`HUD_EDIT_MODE_MENU` 用官译「编辑模式」，色码结构保留。
- 6.0.0 新增 12 条：追踪器汇总文案（`Tracked spells & items`、`Assigned auras: %d`、`Buff Container %d`、`%d custom` 等）+ 德鲁伊形态隐藏（`Hide in Form` / `Hide out of Form` / `Hide in %s`，`%s` 为形态名，`druidForms.lua`）。
- 2026-11-26：`Hide Pandemic Glow` 由「隐藏刷新窗口发光」改为「隐藏恶疾发光」；Pandemic 官译为「恶疾」（Forever 服技能 spellID=427712）。

## 变更记录

- 2026-12-07：镜像 6.0.0 → 6.0.1，zhCN 被覆盖，527=527 不变，回同步并 bump 版本头。
- 2026-12-12：镜像 6.0.1 → 6.1.0，zhCN 再被覆盖；上游 `CHANGELOG.md:3-13` 为 WilduEditModeLib v3、布局/战斗处理与重构兼容更新，未见新增文案；527=527，主档版本头 bump 至 6.1.0 并回同步。复查 check_versions MATCH、dry-run EQUAL、diff_keys 仍 527/527 零缺失。
