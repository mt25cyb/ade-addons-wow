# adeMacroAssistant v7 移植开发计划

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> 用户 2026-12-01 指令：首期 v7 移植 5 个 v6 插件，`adeMacroAssistant` 为 P1。每插件独立维护开发计划，附属实现归入主插件计划。
>
> 引用格式：`起始行:结束行:文件`。源码基线：`_backup/ADEv6-2026-12-01/adeMacroAssistant/`（只读，v6 归档）；v7 公共库：`!LibAdeKit/`（`v7-r001-b002`）。

## 〇、目标与 v7 约定

按职业自动生成常用宏，调整宏界面尺寸并提供宏搜索栏。ADE v7 移植后**零外部库依赖**：内置 LibAdeKit 最小子集到 `Libs/`，停用 `!LibAdeKit` 与 `ade_UIKit` 仍可独立运行。

- 插件名称/描述/版本/图标经 `GetAddonMeta`（`C_AddOns.GetAddOnMetadata`）读取，不设兜底。
- 设置界面标题栏显示插件名（`RegisterTab({ addonName = ... })`），不显示"选项"。
- "统一设置页签"按存档选项可选引入；默认关闭，保持独立设置界面。
- TOC 保留 `IconAtlas: plunderstorm-landingpagebutton-up`（已单独指定图标）。
- 版本四件套统一 `v7-r001-b001`。

## 一、真实依据

- `adeMacroAssistant.toc:1-28`：原 `## Dependencies: ade_UIKit`，v6.5-r004，本地化 Title/Notes 齐全。
- `Core.lua:1-87`：私有表 `_G.adeMacroAssistant`；原 `GetOF()` 走 `GetBlizzOptionsFrame`/`BOF_LIBS`；`GetAddonMeta` 已用于名称/版本；`MODULE_KEYS` 调度顺序。
- `Options.lua:1-384`：`RegisterTab` 契约 3 分区（resize/auto/importexport）、`KeySpec` 点分路径读写、`InitOptionsStub` 加载期注册。
- `Settings.lua:1-91`：导入导出 payload 的构造/校验/写回，依赖 `ShareString`。
- `Modules/`：AutoMacro / AutoMacroData / MacroSearch / MacroUIResize（共 4 文件，约 1552 行）；`MacroSearch.lua:254` 原用旧库右键菜单入口。
- `InitDB.lua:1-130`：`ADEDB_MACROASSISTANT.settings.*` defaults 单一真源，自带 CopyTable / ResetSubtree / Bus。

## 二、移植要点与完成情况

| 项 | 动作 | 状态 |
|---|---|---|
| TOC | 去 `## Dependencies: ade_UIKit`，版本升 v7，`Libs/` 先于业务加载 | ✅ |
| 取库 | `Core.lua` 的 `GetOF()` 改 `GetAdeKit` → `ResolveAdeKitNamespace`，`AM.Kit` 缓存供 `MacroSearch` 使用 | ✅ |
| 元数据 | `GetAddonMeta` 走内置 v7 `Meta.lua`，不设兜底；`RegisterTab` 加 `addonName` | ✅ |
| 内置库 | `Libs/` 按 `!LibAdeKit/IMPORT.md` 裁剪为 25 个文件的极简子集，由 `Libs\embeds.xml` 统一加载（TOC 只写一行入口）；库本地化已化入各单文件 | ✅ |
| 裁剪文件 | NumberFormat/DateFormat/DBBuilder/FramePosition/PanelBuilder/SideTabsExtATT 不进加载清单（删除守卫保留于 `Libs/` 仅供参考） | ✅ |
| 统一切换 | `unifiedTabs` toggle（默认 false），开启后 `Kit.CreateSettingsSideTabs({addons={"adeMacroAssistant","adePerfGuard"}})`，关闭时 `Destroy()`；三语补 `UNIFIED_TABS`/`UNIFIED_TABS_DESC` | ✅ |
| 右键菜单 | `MacroSearch.lua:254` 旧入口改 `ns.Kit or ns.GetOF()` | ✅ |
| 四件套 | TOC / CHANGELOG / README / 本计划一致 | ✅ |

## 三、验收清单（进游戏复核）

1. 设置窗标题显示插件名（TOC Title，按客户端 locale），非"选项"；3 分区与原 spec 一致。
2. `/adema` 打开设置，导入导出 payload 往返成功。
3. 停用 `!LibAdeKit` 与 `ade_UIKit` 仍能独立打开设置窗（内置子集生效）。
4. 「统一设置页签」开关：默认独立；开启后侧边出现 adeMacroAssistant / adePerfGuard 切换按钮，图标来自各自 TOC；点击切换设置内容；关闭即移除。
5. 按职业生成七类宏、宏界面尺寸与搜索栏行为不变。

## 四、完成记录

### v7-r001-b011 - 2026-12-02 16:55

**LibAdeKit 借鉴 BazCore 补强：新增 Timers/SecretSafe/SettingsSpec/PageBuilders/BlockFactory(全套11种)/SoftDeps/ListDetail；保持极致最小化依赖与现有布局；修正 IMPORT/SYNC 过时表述。**


### v7-r001-b010 - 2026-12-02 01:55

**同步库 b010 OptionsStub API。**


### v7-r001-b009 - 2026-12-01 23:55

**同步库 b009 自包含 OptionsStub API。**


### v7-r001-b008 - 2026-12-01 23:44

**存档统一到 ADE v7 口径：ADEMA_DB.profile 迁移为 ADEDB_MACROASSISTANT.settings.*（用户确认不兼容旧存档）；新增仓库级 v7 代码风格公约。**


### v7-r001-b007 - 2026-12-01 23:38

**统一页签改用库级登记；同步库 b008。**


### v7-r001-b006 - 2026-12-01 23:16

**同步库 b007：恢复 RefreshTabs 的 tabs 局部变量，修复 tContains 参数报错。**


### v7-r001-b005 - 2026-12-01 22:57

**移除 chrome 运行时补丁代码；同步库 b006 直接删除式精简。**


### v7-r001-b004 - 2026-12-01 22:51

**修复 chrome 显隐依赖当前 Tab 导致顶部标签/搜索栏再现，统一为无条件隐藏；同步库 b005 本地化修复。**


### v7-r001-b003 - 2026-12-01 22:33

**同步 LibAdeKit b004（取库守卫 + 紧凑留白）；补齐 chrome 显隐逻辑避免与紧凑边距重叠。**


### v7-r001-b002 - 2026-12-01 18:58

**库加载改为 `Libs\embeds.xml` 单入口，同步 LibAdeKit b003 本地化内联方案；内置库保持 28 文件的极致最小化。**

**修法**：按新 `Libs/embeds.xml` 的 `<Script file="..."/>` 清单加载 25 个库文件；TOC 原本逐行的 `Libs/*.lua`（含 3 个旧 `Libs/Locales/*.lua`）全部删去，仅保留 `Libs\embeds.xml` 一行；插件自身 `Locales/` 三语不动。四件套同步 b002。
**验证**：Lua 结构检查通过；TOC 与 embeds 清单对齐；运行行为待按 §三进游戏复核。

### v7-r001-b001 - 2026-12-01 16:49

**ADE v7 首版移植：内置 LibAdeKit 最小子集、零外部库依赖；设置窗标题栏显示插件名，按职业生成宏与宏界面尺寸/搜索逻辑保持；新增可选「统一设置页签」开关。**

**现象**：v6.5 版硬依赖 `ade_UIKit`，设置窗标题走分区名，无跨插件统一入口。
**根因**：v6.5 的 `ade_UIKit` 入口 `GetBlizzOptionsFrame`/`BOF_LIBS` 与 v7 命名空间不兼容；v7 新增元数据、标题栏与统一切换约定。
**修法**：业务文件从 v6 归档复制；`Core.lua`/`Options.lua`/`MacroSearch.lua` 改走 v7 入口；`Libs/` 内置裁剪后的 LibAdeKit；`RegisterTab` 加 `addonName`；新增 `AttachUnifiedTabsIfEnabled()` 与本地化开关；TOC/CHANGELOG/README/本计划同步 v7。
**验证**：Lua 结构检查通过；旧库全局名零命中；Libs 按真实业务调用点裁剪为 25 个文件，改由 `Libs\embeds.xml` 加载（TOC 原本逐行加载 39 个 Lua）；运行行为待按 §三清单进游戏复核。
