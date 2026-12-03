# adeMacroAssistant

按职业自动生成 7 类宏（净化 / 驱散 / 打断 / 战复 / 疾跑 / 嘲讽），调整宏界面尺寸并提供搜索栏。ADE v7 第二版（碎片化 `adeUtilKit`）移植版。

- 版本：`v7-r002-b021`
- 客户端：12.1.5（`## Interface: 120105`）
- 依赖：**零硬依赖**；`Libs\embeds.xml` 逐行加载内置碎片（TOC 只写一行）
- 存档：`ADEDB_MACROASSISTANT.settings.*`（旧 `ADEMA_DB.profile` 不迁移，需重新配置）

## 功能

- 7 类宏按职业法术表自动创建 / 改名 / 清理，支持自定义前缀。
- 宏界面垂直 / 水平双布局，列数、行数、文本区高度 / 宽度可调；搜索栏可过滤宏名与宏体。
- 宏配置导入 / 导出（仅自动宏的名称与宏体，`ADEMA!` 前缀的 CBOR+压缩+Base64 字符串）。

## 设置界面

自绘单窗（860×680），标题栏下方是**极简选项页标签行**（与标题栏等高 30px，纯文本 + 1px 下划线，选中白字白线、未选中灰字，无底色填充）：

| 选项页 | 内容 |
|---|---|
| 宏界面 | 宏界面尺寸调整（启用、布局、双布局行列、文本区高 / 宽、重置当前布局）+ 搜索栏（启用、搜索宏内容） |
| 自动宏 | 宏名前缀（启用自动宏、启用前缀、前缀字符）+ 7 类宏各一组（启用、基名、宏体内嵌多行编辑 + 灰色占位符说明） |
| 导入 / 导出宏 | 生成导出字符串（Base64 或明文，由「导出为明文」勾选决定，默认 Base64）、导入框实时校验（明文与 Base64 均支持）、导入按钮 |

**只有 1 个选项页时标签行整行隐藏，内容区上移 30px 释放空间**（`SettingsUI/TabBar.lua` 的 `ShouldShow`）。

## 命令

`/adeMacroAssistant`、`/adema`、`/adeMA` 打开 / 关闭设置窗口。

## 目录

| 文件 | 内容 |
|---|---|
| `Libs/adeUtilKit/` | 碎片：Locale/MergeDefaults/Metadata、Function/{ShareString,ConfigShare,ContextMenu}、SettingsUI/{Constants,Path,Label,Row,Format,TabBar}、Widgets/{Checkbox,Dropdown,Edit,Range,Button,SideBySide} |
| `Locales/` | enUS / zhCN / zhTW，走 `ns.Locale.Register` |
| `InitDB.lua` | `ns.defaults.settings` 单一真源、Bus / CopyTable / ResetSubtree |
| `Modules/AutoMacroData.lua` | 7 类宏的技能 ID 表 |
| `Modules/AutoMacro.lua` | 按职业解析法术、宏创建 / 改名 / 清理 |
| `Modules/MacroUIResize.lua` | 宏界面双布局重排与几何还原 |
| `Modules/MacroSearch.lua` | 宏界面搜索栏、过滤与原生右键菜单 |
| `Core.lua` | 私有表、存档装配、模块调度、slash 命令 |
| `Settings.lua` | 导入导出 payload 构造 / 校验 / 写回 |
| `Options.lua` | 自绘设置窗 + 三选项页标签行 |

## 进游戏验证清单

1. `/reload` 无 Lua error；`/adema` 打开自绘设置窗，标题栏下出现三个极简标签，可切换页。
2. 「宏界面」改值即时生效；切换布局模式后对应滑块范围与数值正确；「重置当前布局」只重置当前模式。
3. 「自动宏」7 类基名 / 宏体内嵌编辑即时生效；导出串生成、导入实时校验与写回可用。
4. 宏界面搜索栏设置按钮弹出原生右键菜单（搜索正文 / 切换布局 / 打开设置）。
5. 只保留一个选项页时标签行隐藏、内容区上移（单页场景验证）。
6. 三语切换无硬编码文案；Lua 语法检查 0 error。
