# adeAchDateFormat 开发计划（ADE v7.2 / v7-r002）

> 制定：2026-12-08　状态：**b002 新增小地图设置入口（v7-r002-b002），待进游戏复验**
> 源码基线：`_backup/ADEv6-2026-12-01/adeAchDateFormat/`（v6.5-r007，**只读**）。
> 共享代码权威：`!adeUtilKit/`。规范：`_docs/ADE-v7.2-CodeStyle-Convention.md`。
> 铁律：基于真实代码与文档、不臆造 API、不兜底；过程信息简体中文。

## 〇、目标

把 v6 `adeAchDateFormat` 完整复制到工作区顶层 `adeAchDateFormat/`，保留成就日期格式化的**全部业务行为**（暴雪原生成就 UI + Krowi_AchievementFilter + Prat 三个扩展、原有两个设置页分组），只按 v7.2 改造代码组织：去掉 `ade_UIKit` 硬依赖，共享能力改为宿主 `Libs\adeUtilKit\` 内置碎片，`Libs\embeds.xml` 逐行按需加载，TOC 只写 `Libs\embeds.xml` 一行。

**用户已确认（2026-12-08）**：完整保留全部外部扩展与原有设置页分组。

## 一、保留项（迁移时不得改名，避免用户设置丢失）

| 项 | v6 原值 | 证据 |
|---|---|---|
| 内部全局 | `_G.adeAchDateFormat`（文件内局部变量名 `ADF`） | `Core.lua:4-5`，全部文件统一 `local ADF = _G.adeAchDateFormat` |
| 存档变量 | `adeAchDateFormatDB` | `adeAchDateFormat.toc:12`、`Core.lua:41-42` |
| 存档结构 | `db.settings.*`（已是 v7.2 要求的结构，无需迁移） | `Core.lua:43`、`InitDB.lua:2` |
| 默认值权威源 | `ADF.DEFAULTS.settings`，在 `InitDB.lua:6-16` | `Core.lua:45-51` |
| 设置页分组 | `format` / `scope` 两组 | `Options.lua:116-119` |

注意：`enablePrat` 默认值为 `true`（`InitDB.lua:15`），虽有两处注释称"默认关"，**以代码为准**，移植不改此值。

## 二、库依赖映射（v6 → v7.2 碎片）

| v6 `ade_UIKit` API（调用点） | v7.2 替代 | 依据 |
|---|---|---|
| `GetBlizzOptionsFrame("ade_UIKit", true)`（`Core.lua:9`、`Options.lua:6,9`） | 删除，直接用本地 `ADF` 表 | v7.2 无集中式库对象 |
| `GetAddonMeta`（`Core.lua:12`） | `ns.Metadata.Title(addonName)` | `!adeUtilKit/Metadata.lua` |
| `ColorHex`（`Core.lua:15`） | `ns.ColorHex`（`Color.lua`） | `!adeUtilKit/Color.lua` |
| `GetPath` / `SetPath`（`Core.lua:22,27,32,37`） | `S.ReadPath` / `S.WritePath` | `!adeUtilKit/SettingsUI/Path.lua:9,18` |
| `DB.MergeDefaults`（`Core.lua:46,60`） | `ns.MergeDefaults` | `!adeUtilKit/MergeDefaults.lua` |
| `DB.DeepCopy`（`Options.lua:98`） | `ns.DeepCopy` | `!adeUtilKit/Function/DeepCopy.lua` |
| `IsAddOnLoaded`（`Options.lua:52,57`） | `C_AddOns.IsAddOnLoaded` | 原生 API |
| `RegisterTab` + tab:Refresh/Toggle（`Options.lua:113,146,155`） | `S.Window.Create` + `win:Refresh/Toggle` | `!adeUtilKit/SettingsUI/Window.lua:22,47,65` |
| `RegisterOptionsStub`（`Options.lua:128`） | 删除；v7.2 设置窗由 `/aadf` 直接打开 | v7.2 公约 §三.5 |
| `DATE_CUSTOM_DEFAULT` / `DatePresetFormat` / `FormatDate`（`Format.lua:15,17-18,42,52`） | **新建碎片** `Function/DateFormat.lua`，提供同签名 API，并回流顶层 `!adeUtilKit/` | v6 库源码 `Function/Format.lua:14-91`（只读） |

## 三、内置碎片清单（`Libs/embeds.xml` 按依赖顺序）

`Locale.lua` → `Color.lua` → `MergeDefaults.lua` → `Metadata.lua` → `Function/DeepCopy.lua` → `Function/DateFormat.lua` → `SettingsUI/Constants.lua` → `SettingsUI/Path.lua` → `SettingsUI/Label.lua` → `SettingsUI/Row.lua` → `SettingsUI/Section.lua` → `SettingsUI/FrameShell.lua` → `SettingsUI/ScrollContent.lua` → `SettingsUI/TabBar.lua` → `SettingsUI/Window.lua` → `SettingsUI/Format.lua` → `Widgets/Checkbox.lua` → `Widgets/Dropdown.lua` → `Widgets/TextEdit.lua` → `Widgets/Button.lua`

所有碎片顶部的 `local ns = _G.ADE_TimePanel or {}` 必须改为 `_G.adeAchDateFormat or {}`（v7.2 公约 §二）。

## 四、宿主改造点

1. **Locales 三文件**：由 `L.KEY = "..."` 改为 `ADF.Locale.Register("enUS"/"zhCN"/"zhTW", { KEY = "...", ... })`，删 `GetLocale()` 守卫（由 `Locale.Pick()` 统一判定）。依据 v7.2 公约 §三.7。
2. **InitDB.lua**：末尾加 `ADF.L = ADF.Locale.Pick()`；`ADF.DEFAULTS` 原样保留。
3. **Core.lua**：按第二节映射替换库调用；修复 `Core.lua:114,116` 引用 `L.MSG_RESET` / `L.CMD_HELP` 但缺少 `local L = ADF.L` 的既有缺陷。
4. **Format.lua**：`ADF.UIKit.DATE_*` → `ADF.DateFormat.*`；`lib.FormatDate` → `ADF.DateFormat.FormatDate`；中文 tooltip 正则逻辑原样保留。
5. **NativeHooks.lua / Ext_Krowi_AF.lua / Ext_Prat.lua**：业务 hook 与 `RegisterRefresh` 回调机制原样保留，仅确认无残留库 API 调用。
6. **Options.lua**：`lib.RegisterTab` 的声明式 spec 改为 `S.Window.Create({ name, addonName, pages = {{key="format"},{key="scope"}}, initialPage="format", onPageChange })`；控件映射 `note→S.Note`、`select→S.Dropdown`、`toggle→S.Checkbox`、`input→S.TextEdit`；`get/set/default` 契约改走 `S.ReadPath/S.WritePath`；保留 `changedCount` / `resetSection` 等价逻辑（用 `ns.DeepCopy`）。
7. **TOC**：`## Version: v7-r002-b001`、`## Author: ADE 阿德`（已是）、删 `## Dependencies: ade_UIKit`、加 `Libs\embeds.xml` 行；加载顺序 `Libs\embeds.xml` → `Locales\*` → `InitDB.lua` → 业务文件。

## 五、验证清单

1. 全部 Lua 结构/语法检查通过；碎片 `ns` 绑定零遗漏；`embeds.xml` 加载集合 == 目录实际文件集合。
2. 全仓 grep：`ade_UIKit` / `GetBlizzOptionsFrame` / `UIKit.` / `ResolveBOFNamespace` 零命中。
3. 存档 `adeAchDateFormatDB.settings.*` 旧值不丢失；三语键齐平；`Locale.Pick()` 语言切换正确。
4. 进游戏：`/aadf` 打开两页设置窗，7 预设 + custom 格式即时生效；原生成就 UI / Krowi / Prat 三处日期显示与 v6 一致；`reset` 命令可用。

## 六、版本四件套

`adeAchDateFormat.toc` / `CHANGELOG.md` / `README.md` / 本计划统一 `v7-r002-b001`，同一次改动更新。

## b002 小地图图标设置入口（v7-r002-b002，2026-12-08）

**用户要求**：为 adeAchDateFormat 提供小地图图标作为设置界面的入口。

**实现（依 v7.2 公约与已落地插件实证）**：
- 从顶层 `!adeUtilKit/` 复制 `MinimapButton.lua`、`Function/IconTexture.lua`、`Function/MinimapOrbit.lua` 到宿主 `Libs/adeUtilKit/`，顶部 ns 绑定改 `_G.adeAchDateFormat`；`embeds.xml` 按依赖顺序加入（IconTexture/MinimapOrbit 先于 MinimapButton）。依据 `adeStatPlus/Core.lua:86-99` 的同款接入。
- 图标来源：`MinimapButton` 的 `IconTexture.Resolve(spec)` 读 TOC `## IconAtlas: StoryHeader-CheevoIcon`（`IconTexture.lua:53-62`），无需额外素材；桩验证解析结果正确。
- `InitDB.lua` 新增 `minimapEnabled = true`（默认显示，作为入口）/ `minimapAngle = 225`。
- `Core.lua`：新增 `MinimapDB()` getter 与 `InitMinimapButton()`，`PLAYER_LOGIN` 时创建；`onClick` 调 `ADF:ToggleOptions()`，`onTooltip` 显示 `L.MM_LEFT`；`ApplyAll()` 内 `minimapBtn:Refresh()` 使开关即时生效。getter 避免 `ResetSettings` 整表替换后按钮闭包读旧表（桩验证重置后读新值）。
- `Options.lua`：`scope` 页首位加 `LABEL_MINIMAP_ICON` 开关（`minimapEnabled`），并列入 `sectionKeys.scope` 使分页重置生效。
- 三语新增 `MM_LEFT` / `LABEL_MINIMAP_ICON`；四件套同步 `v7-r002-b002`。

**验证**：33 Lua 语法通过；`embeds.xml` 声明与实际碎片集合一致；三语各 39 键齐平含新键；`_G.ADE_TimePanel` 零残留；图标解析与 db getter 桩通过。进游戏复验：小地图图标显示成就图标、左键开设置、拖动位置重载保留、开关显隐与重置生效。

## 2026-12-08 小地图图标选项统一

文案统一为「显示小地图图标 / Show Minimap Icon / 顯示小地圖圖示」，功能统一为勾选=显示。adeStatPlus 的 minimap.hide 存档键加 get/set 反转；adeMinimapPlus 补缺失开关并新增本地化键 LABEL_MINIMAP_ICON。版本 v7-r002-b003。
