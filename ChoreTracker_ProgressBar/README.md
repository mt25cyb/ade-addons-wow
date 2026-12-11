# ChoreTracker - Entry Progress Bars

为 ChoreTracker 计时区条目在文本下一行叠加同宽进度条。子插件形式，主插件零改动，范式参照 `ChoreTracker_CaptainTokka` 与 `ChoreTracker_EventTimers`。

## 安装与依赖

- 与 `ChoreTracker` 同放 `Interface/AddOns/`；TOC 声明 `## Dependencies: ChoreTracker`。
- 客户端基线：12.x（TOC `120105`）。

## 功能

- 覆盖范围：计时区全部条目（CT 自带计时 + `ChoreTracker_EventTimers` 新增计时）。任务条目无结构化起止值，不在范围内。
- 活动期：绿色填充，进度 = `(now - startsAt) / (endsAt - startsAt)`。
- 等待期：黄色填充，显示到下一次开始的倒计时进度；可在设置页关闭。
- 样式：纯色直角无边框，纹理 `Interface\Buttons\WHITE8X8`，背景固定深灰。
- 设置页：ChoreTracker → 计时 → 条目进度条（总开关 / 条高 4~12 / 等待期开关 / 材质 LSM / 颜色模式 动态或自定义 / 自定义色），默认动态色+Solid 材质。

## 实现要点

- `ProgressBar.lua`：注册自定义 AceGUI widget，内含原生 `StatusBar`（12.x API 依据 `z-ref_wow-dev-doc/wow_API_wiki.gg/_2-1_Widget_API.md:2178-2198`），用 `OnWidthSet`/`OnHeightSet` 回调跟随容器尺寸（`ChoreTracker/Libs/AceGUI-3.0/AceGUI-3.0.lua:307-329`）。
- `Hooks.lua`：包装 `Display:AddTimers`（`ChoreTracker/Modules/Display.lua:568-657`），在 CT 重建计时行时按 `enabledTimers` 顺序配对，倒序用 `AddChild(bar, beforeWidget)`（`AceGUI-3.0.lua:437-453`）把进度条插到每条文本行之后。进度条是计时 section 的独立子项，不修改 Label 内部（避开 `AceGUIWidget-Label.lua:19-66` 的高度自更新）。
- 数据源：与 CT 文本行同源，取 `TimersModule.timers[key].startsAt/endsAt`（`ChoreTracker/Modules/Timers.lua:53-56`），避免与文本显示相位不一致。
- 刷新：随 CT 每分钟计时更新广播 `ChoreTracker_Data_Updated`（`Timers.lua:60`），Display 以 0.5 秒 bucket 重绘（`Display.lua:99`），进度条随之重建，无自建 ticker。
- 存档：新增 `profile.timers.progressBar`（选项路径 `sectionTimers.progressBar.*` 经 `Options.lua:139-149` 映射），clone defaults 后 `RegisterDefaults`。

## 验证清单（进游戏）

1. 加载顺序：`ChoreTracker` → `ChoreTracker_EventTimers`（若装）→ 本插件，无 Lua 报错。
2. 行对齐：进度条紧贴计时文本下一行、同宽、不压住下一行；带 waypoint 的 `curseSurge` 同样正确。
3. 状态：活动期绿条、等待期黄条；关闭「等待期显示」后等待条目无条、活动条目仍有条。
4. 刷新：跨整分后填充值更新；切 profile / 重载后仍正确。
5. 设置：总开关关闭后进度条全部消失、行高恢复；条高 4~12 调整后布局跟随。
6. 共存：与 `ChoreTracker_EventTimers` 同时启用，动态名称与进度条都正常。
7. 内存：长时间打开窗口、频繁 Redraw 无持续增长（widget 正常 Release）。

## 文件结构

```
ChoreTracker_ProgressBar/
├── ChoreTracker_ProgressBar.toc
├── Init.lua          入口：defaults 注册与安装
├── Options.lua       设置页注入
├── Hooks.lua         AddTimers 包装与进度计算
├── ProgressBar.lua   自定义 StatusBar widget
└── Locales/          enUS / zhCN
```
