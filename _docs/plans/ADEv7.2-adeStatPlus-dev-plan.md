# adeStatPlus 开发计划（ADE v7.2 / v7-r002）

> 制定：2026-12-08　状态：**b006 角色面板条层级与起点修正（v7-r002-b006），待进游戏复验**
> 源码基线：`_backup/ADEv6-2026-12-01/adeStatPlus/`（v6.5-r011，**只读**）。
> 共享代码权威：`!adeUtilKit/`。规范：`_docs/ADE-v7.2-CodeStyle-Convention.md`。
> 铁律：基于真实代码与文档、不臆造 API、不兜底；过程信息简体中文。

## 〇、目标

把 v6 `adeStatPlus` 完整复制到工作区顶层 `adeStatPlus/`，保留属性面板/角色面板/排序窗/小地图按钮与全部外部扩展（LSM、GearInsight、ClassCodex）的**全部行为**，只按 v7.2 改造代码组织：去掉 `ade_UIKit` 硬依赖，共享能力改为宿主 `Libs\adeUtilKit\` 内置碎片，设置窗改 `S.Window.Create`，存档从 `profile.*` 迁到 `settings.*`。

**用户已确认（2026-12-08）**：① 旧存档 `profile.*` 的值**迁移**到 `settings.*`，不丢用户配置；② 完整保留全部外部扩展与两个设置页分组。

## 一、保留项与改名项

| 项 | v6 原值 | v7.2 处理 | 证据 |
|---|---|---|---|
| 内部全局 | `_G.adeStatPlus`（文件内 `ns` / `SP`） | **保留** | `Core.lua:7-8` 等全部文件 |
| 存档变量 | `ADEDB_ADESTATPLUS` | **保留**（公约 §二） | `adeStatPlus.toc:12`、`Core.lua:35-37` |
| 存档层级 | `db.profile.*` | **改为 `db.settings.*`，旧值迁移** | `Core.lua:37,43`、`Options.lua:54` |
| 默认值源 | `ns.defaults.profile`（`InitDB.lua:18-119`） | 改为 `ns.defaults.settings` | `Core.lua:39-42` |
| 设置页分组 | `general` / `charpanel` | **保留** | `Options.lua:308-311` |
| TOC Author | `ade` | 改为 `ADE 阿德`（全局署名约定） | `adeStatPlus.toc:8` |

## 二、库依赖映射（v6 → v7.2 碎片）

| v6 `ade_UIKit` API（调用点） | v7.2 替代 | 依据 |
|---|---|---|
| `GetBlizzOptionsFrame("ade_UIKit", true)` / `BOF_LIBS`（`Core.lua:12,14`、`Options.lua:12,14`） | 删除，直接用本地 `ns` | v7.2 无集中式库对象 |
| `GetAddonMeta`（`Core.lua:20,71`） | `ns.Metadata.Title(addonName)` | `!adeUtilKit/Metadata.lua` |
| `DB.MergeDefaults`（`Core.lua:39-42`） | `ns.MergeDefaults` | `!adeUtilKit/MergeDefaults.lua` |
| `CreateMinimapButton`（`Core.lua:65,69-92`） | `ns.MinimapButton.Create({name, addonName, icon, db=function() ... end, onClick, onRightClick, onTooltip})` | `!adeUtilKit/MinimapButton.lua:11`；`db` 需传 getter 以避开重置后旧表引用（`:35-40`） |
| `RegisterTab` + tab 方法（`Options.lua:305,335,340,355-358`） | `S.Window.Create` + `win:Toggle/Refresh/GetFrame` | `!adeUtilKit/SettingsUI/Window.lua:65,47,74` |
| `RegisterOptionsStub`（`Options.lua:323`） | 删除；设置窗由 slash 打开 | v7.2 公约 §三.5 |

其余业务模块（StatDefs / SourceRegistry / Collector / Bars / Panel / CharPanel / SortWindow / Extend / Media）**不含 v6 库调用**，原样复制，仅改存档访问路径。

## 三、内置碎片清单（`Libs/embeds.xml` 按依赖顺序）

`Locale.lua` → `Color.lua` → `MergeDefaults.lua` → `Metadata.lua` → `Function/DeepCopy.lua` → `Function/IconTexture.lua` → `Function/MinimapOrbit.lua` → `MinimapButton.lua` → `SettingsUI/Constants.lua` → `SettingsUI/Path.lua` → `SettingsUI/Label.lua` → `SettingsUI/Row.lua` → `SettingsUI/Section.lua` → `SettingsUI/FrameShell.lua` → `SettingsUI/ScrollContent.lua` → `SettingsUI/TabBar.lua` → `SettingsUI/Window.lua` → `SettingsUI/Format.lua` → `Widgets/Checkbox.lua` → `Widgets/Range.lua` → `Widgets/Dropdown.lua` → `Widgets/ColorPicker.lua` → `Widgets/ColorSwatch.lua` → `Widgets/Button.lua` → `Widgets/SideBySide.lua`

所有碎片顶部 `local ns = _G.ADE_TimePanel or {}` 改为 `_G.adeStatPlus or {}`。

## 四、宿主改造点

1. **Locales 三文件**：`ns.Loc.{enUS,zhCN,zhTW} = {...}` 改为 `ns.Locale.Register("enUS"/"zhCN"/"zhTW", {...})`；删 `ns.Loc` 子表与语言守卫。
2. **InitDB.lua**：`ns.L = ns.Locale.Pick()`（替代 `:16` 的 `ns.Loc[GetLocale()]`）；`ns.defaults.profile` 改名 `ns.defaults.settings`。
3. **Core.lua**：
   - `:35-43` 存档初始化：取 `_G.ADEDB_ADESTATPLUS`，若存在旧 `db.profile` 且 `db.settings` 为空，则把 `db.profile` 的表内容复制为 `db.settings`（用 `ns.MergeDefaults(settings, profile)`），保留旧值；随后按 `ns.defaults.settings` 合并；删除 `db.profile` 引用。
   - 按第二节映射替换库调用；小地图按钮改 `ns.MinimapButton.Create`，`db` 传 getter 实时读 `ns.db.settings`。
4. **全业务模块**：所有 `ns.db.profile` / `db.profile` 读写改为 `ns.db.settings` / `db.settings`（覆盖 `Options.lua:54,62,66-70`、`Modules/Bars.lua:115,147`、`Modules/Panel.lua:40,54` 等全部命中点，改后全仓 grep 零残留）。
5. **Options.lua**：`lib.RegisterTab` 的 spec 改为 `S.Window.Create({ name, addonName, pages = {{key="general"},{key="charpanel"}}, initialPage="general", onPageChange })`；行类型 `subheading→S.Section`、`toggle→S.Checkbox`、`range→S.Range`、`select→S.Dropdown`、`color→S.ColorSwatch`、`execute→S.Button`；`get/set/default` 点分路径改走 `S.ReadPath/S.WritePath`；`tab:Refresh()` → `win:Refresh()`；`GetWindowFrame()` → `win:GetFrame()`（未建窗时先 `EnsureWindow()`，排序窗锚定依赖此帧）。
6. **TOC**：`## Version: v7-r002-b001`、`## Author: ADE 阿德`、删 `## Dependencies: ade_UIKit`、加 `Libs\embeds.xml`；加载顺序 `Libs\embeds.xml` → `Locales\*` → `InitDB.lua` → `Data/` → `Extend/` → `Modules/` → `Options.lua` → `Core.lua`。
7. **可选库 LSM**：`Modules/Media.lua:36` 的 `LibStub("LibSharedMedia-3.0", true)` 原样保留（v7.2 不禁止可选第三方库）。

## 五、验证清单

1. 全部 Lua 结构/语法检查通过；碎片 `ns` 绑定零遗漏；`embeds.xml` 加载集合 == 目录实际文件集合。
2. 全仓 grep：`ade_UIKit` / `GetBlizzOptionsFrame` / `BOF_LIBS` / `UIKit.` / `db.profile` 零命中（第三方插件自身的 `self.db.profile` 除外，如 Prat）。
3. **存档迁移验证**：构造 `{ profile = { panel = {...} } }` 的旧档，加载后 `ns.db.settings.panel` 保留原值，旧 `profile` 不再被读写。
4. 进游戏：`/adestatplus panel|sort|config|charpanel` 全部可用；小地图按钮显隐/角度持久化；两页设置窗控件正常；GearInsight / ClassCodex 扩展数据仍生效；三语切换正常。

## b002 设置页加载报错修复（v7-r002-b002，2026-12-08）

**报错**：`4x adeStatPlus/Libs/adeUtilKit/SettingsUI/Path.lua:11: attempt to call a nil value`，调用链 `ReadPath` → `Options.lua:52 KeySpec` → `Options.lua:68 main chunk`；locals 中 `key=<table>{settings=...}`。

**根因**：v6 的 `GetPath(table,key)` 支持双参（以指定表为根读点号路径）；移植到 v7.2 单参碎片 `S.ReadPath(key)` 时漏改——`S.ReadPath` 固定从 `ns.db.settings` 读（`Path.lua:6,9-16`），多传的表参数被当成 key，对表调 `gmatch` 即报 nil value。全仓检索仅 `Options.lua` 两处误用（`:52` KeySpec 的 `spec.default`、`:166` 背景色 `default`），其余 `ReadPath` 均为合规单参。同批移植的 `adeAchDateFormat/Core.lua:19-27` 已用本地 `ReadDefaultPath` 正确处理，adeStatPlus 属漏改。

**修复**：`adeStatPlus/Options.lua` 新增本地 `ReadDefaultPath(key)`（显式以 `ns.defaults.settings` 为根，与 `S.ReadPath` 同口径），替换两处 `S.ReadPath(ns.defaults, ...)`。

**验证**：41 Lua 语法通过；双参误用精确检索零残留；默认值读取桩验证 `panel.locked/scale/background.colorHex/format.segmented` 均读到正确默认值、不存在键返回 nil。进游戏复验：`/adestatplus config` 与 `/adesp` 打开双页设置窗无报错、各控件默认值正确、切换页与刷新不报错。

## 六、版本四件套

`adeStatPlus.toc` / `CHANGELOG.md` / `README.md` / 本计划统一 `v7-r002-b004`，同一次改动更新。

## b003 命令整理（v7-r002-b003，2026-12-08）

**用户要求**：adeStatPlus 只使用 `/adestatplus` 和 `/adesp` 两条命令。

**根因**：原 `Core.lua:140,159` 注册 `/adsp`（主命令带子命令）与 `/adeSP`（直接开设置），两者仅大小写不同——WoW slash 命令不区分大小写，实际会冲突，导致入口行为不确定。

**改动（改名不改行为）**：
- `Core.lua`：`SLASH_ADESTATPLUS1` 由 `/adsp` 改 `/adestatplus`（保留 panel/sort/config/charpanel 子命令与 `CMD_USAGE` 出口）；`SLASH_ADESTATHINT1` 由 `/adeSP` 改 `/adesp`（仍直接 `SP.OpenSettings()`）。
- 三语 `CMD_USAGE` 更新为新命令与完整子命令列表；`Modules/SortWindow.lua:409`、`Modules/CharPanel.lua:234,504` 注释里的旧命令引用同步更新。
- README 命令段/验证项、本计划旧命令引用同步；CHANGELOG b001 历史条目保留原样（记录当时状态）。
- 四件套同步 `v7-r002-b003`。

**验证**：语法编译通过；全插件（含 Lua/文档）旧命令 `/adsp`、`/adeSP` 零命中（CHANGELOG 历史条目除外）；两条新命令各对应唯一 SlashCmdList 项。进游戏复验：`/adestatplus panel|sort|config|charpanel` 与 `/adesp` 分别生效、无冲突。

## b004 命令简化与角色面板行内叠加（v7-r002-b004，2026-12-08）

**用户要求**：① 命令不要复杂，只直接打开设置窗口；② 角色面板内嵌原先「在对应条下方加一行」会在属性变动时让下方内容全部消失；③ 进度条改为加在对应条同行下方，以 `:`（Label 左缘）为起点、以右侧值的右缘为进度条右端（用户截图实证）。

**根因**：原 `CharPanel.lua` 为腾出条空间而 `row:SetHeight(base + 13)` 并上移 `Label`/`Value`，还把 `CharacterStatsPane` reparent 到自建 `ScrollFrame` 并按「最底子帧 bottom」算高度。属性变动时暴雪重锚池化行，与自建高度/锚点竞态 → 内容被裁（用户实测黑屏/空白）。这是机制性错误，不是个别帧兼容问题。

**改动**：
- `Core.lua`：`/adestatplus` 与 `/adesp` 都只 `SP.OpenSettings()`，移除子命令解析；面板显隐仍走小地图左键、排序窗仍走设置页按钮，功能不丢。三语 `CMD_USAGE` / README 同步。
- `Modules/CharPanel.lua`：整体移除自建滚动容器（`CreatePlainScrollFrame`/`EnsureScroll`/`AdoptPane`/`UpdateScrollRange`）、增高行（`row:SetHeight`/`ShiftFontString`/`Restore`/`grownRows`）与高度测量/去抖；原生 pane 保持原父级与锚点，不 reparent、不改尺寸。`ApplyBar` 改为 `bar:SetParent(row)` + `TOPLEFT` 对齐 `row.Label` 底左、`TOPRIGHT` 对齐 `row.Value` 底右（各下沉 `BAR_TEXT_GAP=3`），条高 8。原生行模板实证：`z-ref_wow-dev-git/wow-ui-source/.../Mainline/CharacterFrame.xml:102-129`（187×15、Label LEFT x=11、Value RIGHT x=-8）；桩算条左 11 / 条右 179 / 宽 168，与截图一致。就绪判定改为「挂载行数>0」，禁用时直接 true。删除不再有命令入口的 `CharPanel.Diagnose`。
- 四件套同步 `v7-r002-b004`。

**验证**：41 Lua 语法通过；旧符号（scrollFrame/scrollChild/grownRows/IsPaneReady/Diagnose 等）零残留；三语键齐平；条锚点桩与原生行尺寸一致。进游戏复验：暴击/急速/精通/全能条在文字下方、左端冒号右端数值；反复换装/切专精后下方内容不再消失；两条命令与设置页/小地图入口正常。

## b005 CharPanel 误删函数报错修复（v7-r002-b005，2026-12-08）

**报错**：`7x adeStatPlus/Modules/CharPanel.lua:135: attempt to call a nil value`，调用链 `Relayout` → `PaperDollFrame_UpdateStats`；locals 显示 `mounted=true`、数值已正常读出，nil 的是 `BuildLabelMap`。

**根因**：b004 删除自建滚动容器时用「按标记截取」的大段删除脚本，把夹在滚动块之前的四个**与滚动无关**的「行匹配」纯函数（`NATIVE_LABELS` / `BuildLabelMap` / `ForEachStatRow` / `MatchStatRow`）一并删掉；`Relayout` 仍调用它们故报 nil。同一脚本的删除标记还误命中文件头注释里的同名文字，留下了重复的 `CharPanel.Init` 定义与一段 r009 诊断注释残片。这是删除手法错误，不是设计问题。

**修法**：按只读备份 `_backup/ADEv6-2026-12-01/adeStatPlus/Modules/CharPanel.lua:70-113` 原文恢复四个函数（保持 b004 的行内叠加新逻辑不动）；删除重复 `Init`，只留一份；清掉尾部残片。

**验证**：41 Lua 语法通过；`CharPanel.lua` 内所有本地函数调用都有且仅有一份定义（`BuildLabelMap`/`ForEachStatRow`/`MatchStatRow` 各 1 份，`Init` 1 份）；旧滚动符号（scrollFrame/scrollChild/grownRows/IsPaneReady/Diagnose 等）零残留；其它模块静态符号检查无缺失（Options 的 Bump/ResetSection 为前向声明，RefreshAllViews 为 ns 成员）。四件套同步 `v7-r002-b005`。进游戏复验：角色面板打开无报错、进度条在文字下方且换装/切专精后内容不再消失。

## b006 角色面板条层级与起点修正（v7-r002-b006，2026-12-08）

**用户截图反馈**：进度条叠加在原条目「上面」（盖住黄字），希望叠在「下面」；条起点视觉上应是「:」位置（黄字右侧），实际却从标签左侧起。

**根因**：b004 `ApplyBar` 用 `SetFrameLevel(row+2)` 把条放到行文字之上；左端锚 `Label.BOTTOMLEFT` 即「爆击:」的左缘。

**改动**（`Modules/CharPanel.lua:123-139`）：
- 层级改 `math.max(0, row:GetFrameLevel() - 1)`——条低于行一级，原生 Label/Value 文字绘制在条之上，条只作背景。实证：`_temp/_EQoL/EnhanceQoLDungeonRaid/MythicPlusTimer.lua:1590` 同款写法。
- 左端锚点 `Label.BOTTOMRIGHT`（冒号/黄字右缘），右端仍 `Value.BOTTOMRIGHT`；行高与 Label/Value 锚点完全不动。
- 四件套同步 `v7-r002-b006`。

**验证**：41 Lua 语法通过；起点桩验证旧 11（标签左缘）→ 新 41（冒号右侧），条右端 179、宽 138。进游戏复验：条在文字下方不遮挡黄字、左端起于冒号右侧，反复换装/切专精后内容不消失。

## 2026-12-08 小地图图标选项统一

文案统一为「显示小地图图标 / Show Minimap Icon / 顯示小地圖圖示」，功能统一为勾选=显示。adeStatPlus 的 minimap.hide 存档键加 get/set 反转；adeMinimapPlus 补缺失开关并新增本地化键 LABEL_MINIMAP_ICON。版本 v7-r002-b007。

## 2026-12-08 滑动条值编辑框字号

Widgets/Range.lua 值编辑框由 NumberFont_Shadow_Small（12px ARIALN+阴影）改为 SetFont("Fonts\ARIALN.TTF", 10, "OUTLINE")，字号 12→10（用户选小两号）。SetFont 不支持阴影，改用 OUTLINE。主库 !adeUtilKit 与 6 个内嵌副本共 7 份同步。版本 v7-r002-b008。
