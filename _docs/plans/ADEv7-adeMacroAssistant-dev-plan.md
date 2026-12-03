# adeMacroAssistant v7 移植开发计划

> - v7 第一版 **（历史文档，§一–§四为 r001 记录）** 基于 `!LibAdeKit` 的 v7-r001 架构，已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。**当前基线 `adeMacroAssistant/` v7-r002-b012，详见 §五。**

## 五、v7r2 移植（v7-r002-b001，2026-12-03）

**用户决策（2026-12-03）**：① 存档迁至 `ADEDB_MACROASSISTANT.settings.*`，旧 `ADEMA_DB.profile` 不迁移；② 选项页分 3 页（宏界面 / 自动宏 / 导入导出）；③ 缺失依赖（ShareString / ShowContextMenu）都移植为碎片，控件尽量用暴雪原生模板。

**真实依据**：v6 备份 `_backup/ADEv6-2026-12-01/adeMacroAssistant/`（toc:14 硬依赖 ade_UIKit、Options.lua:340-354 RegisterTab 三分区、InitDB.lua:60-130 defaults、Modules/ 共 1552 行）；v7 参考 `adeTimePanel/Libs/embeds.xml:3-20`、`adeTimePanel/Settings.lua:211-266`。

**改动清单**：

| 项 | 落点 |
|---|---|
| 骨架 | `adeMacroAssistant/adeMacroAssistant.toc` 零 Dependencies；`Libs/embeds.xml` 逐行加载 16 个碎片 |
| 碎片 | 从 `adeTimePanel/Libs/adeUtilKit/` 拷贝并改 ns 绑定为 `_G.adeMacroAssistant`；裁剪 Color/FramePosition/TimeTooltip/ColorPicker/ColorSwatch |
| 新增碎片 | `Function/ShareString.lua`（v6 ShareString:20-65）、`Function/ContextMenu.lua`（v6 ContextMenu:19-163）、`SettingsUI/TabBar.lua`、`Widgets/Edit.lua`；已同步顶层 `!adeUtilKit/` |
| 本地化 | `Locales/*.lua` 改 `ns.Locale.Register`；`InitDB.lua` 用 `ns.Locale.Pick()` |
| 存档 | `InitDB.lua` `ns.defaults.settings`；4 个业务模块 `db.profile` → `db.settings` |
| 业务模块 | `MacroSearch.lua:253-256` 菜单取库点改 `ns.ContextMenu.Show`；其余逐字迁入 |
| 入口 | `Core.lua` 零依赖装配（`ADEDB_MACROASSISTANT.settings` + MergeDefaults + PLAYER_LOGIN）；`Settings.lua` payload 去 GetOF |
| 设置窗 | `Options.lua` 自绘 860×680，标题栏 30px + TabBar 30px，scroll 从 -66 起；`S.rows` 按页重建；`S.Edit`/`S.Multiline` 原生 InputBoxTemplate + ScrollFrameTemplate |
| 四件套 | TOC / CHANGELOG / README / 本计划一致 bump `v7-r002-b001` |

**TabBar 规格**：`SettingsUI/TabBar.lua` 高 30px（与标题栏等高），纯文本 + 1px 下划线，选中白字白线、未选中灰字，无底色填充；`M.ShouldShow(pages)` 在页数 < 2 时返回 false，调用方不建标签行且 scroll 顶边上移 30px 释放空间。

### v7-r002-b002 - 2026-12-03（运行报错修复）

**依据**：`_docs/_debug.log` 两条报错 + 用户截图（窗口空内容、尺寸非 860×680）。
**根因与修法**：
1. `Options.lua:194 attempt to index upvalue 'content'`：Build 中 `TabBar.Create` 在 `scroll/content` 之前创建，其内部 `Select(pages[1].key)` 立即回调 `onSelect` → `ShowPage` → `Layout()` 访问 nil。修法：`TabBar.Create` 拆出 `Highlight`（仅视觉，初始化/Refresh 用）与 `Select`（含回调，仅点击用），初始化只调 `Highlight`；`ns.RefreshSettings` 改用 `Highlight`。
2. `Edit.lua:55 attempt to call a nil value`：`SetMinMaxHeight` 是 UIKit 自绘控件方法，原生 `EditBox` 没有。修法：改 `edit:SetHeight(h)`。
3. 窗口 860×680 但 `Constants.lua` 仍 720×560，碎片按 720 布局。修法：`adeMacroAssistant` 本地 `S.WIN_W/H` 改 860/680，`Options.lua` 局部常量改读 `S.WIN_W/H`（单一真源）；顶层 `!adeUtilKit` 的 Constants 不动（adeTimePanel 仍 720×560）。
**验证**：28 个 Lua 文件通过语法解析；尺寸与回调逻辑已复核；进游戏清单见 README。

### v7-r002-b003 - 2026-12-03（内容错乱修复）

**依据**：`_docs/_debug.log` 的 `Label.lua:11 bad argument #1 to 'SetText'` + 用户截图（多页重叠、控件溢出、内容在背景底下）。
**根因与修法**：
1. **多页重叠 / 溢出 / 层级错乱（同一根因）**：`SettingsUI/Row.lua:8` 用 `S.content` 作所有行的父节点，但 `Options.lua` 只创建局部 `content`，从未赋给 `S.content`，导致行挂到 UIParent——不受 scroll 裁剪（溢出）、不在窗口层级内（背景底下）、切页 `content:GetChildren()` 隐藏不到（重叠）。修法：`Build()` 补 `S.frame = frame`、`S.scroll = scroll`、`S.content = content`（对齐 `adeTimePanel/Settings.lua:215,253,258`）；`Layout()`/`ShowPage()` 统一改用 `S.content`。
2. **`SetText(function)` 报错**：`Options.lua:185` 的 `S.Note(function() return importStatus end)` 传函数，而 `Note` 直接 `MakeLabel → SetText(function)`。修法：`SettingsUI/Row.lua` 的 `Note` 支持函数文本——初次求值后 `SetText`，并登记 `AddRefresh` 动态刷新；已同步顶层 `!adeUtilKit`。
**验证**：28 个 Lua 文件通过语法解析；`S.frame/scroll/content` 三处赋值已核对；进游戏清单见 README。

### v7-r002-b004 - 2026-12-03（标签三态 / 写值 / 多行框）

**依据**：用户截图两张 + 反馈「标签无边框与状态、自动宏选项无法设置、多行框无实体」。
**根因与修法**：
1. **自动宏选项无法设置**：`BuildAutoPage` 的 `set = Apply` 只调 `ns:ApplyAll()`，从不写存档（`S.SetValue` 才写）。修法：新增 `ApplyValue(key, value)` → `S.SetValue(key, value)`，所有自动宏 Toggle / Edit / Multiline 的 set 改为该函数；`S.SetValue` 内部 `S.Apply` → `ns:ApplyAll()` 已含 AutoMacro.Refresh。
2. **多行框无实体**：`CreateFrame("EditBox", nil, scroll)` 无模板、无背景，且创建时 `scroll:GetWidth()` 不可靠。修法：改 `BackdropTemplate` + WHITE8X8 底色（0.04/0.9）与 1px 固定灰边（0.45），用 `SetPoint` 锚到 scroll 左右（右侧留 20px 给滚动条）+ `SetHeight(h)`。
3. **标签行样式**：`SettingsUI/TabBar.lua` 重写——每标签为 `BackdropTemplate` 按钮，1px 边框 + 深色底（0.06/0.7），三态：激活（白边 0.9 + 白字 + 底部白线）、未激活（暗边 0.35 + 灰字）、指向（亮边 0.72 + 提亮字）。`OnEnter`/`OnLeave` 切 hover，`Highlight` 仅视觉、`Select` 含回调。均为固定黑白灰，不随主题色。
**验证**：28 个 Lua 文件通过语法解析；TabBar / Edit 已同步顶层 `!adeUtilKit`；进游戏清单见 README。

### v7-r002-b005 - 2026-12-03（多行框实体可见）

**依据**：用户截图（宏体标签下仍为空白）+ 原生实证 `z-ref_wow-dev-git/wow-ui-source/Interface/AddOns/Blizzard_MacroUI/Blizzard_MacroUI.xml:117-182`、`z-ref_wow-dev-git/wow-ui-source/Interface/AddOns/Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.lua:21-59`。
**根因**：上一版把背景画在 EditBox 自身的 Backdrop 上，而原生宏体是「独立背景兄弟帧 + 无模板多行 EditBox」；给 EditBox 套 Backdrop 在此布局下不产生可见实体。
**修法**：`Widgets/Edit.lua` 的 `Multiline` 照原生重做——① 独立 `TooltipBackdropTemplate` 兄弟帧作背景（自带暴雪边框纹理）；② `ScrollFrameTemplate` 内嵌 `CreateFrame("EditBox", nil, scroll)` 无模板 + `SetMultiLine(true)`，宽度用 SetPoint 锚定自适应；③ 原生滚动三件套 `ScrollingEdit_OnCursorChanged` / `OnTextChanged` / `OnUpdate(self, elapsed, scroll)` 驱动。已同步顶层 `!adeUtilKit/Widgets/Edit.lua`。
**验证**：28 个 Lua 文件通过语法解析；原生 API 引用逐条有源码依据；进游戏清单见 README。

### v7-r002-b006 - 2026-12-03（内容填充 / 标题位置 / 窗口尺寸 / 明文导出）

**依据**：用户截图与四项要求；原生 `InputBoxTemplates.lua:27-39` 的 `ScrollingEdit_SetCursorOffsets`（OnLoad 调用）。
**根因与修法**：
1. **多行框内容不填充**：原生 OnLoad 会 `ScrollingEdit_SetCursorOffsets(self,0,0)`，我们的无模板 EditBox 漏掉，导致 `ScrollingEdit_OnUpdate` 读 `cursorOffset=nil` 行为异常。修法：注册脚本后显式 `ScrollingEdit_SetCursorOffsets(edit,0,0)` 并 `edit:SetText(Current() or "")` 填一次。
2. **「宏体」标题位置**：`MakeLabel` 默认 `SetPoint("LEFT",...,0)` 垂直居中落在框内。修法：多行框标题改为自建 FontString 锚 `TOPLEFT` y=0，背景帧下移 24px。
3. **窗口尺寸**：用户确认 v7 统一 720×600。修法：两个插件与顶层 `!adeUtilKit` 的 `Constants.lua` 均改 `S.WIN_W/H = 720/600`；公约新增 §三.5。
4. **明文导出**：`Settings.lua` 新增 `PLAIN_PREFIX="ADEMA!P1:\n"` 与 `EncodePlain`/`DecodePlain`（每行 `type|enabled|base|body`，body 换行转义 `\n`、竖线 `\|`、反斜杠 `\\`）；`Options.lua` 导入先试明文再回退 Base64，`SideBySide` 扩展 `Execute` 工厂，导出按钮右侧加「导出为明文」勾选（运行时变量 `exportPlain`，默认 false）。三语新增 `LABEL_EXPORT_PLAIN`/`MSG_PLAIN_HINT`。
**验证**：28 个 Lua 文件语法通过；明文往返实跑 body/base 一致（`ADEMA!P1:` 前缀、err=nil）；尺寸与三语键已核对。

### v7-r002-b007 - 2026-12-03（刷新中断修复 / 导入导出 API 化）

**依据**：`_docs/_debug.log` 的 `Path.lua:11 attempt to index local 'key' (a nil value)` + 用户三项要求。
**根因与修法**：
1. **运行报错 + 多行框空白（同一根因）**：`Widgets/Checkbox.lua:37` 等 5 处用 `spec.get and spec.get() or ReadPath(spec.key)`；「导出为明文」勾选框无 `key` 且 `get()` 返回 `false`，被 Lua `or` 当作假值回退执行 `ReadPath(nil)` 抛错，异常中断 `RefreshSettings` 遍历，后续所有行（含多行框）刷新不执行。修法：5 处改为显式 `if spec.get ~= nil then ... else ReadPath(spec.key) end`（Checkbox/Dropdown/Edit×2/Range），并同步顶层。
2. **导入导出 API 化**：新增碎片 `Function/ConfigShare.lua` —— 通用 `Encode(payload, spec, plain)` / `Decode(text, spec)` / `EncodePlain` / `DecodePlain` / `Spec(prefix, group, fields, schemaVersion, validate)`；明文格式 `prefix+"P1:\n"` + 每行 `entryKey|field...`，按 spec.fields 类型编解码，转义的 `\|` 不被误切分。`Settings.lua` 只保留宏专属 `SHARE_SPEC`（automacro + enabled/base/body），`EncodePlain`/`DecodePlain` 退化为薄包装；`Options.lua` 导出/导入统一走 `ConfigShare.Encode/Decode`。将来插件整体配置只需换 spec 即可复用。已同步顶层 `!adeUtilKit`。
**验证**：29 个 Lua 文件语法通过；明文往返（薄包装与通用 API）body/base/enabled 全部一致；旧 Base64 串仍兼容。

### v7-r002-b008 - 2026-12-03（原生输入模板重写）

**依据**：用户截图与要求「多行框内容仍空白、滚动条偏右与边框重叠、参考原生宏体框；宏名去标题用暗灰占位；宏体标题改灰色『宏命令内容』」；原生实证 `InputBoxTemplates.xml:72-178`（`InputScrollFrameTemplate` 自带原生边框纹理、`parentKey="EditBox"` 多行编辑框、`Instructions` 暗灰占位、原生滚动脚本与 ScrollBar 定位）、`:180-206`（`InputBoxInstructionsTemplate` 暗灰 Instructions）；`InputBoxTemplates.lua:82-95`（`InputScrollFrame_OnLoad` 设 scrollBarX=-10 与 EditBox 宽度）。
**根因**：此前手工拼 `TooltipBackdropTemplate` + `ScrollFrameTemplate` + 无模板 EditBox + `ScrollingEdit_On*` 三件套，任一环节（cursorOffsets、滚动范围、EditBox 宽度在 OnLoad 时为 0）出错都会导致内容不显示或滚动条错位。原生模板已封装全部正确行为。
**修法**：`Widgets/Edit.lua` 完全改用原生模板——① `S.Edit` 用 `InputBoxInstructionsTemplate`，`spec.placeholder` 写入 `box.Instructions`（暗灰）；② `S.Multiline` 用 `InputScrollFrameTemplate`，取 `scroll.EditBox` 填值，关掉 `CharCount`，OnLoad 后按原生 `:90` 规则重算 `edit:SetWidth(scroll:GetWidth()-18)`；③ 自定义 `onTextChanged` 包在原生日式回调外层，不覆盖原生滚动。布局：`Options.lua` 宏名 `noLabel=true` 填满整行 + 占位 `L.NAME_TYPE`；宏体标题 `labelSmall=true` + 灰色 `{0.72,0.72,0.72}` + 文案 `L.LABEL_MACRO_COMMAND`（三语新增）。
**验证**：29 个 Lua 文件语法通过；原生模板引用逐条有源码行号依据；顶层 `!adeUtilKit` 已同步。

### v7-r002-b009 - 2026-12-03（换行 / 重置宏 / 顺序 / 占位符配色）

**依据**：用户截图（长文本溢出与滚动条重叠）+ 四项要求。
**根因与修法**：
1. **长文本不换行 / 与滚动条重叠**：`InputScrollFrame_OnLoad` 在 CreateFrame 时宽 0，`edit:SetWidth(scroll:GetWidth()-18)` 当时拿到 0 或旧值，EditBox 宽度错误导致长行溢出。修法：`scroll:SetScript("OnSizeChanged", ResizeEdit)` 在锚点布局完成后按原生 `InputBoxTemplates.lua:90` 的绝对宽度公式 `scroll:GetWidth() - 18` 重算 EditBox 宽度，`Instructions` 宽设 `scroll:GetWidth()`。
2. **重置宏按钮**：`Options.lua` 自动宏页把每类 Toggle 改为 `S.SideBySide({Toggle, Execute}, {3,1})`，执行按钮恢复该类 `base`/`body` 为 `ns.defaults.settings.automacro[typeKey]` 默认值（不动 `enabled`），刷新 AutoMacro 与设置页。三语新增 `BTN_RESET_MACRO`。
3. **宏顺序**：`Settings.lua:15` TYPE_ORDER 改为 `interrupt, taunt, sprint, cleanse, purge, dispel, resurrection`，只影响设置页呈现顺序（payload 的 automacro 是 keyed table，导出/导入按 key 匹配，不受顺序影响）。
4. **占位符配色**：`Options.lua` 的 `BodyDesc` 把 `*_SPELL` token 包 `|cffEEE4AE...|r`（淡金 #EEE4AE），其余文案保持原色，经 `S.Note` 的 FontString SetText 支持颜色码。
**验证**：29 个 Lua 文件语法通过；TYPE_ORDER 全部使用点（Settings 的 Build/Validate/Write 与 Options 的循环）已核对；顶层 `!adeUtilKit/Widgets/Edit.lua` 已同步。

### v7-r002-b010 - 2026-12-03（设置项布局调整）

**用户要求**：① 宏界面页「启用界面尺寸调整 / 布局模式」同行；垂直「每行宏数 / 图标行数」同行且两行式滑动条；「文本区额外高度」两行式；水平「每行宏数 / 图标行数」同行且两行式；「启用搜索栏 / 同时搜索宏内容」同行。② 自动宏页「启用自动宏 / 启用宏名前缀 / 前缀字符」三项同行；前缀字符文案去掉「（如'）」。
**修法**：`Options.lua` 对应项全部改 `S.SideBySide`（权重 1:1 或 1:1:1），滑动条加 `sliderLayout = "stacked"`（两行式，标题在上、滑块+编辑框在下）；`SideBySide.lua` 加 `Edit = S.Edit` 工厂以支持前缀字符同行（`Edit` 本身已支持 spec.layout 的 RowFor/ColX/ColW）；三语 `PREFIX_CHAR` 改为「前缀字符 / Prefix character / 前綴字元」。`SideBySide.lua` 已同步顶层。
**验证**：29 个 Lua 文件语法通过；`sliderLayout` 与 `SideBySide` 的 stacked 行高分支已核对（`SideBySide.lua:44-48`）。

### v7-r002-b011 - 2026-12-03（前缀字符同行修复）

**依据**：用户截图——「启用自动宏 / 启用宏名前缀」同行，但「前缀字符」独占下一行且输入框占满整窗。
**根因**：`Widgets/Edit.lua` 的 `S.Edit` 用 `AddRow(ROW_H)` 自建新行，完全忽略 `SideBySide` 传入的 `spec.layout`；宽度按整窗 `WIN_W` 计算而非列宽。其它控件（Toggle/Range/Checkbox）均用 `RowFor(spec)` + `ColX/ColW`。
**修法**：`S.Edit` 改用 `RowFor(spec, ROW_H)`、`ColX(spec)`、`ColW(spec)`；标签宽 `min(200, colW*0.35)`（列宽自适应），输入框 `LEFT` 锚到 `colX+labelW+8`、`RIGHT` 锚到 `colX+colW-6`（列内动态宽度）。顶层 `!adeUtilKit/Widgets/Edit.lua` 已同步。
**验证**：29 个 Lua 文件语法通过；同行三控件均走 `spec.layout` 分支已核对。

### v7-r002-b021 - 2026-12-03（小地图图标冗余清理）

与 ATP 同步清理：InitDB 删 `minimapHide` 与 v6 遗留 `minimap={hide,minimapPos,radius}`；MinimapButton 显隐简化为 `minimapEnabled==true`；IconTexture.Resolve 删未用的 `iconAtlas/iconTexture` 直传分支；Options.lua 删重复的 Apply 调用（S.SetValue→ApplyAll 已覆盖）。冗余零残留，119 个 Lua 文件语法通过，显现实跑正确。

### v7-r002-b020 - 2026-12-03（小地图图标显隐不同步修复）

与 ATP 同步：`UI/MinimapIcon.lua` 的 `db` 改为 getter 函数实时读取 `ns.db.settings`；`MinimapButton.lua` 的 `spec.db` 支持 getter（每次 `DB()` 取当前表），拖动写角度也走 `DB()`。修复 settings 整表替换后图标读旧表导致的显隐不同步与重载后仍显示。三副本同步，119 个 Lua 文件语法通过，实跑显隐链路正确。

### v7-r002-b019 - 2026-12-03（重构回归修复）

**依据**：`_docs/_debug.log` —— `Window.lua:29 attempt to index global 'win' (a nil value)`，切页失效。
**根因**：碎片化拆分时，`local win = {}` 声明在 `S.TabBar.Create` 回调 `function(key) win:SelectPage(key) end` 之后；Lua 的 local 在声明前不可见，回调捕获到的是全局 nil（不是局部变量）。
**修法**：重排 `M.Create` 顺序——先 `sc = S.ScrollContent.Create(...)`、再 `local win = {}` 并定义全部方法、最后建 TabBar（此时回调可安全捕获 win）+ 赋值 `win.tabBar`。三副本同步。
**验证**：119 个 Lua 文件语法通过；实跑 TabBar 回调切页正常（built=a,b，无 nil 报错）。

### v7-r002-b018 - 2026-12-03（adeUtilKit 碎片化 API 全面梳理）

与 ATP 同步全面梳理：7 个多功能文件按「单功能文件 + 组合消费」拆分（详见 `_docs/plans/ADEv7r2-adeUtilKit-FragmentRefactor-dev-plan.md`）。AMA 加载清单改为 TextEdit/MultiEdit/FontPair/PlainCodec 等新碎片；旧 Edit.lua 删除。119 个 Lua 文件语法通过，embeds 引用零缺失。

### v7-r002-b017 - 2026-12-03（设置窗主框架碎片化）

与 ATP 同步：新增 `adeUtilKit/SettingsUI/Window.lua` 的 `S.Window.Create(spec)`，统一封装建窗/标题栏/TabBar/滚动容器/Layout/生命周期，`SetToplevel(true)` 与顶边规则内置。`Options.lua` 删除约 100 行自建框架代码，仅保留 PAGES、page builders 与 spec 回调（`onPageChange` 重建行）。公约新增 §三.5 规定新插件一律走此碎片。Lua 实跑 Create 流程通过，64 个 Lua 文件语法通过。

### v7-r002-b016 - 2026-12-03（设置窗口层级穿透——正解）

与 ATP 同步：撤销 b015 的「不透明背景 + 手动 Raise」，改用 MiliUI 正解 `frame:SetToplevel(true)` + 恢复背景 alpha 0.8。根因依据 `_temp/_Mili's_UI_Package/MiliUI/Libs/MiliUIWidgets/Widgets.lua:838-847`（Raise 只抬面板自身，子框按 level 交错穿透；toplevel 让整窗连子孙扁平化为一层、点击自动置顶）；`Frame:SetToplevel` 见 `_2-1_Widget_API.md:899`。窗口内无自设高 level 的弹窗（grep 确认），64 个 Lua 文件语法通过。

### v7-r002-b015 - 2026-12-03（设置窗口层级隔离）

与 ATP 同步：设置窗口背景 alpha 0.8 → 1（不透明），`OnMouseDown`/`OnDragStart` 与 `Settings.Toggle` 的 Show 分支均加 `frame:Raise()`，多插件设置窗叠放时激活窗口完整盖住下层。`Frame:Raise()` 依据 `_2-1_Widget_API.md:825`。64 个 Lua 文件语法通过。

### v7-r002-b014 - 2026-12-03（小地图图标变形修复）

`MinimapButton.ApplyIcon` 的 atlas 分支改 `SetAtlas(atlas, false)` + `C_Texture.GetAtlasInfo` 按宽高比等比缩放到 20×20（照 `Boussole_TrackerExt/Emphasis.lua:33-73` 已验证实现），修复 `useAtlasSize=true` 用 atlas 原始尺寸覆盖导致的溢出/变形。三份副本同步，64 个 Lua 文件语法通过，实跑分派验证通过。

### v7-r002-b013 - 2026-12-03（小地图材质三态）

**改动**：共用 `adeUtilKit/MinimapButton.lua` 新增 `M.ApplyIcon`/`M.ResolveIcon`，支持单独指定（atlas/path/fileID）> TOC IconAtlas > TOC IconTexture（路径/FileID）的材质解析；宿主 `UI/MinimapIcon.lua` 改为传 `addonName` 由碎片统一解析。56 个 Lua 文件（ATP+AMA）语法通过，六类入参实跑分派正确。
**依据**：项目图标源三态规范（FilePath/FileID/Atlas）+ API 查证（`_2-1_Widget_API.md:255,283`、`_1-1_Main.md:257`）。

### v7-r002-b012 - 2026-12-03（小地图图标 / 三按钮平分）

**改动**：新增 `UI/MinimapIcon.lua`（左键 `ns.Settings.Toggle()` 打开设置、右键无功能），图标取 TOC IconAtlas；`InitDB.lua` 加 `minimapEnabled=false/minimapAngle=225/minimapHide=false`；`Options.lua` 把「小地图图标」勾选项置于「宏界面尺寸调整」分组上方；Core 的 Init/ApplyAll 装配 Build/Apply；共用 `adeUtilKit/MinimapButton.lua` 碎片（由 ATP 同步，与顶层一致）；`Widgets/Button.lua` 的 `ExecuteRow` 修正 avail 计算使三按钮同行平分。
**验证**：64 个 Lua 文件（ATP+AMA）语法通过；小地图装配链已核对。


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
