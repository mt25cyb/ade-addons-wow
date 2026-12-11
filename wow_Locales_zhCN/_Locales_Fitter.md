# Fitter 本地化维护

> 类型：A-② 覆盖层；基准版本：2.13.0。

## 机制

- `Locales/Localization.lua` 建立 `ns.L`，`__index` 缺键回退返回 key。
- `Locales/enUS.lua` 是**字符串清单表**（`local strings = {...}`，权威 key 清单），各语种文件按 key 覆盖。
- TOC 已登记 `Locales\zhCN.lua`，清单无需改动。

## 当前状态

- 主档：`Fitter_zhCN.lua`，**403 键**。
- 2.12.2 上游把 `Localization/` 改名为 `Locales/`，zhCN 落点变为 `Locales\zhCN.lua`。
- enUS 基准为清单型，`zhcn_diff_keys.py` 使用 `enus_mode="list"` 登记。
- 当前镜像已无 `Fitter/` 目录，sync 报 `UNINSTALLED`；主档保留备查，重装后按既有流程恢复同步。

## 术语与格式

- `座骑` → `坐骑`（官方用字）；favorite 系 → 最爱。
- `Astral Recall` 星界回溯、`Nazjatar` 纳沙塔尔、`G-99 Breakneck` G-99疾飙飞车、`Undermine` 安德麦、`Zen Flight` 禅意飞行。
- 修饰键 `Alt` / `Ctrl` / `Shift` 保留英文同值。
- 格式约定：**每行一个 key**（`["key"] = "value",`），不合并多条到同一行。
- 节日名取官方日历用词：新年节、爱就在空中、贵族花园节、儿童周、仲夏火焰节、美酒节、万圣节、亡者节、朝圣者的恩赐、冬幕节、暗月马戏团、魔兽世界周年庆。

## 变更记录

- 2.12.2：对照 enUS 399 条补齐 95 条，删除 7 条失效 key，399=399。
- 2.12.3：纯 bugfix，enUS 399=399，版本头 bump 与同步。
- 2.13.0：新增 4 条「坐下（Sit）」活动词条，403=403，版本头 bump 与同步。
- 2026-11-30：镜像目录删除，`UNINSTALLED`，本次不处理。
