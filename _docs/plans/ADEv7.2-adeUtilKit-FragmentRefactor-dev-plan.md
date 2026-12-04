# ADE v7.2 adeUtilKit 碎片化 API 全面梳理规划

> 日期：2026-12-03　用户指令：碎片化 API 的真正用意是把重复性动作/逻辑封闭成 API，
> 单文件尽量最小化，一个文件不塞多个功能；需要组合的另起文件消费单功能文件。
> 新插件触及旧 API 更新时，同步修正使用该 API 的插件与库 adeUtilKit。
> 当前落地插件仅 `adeTimePanel`、`adeMacroAssistant`，按此标准全面梳理。

## 一、判定标准

1. **单功能文件**：一个文件只提供一类能力（如「颜色转换」「路径读写」「行原语」）。
2. **组合文件**：消费多个单功能文件，提供面向宿主的成品 API；组合文件本身不再实现底层逻辑。
3. **同域小工具保留**：文件内容均属同一能力域且总量 < 40 行（如 Color 全为颜色转换、Button 全为按钮），不强行拆。
4. **三副本同步**：任何碎片改动必须同步 `adeTimePanel/Libs/adeUtilKit/`、`adeMacroAssistant/Libs/adeUtilKit/`、顶层 `!adeUtilKit/`，并更新三份 `embeds.xml`。

## 二、现状盘点（顶层 !adeUtilKit，25 个 Lua 文件）

### 2.1 需要拆分（7 个文件塞了多个独立功能）

| 文件 | 行数 | 塞入的功能 | 拆法 |
|---|---|---|---|
| `SettingsUI/Window.lua` | 164 | 建窗、标题栏、TabBar、滚动容器、Layout、生命周期 | 拆 3 个：FrameShell（建窗）/ ScrollContent（滚动+Layout）/ Window（组合） |
| `MinimapButton.lua` | 197 | 定位算法、材质解析、按钮创建 | 拆 3 个：IconTexture（材质）/ MinimapOrbit（定位）/ MinimapButton（组合） |
| `Widgets/Edit.lua` | 103 | 单行输入框、多行输入框 | 拆 2 个：TextEdit / MultiEdit |
| `SettingsUI/Row.lua` | 56 | 行原语、分组标题、说明行 | 拆 2 个：Row（原语）/ Section（标题+说明） |
| `Function/ConfigShare.lua` | 139 | 明文编解码、Base64 组合、spec 构造 | 拆 2 个：PlainCodec（明文）/ ConfigShare（组合） |
| `Widgets/Dropdown.lua` | 98 | 下拉框、字体双下拉 | 拆 2 个：Dropdown（Select）/ FontPair（消费 _MakeDropdown） |
| `Widgets/ColorSwatch.lua` | 55 | 颜色控件、勾选+颜色同行 | 拆 2 个：ColorSwatch（Color）/ ToggleColor（组合） |

### 2.2 保留（单功能或同域小工具，无需拆）

`Locale.lua`、`MergeDefaults.lua`、`Metadata.lua`（Title+Notes 同属 TOC 元数据）、`Color.lua`、`FramePosition.lua`、`Format.lua`（FormatValue+Items 同属格式化）、`Path.lua`、`Label.lua`、`TabBar.lua`、`Checkbox.lua`、`Range.lua`、`Button.lua`、`SideBySide.lua`、`TimeTooltip.lua`、`ShareString.lua`、`ContextMenu.lua`、`SettingsUI/Constants.lua`。

## 三、拆分后文件清单与职责

### 3.1 SettingsUI 域

| 新文件 | 职责 | 对外 API |
|---|---|---|
| `SettingsUI/FrameShell.lua` | 建窗：尺寸 WIN_W/H、DIALOG、Backdrop、`SetToplevel(true)`、拖动注入、标题栏（Metadata 标题）、关闭按钮 | `S.FrameShell.Create(spec) → frame` |
| `SettingsUI/ScrollContent.lua` | ScrollFrameTemplate + `ScrollUtil.InitScrollFrameWithScrollBar` + content + Layout 排布 | `S.ScrollContent.Create(frame, top) → {scroll, content, Layout}` |
| `SettingsUI/Window.lua` | 组合：消费 FrameShell + ScrollContent + TabBar，提供 Toggle/Show/Hide/Refresh/SelectPage | `S.Window.Create(spec) → win` |
| `SettingsUI/Row.lua` | 行原语：AddRow/AddRefresh/RowFor/ColX/ColW | 同名 |
| `SettingsUI/Section.lua` | 分组标题 + 说明行 | `S.Subheading` / `S.Note` |

### 3.2 Function 域

| 新文件 | 职责 | 对外 API |
|---|---|---|
| `Function/IconTexture.lua` | 图标材质三态解析与等比缩放（FilePath/FileID/Atlas） | `ns.IconTexture.Apply` / `.Resolve` |
| `Function/MinimapOrbit.lua` | 小地图角度定位与拖动换算（纯几何） | `ns.MinimapOrbit.Place` / `.AngleFromCursor` |
| `Function/PlainCodec.lua` | 明文配置串编解码（转义、字段类型） | `ns.PlainCodec.Encode` / `.Decode` |
| `Function/ConfigShare.lua` | 组合：消费 PlainCodec + ShareString，提供统一 Encode/Decode/Spec | `ns.ConfigShare.*`（不变） |
| `MinimapButton.lua` | 组合：消费 IconTexture + MinimapOrbit，创建小地图按钮 | `ns.MinimapButton.Create`（不变） |

### 3.3 Widgets 域

| 新文件 | 职责 | 对外 API |
|---|---|---|
| `Widgets/TextEdit.lua` | 单行输入框（原生 InputBoxInstructionsTemplate） | `S.Edit` |
| `Widgets/MultiEdit.lua` | 多行输入框（原生 InputScrollFrameTemplate） | `S.Multiline` |
| `Widgets/Dropdown.lua` | 下拉框原语 + 单选行 | `S._MakeDropdown` / `S.Select` |
| `Widgets/FontPair.lua` | 字体双下拉（消费 `_MakeDropdown`） | `S.FontPair` |
| `Widgets/ColorSwatch.lua` | 色块原语 + 颜色行 | `S._MakeColorSwatch` / `S.Color` |
| `Widgets/ToggleColor.lua` | 勾选+颜色组合行（消费 `_MakeCheckbox` + `_MakeColorSwatch`） | `S.ToggleColor` |

## 四、宿主改动点

1. **三份 `embeds.xml`**：按新文件清单逐行加载，顺序为「原语 → 组合 → 宿主业务」。
2. **两个插件业务代码**：API 名保持不变（`S.Edit`/`S.Multiline`/`S.Color`/`S.ToggleColor`/`S.Select`/`S.FontPair`/`S.Subheading`/`S.Note` 均为最小单功能 API），无需改调用；仅加载清单变化。
3. **顶层 `!adeUtilKit/embeds.xml`**：同步新文件。
4. **版本四件套**：两个插件 bump，README/CHANGELOG/各自开发计划同步；本规划文档记录拆分明细。

## 五、API 依据（拆分不改行为）

- 所有 API 均为现有代码搬迁，无新增暴雪 API。
- 保留既有依据：`SetToplevel`（`_2-1_Widget_API.md:899`）、`ScrollUtil`（项目记忆 12.x 手动布局标准）、材质三态（`_2-1_Widget_API.md:255,283`、`_1-1_Main.md:8771`）、定位算法（`_temp/Stats/Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:120-139`）。

## 七、执行记录（2026-12-03 完成）

按三批执行，每批验证后推进（用户确认节奏）：

- **第一批 SettingsUI**：`Window.lua`（164 行）拆为 `FrameShell.lua`（建窗/标题栏/关闭）+ `ScrollContent.lua`（滚动+Layout）+ `Window.lua`（纯组合：组装/切页/生命周期）；`Row.lua`（56 行）拆为 `Row.lua`（行原语）+ `Section.lua`（Subheading/Note）。Lua 实跑 Create 流程通过（toplevel、切页回调、rows 创建）。
- **第二批 Function**：`MinimapButton.lua`（197 行）拆为 `Function/IconTexture.lua`（材质三态）+ `Function/MinimapOrbit.lua`（定位几何）+ `MinimapButton.lua`（纯组合：按钮/事件）；`ConfigShare.lua`（139 行）拆为 `Function/PlainCodec.lua`（明文编解码）+ `ConfigShare.lua`（纯组合：路由/Spec）。Lua 实跑材质分派（atlas/path/FileID/TOC 解析）与定位角度通过。
- **第三批 Widgets**：`Edit.lua`（103 行）拆为 `TextEdit.lua`/`MultiEdit.lua`（旧文件删除）；`Dropdown.lua` 拆出 `FontPair.lua`（消费 `_MakeDropdown`）；`ColorSwatch.lua` 拆出 `ToggleColor.lua`（消费 `_MakeCheckbox`+`_MakeColorSwatch`）。

**同步**：三份副本（ATP/AMA/顶层）+ 三份 embeds.xml 全部更新；按「未用能力不加载」ATP 只取 IconTexture/MinimapOrbit 不取 PlainCodec/ConfigShare。

**验证**：119 个 Lua 文件语法通过；三份 embeds 引用文件全部存在（无缺失）。版本：ATP v7-r002-b020、AMA v7-r002-b018。

## 六、验证方案

1. 91 个 Lua 文件语法检查（两插件 + 顶层库）。
2. Lua 实跑：Window 组合创建、IconTexture 六类材质分派、PlainCodec 往返、MinimapOrbit 定位。
3. 三副本一致性检查（逐文件比对）。
4. 进游戏验证清单交用户：设置窗叠放/点击置顶、小地图图标显示与拖动、明文导出导入、所有控件显示与交互。
