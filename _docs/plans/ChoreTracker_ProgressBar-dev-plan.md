# ChoreTracker 条目进度条子插件 · 可行性与开发计划

> 状态：**1.0.0 已落地**（2026-12-09）。本文只依据真实源码，结论附 `路径:行号`。
> 参考：`z-ref_retail_Interface_AddOns/ChoreTracker/`（只读镜像）、已落地子插件 `ChoreTracker_EventTimers/`。

## 决策记录（2026-12-09 用户拍板）

- **呈现位置**：方案 B —— 文本下一行的同宽细条（独立 AceGUI child，不嵌入 Label frame）。
- **范围**：暂只做计时区（CT 自带 16 条 + `ChoreTracker_EventTimers` 5 条），不碰任务条目。
- **等待期**：提供选项「等待期显示倒计时进度」，可切换显示/隐藏，默认显示。
- **样式**：纯色直角无边框（MiliUI 着色纪律），纹理 `Interface\Buttons\WHITE8X8`。
- **默认启用**：进度条默认开启，设置页可关闭。

### 落地实现与计划的偏离说明

- 数据源统一取 `TimersModule.timers[key].startsAt / endsAt`，与 CT 文本行（`Display.lua:642-650`）完全同源，故不再单独接入 `Scanner.events` 权威时间表——避免进度条与文本显示出现相位不一致。
- 进度条作为计时 section 的独立 child，通过倒序 `AddChild(bar, nextLabel)` 插入到每条文本行之后；`OnWidthSet` / `OnHeightSet`（`AceGUI-3.0.lua:307-329`）回调让进度条跟随容器尺寸。
- 重建判定与 CT 一致：`changed == nil or changed.timers ~= nil`（`Display.lua:573`），只在重建分支插入。AceBucket 传入的是 `received` 表（`AceBucket-3.0.lua:76-86`），字段 `timers` 存在时成立。

### 验证结果

- `luaparser` 解析全部 6 个 Lua 文件：0 失败。
- 项目 lint 规则（MCP `lint_addon_lua`）：6 个文件均 0 error / 0 warning。初版 widget 的 `frame:Show/Hide` 触发 `secure-call-needs-combat-check` 误报，已移除——AceGUI 的 `AddChild`（`AceGUI-3.0.lua:451`）与 `ReleaseWidget`（`:176`）会自动 Show/Hide，无需手动调用。
- TOC 6 个加载项全部存在；enUS/zhCN 各 4 键完全对称；无禁用 API 调用。
- 倒序插入逻辑经模拟验证：进度条精确落在目标文本行之后，多行/单行/跳行场景均不错位。
- **进游戏验证尚未进行**，按 §6.4 清单由用户执行。

## 一 结论（可行性）

**可行，且无需改动 ChoreTracker 主插件。** 子插件可以通过 hook `Display` 的方法，在带起止值的计时条目文本下方插入进度条控件；CT 的布局与滚动容器会自动为新控件分配高度。有三个现实约束需要在计划里处理（见 §五）。

## 二 依据：CT 的渲染结构

1. **条目由 AceGUI Label 构成**：`Display.lua:1160-1184` 的 `AddLine(frame, text, size, waypointFunc)` 创建 `AceGUI:Create('Label')`，普通行直接 `frame:AddChild(label)`；带 waypoint 的行包一层 `SimpleGroup`，用 `LabelWithButton` 布局（`AceGUI/LabelWithButton.lua:6-30`，固定高 `BUTTON_SIZE + 5 = 21`）。
2. **Label 高度由文本决定且会自更新**：`AceGUIWidget-Label.lua:19-66` 的 `UpdateImageAnchor` 在 `SetText` / `SetFont` / `OnWidthSet` 时把 `frame.height` 重算为 `label:GetStringHeight()`（至少 1）。所以**不能靠直接改 `label.frame.height` 常驻额外高度**——下一次文本/宽度变化会覆盖。
3. **容器按子项高度顺序堆叠**：`AceGUI/FancyList.lua:19-52` 把每个 child 依次排在上一 child 的 `BOTTOMLEFT` 下方，间距 `spacing`，累加 `frame.height or GetHeight()` 得出总高，最后 `content.obj.LayoutFinished` 通知滚动。
4. **AceGUI 支持定点插入**：`AceGUI-3.0.lua:437-453` 的 `AddChild(child, beforeWidget)` 可在指定兄弟控件之前插入，并立即 `DoLayout()`。这是把进度条放到目标行正下方的关键机制。
5. **滚动容器会自动适配高度**：`Display.lua:155-166` 用 `AceGUI:Create('ScrollFrame')` + `FancyList`；`Display.lua:411-412` 在 `Redraw` 末尾重设 children 并 `DoLayout()`。新增子项带来的高度经 `LayoutFinished` 进入滚动范围。
6. **各 section 是独立 SimpleGroup**：`Display.lua:420-435` 的 `GetSectionFrame(key)` 按 key 缓存；计时区 key 为 `'timers'`（`AddTimers` 里 `GetSectionFrame('timers')`，`Display.lua:571`）。子插件可单独拿到计时容器，不碰任务条目容器。

## 三 依据：起止值数据源

| 来源 | 字段 | 依据 | 说明 |
|---|---|---|---|
| 计时结果 | `TimersModule.timers[key].startsAt / endsAt` | `Modules/Timers.lua:53-56` | 所有计时条目（含 CT 自带 16 条 + 子插件 5 条）都有；`endsAt - startsAt = duration` 可直接算进度 |
| 权威时间表 | `ScannerModule.events[areaPoiID] = {{startTime, endTime}, ...}` | `Modules/Scanner.lua:142-159`；`Display.lua:587-608` 消费 | `curseSurge` 等带 areaPois 的条目优先用此，避免周锚点估算误差 |
| 日历事件 | `event.startTime / endTime` | `Display.lua:233-239` | 仅用于 `activeEvents` 布尔判定（`requiredEventIds`），不进条目行，不作为进度条数据源 |

**覆盖判断**：进度条只对「计时区」条目生效最有把握——它们必定有 `startsAt/endsAt`。普通任务条目（`AddChores`，`Display.lua:437-456`）的 `entries` 是格式化文本，没有结构化起止值；若强行解析文本取时间属于臆测，不纳入本期。

## 四 候选方案对比

| 方案 | 做法 | 优点 | 缺点 |
|---|---|---|---|
| A. 包装 `AddLine` + 附着子 frame | 在 `AddLine` 原方法后拿刚创建的 label，把 StatusBar 作为其 `frame` 子控件、锚在文字下方 | 改动最集中，天然跟随行生命周期 | Label 的 `UpdateImageAnchor` 会重置 `frame.height`，需额外包装 SetText/OnWidthSet；waypoint 行结构不同，分支多 |
| B. 自定义 AceGUI widget + `AddChild(beforeWidget)` | hook `AddTimers`，为每条计时行在文本 Label 之后插入一个进度条 widget，作为计时 section 的独立子项 | 不动 Label 内部；高度由 widget `frame.height` 自行声明；`FancyList` 自动堆叠；生命周期随 `ReleaseChildren` | 进度条是「文本下一行」而非同一 frame 内；视觉间距受 `spacing=4` 影响 |
| C. 重绘时按 key 注入原生 StatusBar | hook `Redraw` 后遍历 `timerFrame.children`，按 `enabledTimers` 顺序配对插 frame | 能精确绑定 key | 直接操作 AceGUI 内部 children 数组，脆弱；`Redraw` 频繁，易重复插入 |

**推荐方案 B**：风险最低、与 AceGUI 生命周期兼容最好。用户所说「叠加在相关条目同行的下方」，在 FancyList 的顺序布局下，B 的「紧跟文本行、间距 4px、同宽」视觉上就是该行下方的细条，且不会被下一行遮挡。

## 五 关键约束与对策

1. **Label 高度自更新（致命点）** → 选方案 B，进度条是独立 child，自己设 `frame.height`（如 6~8px），不依赖修改 Label 高度。
2. **进度条刷新时机** → CT 的计时每 60 秒 `UpdateTimers` 并广播 `ChoreTracker_Data_Updated`（`Timers.lua:28-60`），Display 以 0.5 秒 bucket 收到后 `Redraw`（`Display.lua:99`）。hook `AddTimers` 时进度条随文本一起重建，周期与 CT 一致，**无需自建 ticker**。但注意：`AddTimers` 仅在 `changed == nil or changed.timers ~= nil` 时重建行（`Display.lua:573`），所以 hook 必须在重建分支内插入，否则只在初始绘制出现。
3. **已过 / 未开始两种状态** → 用 `now` 与 `startsAt/endsAt` 比较（`Display.lua:642-650` 已有同样判断）：活动期显示「填充推进 + 剩余时间色」，等待期显示「到开始的进度 + 黄色」。复用 `STATUS_COLOR`（`Display.lua:70-74`：红/黄/绿）与 `GetDuration`（`Display.lua:1004`）。
4. **进度条纹理与样式（项目纪律）** → 12.x 用 `CreateFrame("StatusBar")` + `SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")`（`_2-1_Widget_API.md:2192,2198` 有 API 依据；该纹理在本仓库 `!adeUtilKit/SettingsUI/FrameShell.lua:26` 等已实际使用）。配色走固定黑白灰 + 强调色只用于填充条，符合 MiliUI 着色纪律；背景用暗灰、填充用状态色，不引入主题色派生。
5. **Secret Values** → 起止值来自 `GetServerTime()` 与 CT 自己算的计时结果；`timers` 表可读且已在 CT 文本中公开显示。进度条只做 `value / max` 的数值计算，不进入 secure 代码路径，无 taint 风险。代码中仍用 `canaccessvalue` 与否？不需要——这些不是战斗 secret。
6. **waypoint 行** → 带 `areaPois` 的条目（如 `curseSurge`）用 `rowGroup`，其 AddLine 结构不同（`Display.lua:1167-1179`）。方案 B 插在计时 section 的下一 child，不依赖行内部结构，因此 waypoint 行同样适用。

## 六 开发计划（子插件 `ChoreTracker_ProgressBar`）

### 6.1 目录与文件（新建，不碰只读镜像）

```
ChoreTracker_ProgressBar/
  ChoreTracker_ProgressBar.toc        # ## Dependencies: ChoreTracker
  Init.lua                            # 入口：取 Addon、安装 hook、注入默认开关
  ProgressBar.lua                     # 自定义 AceGUI widget（StatusBar 封装）
  Hooks.lua                           # 包装 Display:AddTimers，配对 timer 与行
  Locales/enUS.lua, zhCN.lua          # 选项文本与本地化
  README.md / CHANGELOG.md            # 版本 1.0.0
```
本地化命名空间独立（`ChoreTracker_ProgressBar`），enUS 默认、zhCN 跟随，范式照 `ChoreTracker_EventTimers`。

### 6.2 实现步骤

1. **自定义 widget**：`AceGUI:RegisterWidgetType('CTProgressBar', Constructor, Version)`，内部 `CreateFrame('StatusBar')` + `SetStatusBarTexture('Interface\\Buttons\\WHITE8X8')`；实现 `OnAcquire` / `OnRelease` / `SetValue` / `SetColor` / `SetWidth` / `SetHeight`，`frame.height` 自行声明（如 7px）。
2. **hook AddTimers**：保存原方法，包装后在 `changed == nil or changed.timers ~= nil` 分支里，按 `self.enabledTimers` 顺序，对每个有 `startsAt/endsAt` 的 timer 找到其刚插入的 Label child，再 `timerFrame:AddChild(barWidget, nextLabelOrNil)` 把进度条插到该 Label 之后；无下一行时 `AddChild(barWidget)` 追加。
3. **数值计算**：`elapsed = now - startsAt`，`total = endsAt - startsAt`，`value = clamp(elapsed, 0, total)`；活动期用绿色、等待期用黄色；`curseSurge` 若命中 `Scanner.events` 则以其 `{startTime, endTime}` 为准。
4. **选项开关**：在 CT 设置页注入一个 `sectionTimers` 子组「条目进度条」，提供总开关 `enable`、高度 `height`（4~12）、是否显示等待期进度 `showWaiting`；存进 `Addon.db.profile`，通过 clone defaults + `RegisterDefaults` 补齐（照 CaptainTokka.lua:21-29 与 EventTimers/Init.lua）。关闭时 hook 直接转发原方法，不插入任何控件。
5. **与现有子插件共存**：`ChoreTracker_EventTimers` 也包装了 `Display:AddTimers`（名称刷新，`Core/Names.lua`）。两者都采用「保存原方法 + 转发」链式包装，顺序无关；需在验证清单里确认链式调用不会漏刷新名称或进度条。
6. **文档四件套**：TOC `1.0.0`、CHANGELOG、README、本计划；TOC 首行 `## Interface: 120105`（非注释），作者 `ADE 阿德`。

### 6.3 待用户拍板

1. **呈现位置**：确认 B 方案「文本下一行的同宽细条」是否满足「同行的下方」；若必须同一 frame 内（无 4px 间距、完全贴合），需改走方案 A 并接受包装 Label 方法的复杂度。
2. **覆盖范围**：只做计时区（16 自带 + 5 新增），还是也尝试任务条目（无结构化时间，本期不建议）。
3. **进度语义**：活动期填充「已进行比例」是否正确；等待期是显示「距开始的倒计时进度」还是隐藏。
4. **条纹/圆角**：按 MiliUI 纪律用纯色 + 直角，还是接受 1px 发丝边框；默认建议纯色无边框。
5. **是否默认启用**：建议默认开启进度条，用户可在设置页关闭。

### 6.4 进游戏验证清单

- 加载顺序：`ChoreTracker` → `ChoreTracker_EventTimers`（若装）→ 本插件；无 Lua 报错。
- 行对齐：进度条紧贴对应计时文本下方、同宽、不覆盖下一行；带 waypoint 的 `curseSurge` 同样正确。
- 状态切换：活动期与等待期分别显示正确填充方向/颜色，跨整分刷新后数值更新。
- 滚动：条目数量变化时滚动条范围正确，无内容被裁切或重叠。
- 开关：关闭后进度条完全消失、行高恢复；调整高度后布局随之变化。
- 共存：与 `ChoreTracker_EventTimers` 同时启用，动态名称与进度条都正常。
- 性能：窗口长时间打开、频繁 Redraw 无内存增长（widget 正常 `Release`）。

## 七 结论

CT 的计时条目具备完整起止值，AceGUI 的 `AddChild(child, beforeWidget)` + `FancyList` 自动布局使「不改主插件、在条目下方叠加进度条」可行。推荐做成独立子插件，用自定义 StatusBar widget 插在每条计时文本之后，随 CT 每分钟刷新自动更新。主要风险是 Label 高度自更新——通过独立 child 规避。待 §6.3 决策后进入编码。

## 八 材质与颜色选项（2026-12-10）
- **材质**：新增 `texture` 选项（`dialogControl='LSM30_Statusbar'`，`values=LSM:HashTable('statusbar')`，默认 `Blizzard` 或注册 `WHITE8X8`）；ProgressBar widget 加 `SetTexture(path)`，fill/bg 同材质（bg 固定深灰不随色）。依据：CT.toc:36-37 已加载 LSM + SharedMediaWidgets；EasyExperienceBar.lua:278 实证 dialogControl 写法。
- **颜色**：新增 `colorMode`（`dynamic` 活动绿/等待黄＝现状；`custom` 固定自定义色）+ `customColor`（AceConfig color 类型）。Hooks 计算 state 后：dynamic 用 STATUS_GREEN/YELLOW；custom 用 `profile.customColor`。
- **落点**：Init defaults 补 4 键；Options.BuildOptions 加 3 行（texture/colorMode/customColor，disabled 跟随 enable）；Locales enUS/zhCN 加文案；Hooks 传色/材质；ProgressBar.SetTexture；README/CHANGELOG/TOC 版本同步。

### 实施记录（1.0.1，2026-12-10）
- Init defaults 补 texture='Solid' / colorMode='dynamic' / customColor={0.2,0.8,1,1}。
- ProgressBar widget 加 SetTexture（fill+bg 同纹理）；Hooks 用 LSM:Fetch('statusbar',key) 解析，custom 模式取 customColor。
- Options 加 3 行（texture 用 dialogControl='LSM30_Statusbar'；colorMode select；customColor color hasAlpha），各带 set→RefreshBars 广播 ChoreTracker_Data_Updated 即时重绘（Display.lua:99）。
- 本地化 enUS/zhCN 补 6 键；TOC/CHANGELOG/README 同步 1.0.1；全量 Lua 语法通过。

### 2026-12-10 选项位置调整（1.0.2）
PB 的「条目进度条」选项组从 `self.options.args.sectionTimers.args.progressBar` 移到 `self.options.args.general.args.progressBar`（通用页），为后续把进度条扩展到其他位置（任务条目等）时仍集中在通用页做准备。选项内容不变。

### 2026-12-10 选项搬迁修复（1.0.4）
选项组移到 general 后，CT 的 GetOption/SetOption 按首层 key 经 GetDbSection 映射到 db 分区（Options.lua:71-110,139 只认 sectionChores/Professions/Delves/Timers），general 解析失败 → 读写全失效并打印 womp womp。修复：BuildOptions 的 6 个选项全部加自带 get/set，经 PB() helper 直接读写 Addon.db.profile.timers.progressBar，PB() 对 profile 缺失做保护；set 后仍广播 ChoreTracker_Data_Updated 即时重绘。
