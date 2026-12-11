# adeStatPlus

属性信息面板（ADE v7.2 原生重写，`v7-r002-b008`）。

## 定位

- 私有表 `adeStatPlus` + 宿主内置 `Libs/adeUtilKit/` 碎片 + `SettingsUI/Window` 双页设置窗 + 小地图按钮。
- 存档变量保留 `ADEDB_STATPLUS`；装配时把旧配置子表一次性迁移到 `settings.*`，缺失键由 `ns.MergeDefaults` 补全。已有 `settings` 不会被旧档覆盖。
- 外部扩展 GearInsight / ClassCodex 与可选 `LibSharedMedia-3.0` 保持原有接入方式。

## 模块

| 模块 | 说明 |
|---|---|
| `Data/StatDefs.lua`、`Modules/SourceRegistry.lua`、`Modules/Collector.lua`、`Extend/Ext_*.lua` | 业务数据与推荐值来源注册表，逻辑保持 v6.5 |
| `Modules/Media.lua` | 字体/材质表：内置默认项 + 可选 LSM 介质即时合并 |
| `Modules/Bars.lua`、`Modules/Panel.lua` | 数据面板行内进度条与属性文本渲染 |
| `Modules/CharPanel.lua` | 角色面板内嵌进度条、滚动容器与诊断 |
| `Modules/SortWindow.lua` | 显示/排序/颜色侧窗，锚定设置窗 shell |
| `Options.lua` | `general` / `charpanel` 两页设置窗，行类型映射到碎片真实工厂 |
| `Libs/adeUtilKit/` | 按 `Libs/embeds.xml` 依赖顺序加载的单功能碎片 |

## 命令

只使用两条命令，效果相同：都直接打开设置窗口。

- `/adestatplus` 打开设置窗口
- `/adesp` 打开设置窗口

面板显隐走小地图按钮左键；排序窗走设置页「常规」页的「打开排序窗口」按钮；角色面板进度条在「角色面板」页配置。

角色面板内嵌进度条直接挂在原生属性行内、文字下方：左端对齐「爆击:」等标签的冒号右侧（黄字右缘），右端对齐右侧数值右缘；层级低于行一级，条作背景不遮挡文字。不增高原生行、不移动 Label/Value、不 reparent 原生面板（b004 移除自建滚动容器，此前的「属性变动后下方内容全部消失」由此根治）。

## 加载顺序

`Libs/embeds.xml` → `Locales/*` → `InitDB.lua` → `Data/StatDefs.lua` → `Modules/SourceRegistry.lua` → `Extend/*` → `Modules/*` → `Options.lua` → `Core.lua`。

`Modules/SourceRegistry.lua` 必须先于 `Extend/*`，因为扩展文件在加载期调用 `Sources.Register`。

## 验证清单（需进游戏确认）

1. `/reload` 后面板出现且可拖动/折叠/锁定；数据行随装备/等级刷新。
2. 小地图按钮可拖动；左键切换面板、右键打开设置、tooltip 显示左右键提示；角度与显隐重载后保留。
3. 设置窗两页可切换，联动禁用即时生效，分页重置按钮生效；背景色取色器实时预览与取消还原正常。
4. `/adestatplus` 与 `/adesp` 均打开设置窗口；小地图左键切面板、设置页排序窗按钮生效；排序窗锚定设置窗左侧。
5. GearInsight / ClassCodex 适配器仍出现在推荐来源下拉；三语切换文案正确。
6. 旧 `ADEDB_STATPLUS` 配置子表的值在迁移后仍生效，且新档不被旧档覆盖。
7. 角色面板：暴击/急速/精通/全能等进度条在对应属性行文字下方，左端对齐冒号右侧（黄字右缘）、右端对齐数值右缘；条不遮挡黄字，反复换装/切换专精后下方属性内容不再消失。
