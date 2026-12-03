# adeTimePanel 开发计划（ADE v7 第二版 / v7-r002）

> **代际**：
> - v7 第一版（v7-r001，基于 `!LibAdeKit`）已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除。
> - v7 第二版首个插件（v7-r002-b002）的计划，公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`。
>
> 引用格式：`起始行:结束行:文件`。源码基线：`_backup/ADEv6-2026-12-01/ADE_TimePanel/`（只读，v6-r001-b006）。共享代码权威：`!adeUtilKit/`。

## 〇、目标

把 v6 `ADE_TimePanel` **完整复制**为 `adeTimePanel/`，保留主面板与设置界面的**全部视觉外观**，只按 v7r2 新结构改造代码组织：把可共享的代码抽成碎片放进 `Libs\adeUtilKit\`，宿主 `Libs\embeds.xml` 逐行按需加载（TOC 只写 `Libs\embeds.xml` 一行）。

- 目录名改 `adeTimePanel`，`.toc` 同名；**内部 `ns` 保留 `_G.ADE_TimePanel`、存档键保留 `ADEDB_TIMEPANEL`**（用户 2026-12-03 确认，避免用户设置丢失）。
- 不整合 `adeTimerHUD` 的额外模块——v6 备份的 `ADE_TimePanel` 已含 r057/v15 时钟更新（实证见旧版完成记录 v7-r001-b001），本次以**保留 v6 原样**为最高优先。
- 版本四件套（TOC/CHANGELOG/README/本计划）统一 `v7-r002-b006`。

## 一、碎片化拆分（已完成 2026-12-03）

从 v6 代码中抽出 16 个共享碎片，放在 `adeTimePanel/Libs/adeUtilKit/`：

| 碎片 | 来源 | 职责 |
|---|---|---|
| `Color.lua` | `Function/Color.lua:1-34` | hex 颜色解析/生成（纯 Lua） |
| `FramePosition.lua` | `Modules/FramePosition.lua:1-103` | 定位/钳制/拖拽 9 方法（零依赖） |
| `MergeDefaults.lua` | `Core.lua:18-29` | 存档默认值深合并 |
| `Metadata.lua` | `Settings.lua:231-240` | TOC 元数据 → 标题图标+文本（纯函数） |
| `SettingsUI/Constants.lua` | `UI/Common.lua:4-24` | 设置界面常量与 `ns.SettingsUI` 状态 |
| `SettingsUI/Path.lua` | `UI/Common.lua:26-62` | `P/ReadPath/WritePath/Apply/SetValue` |
| `SettingsUI/Label.lua` | `UI/Common.lua:64-71` | 行内标签文本工厂 |
| `SettingsUI/Row.lua` | `UI/Common.lua:73-118` | 行创建/刷新登记/分组标题/说明行 |
| `SettingsUI/Format.lua` | `UI/Common.lua:120-137` | 数值格式化、表转 items |
| `Widgets/Checkbox.lua` | `UI/OptionRow.lua:34-63` | 原生勾选行 |
| `Widgets/ColorPicker.lua` | `UI/OptionRow.lua:17-32` | 12.x 原生取色器 |
| `Widgets/ColorSwatch.lua` | `UI/OptionRow.lua:194-235` | 原生色块 + 勾选色块同行 |
| `Widgets/Dropdown.lua` | `UI/OptionRow.lua:65-125` | 原生下拉框 + 字体双下拉 |
| `Widgets/Range.lua` | `UI/OptionRow.lua:127-192` | 原生滑动条 |
| `Widgets/Button.lua` | `UI/OptionRow.lua:237-264` | 原生按钮与按钮行 |
| `Widgets/SideBySide.lua` | `UI/OptionRow.lua:266-298` | 多控件同行并排 |

拆分时保持原逻辑一比一，仅做必要改造：local 辅助函数挂到共享表 `S`（`S._MakeCheckbox` 等）、`MergeDefaults` 与 `Metadata.Title` 变为命名空间函数。

原 `Function/Color.lua`、`Modules/FramePosition.lua`、`UI/Common.lua`、`UI/OptionRow.lua` 已删除，改由 `Libs\embeds.xml` 逐行加载碎片。

## 二、宿主改造

- `adeTimePanel.toc`：版本 `v7-r002-b006`，只写 `Libs\embeds.xml` 一行；16 个碎片在 `Libs\embeds.xml` 中按依赖顺序逐行加载，然后由 TOC 加载插件业务文件。
- `Settings.lua:231-232`：标题元数据拼装改用 `ns.Metadata.Title(addonName)`（返回 `iconText, metaTitle`），控件创建与 SetText 留宿主。
- `Core.lua:18-19`：`MergeDefaults` 改用 `ns.MergeDefaults`。
- 其它业务文件（时钟、时间格式、阵营图标、本地化、存档默认值）**完全沿用 v6**，未改一字。

## 三、验收清单（落地后进游戏复核）

1. 时钟 HUD 显示正确，阵营图标随阵营切换；视觉与 v6 完全一致。
2. 拖动后位置重载保留（碎片 `FramePosition.lua` 的 Save/Clamp 生效）。
3. 设置窗视觉与 v6 一致；标题栏显示插件名与图标；各选项行（勾选/下拉/滑动条/色块/按钮）正常。
4. 三语切换正常；`ADEDB_TIMEPANEL` 旧存档值不丢失。
5. 停用任何外部库后插件独立运行（TOC 只引用自身 `Libs\adeUtilKit\`）。

## 四、完成记录

### v7-r002-b023 - 2026-12-03（小地图图标冗余清理）

**前提**：用户确认「重载后图标仍显示」根因是安装了 HidingBar 强制显示，未装时功能正常；b022 的 getter 改动本身无害且对整表替换场景仍必要，保留。本次只清理冗余。
**清理项**：① 两插件 InitDB 删 `minimapHide`（零写入点）；② AMA InitDB 删 v6 遗留 `minimap = {hide, minimapPos, radius}`（全仓零读取）；③ `MinimapButton.Refresh` 显隐简化为 `minimapEnabled == true → Show else Hide`（删死分支）；④ `IconTexture.Resolve` 删从未被宿主使用的 `spec.iconAtlas/spec.iconTexture` 直传分支（保留 `spec.icon` 显式覆盖）；⑤ AMA `Options.lua` 删重复的 `UI_MinimapIcon.Apply()`（`S.SetValue → ApplyAll` 已统一调用）。ATP 设置页的手动 `Apply()` 保留（其用 `WritePath` 不走 `ApplyAll`）。
**验证**：冗余键/分支零残留；119 个 Lua 文件语法通过；实跑显隐（构建隐藏→勾选显示→取消隐藏）与 TOC 材质解析正确。

### v7-r002-b022 - 2026-12-03（小地图图标显隐不同步修复）

**根因**：`UI/MinimapIcon.lua` 的 `Build()` 用 `local s = ns.db.settings` 捕获了 settings 表引用传给 `MinimapButton.Create` 的 `db`；而 `ResetAllSettings()`（Core.lua:39）会整表替换 `ns.db.settings`，`s` 指向旧表——勾选写入新表、图标读旧表，导致显隐不同步、重载后仍显示旧状态。
**修法**：`MinimapButton.lua` 的 `spec.db` 支持 getter 函数（每次 `DB()` 实时读取当前 settings）；两个宿主的 `db` 改为 `function() return ns.db and ns.db.settings or {} end`，ATP 左键回调也改为实时取表。三副本同步。
**验证**：Lua 实跑整表替换场景——构建后隐藏（enabled=false）、勾选后显示、取消后隐藏，全部正确；119 个 Lua 文件语法通过。

### v7-r002-b021 - 2026-12-03（重构回归修复）

**依据**：`_docs/_debug.log` + 用户截图（设置界面内容为空、阵营图标右键菜单失败）。
**根因与修法**：
1. **右键菜单失败**：`UI/FactionIcon.lua:85` 在 b014 把 `OpenContextMenu` 改为 `M.OpenContextMenu` 后，OnClick 仍调旧名 → nil。改为 `M.OpenContextMenu(self)`。
2. **设置界面内容为空**：`Settings.lua` 的 `onBuild = function() S.BuildRows() end` 在 `Window:SelectPage` 之前执行，而 SelectPage 会先 `S.rows = {}` 清空刚建的行。改为 `onPageChange = function() S.BuildRows() end`（单页也能随 SelectPage 重建）。
**验证**：119 个 Lua 文件语法通过；实跑切页回调正常（a→b）。

### v7-r002-b020 - 2026-12-03（adeUtilKit 碎片化 API 全面梳理）

按用户「单功能文件 + 组合消费」标准全面梳理，7 个多功能文件拆分：Window→FrameShell/ScrollContent/Window、MinimapButton→IconTexture/MinimapOrbit/MinimapButton、Edit→TextEdit/MultiEdit、Row→Row/Section、ConfigShare→PlainCodec/ConfigShare、Dropdown→Dropdown/FontPair、ColorSwatch→ColorSwatch/ToggleColor。三副本 + 三 embeds 同步，119 个 Lua 文件语法通过，embeds 引用零缺失。详细规划与执行记录见 `_docs/plans/ADEv7r2-adeUtilKit-FragmentRefactor-dev-plan.md`。

### v7-r002-b019 - 2026-12-03（设置窗主框架碎片化）

**用户想法**：设置面板主框架构建应做成碎片化 API 以便新插件复用且不易出错；并要求同类差异（拖动、标题栏高度等）复用一套规则，不要各插件各做一套。经分析合理并依此调整。
**新增碎片**：`adeUtilKit/SettingsUI/Window.lua` 的 `S.Window.Create(spec)` 统一封装：建窗（WIN_W/H、DIALOG、Backdrop、SetToplevel 防穿透）、30px 标题栏 + Metadata 标题 + 关闭、可选 TabBar（顶边统一规则）、ScrollFrameTemplate + ScrollUtil + content、Layout（row 间距 4/上下 8）、Toggle/Show/Hide/Refresh/SelectPage 生命周期。差异全部由 spec 回调注入：`onDragStart/onDragStop`（ATP 传 FramePosition、AMA 不传走默认 StartMoving）、`onPageChange`、`onBuild`、`onShow`、`refresh`。三份副本 + 三份 embeds 已同步。
**宿主改造**：`Settings.lua` 删除自建 Layout/Build/Toggle/RefreshSettings（约 80 行），改为 `EnsureWindow()` + `S.Window.Create`。AMA 同步删除约 100 行。
**验证**：Lua 实跑 Create（toplevel=true / strata=DIALOG / 切页回调触发 / 拖动脚本注册 / 尺寸 720×600 / Toggle 显示正常）；64 个 Lua 文件语法通过。

### v7-r002-b018 - 2026-12-03（设置窗口层级穿透——正解）

**背景**：b017 用「不透明背景 + Raise」未解决问题，用户指出透明度无关、根因是元素未与窗口处于同一层级，并提示 MiliUI 同系列设置窗互不穿透。
**深度解析**：在 `_temp/_Mili's_UI_Package/MiliUI/Libs/MiliUIWidgets/Widgets.lua:838-847` 找到 MiliUI 自己的注释——「各插件视窗都是 DIALOG／level 100，只靠开启时 `panel:Raise()` 排前后；**Raise 只抬面板自己，里面自己 SetFrameLevel 过的子框留在原地** ⇒ 同时开两扇时两边的控件照 level 大小交错着画。」正解是 `panel:SetToplevel(true)`：**toplevel 隐含 render layer flattening，整扇视窗连子孙并成一层、照面板自己的 level 画，视窗之间只剩整扇的前后；点一下也会自动拉到最前**。代价是子孙 strata 绘制上失效（本仓窗口内无自设 high level 的弹窗，安全）。
**修法**：① 背景 alpha 1 恢复为 0.8（用户要求）；② 窗口 `frame:SetToplevel(true)`；③ 移除上一轮加的 `OnMouseDown`/`OnDragStart`/`Toggle` 手动 `Raise()`（toplevel 已自动处理点击置顶）。`Frame:SetToplevel` 依据 `_2-1_Widget_API.md:899`。AMA 同步。
**验证**：64 个 Lua 文件语法通过；窗口内无子控件 `SetFrameLevel/SetFrameStrata`（grep 确认），toplevel 扁平化无副作用。

### v7-r002-b017 - 2026-12-03（设置窗口层级隔离）

**依据**：用户截图——ATP 与 AMA 两个设置窗叠放时元素互相透出、鼠标可同时命中两窗控件。
**根因**：两窗均为 `DIALOG` 层、`SetBackdropColor(..., 0.8)` 半透明，且打开时无 Raise，同层同 frameLevel 导致视觉透出与鼠标交叉命中。
**修法**：① `Settings.lua` 窗口背景 alpha 0.8 → 1（不透明，完整盖住下层）；② `OnMouseDown`/`OnDragStart` 加 `self:Raise()`（点击/拖动即提升到本 strata 顶层）；③ `ToggleSettings` 的 Show 分支加 `S.frame:Raise()`。`Frame:Raise()` 依据 `_2-1_Widget_API.md:825`（提升到本 strata 所有帧之上）。AMA 同步同样处理。
**验证**：64 个 Lua 文件语法通过；两窗 Raise 调用点（打开/点击/拖动）已核对。

### v7-r002-b016 - 2026-12-03（小地图图标变形修复）

**依据**：用户截图（图标纹理溢出圆形边框且变形）。
**根因**：`M.ApplyIcon` 用 `SetAtlas(atlas, true)`，第二参 `useAtlasSize=true` 让纹理采用 atlas 原始尺寸（TOC 的 atlas 如 `islands-queue-prop-compass` 远大于 20×20），覆盖了 `SetSize(20,20)`，导致溢出边框。
**修法**：照仓库已验证实现 `Boussole_TrackerExt/Emphasis.lua:33-73` —— 改 `SetAtlas(atlas, false)`，再用 `C_Texture.GetAtlasInfo`（`_1-1_Main.md:8771`）的 `width/height` 按宽高比等比缩放到 targetSize（近正方形按比例、长条铺满），FileID/FilePath 固定 `SetSize(targetSize)` + `SetTexCoord(0,1,0,1)`。`ApplyIcon` 新增 `targetSize` 参数，`Create` 传 20；icon 的 SetSize 交给 ApplyIcon 统一处理。三份副本同步。
**验证**：Lua 实跑 wide(128×32)/square(64×64)/FileID 三类均 `useAtlas=false` 且尺寸 ≤20×20；64 个 Lua 文件语法通过。

### v7-r002-b015 - 2026-12-03（小地图材质三态）

**依据**：项目记忆「图标源三态规范」（FilePath / FileID / Atlas 三类全支持，判定逻辑收敛为公共辅助，`_docs/plans/ade_API-dev-plan.md` §〇.7）；API 依据 `Texture:SetAtlas/SetTexture`（`_2-1_Widget_API.md:255,283`）、`C_AddOns.GetAddOnMetadata`（`_1-1_Main.md:257`）。
**改动**：`MinimapButton.lua` 新增 `M.ApplyIcon(texture, icon)`（分派 `{atlas=...}` → SetAtlas、数字/数字串 → SetTexture(fileID)、其它字符串 → SetTexture(path)）与 `M.ResolveIcon(spec)`（优先级：显式 `spec.icon` > `spec.iconAtlas` > `spec.iconTexture` > TOC IconAtlas > TOC IconTexture）。两个宿主的 `UI/MinimapIcon.lua` 改为传 `addonName` 由碎片自动解析 TOC，不再硬读 IconAtlas。三处副本（ATP/AMA/顶层）已同步。
**验证**：Lua 实跑六类入参（atlas / 路径 / 数字 FileID / 数字串 FileID / {texture} / {fileID}）分派全部正确，TOC 解析优先 atlas；64 个 Lua 文件语法通过。

### v7-r002-b014 - 2026-12-03（小地图图标 / 三按钮平分）

**用户决策**：自写碎片零第三方依赖；图标复用各自 TOC IconAtlas；ATP 右键菜单完全复用阵营图标三项。
**改动**：① 新增 `adeUtilKit/MinimapButton.lua` 碎片（角度定位算法参考 LibDBIcon 的纯几何 `LibDBIcon-1.0.lua:120-139`，拖动 atan2 换算角度存档；同步顶层与 AMA）；② 新增 `UI/MinimapIcon.lua`：左键切 `settings.shown` 显隐时钟，右键 `UI_FactionIcon.OpenContextMenu`，tooltip `UI_FactionIcon.ShowTooltip`（含时间数据）；③ `FactionIcon.lua` 把菜单/tooltip 抽为导出函数供复用；④ `InitDB.lua` 加 `minimapEnabled=false/minimapAngle=225/minimapHide=false`；⑤ `Settings.lua` 显示时钟/阵营图标/小地图图标三项 1:1:2；⑥ `Widgets/Button.lua` 的 `ExecuteRow` 修正 `avail` 少扣一个 RIGHT，三按钮同行平分（已同步顶层与 AMA）。
**验证**：64 个 Lua 文件语法通过；小地图装配链（Core Init/ApplyAll/PLAYER_LOGIN）已核对；进游戏清单见 README。

### v7-r002-b013 - 2026-12-03

**设置窗口尺寸统一为 720×600（碎片 Constants 单一真源，四件套同步）。**

### v7-r002-b012 - 2026-12-03

**同步子插件 b008 版本引用与 `lunarYearStyle` 枚举注释（GANZHI/ZODIAC/REPUBLIC）。**

### v7-r002-b011 - 2026-12-03

**首行描述样式与子插件 Note 统一。**

### v7-r002-b010 - 2026-12-03

**设置首行显示 TOC Notes + 恢复默认设置按钮。**

### v7-r002-b009 - 2026-12-03

**预留农历接口（cnStyle 槽 / LunarText / 4 存档键 / 公历日期行）。**

### v7-r002-b008 - 2026-12-03

**多语言机制改为 Locale API（Register/Pick），语言文件通过 API 注册。**

### v7-r002-b006 - 2026-12-03

**显示时钟与阵营图标显示同行；tooltip 固定显示本地+服务器时间。**

### v7-r002-b005 - 2026-12-03

**精简阵营图标显示选项为两态，删除不透明度选项。**

### v7-r002-b004 - 2026-12-03

**移植 EnhanceQoL 时间数据 tooltip（服务器/本地时间），排除保存副本与重置。**

### v7-r002-b003 - 2026-12-03

**移除插件自带字体文件（RobotoMono-Regular.ttf）与字体表对应项，不再打包 ttf。**

### v7-r002-b002 - 2026-12-03

**按 adeTimerHUD v6.5-r072 对 B 补齐 5 项差异：r069 居中修复、图标右键菜单、图标三态+alpha、字体预览、RobotoMono 字体。**

### v7-r002-b001 - 2026-12-03

**首个 v7r2 插件：从 v6 ADE_TimePanel 完整复制为 adeTimePanel，保留全部视觉；抽出 16 个碎片到 Libs\adeUtilKit\，`Libs\embeds.xml` 逐行按需加载（TOC 只写一行）；创建 !adeUtilKit 源码权威。**

### 以下为 v7 第一版（v7-r001）历史记录，仅供回溯，不再执行

#### v7-r001-b011 - 2026-12-02 16:55

**LibAdeKit 借鉴 BazCore 补强：新增 Timers/SecretSafe/SettingsSpec/PageBuilders/BlockFactory(全套11种)/SoftDeps/ListDetail；保持极致最小化依赖与现有布局；修正 IMPORT/SYNC 过时表述。**

#### v7-r001-b010 - 2026-12-02 01:55

**TOC 标题统一为 [ADE] 前缀；同步库 b010 OptionsStub API。**

#### v7-r001-b009 - 2026-12-01 23:55

**同步库 b009 自包含 OptionsStub API。**

#### v7-r001-b008 - 2026-12-01 23:38

**补统一页签开关与库登记（含 tooltip/图标/点击切换）；补原生设置入口；同步库 b008。**

#### v7-r001-b007 - 2026-12-01 23:16

**同步库 b007：恢复 RefreshTabs 的 tabs 局部变量，修复 tContains 参数报错。**

#### v7-r001-b006 - 2026-12-01 22:57

**移除 chrome 运行时补丁代码；同步库 b006 直接删除式精简。**

#### v7-r001-b005 - 2026-12-01 22:51

**chrome 统一隐藏；同步库 b005 本地化词条修复，设置窗保持 RegisterTab 同款。**

#### v7-r001-b004 - 2026-12-01 22:33

**设置窗改为与 adeTrackList 同款的 RegisterTab（左侧导航树 + 右侧选项区），内置库扩至 21 文件。**

#### v7-r001-b003 - 2026-12-01 18:58

**库加载改为 `Libs\embeds.xml` 单入口（FramePosition/Meta/DateFormat 三单拷文件），同步 LibAdeKit b003 本地化内联方案。**

#### v7-r001-b002 - 2026-12-01 18:02

**并入原 adeAchDateFormat 为功能模块：成就日期格式化进统一存档与自绘设置窗，三个扩展（原生/Krowi/Prat）保持；新增 /aadf 命令别名。**

#### v7-r001-b001 - 2026-12-01 17:18

**ADE v7 首版移植：新插件名 adeTimePanel；只单拷 LibAdeKit 的 FramePosition/Meta 两文件；保留自绘设置窗并将标题改为 TOC 插件名；确认已含 adeTimerHUD 全部时钟更新，不纳入非时钟模块。**
