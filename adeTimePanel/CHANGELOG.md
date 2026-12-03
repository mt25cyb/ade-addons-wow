# adeTimePanel CHANGELOG

## v7-r002-b012 - 2026-12-03

**同步子插件 `adeTimePanel_CNStyle` b008 的版本引用，并把 `lunarYearStyle` 枚举注释补为 GANZHI/ZODIAC/REPUBLIC。**

## v7-r002-b011 - 2026-12-03

**设置首行描述改为与子插件描述同款 Note 样式（小字号、0.82 灰）。**

## v7-r002-b010 - 2026-12-03

**设置首行改为 TOC Notes 描述 + 右侧「恢复默认设置」按钮；Metadata 碎片增加 Notes 读取（已同步 !adeUtilKit）。**

## v7-r002-b009 - 2026-12-03

**预留农历接口：新增 cnStyle 设置槽、LunarText 扩展字段、4 个存档键与公历日期行（左上锚主时间右下，与常规时间同一水平），由扩展子插件实现。**

## v7-r002-b008 - 2026-12-03

**多语言机制做成 API：新增碎片 adeUtilKit/Locale.lua（Register/Pick），语言文件统一通过 API 注册；子插件共用同一注册表，修复加载后显示繁体的问题。**

## v7-r002-b007 - 2026-12-03

**中式功能剥离：删除传统计时/中文时段/中文星期实现与选项，保留 RegisterCNStyle 与设置槽接口；由扩展子插件 adeTimePanel_CNStyle 按需接入。**

## v7-r002-b006 - 2026-12-03

**「显示时钟」与「阵营图标显示」改为同行并列；悬停 tooltip 同时显示本地时间与服务器时间（不再随面板时间源切换）。**

## v7-r002-b005 - 2026-12-03

**阵营图标显示选项精简：文案改「阵营图标显示」，只保留「始终显示」「鼠标指向时显示」两态；删除「图标不透明度」选项与对应本地化键，旧档 HIDDEN 按 ALWAYS 处理。**

## v7-r002-b004 - 2026-12-03

**移植 EnhanceQoL 时间数据 tooltip：新增碎片 Libs\adeUtilKit\TimeTooltip.lua，在阵营图标悬停时以原生 GameTooltip 显示服务器时间/本地时间（按用户要求排除已保存副本与每日/每周重置信息）。**

## v7-r002-b003 - 2026-12-03

**移除插件自带字体文件（RobotoMono-Regular.ttf）及 Media.lua 中对应字体表项，不再打包任何 ttf；默认字体仍用 STANDARD_TEXT_FONT，LSM 软接入不变。**

## v7-r002-b002 - 2026-12-03

**对齐 adeTimerHUD v6.5-r072 补齐时钟面板功能：r069 传统计时垂直居中修复；阵营图标右键原生菜单（锁定/设置）与三态+透明度设置；字体下拉实时预览；引入 Roboto Mono Regular 自带字体（assets/fonts）。**

## v7-r002-b001 - 2026-12-03

**v7 第二版首个插件：从 v6 ADE_TimePanel 完整复制为 adeTimePanel，保留主面板与设置界面全部视觉；可共享代码抽成 16 个碎片放进 Libs\adeUtilKit\，TOC 逐行按需加载；存档键 ADEDB_TIMEPANEL 与 ns 保持不变。**

## v6-r001-b006 - 2026-11-26

**定位改用与 ade_UIKit b053 同源的零依赖内置副本 `Modules/FramePosition.lua`：统一 `OF.FramePosition` 同款 API，时钟拖动与设置窗口共用 BeginDrag/FinishDrag；修掉原 Save 混单位导致的重载漂移与原 Apply 端误钳（Clamp 只在 Save 端）；TOC 无新增依赖，仍可独立运行。**

## v6-r001-b005 - 2026-11-25

**设置界面分组标题（显示内容/外观/字体组等）文本改为白色，描述文本（字号微调说明等）改为灰白色，覆盖暴雪字体对象的默认金色。**

## v6-r001-b004 - 2026-11-25

**设置页「显示内容」新增勾选项「鼠标指向时显示」（三语），映射现有 `icon.mode`（勾选=HOVER 仅指向时显形、取消=ALWAYS），不新增存档键；切换即时刷新图标。**

## v6-r001-b003 - 2026-11-25

**字体下拉软接入 LSM：环境有 `LibSharedMedia-3.0` 时合并其 font 清单，`FontPath` 对非内置 key 走 `LSM:Fetch`；LSM 每次即时取（避免加载期 nil）。TOC 不加 Dependencies，无 LSM 时仍零依赖独立运行，默认字体保持 `STANDARD_TEXT_FONT`。**

## v6-r001-b002 - 2026-11-25

**设置界面右上角新增原生 `UIPanelCloseButton` 关闭按钮（X），点击隐藏窗口；ESC 与图标左键通道保留。**

## v6-r001-b001 - 2026-11-25

**修复设置界面控件错乱：滚动内容容器宽度只有 1，而行 RIGHT 锚点锚到它——标签被压成竖排、下拉挤成小块；改为按窗口宽计算 content 真实宽度。**

## v6-r001 - 2026-11-25

**从 adeTimerHUD r057 拆出时间面板为独立零依赖插件：仅时钟本体 + 阵营图标 + 精简自绘设置页（无顶部标签/搜索栏/左树/底部搜索加强/关闭按钮，图标左键开合 + ESC 关闭）；存档 ADEDB_TIMEPANEL，默认字体 STANDARD_TEXT_FONT，不打包 ttf；定位沿用面板中心基准 r057 口径。**
