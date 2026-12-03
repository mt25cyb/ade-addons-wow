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
