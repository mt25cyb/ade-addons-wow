# adeTrackList v7 移植开发计划

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> 用户 2026-12-01 指令：首期 v7 移植 5 个 v6 插件，`ADE_TrackList` 以新名 `adeTrackList` 移植。每插件独立维护计划，附属实现（本插件的 `UIKit/` 内置 v6.5 副本、`UI/` 各面板）归入本计划，不另建文档。
>
> 引用格式：`起始行:结束行:文件`。源码基线：`_backup/ADEv6-2026-12-01/ADE_TrackList/`（只读）；v7 公共库：`!LibAdeKit/`（`v7-r001-b002`）。

## 〇、目标与 v7 约定

清单类信息显示框架，首个模块为事件追踪。ADE v7 移植后目录/插件名改 `adeTrackList`，保留旧存档名 `ADEDB_TRACKLIST` 兼容。

- 设置界面符合 v7 样式：内置 LibAdeKit 子集，`RegisterTab` 加 `addonName`，标题栏显示插件名。
- 主面板改调 `Kit.CreatePanel` / `Kit.CreatePanelRowPool`，剥离 v6 `GetP().autohide` / `ShowButtons` 闭包依赖。
- 插件名称/描述/版本/图标经 `GetAddonMeta` 读取，不设兜底。
- 保留 `IconAtlas: poi-workorders`（已单独指定图标）。
- "统一设置页签"按选项可选引入，默认保持独立。
- 版本四件套在落地时同步 `v7-rXXX-bXXX`。

## 一、真实依据

- `ADE_TrackList.toc`：v6-r001-b046，`IconAtlas: poi-workorders`，`SavedVariables: ADEDB_TRACKLIST`，本地化 Title/Notes 齐全。
- `UI/Panel.lua:217-318`（`CreateFramePool` 行池）、`:505-564`（Render 垂直堆叠）、`:638-816`（Build 主窗、MakeAtlasButton、Atlas 依据）→ 已抽出为 `!LibAdeKit/Function/PanelBuilder.lua`。
- `UI/Settings.lua:94-131`（KeySpec/ColorKeySpec 工厂）、`:273-349`（ApplyChrome 单 Tab 显隐、`RegisterTab` 配置）。
- `InitDB.lua:72-106`（CopyValue/Merge/clamp）→ 已抽出为 `!LibAdeKit/Function/DBBuilder.lua`。
- `UIKit/` 是 v6.5 内置副本（Core/Function/Widget/Locales），整目录属本插件附属，移植时移除并改 v7 子集。
- `Modules/` 为事件追踪与专业模块，属本插件附属，随主插件计划一并移植。

## 二、移植阶段

| 阶段 | 内容 | 验收 |
|---|---|---|
| T1 骨架与元数据 | 新建 `adeTrackList/`；TOC 升 v7、Author 统一、保留 IconAtlas 与存档名；业务文件与 Modules 从归档复制 | 目录名/TOC 名一致，旧存档可读 |
| T2 去 v6 库 | 删 `UIKit/` 引用，改内置 LibAdeKit 子集；`Settings.lua` 的 `RegisterTab` 加 `addonName`；`GetOF` 改 v7 入口 | 停用 `!LibAdeKit`/`ade_UIKit` 仍可开设置窗 |
| T3 主面板 | `UI/Panel.lua` 改调 `Kit.CreatePanel` / `CreatePanelRowPool` / `Kit.FramePosition` | 拖动/落点持久化、行池渲染、隐藏/倒计时/进度条状态正常 |
| T4 可选统一切换 | 按存档选项调用 `Kit.CreateSettingsSideTabs`，默认独立 | 开关行为符合 v7 约定 |
| T5 四件套 | TOC/CHANGELOG/README/本计划同步 | 版本串一致 |

## 三、验收清单（落地后进游戏复核）

1. 主面板拖动、位置重载后保留、行池不串 Kind。
2. 设置页三语正常，标题栏显示插件名，颜色 `{red,green,blue}` ↔ 8 位 hex 边界正确。
3. 旧 `ADEDB_TRACKLIST` 存档不丢值（只补缺键、不覆盖）。
4. 停用外部库后独立运行。

## 四、完成记录

### v7-r001-b011 - 2026-12-02 16:55

**LibAdeKit 借鉴 BazCore 补强：新增 Timers/SecretSafe/SettingsSpec/PageBuilders/BlockFactory(全套11种)/SoftDeps/ListDetail；保持极致最小化依赖与现有布局；修正 IMPORT/SYNC 过时表述。**


### v7-r001-b010 - 2026-12-02 01:55

**TOC 标题统一为 [ADE] 前缀；同步库 b010 OptionsStub API。**


### v7-r001-b009 - 2026-12-01 23:55

**同步库 b009 自包含 OptionsStub API。**


### v7-r001-b008 - 2026-12-01 23:38

**统一页签改用库级登记并去掉含已删插件的硬编码列表；补原生设置入口；同步库 b008。**


### v7-r001-b007 - 2026-12-01 23:16

**同步库 b007：恢复 RefreshTabs 的 tabs 局部变量，修复 tContains 参数报错。**


### v7-r001-b006 - 2026-12-01 23:08

**事件临近闪烁统一：固定 1.0 / 0.2 两态可见度，触发收紧到剩余 60 秒；世界地图改用与主面板相同的 GetState + FlashAlpha 口径。**


### v7-r001-b005 - 2026-12-01 22:57

**移除 chrome 运行时补丁代码；同步库 b006 直接删除式精简。**


### v7-r001-b004 - 2026-12-01 22:51

**修复 chrome 显隐依赖当前 Tab 导致顶部标签/搜索栏再现，统一为无条件隐藏；同步库 b005 本地化修复。**


### v7-r001-b003 - 2026-12-01 22:33

**同步 LibAdeKit b004 修复主面板 FP nil 与无法拖动；设置窗上下留白按历史紧凑值收紧。**


### v7-r001-b002 - 2026-12-01 18:58

**库加载改为 `Libs\embeds.xml` 单入口，同步 LibAdeKit b003 本地化内联方案；内置库保持 28 文件的极致最小化。**

**修法**：按新 `Libs/embeds.xml` 的 `<Script file="..."/>` 清单加载 25 个库文件；TOC 原本逐行的 `Libs/*.lua`（含 3 个旧 `Libs/Locales/*.lua`）全部删去，仅保留 `Libs\embeds.xml` 一行；插件自身 `Locales/` 三语不动。四件套同步 b002。
**验证**：Lua 结构检查通过；TOC 与 embeds 清单对齐；运行行为待按 §三进游戏复核。

### v7-r001-b001 - 2026-12-01 17:16

**ADE v7 首版移植：新插件名 adeTrackList；移除 v6.5 内置 UIKit 副本改内置 LibAdeKit 子集；设置窗标题栏显示插件名、主面板 FramePosition 走 Kit.FramePosition；新增可选「统一设置页签」开关。**

**现象**：v6 插件名 `ADE_TrackList`，业务模块统一挂 `_G.ADE_TrackList`；内置 v6.5 UIKit 副本（私有命名空间 `ADE_TrackList_UIKit`），与外部库形态漂移。
**根因**：v7 要求每插件独立计划、最小依赖独立运行、元数据经 `C_AddOns.GetAddOnMetadata`、标题栏显示插件名、可选统一界面。
**修法**：新建 `adeTrackList/`；全量替换 19 个业务 Lua 的 `_G.ADE_TrackList` → `_G.adeTrackList` 与旧私有 UIKit 名；`Libs/` 内置 LibAdeKit 子集，TOC 移除 `UIKit/` 整目录改 `Libs/`；`Core.lua` 的 `GetUIKit()` 改 `GetAdeKit` → `ResolveAdeKitNamespace`；`UI/Panel.lua` 与 `UI/Settings.lua` 的顶部取库改走 `ns.GetUIKit()`，`RegisterTab` 加 `addonName`；`UI/Panel.lua` **保留原生 `CreateFrame`/`CreateFramePool`**，仅把 `FP` 切到 `Kit.FramePosition`——理由：内置 `PanelBuilder` 简化版不覆盖原面板的 autohide/clock/glow/expander 完整行为，直接替换会回归；`unifiedTabs` 默认值与三语键补齐；存档名 `ADEDB_TRACKLIST` 保留兼容；四件套同步 v7。
**验证**：grep 确认旧插件名/旧库入口零命中；Libs 按真实业务调用点裁剪为 25 个文件，改由 `Libs\embeds.xml` 加载（TOC 原本逐行加载 47 个 Lua），去掉无引用的 `Function/{Locale,ShareString,OptionsStub,API}.lua`；运行行为待按 §三清单进游戏复核。
