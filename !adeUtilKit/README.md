# adeUtilKit — ADE v7 第二版（v7-r002+）碎片化共享基础库

## 定位

本目录是 ADE v7r2 共享代码的**源码权威与全集清单**，不作为独立 AddOn 加载（`X-NoLoad: 1`）。

新方向与旧的 `!LibAdeKit` 根本不同：

1. **不先建共享框架**：开发插件时，把可共享的代码放进该插件自身的 `Libs\adeUtilKit\` 目录。
2. **按需逐文件引用**：宿主 `Libs\embeds.xml` 逐行加载实际用到的碎片，TOC 只写 `Libs\embeds.xml` 一行，未用的能力不加载、不打包。
3. **每开发一个插件就回填本目录**：从完成开发的插件同步新增/修订的碎片到本目录；下一个插件开发前先复盘这里再复用。
4. **极致碎片化**：一个独立能力一个文件，能拆就拆，避免大文件牵连无关依赖。

## 目录结构与职责

| 文件 | 职责 | 依赖 |
|---|---|---|
| `Locale.lua` | 多语言注册表 API（`Register`/`Pick`），语言文件通过它注册文案 | 纯 Lua |
| `Color.lua` | 存档颜色 hex 解析/生成（3 个纯 Lua 函数） | 无 |
| `FramePosition.lua` | 窗口定位、钳制、拖拽（9 个方法，零依赖） | 暴雪原生 |
| `MergeDefaults.lua` | 存档默认值深合并 | 纯 Lua |
| `Metadata.lua` | 从 TOC 元数据拼装标题图标+标题文本 | `C_AddOns` |
| `Function/DateFormat.lua` | 成就完成日期格式化（7 预设 + custom，`LocalizeDateFormat` / `FormatDate`） | 纯 Lua |
| `SettingsUI/Constants.lua` | 设置界面常量与共享状态 `ns.SettingsUI` | 无 |
| `SettingsUI/Path.lua` | `P/ReadPath/WritePath/Apply/SetValue` | Constants |
| `SettingsUI/Label.lua` | 行内标签文本工厂 | Constants |
| `SettingsUI/Row.lua` | 行创建、刷新登记、分组标题/说明行 | Constants、Label |
| `SettingsUI/Format.lua` | 数值格式化、表转 items | 纯 Lua |
| `Widgets/Checkbox.lua` | 原生 `SettingsCheckboxTemplate` 勾选行 | SettingsUI 基础 |
| `Widgets/ColorPicker.lua` | 12.x 原生取色器写入 | Color、Path |
| `Widgets/ColorSwatch.lua` | 原生色块 + 勾选色块同行 | Checkbox、ColorPicker |
| `Widgets/Dropdown.lua` | 原生下拉框 + 字体双下拉 | SettingsUI 基础 |
| `Widgets/Range.lua` | 原生 `MinimalSliderWithSteppersTemplate` | SettingsUI 基础 |
| `Widgets/Button.lua` | 原生按钮与按钮行 | SettingsUI 基础 |
| `Widgets/SideBySide.lua` | 多控件同行并排（引用上列工厂） | 全部 Widgets |

## 复制到新插件时的规则

1. 从本目录拷贝**需要的碎片**到新插件的 `Libs\adeUtilKit\`，不要整包复制。
2. 每个碎片顶部 `local ns = _G.ADE_TimePanel or {}` 是**宿主绑定**：改成新插件的 `ns` 全局变量名。
3. 在宿主 `Libs\embeds.xml` 中按依赖顺序逐行加载：

```
Libs\adeUtilKit\Color.lua
Libs\adeUtilKit\SettingsUI\Constants.lua
Libs\adeUtilKit\SettingsUI\Path.lua
Libs\adeUtilKit\SettingsUI\Label.lua
Libs\adeUtilKit\SettingsUI\Row.lua
Libs\adeUtilKit\SettingsUI\Format.lua
Libs\adeUtilKit\Widgets\Checkbox.lua
... （只列实际使用的）
```

4. 在插件开发中对碎片做的**任何修订**，必须同步回本目录（源码权威），保持单向一致。

## 来源

大部分碎片由 `_backup/ADEv6-2026-12-01/ADE_TimePanel/` 的 v6 代码拆分而来；`TimeTooltip.lua` 自 `_temp/_EQoL/EnhanceQoL/Core/Streams/Stream_Time.lua:57-90,259-308` 移植（排除保存副本与重置行），首个应用插件为 `adeTimePanel/`（v7-r002-b002）。拆分时保持原逻辑一比一，仅做以下必要改造：

- local 辅助函数改为挂在共享表 `S`（`ns.SettingsUI`）上，供跨文件调用：`S._MakeCheckbox`、`S._MakeDropdown`、`S._MakeColorSwatch`、`S._MakeButton`、`S._OpenColorPicker`。
- 元数据拼装抽为纯函数 `ns.Metadata.Title(addonName)`，返回 `iconText, metaTitle`，控件创建留宿主。
- `MergeDefaults` 从 `Core.lua` 抽为 `ns.MergeDefaults`。
