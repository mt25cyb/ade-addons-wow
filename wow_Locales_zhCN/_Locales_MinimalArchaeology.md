# MinimalArchaeology 本地化维护

> 类型：A-① AceLocale；基准版本：12.1.5。

## 机制

- 语言文件位置：`addon/locales/ZhCN.lua`（**首字母大写**，作者命名如此）。
- `Locales.xml` 已登记加载，无需改动。
- 另一个 `addon/locales/DigSiteLocales/ZhCN.lua`（挖掘场地名）作者已提供且完整，**无需维护**。

## 当前状态

- 主档：`MinimalArchaeology_zhCN.lua`，同步至镜像 `addon/locales/ZhCN.lua`。
- 原有 13 处 `--[[Translation missing --]]`（值仍英文）已全部填充，并移除缺失标记。
- 主文件 **322 键**与 enUS 齐平，占位符一致。

## 变更记录

- 2026-11-24：镜像 12.1.2 → 12.1.3，键集合不变（322=322，缺失 0），仅版本头 bump。
- 2026-12-07：镜像 12.1.3 → 12.1.5，键集合不变（322=322，缺失 0），zhCN 被上游覆盖后已回同步，版本头 bump 至 12.1.5。
