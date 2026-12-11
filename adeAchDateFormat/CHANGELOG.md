## v7-r002-b003 - 2026-12-08

**统一「显示小地图图标」文案与勾选=显示语义。**

## v7-r002-b002 - 2026-12-08

**新增小地图图标作为设置入口。**内置 `adeUtilKit` 的 `MinimapButton` + `Function/IconTexture` + `Function/MinimapOrbit` 三个碎片（ns 绑定本插件），按依赖加入 `embeds.xml`；TOC 的 `IconAtlas: StoryHeader-CheevoIcon` 自动作为图标。`Core.lua` 在 `PLAYER_LOGIN` 创建按钮（左键打开设置、拖动改角度、tooltip 说明），`db` 传 getter 以避开 `ResetSettings` 整表替换后拿到旧表；`ApplyAll` 中 Refresh 使开关即时生效。`InitDB.lua` 新增 `minimapEnabled`（默认 true）/ `minimapAngle`（225），「生效范围」页加开关并纳入重置计数；三语新增 `MM_LEFT` / `LABEL_MINIMAP_ICON`。

## v7-r002-b001 - 2026-12-08

**ADE v7.2 移植完成。**保留 v6 全部业务行为：`format` / `scope` 两个设置页分组、暴雪原生成就 UI、Krowi_AchievementFilter 与 Prat 3.0 三处日期格式化；存档键 `ADEDB_ACHDATEFORMAT.settings.*` 与默认值（含 `enablePrat = true`）沿用 v6 原值。

- 去掉 v6 共享库硬依赖：共享能力改为宿主内置 `Libs\adeUtilKit\` 碎片，`Libs\embeds.xml` 按依赖顺序逐行加载，TOC 只写一行清单。
- 日期格式化抽为 `Function/DateFormat.lua`（7 预设 + custom、`LocalizeDateFormat` / `FormatDate`），并同步回流顶层 `!adeUtilKit/`。
- 设置窗改走 `S.Window.Create`；控件映射为 `S.Note` / `S.Select` / `S.Toggle` / `S.Edit`，读写走 `S.ReadPath` / `S.WritePath`，逐页变更计数与恢复默认逻辑等价保留。
- 多语言改 `Locale.Register` / `Locale.Pick`，`InitDB.lua` 选定 `ADF.L`；修复 `Core.lua` 引用 `MSG_RESET` / `CMD_HELP` 时缺少 `local L` 绑定的既有缺陷。
- 三语补齐重置按钮文案；`/aadf` 直接打开设置窗，不再注册原生设置 stub 页。

## v6.5-r007 - 2026-11-18

**外部支持选项接入统一口径（用户明确要求；规范 _docs/External-Addon-Support-Convention.md）：`enableKrowi`（Krowi_AchievementFilter）与 `enablePrat`（Prat-3.0）开关改为目标插件未加载时禁用并给出动态提示；三语补 DESC_ENABLE/DESC_NEED 文案。**

## v6.5-r006 - 2026-11-18

**日期格式新增「不显示 时:分」开关（`dateFormat.hideTime`，默认关）：成就日期无时间，预设/自定义串中的 `%R`、`%I:%M %p` 会渲染成 00:00——开启后在 `GetFormatString()` 出口剥除时间 token（`%c` 整体不可拆改用 `%x` 本地纯日期），对全部预设与自定义串生效；说明文案（NOTE_FORMAT 三语）同步提示。**

## v6.5-r005 - 2026-11-18

**修复 r004 `Ext_Prat.lua` 登录报错：① Prat 的 `GetModule` 覆盖版不透传 silent——Achievements 模块未注册时直接对 nil 抛错，改 pcall 保护；② 模块经 `AddModuleToLoad` 工厂延迟创建，补 `PLAYER_ENTERING_WORLD` 兜底试挂；③ `addDate` 契约检查移到 `enablePrat` 开关启用之后。**

## v6.5-r004 - 2026-11-18

**① `Krowi_AF_Ext.lua` 改名 `Ext_Krowi_AF.lua`（对齐 Extend/Ext_*.lua 扩展命名惯例，逻辑不变）；② 新增 `Ext_Prat.lua`：包装 `module.addDate`，复用 Prat 三语文案与白色外壳，仅把格式化出口换成本插件的统一日期格式化；设置页新增开关；Prat 未装静默闲置，模块契约漂移 error 暴露。**

## v6.5-r003 - 2026-11-18

**TOC 补 `Title-zhCN/zhTW`；名称/版本统一改走 TOC 元数据。**

## v6.5-r002 - 2026-11-18

**「打开选项」stub 页改在 ADDON_LOADED 加载期注册；删除取色与旧门面防御链/兜底（硬依赖缺失即报错暴露）。**

## v6.5-r001 - 2026-11-17

**由 Z_AchievementDateFormat 重构：日期格式化改由 v6 公共库提供；实测有效的 Krowi_AchievementFilter 行 hook 纳入插件；新增设置页（7 预设 + 自定义、原生/Krowi 生效开关）；在原生「设置 > 插件」注册「打开选项」入口页。**
