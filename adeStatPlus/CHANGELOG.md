## v7-r002-b008 - 2026-12-08

**滑动条值编辑框字号 12→10（ARIALN + OUTLINE）。**

## v7-r002-b007 - 2026-12-08

**统一「显示小地图图标」文案与勾选=显示语义。**

# adeStatPlus — CHANGELOG

## v7-r002-b006 - 2026-12-08

**修正角色面板内嵌条层级与起点：层级由 `row+2` 改为低于行一级（`max(0,row-1)`），条作背景不再盖住黄字；左端由 `Label.BOTTOMLEFT` 改为 `Label.BOTTOMRIGHT`（冒号/黄字右侧），右端仍对齐数值右缘。行高与 Label/Value 锚点不动。**

## v7-r002-b005 - 2026-12-08

**修复角色面板 `Relayout` 报错：`attempt to call a nil value`（`BuildLabelMap`）。b004 删除自建滚动容器时，误把同区段的四个「行匹配」纯函数（`NATIVE_LABELS` / `BuildLabelMap` / `ForEachStatRow` / `MatchStatRow`）一并删掉；本次按只读备份原文恢复，并清理误删导致的重复 `CharPanel.Init` 定义与尾部诊断注释残片。**

## v7-r002-b004 - 2026-12-08

**命令进一步简化：`/adestatplus` 与 `/adesp` 都只直接打开设置窗口，移除子命令解析（面板/排序窗入口保留在小地图左键与设置页按钮）。角色面板内嵌改行内叠加：进度条挂在原生属性行内、文字下方，左端对齐 Label（冒号标签）左缘、右端对齐 Value 右缘；移除增高原生行、Label/Value 位移与自建滚动容器（含 reparent 与高度测量），根治属性变动时下方内容被裁消失；删除不再需要的 charpanel 诊断命令与函数。**

## v7-r002-b003 - 2026-12-08

**命令整理为两条：`/adestatplus`（主命令，保留 panel/sort/config/charpanel 子命令）与 `/adesp`（直接打开设置）。** 原 `/adsp` 与 `/adeSP` 仅大小写不同且在 WoW 中冲突，本次去掉冲突注册、统一三语 `CMD_USAGE` 文案，并同步 README / 模块注释 / 计划文档中的旧命令引用。

## v7-r002-b002 - 2026-12-08

**修复设置页加载报错：`Options.lua` 两处把 v6 双参 `GetPath(table,key)` 误换成单参 `S.ReadPath(key)`，导致表被当作路径字符串调用 `gmatch` 报 nil value；新增以默认值表为根的本地 `ReadDefaultPath`，替换 `KeySpec` 的 `spec.default` 与背景色 `default` 两处。**

## v7-r002-b001 - 2026-12-08

**ADE v7.2 移植：移除旧集中式框架依赖，共享能力改为宿主内置 `Libs/adeUtilKit/` 碎片。存档变量 `ADEDB_STATPLUS` 与内部全局 `adeStatPlus` 保留；旧配置从原子表一次性迁移到 `settings.*`，不覆盖已有新档。Locales 三语改走 `ns.Locale.Register`，`InitDB.lua` 用 `ns.Locale.Pick()` 选定当前语言表。设置窗改 `S.Window.Create` 双页（general/charpanel），行类型按碎片真实工厂映射，保留分组、联动禁用与分页重置；排序窗继续锚定设置窗 shell。小地图按钮改 `ns.MinimapButton.Create`，`db` 传 getter 代理以保持旧 `minimap.hide/angle` 存档结构。LSM、GearInsight、ClassCodex 外部扩展与 `/adsp`、`/adeSP` 命令保持不变。TOC 作者改 `ADE 阿德`，版本统一 `v7-r002-b001`。**
