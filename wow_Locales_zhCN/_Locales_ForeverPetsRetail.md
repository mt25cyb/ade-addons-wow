# ForeverPetsRetail 本地化维护

> 类型：A-② 自建 RegisterLocale；基准版本：1.14.2。

## 机制

- `Locale.lua` 自建 `NS.RegisterLocale(loc, tbl)`，`NS.L` metatable 缺键回退 enUS。
- `Locale_zhCN.lua` 已在 TOC 第 33 行登记，加载清单无需改动。

## 当前状态

- 主档：`ForeverPetsRetail_zhCN.lua`，版本头 1.14.2 + 256 条。
- 上游 zhCN 仅 **176 键**，enUS **256 键**，缺 80 键（Tracker / 商店 / 商栈 / 商人 / 流通状态 / 宠物属性等后期功能）。
- 以上游 zhCN 176 条为底，按 enUS 行序补齐 80 条，并修正 3 条：
  - `btn_codex`「Pet Journal」→ **宠物手册**（`wow_dict term` confirmed）；
  - `src_legacy`「Legacy」→ **旧版**；
  - `msg_help` 补全 `vendors | source <名称> | unknown` 等新命令。
- diff_keys 256/256，缺失 0、多余 0；值相同 2 条为命令用法串（`/fpets alert`、`/fpets lang`），按踩坑 #9 保留。

## 术语与限制

- Pet Journal 宠物手册、Trading Post 商栈、Delve 地下堡、Pet battle 宠物对战。
- Black Market 黑市、Trading Card Game 集换式卡牌游戏、Class Hall 职业大厅、Recruit-A-Friend 好友招募（招募战友）。
- `AllTheThings`、`TomTom`、`/fpets ...` 命令保留原文。
- 上游 `Locale.lua` 的 `NS.Detail` 读取 `active.detail` 子表，但所有语言文件（含 enUS）都未定义该表，属上游机制空壳；短语详情回退英文是上游既有行为，不在本次补译范围。
- zhTW 同样缺 80 键，按用户裁决本次只做简体，未改繁体。

## 工具

- 工具登记：sync `ADDONS`、check_versions `HEADER_FILES`、diff_keys `ADDONS` 三处。
- 校验：占位符/转义门禁不一致 0；Lua 语法 OK；check_versions 1.14.2 MATCH；sync dry-run EQUAL。
