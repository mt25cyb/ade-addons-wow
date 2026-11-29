# ADE_TimePanel CHANGELOG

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
