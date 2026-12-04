# ADE v7 代码风格公约

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7.2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> 适用范围：本仓库所有 ADE v7 插件（`!LibAdeKit` 与 `ade*` 宿主插件）的新建、移植与后续开发。
> 依据：五个已完成 v7 插件的真实代码交叉核对（2026-12-01），不凭印象补全。
> 所有条目均可回溯到 `文件路径:行号`；与本文件冲突的旧文档/旧插件代码视为待修正项。

## 一、存档（最高优先级）

1. **SavedVariables 一律 `ADEDB_<插件名大写>`**，如 `ADEDB_PERF_GUARD`、`ADEDB_MACROASSISTANT`、`ADEDB_TRACKLIST`、`ADEDB_TIMEPANEL`。
2. **配置一律走 `settings.*` 子层**：`ns.db.settings.<section>.<key>`；默认值集中在 `InitDB.lua` 的 `ns.defaults.settings`。
   - 禁止 `db.profile` / `ns.defaults.profile` 等 v4 遗留结构。
   - 例外：对接第三方插件自身的存档（如 `adeTimePanel/Modules/AchDateFormat/Ext_Prat.lua:45` 的 `self.db.profile.showCompletedDate`，`self` 是 Prat 的 Achievements 模块，属 AceDB 契约），不算本插件风格违规。
3. **颜色**：8 位 hex `AARRGGBB` 字符串（`adeTimePanel/InitDB.lua`）；若沿用 v6 的 `{red,green,blue}` 结构，须在设置行边界转换，不混用。

## 二、库与加载

4. **零外部库依赖**：宿主 TOC 不写 `Dependencies`，只内置 LibAdeKit 子集。
5. **库加载统一走 `Libs\embeds.xml` 单入口**：TOC 只写一行，`<Script file="..."/>` 列出实际文件；按 `!LibAdeKit/IMPORT.md` 最小化裁剪。
6. **本地化词条化入各单文件**：不从 `Libs/Locales/` 加载；词条内联时须用 `rawget(L0, k) == nil` 判断，因 `lib.L` 带 `__index` 回退 key 的 metatable（`!LibAdeKit/Core/Namespace.lua`）。
7. **库实例单例**：多宿主内置副本共存时，无 minor 的 `ResolveAdeKitNamespace(major)` 必须始终返回仲裁后的库表，不得因 `ADEKIT_LOAD_ALLOWED=false` 返回 nil（否则后加载插件缺失 API）。
8. **统一页签单例**：插件只调 `lib.RegisterUnifiedAddon(name, enabled)` 登记开关（`!LibAdeKit/Function/SettingsSideTabs.lua`），禁止各自 `CreateSettingsSideTabs` 建多条侧栏。

## 三、元数据与本地化

9. **名称/版本/描述/图标统一经 `C_AddOns.GetAddOnMetadata`（或库封装 `GetAddonMeta`）读取，不设兜底**（`adePerfGuard/Core.lua:18`、`adeTrackList/Core.lua:11-12`、`adeMacroAssistant/Core.lua:21`）。
10. **TOC 元数据**：`## Interface: 120105`、`## Author: ADE 阿德`、`## Version: v7-r001-bXXX`、至少一个 `IconTexture`/`IconAtlas`。
11. **用户可见文本走 `Locales/{enUS,zhCN,zhTW}.lua`**，不在业务代码里硬编码；版本四件套（TOC / CHANGELOG / README / 独立计划）必须同版本、同一次改动更新。

## 四、设置窗

12. **设置窗统一基于内置 LibAdeKit 的 `RegisterTab`**：原生设置窗 + 左侧导航树 + 右侧选项区（`adeTrackList/UI/Settings.lua`、`adeTimePanel/UI/Settings.lua`）。
13. **不显示顶部插件标签条、搜索栏、底部搜索加强项、关闭按钮**——直接从库中删除相关创建与引用代码，不做运行时 `Hide()`。
14. **标题栏文本显示当前 Tab 的插件名**（`Widget/WindowMixin.lua` 的 `ShowTab`），不写死 `SETTINGS_TITLE`。
15. **原生设置页入口**：统一用自包含单文件 API `Libs/Function/OptionsStub.lua`（v7-r001-b009 起，零依赖插件单拷即用）：
    - 全局函数 `_G.AdeRegisterOptionsStub(spec)`：任何插件（含零外部依赖）在 TOC 加载该文件后即可调用；
    - 库形态兼容：`lib.RegisterOptionsStub(spec)` 仍可用；
    - `spec.tab` 提供时显示「打开选项」按钮；无 `spec.tab` 但给 `spec.command` 时显示命令说明（如 `adePerfGuard` 的 `/adeperf on|off`）；
    - `spec.title` 必填，`version`/`hint`/`ways`/`buttonText`/`sectionId` 可选；三语文案内嵌文件，不依赖 Locales。
16. **紧凑留白**：`Core/Config.lua` 用 `BodyTop=-48 / BodyBottom=22 / InnerTop=-36 / InnerBottom=18`（ADE v6 已验证值）。
17. **统一页签默认关闭**（`unifiedTabs=false`），侧边按钮形态，勾选才出现。

## 五、校验口诀（交付前必做）

- 全仓检索 `db.profile` / `ADEMA_DB` / `profile =` 零命中（第三方适配除外）；
- `embeds.xml` 与 TOC 引用文件全部存在；
- Lua 块结构与括号平衡检查通过；
- 版本四件套与库 MINOR 同步；
- 进游戏复核清单按各插件独立计划的 §验证。

## 六、修订记录

- 2026-12-01：`adeMacroAssistant` 从 `ADEMA_DB.profile` 迁移到 `ADEDB_MACROASSISTANT.settings.*`（用户确认不兼容旧存档），五大插件存档风格统一；本文归纳既有 v7 公约。
