# ItemEra 本地化维护

> 类型：A-② AceLocale；基准版本：3.2.1。

## 机制

- `Locales/enUS.lua` 为默认表（`NewLocale(..., "enUS", true, true)`）。
- `locales.xml:2-10` 逐语言加载，`zhCN.lua` 已在第 8 行登记；功能代码用 `GetLocale(addonName)` 取表。

## 当前状态

- 主档：`ItemEra_zhCN.lua`，版本头 3.2.1。
- **102 / 102**，缺失 0、多余 0。
- 早期从社区译文补全 95 键（原 82 → 95）；术语统一为「资料片」（原「扩展」），资料片名采用项目词典官方译名；`Forever` 按既有口径统一为「无限」。
- 缺键曾影响 `Utils.lua:21-34` 的 12 个资料片名工具提示与 `Settings.lua:89-94` 的单资料片客户端提示，均已补齐。

## 3.2.1 新增

- enUS 由 95 → **102 键**，新增「职业法术施法材料」功能。
- 已自译 7 条：`SPELL_REAGENT` tooltip 金色标签 + 6 条设置页文案（分组与 3 个开关的名称/说明）。
- 语境：某类物品被职业法术消耗，游戏既不标为施法材料也不标为杂物，例如萨满水上行走消耗鱼油、重生消耗重生十字章。

## 术语与保留项

- `Reagent` → 施法材料；`Ankh of Reincarnation` → 重生十字章（均 `wow_dict confirmed`）。
- `Water Walking` 水上行走、`Fish Oil` 鱼油：按工作流查证 Wowhead CN `spell=546`、`item=17058`，并交叉印证繁体页与简体数据库；三条已入 `wow_dict`。
- 插件名 `ItemEra`、第三方名 `Baganator` / `Bagnon` / `Discord`、API 名 `C_Item.GetItemInfo`、命令 `/reload`、颜色码与多行文本结构保留。

## 变更记录

- 2026-12-07：3.1.0 → 3.1.1，纯数据/代码更新，文案无新增，版本头 bump 并回同步。
- 2026-12-09：3.1.1 → 3.1.2（数据周同步）、3.1.2 → 3.1.3（Baganator 下拉框锚点 bugfix），均无文案新增，95 键不变。
- 2026-12-09 稍后：3.1.3 → 3.2.1，引入职业法术施法材料功能，enUS 95 → 102，补齐 7 条并回同步。
