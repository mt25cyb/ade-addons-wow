# adeTimePanel

独立时间面板插件，从 `adeTimerHUD` v6.5-r057 拆出时钟功能。**无硬依赖**（TOC 无 `## Dependencies`），可单插件安装运行；LSM 仅作软接入（有则支持其注册字体，无则独立运行）。

当前版本 **v7-r002-b023**（v7 第二版）。v6 原版 `ADE_TimePanel` 见 `_backup/ADEv6-2026-12-01/ADE_TimePanel/`。本插件完整保留 v6 的主面板与设置界面视觉，仅把可共享代码抽成碎片放进 `Libs\adeUtilKit\`，`Libs\embeds.xml` 逐行按需加载（TOC 只写 `Libs\embeds.xml` 一行）；共享代码权威在顶层 `!adeUtilKit/`。中国传统计时、AM/PM 中文格式与中文星期缩写已剥离至扩展子插件 `adeTimePanel_CNStyle/`，本插件独立运行时只有国际格式与暴雪本地化星期全称。内部 `ns` 仍为 `_G.ADE_TimePanel`、存档键仍为 `ADEDB_TIMEPANEL`（保留用户设置）。详见 `_docs/plans/ADEv7-adeTimePanel-dev-plan.md` 与 `_docs/ADE-v7r2-CodeStyle-Convention.md`。

## 功能

- 单面板时钟：时间三段（HH / : / MM）、可选缩写前缀 `[S]`/`[L]`、公历日期、星期（英文或客户端本地语言全称）、AM/PM（国际通用）、12/24 小时制；中文时段/传统计时/农历由扩展子插件提供。
- 时间源：服务器 / 本地；阵营图标（左键打开/关闭设置面板；右键不注册）；「鼠标指向时显示」勾选后图标仅在悬停时显形（映射 `icon.mode` 的 HOVER/ALWAYS，不新增存档键）。
- 定位：拖动面板移动；面板中心基准（x=中心、y=顶边，UIParent 坐标），「水平居中 - 时间 / 面板」与「重置位置与缩放」；锁定仅切可移动性；24px 屏幕内钳制。拖动定位由 `Libs\adeUtilKit\FramePosition.lua` 统一提供（与 ade_UIKit b053 的 `OF.FramePosition` 同源，零依赖、不加载任何库），时钟与设置窗口共用 `BeginDrag/FinishDrag`。
- 外观：背景色/透明度、边框、面板透明度、缩放；五组字体（时间/日期/星期/AM-PM/前缀）各自 face / outline / color（AM-PM、前缀支持职业色）。

## 设置界面

- 入口：点击时钟左侧阵营图标（`ICON_TIP` 本地化提示），或斜杠命令 `/atp`；悬停图标显示服务器/本地时间 tooltip（`/atp options`、`/atp reset`）。
- 窗口为自绘单页滚动面板：**无顶部插件标签、无搜索栏、无左侧选项树、无底部搜索加强选项**；右上角有原生 X 关闭按钮，另可再次点图标或按 ESC（`UISpecialFrames`）关闭。
- 设置项按原时钟页顺序（显示内容 → 外观 → 五组字体），改值即时生效。

## 存档与字体

- 存档：`ADEDB_TIMEPANEL.settings.*`，只含时钟与图标键；老档不迁移。
- 字体：默认 `STANDARD_TEXT_FONT`（游戏默认字体），下拉含暴雪内置字体；**软接入 LSM**——环境有 `LibSharedMedia-3.0` 时自动合并其注册字体并支持 `LSM:Fetch` 解析，无 LSM 时仍可独立运行；**不打包 ttf、TOC 无 Dependencies**。

## 计划与来源

迁移口径与 API 依据见 `_docs/plans/ADEv6-ADE_TimePanel-dev-plan.md`。源插件 `adeTimerHUD` 未做任何改动。

## 版本

当前 `v7-r002-b023`（主插件）；农历功能由扩展子插件 `adeTimePanel_CNStyle` v7-r002-b008 提供。
