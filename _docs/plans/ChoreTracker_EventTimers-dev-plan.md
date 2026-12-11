# ChoreTracker_EventTimers 子插件开发计划

> 状态：**1.0.0 已落地**（2026-12-09）。本文只依据真实源码，所有结论附带 `路径:行号`。
> 参考源：`_temp/_Event/`（只读参考）、`z-ref_retail_Interface_AddOns/ChoreTracker/`（只读镜像）、子插件范式 `ChoreTracker_CaptainTokka`。

## 决策记录（2026-12-09 用户拍板）

- **范围**：本期做 A 类 + B 类；C 类（Warfront、WorldQuest 成就倒计时）留作后续计划。
- **相位算法**：先按 (a) 实现（`baseTime → offset` 换算进 CT 数据模型）；偏差大的事件后续再考虑 (b)（hook `startsAt/endsAt`）。
- **已有重叠事件**：保留 CT 现值（不按 IT 修正），后续发现不准再改。
- **Legion Invasion 参数**：先用 Remix 值（52200/21600），不准再切常规 66600。
- **命名与位置**：根目录 `ChoreTracker_EventTimers/`。
- **代码文件**：按资料片拆分到 `Data/{Legion,BattleForAzeroth,Shadowlands,Dragonflight}.lua`。

## 落地实现说明

- `Core/Phase.lua` 采用**动态 offset**：每次刷新时按当前周重置锚点算 `(baseTime - weeklyReset) % interval`，并挂 60 秒 ticker，跨周重置后重算并调 `CT:Timers:UpdateTimers()`。这是 (a) 的运行时版本，不改 CT 算法；相较静态 offset 避免了「周重置值与 baseTime 基准不同」导致的漂移。
- `Core/Names.lua` 的 B 类名称增强采用「渲染前刷新 `Addon.L['timer:<key>']`」+ 包装 `Display:AddTimers` 的方式，而非复制 CT 渲染逻辑，改动面更小。
- `Init.lua` 在 `Addon.db` 缺失时直接 `error` 暴露问题，不做静默兜底（符合项目「问题要暴露」约定）。
- 本插件非 ADE 系列，版本号沿用第三方子插件惯例 `1.0.0`（与 `Boussole_TrackerExt` / `idTipExt` 一致），TOC `Author` 按统一署名为 `ADE 阿德`。

### 验证结果

- `luaparser` 解析全部 10 个 Lua 文件：0 失败。
- 项目 lint 规则（MCP `lint_addon_lua`）：0 error / 0 warning（仅 `missing-addon-namespace` info，因首行注释与 `local _, ns = ...` 写法）。
- 全仓 grep：无 `getglobal` / `setglobal` / 全局 `message` / 废弃 `GetItemInfo` / `GetSpellInfo` / `GetCoinTextureString` 调用。
- 一致性检查：TOC 首行为 `## Interface: 120105`（非注释）；enUS/zhCN 各 9 键完全对称；5 个 timer 键均有对应 `timer:<key>` 本地化名；TOC 10 个加载项与实际文件一一对应。
- 相位数学验证：按真实约束 `weeklyReset ∈ (now, now+604800]`，对 5 组实际 `(interval, duration)` 各做 10000 次随机采样，CT 选中起点与 IT 周期序列对齐 50000/50000。
- **进游戏验证尚未进行**，按 README「验证清单」由用户执行。

## 〇 目标

为 ChoreTracker 增加一个独立子插件（建议目录 `ChoreTracker_EventTimers/`），参照 `ChoreTracker_CaptainTokka` 的「独立顶层 AddOn + `## Dependencies: ChoreTracker` + 运行时单向扩展」范式，把 `_temp/_Event/` 下三个计时插件覆盖的事件计时补进 CT，并明确处理「CT 已有计时但算法不同」的问题。**主插件镜像不改**。

## 一 参考插件的事件计时清单

### 1.1 InvasionTimer（当前版本，TOC 120105）

核心是 `Core:RegisterEntry(entry)` 注册表（`_temp/_Event/InvasionTimer/Core.lua:98-101`），分两类：

- `timeEvent`：固定周期 + 区域基准取模。`GetSequence()` 计算当前剩余与未来 N 次（`Core.lua:61-96`）：
  `elapsed = (GetServerTime() - baseTime[region]) % interval`；`nextTime = interval - elapsed + GetServerTime()`；有 `rotation` 时按 `floor((now-baseTime)/interval)+1` 取轮转索引（`Core.lua:72-78, 86-89`）。
  `region` 由 `GetCVar('portal')` / `GetCurrentRegion()` 归一为 US/EU/CN（`Core.lua:17-28`）。
- `custom`：自己实现 `func(tooltip)`，不走周期公式（如 Warfront）。

已注册的 `timeEvent`：

| 事件 | 资料片 | interval / duration | 特殊机制 | 依据 |
|---|---|---|---|---|
| Legion Invasion（军团突袭） | 6 | 52200s(14.5h) / 21600s(6h) | 4 地图 POI 检测当前区域；Remix 参数（原 66600s 被注释） | `Expansions/Legion/Invasion.lua:27-59` |
| Elemental Storm（元素风暴） | 9 | 10800s(3h) / 7200s(2h) | 按 POI + 成就判定当前元素，Atlas 图标着色 | `Expansions/Dragonflight/Storm.lua:70-101` |
| Little Scales Daycare（幼鳞日托所） | 9 | 86400s(1天) / 86400s | 30 项 rotation，成就条件拼名称 | `Expansions/Dragonflight/Daycare.lua:13-72` |
| Community Feast（社区盛宴） | 9 | 5400s(90min) / 900s(15min) | 无 | `Expansions/Dragonflight/Feast.lua:5-17` |
| Siege on Dragonbane Keep（围攻灭龙要塞） | 9 | 7200s(2h) / 3600s(1h) | 无 | `Expansions/Dragonflight/Siege.lua:5-17` |
| Tormentor of Torghast（托加斯特的折磨者） | 8 | 7200s(2h) / 7200s(2h) | 15 项 rotation，成就条件取名称 | `Expansions/Shadowlands/Tormentor.lua:12-45` |
| Faction Assault（阵营突袭） | 7 | 68400s(19h) / 25200s(7h) | 6 地图 rotation + POI 检测 | `Expansions/BattleForAzeroth/Assault.lua:31-62` |
| Warfront（战争前线） | 7 | custom | `C_ContributionCollector.GetState` 等 4 个 API，按进度/攻占状态算倒计时 | `Expansions/BattleForAzeroth/Warfront.lua:32-81` |

另有一大类 `WorldQuest:RegisterEntry()`（成就关联的世界任务倒计时），按 `single` / `criteria` / `multiple` 三种结构，用 `C_TaskQuest.IsActive` + `C_TaskQuest.GetQuestTimeLeftMinutes` 显示活跃任务的剩余时间（`WorldQuest.lua:48-153`）。条目分布在各资料片 `WorldQuest.lua`，例如 Midnight 4 条（`Expansions/Midnight/WorldQuest.lua:5-51`）、TWW 7 条（`Expansions/TheWarWithin/WorldQuest.lua:5-68`）。这类不是固定周期事件，性质不同。

开关由 `Config.lua:27-41` 按 `expansion .. '_' .. key` 生成设置项，默认全部开启（`Config.lua:39`）。

### 1.2 BFAInvasionTimer / LegionInvasionTimer（旧版，算法不同）

两者都是单事件插件，均用 **POI 实时剩余时间 + 存档记录推算下一次**，而不是固定周期取模：

- `BFAInvasionTimer`：`C_AreaPoiInfo.GetAreaPOISecondsLeft(zonePOIIds[i])`，仅接受 60 < 值 < 25201（7h）才视为有效；新事件初始化时会返回异常大值，需过滤（`BFAInvasionTimer.lua:359-392`）。下一次按存档的 `BFAInvasionData[1]` 回推 19h 周期并轮换区域（`:394-430`）。
- `LegionInvasionTimer`：同类逻辑，阈值 21600s(6h)，下一次按 `LegionInvasionTime` 回推 52200s(`:344-425`)；另外用 `C_AreaPoiInfo.GetAreaPOIForMap(619)` 等待 POI 上线（`:379-397`）。

这两份源码对 InvasionTimer 中的 Faction Assault / Legion Invasion 提供了**更稳健的取数方式**（POI 权威值，避免 baseTime 过期），是补齐时的重要参考。

## 二 ChoreTracker 现有事件计时与计算方法

数据契约在 `Data/Timers/*.lua`：每个 category 有 `key/name/timers`，每条 timer 有 `key/minimumLevel/interval/duration`，可选 `offset/requiredEventIds/uiMapId/areaPois`。

现有条目：

| category | 条目（interval/duration/offset） | 依据 |
|---|---|---|
| events | brewfestBanquet 3600/600/0，`requiredEventIds={372}` | `Data/Timers/Events.lua:5-17` |
| midnight | aqirInvasion 3600/900/0；curseSurge 1800/600/0 + 5 个 areaPois | `Data/Timers/Midnight.lua:5-33` |
| warWithin | nightfallScenario 3600/600/0；surgePricing 3600/600/1800；beledarsShadow 10800/1800/3600；theaterTroupe 3600/600/60 | `Data/Timers/The_War_Within.lua:5-37` |
| dragonflight | communityFeast 5400/900；dragonbaneKeep 7200/**900**；researchersUnderFire 3600/1500/1800；timeRift 3600/900；superbloom 3600/900；dreamsurge 1800/300；bigDig 3600/1500/1800 | `Data/Timers/Dragonflight.lua:5-54` |

**核心算法**（`Modules/Timers.lua:33-60`）：以 `weeklyReset = now + C_DateAndTime.GetSecondsUntilWeeklyReset() + 1` 为锚点，`lastStart = weeklyReset + offset`，再 `while nextEnd > now` 按 interval 逐步回推到最近一次已开始实例，输出 `startsAt/endsAt`（`Timers.lua:41-56`）。这是**周重置锚点 + 固定周期回推**，没有区域 baseTime、没有 rotation、没有 POI 实时值。

显示侧 `Modules/Display.lua:568-657`：
- 名称固定取 `L['timer:' .. key]`（`:579`），开关走 `Addon.db.profile.timers[category][key]`（`:342`），选项由 `GetTimerOptions()` 生成（`Modules/Options.lua:671-690`，页面在 `:514-524` 写死 4 个 category）。
- 若 timer 带 `areaPois`，会从 `ScannerModule.events[areaPoiID]` 取 `{startTime, endTime}` 选最近事件，并用 `C_AreaPoiInfo.GetAreaPOIInfo` 的 `name` 覆盖标题、生成地图/path 导航（`Display.lua:583-636`）。`Scanner.events` 来源是 `C_EventScheduler.GetScheduledEvents()` + `EVENT_SCHEDULER_UPDATE`（`Modules/Scanner.lua:142-159`）。**这是 CT 已有的权威时间表能力，可用于替代固定周期估算。**

## 三 计算方法差异（关键结论）

| 维度 | CT 现有 | InvasionTimer | 旧版 BFA/Legion Timer |
|---|---|---|---|
| 时间基准 | 周重置 + offset 回推（`Timers.lua:37-51`） | 区域 baseTime 取模（`Core.lua:69-93`） | POI `GetAreaPOISecondsLeft` 实时值（`:359`/`:349`） |
| 区域差异 | 无，靠 offset 手调 | US/EU/CN 三套 baseTime（`Core.lua:17-28`） | 无（靠 POI 自适应） |
| 轮转名称 | 仅 areaPois 可覆盖标题 | rotation 表 + 成就/POI（`Core.lua:72-89`） | 按 POI 顺序轮换区域 |
| 更新频率 | 对齐整分 60s（`Timers.lua:18-30`） | tooltip 即时计算 | `C_Timer.After` 按剩余时间调度 |

**已重叠的事件存在数据差异**：

- `communityFeast`：CT 5400/900（`Dragonflight.lua:10-14`）与 IT 5400/900（`Feast.lua:10-15`）周期/时长一致，但基准不同（周重置 vs baseTime `1678698000`），实际相位可能差若干分钟。
- `dragonbaneKeep`：CT **7200/900**（`Dragonflight.lua:16-20`），IT **7200/3600**（`Siege.lua:10-15`），duration 差 4 倍，需实机确认哪个正确。

因此不能把 IT 的数据无脑复制进 CT；计划里把「相位对齐」和「时长校准」列为独立步骤。

## 四 补齐范围建议（分三类）

**A 类：固定周期、可直接接入 CT 现有 `data.timers`（优先）**

- Elemental Storm（3h/2h）
- Little Scales Daycare（1d/1d）
- Tormentor of Torghast（2h/2h）
- Faction Assault（19h/7h）
- Legion Invasion（需先确认用 Remix 的 52200 还是常规的 66600）

这 5 条可直接按 `key/minimumLevel/interval/duration/offset` 写进子插件新增的 category；`offset` 需按「CT 周重置基准」重新推导（见 §5.2）。

**B 类：需要 rotation/当前名称增强**

- 上述 5 条中的 Elemental Storm / Daycare / Tormentor / Faction Assault / Legion Invasion 都带 rotation 或 POI 当前名。CT 现有 display 只能显示固定 `L['timer:'..key]`，需按 §5.3 选择「用 areaPois 字段接权威时间表」或「hook `Display:AddTimers` 追加名称」。

**C 类：CT 数据结构不支持，建议另案或暂缓**

- Warfront：custom 类型，依赖 `C_ContributionCollector` 四 API（`Warfront.lua:32-81`），无法用 `interval/duration` 表达。
- WorldQuest 成就倒计时：各资料片合计 70+ 条条目，需 `C_TaskQuest` + 成就 API，属于「活跃世界任务剩余时间」而非周期事件，CT 无对应机制；建议独立评估，不混在本期。
- BG 两个旧插件的「突袭警告 / 条状计时器 / 小地图图标」属于独立 UI，CT 已有自己的窗口，不移植。

## 五 子插件架构（参照 CaptainTokka 范式）

证据：`z-ref_retail_Interface_AddOns/ChoreTracker_CaptainTokka/CaptainTokka.lua:1-131`、`.toc:1-9`。

### 5.1 目录与入口

```
ChoreTracker_EventTimers/
  ChoreTracker_EventTimers.toc   -- ## Dependencies: ChoreTracker；Locales → 实现
  Locales/enUS.lua, zhCN.lua    -- 独立 AceLocale 命名空间（参考 CaptainTokka Locales/enUS.lua:2）
  EventTimers.lua               -- 主实现
```
取 `Addon = LibStub('AceAddon-3.0'):GetAddon('ChoreTracker')`，复用 CT 的 Ace3/LibStub，**不内置 Libs、不新增 SavedVariables**（存档挂 CT 的 `ChoreTrackerDB`）。

### 5.2 数据与存档扩展（对应 CaptainTokka.lua:3-41）

1. 新增 `Addon.data.timers.<newCategory>`（或分资料片多个 category），`table` 结构严格匹配 `Data/Timers/*.lua`。
2. 写 `Addon.L['timer:'..key]` 与分类名（CT 显示取 `L['timer:'..key]`，见 `Display.lua:579`、`Options.lua:682`）。
3. 因依赖先加载，CT 的 `OnInitialize` 已完成（`ChoreTracker.lua:145-196`，AceAddon 在 `ADDON_LOADED` 调 `OnInitialize`，见 `Libs/AceAddon-3.0/AceAddon-3.0.lua:613-619`），须 clone `Addon.db.defaults`、补 `profile.timers[category][timerKey] = true/false`，再 `Addon.db:RegisterDefaults(defaults)`（参考 CaptainTokka.lua:21-29）。
4. 重建选项：保存 `options.options` 根表 identity → `options:CreateOptions()` → 搬回原表 → `AceConfigRegistry:NotifyChange('ChoreTracker')`（参考 CaptainTokka.lua:30-40）。注意 CT 的 `CreateOptions` 在 `Options.lua:514-524` 把 4 个 timers category 写死，新增 category 必须在此 hook 注入，否则选项不显示。
5. **相位对齐**：在插件内按 `weeklyReset = GetServerTime() + C_DateAndTime.GetSecondsUntilWeeklyReset() + 1` 计算 `offsetCandidate = (baseTime[region] - weeklyReset) % interval`（region 判定照抄 `InvasionTimer/Core.lua:17-28`），把 IT 的绝对 baseTime 转成 CT 的周偏移；或直接 monkey-patch `Timers:UpdateTimers`，在 CT 结果上覆盖自定义 `startsAt/endsAt`。两方案见 §7 待确认项。

### 5.3 显示增强（可选，对应 CaptainTokka.lua:43-117）

- 优先用 CT 已有 `areaPois` 字段：把事件的 POI ID 与坐标写进 timer 数据，Display 会自动从 `Scanner.events` 取权威起止时间、用 POI 名覆盖标题并生成导航（`Display.lua:583-636`）；`Scanner` 监听 `AREA_POIS_UPDATED`（`Scanner.lua:76-82`），需确认目标事件 POI 在该事件表中。
- 若权威时间表无覆盖，再保存 `display.GetSections`/`AddChores`/`GetEntryText` 等原方法做包装（CaptainTokka 模式），**只在自己的 timer 上改显示**，不要碰 CT 渲染核心。

### 5.4 刷新与失效保护

- CT 的 `Timers` 模块已在 `OnEnteringWorld` 对齐整分 60s 刷新（`Timers.lua:15-31`），子插件只需保证数据已就位；不重复建 ticker。
- 对 Remix 参数这类临时事件，需保留「常规参数」注释与开关，避免活动结束后给出错误倒计时（`InvasionTimer/Expansions/Legion/Invasion.lua:32-42` 已留原值注释）。

## 六 改动点清单（编码阶段执行，本次不写）

1. 新增 `ChoreTracker_EventTimers/` 目录及 3 类文件（toc / Locales / 实现）。
2. 实现数据注入 + defaults 重注册 + options 重建（§5.2）。
3. 实现 baseTime→offset 换算或直接覆盖 `startsAt/endsAt`（§5.2 第 5 点，二选一）。
4. 逐事件核对 `duration` 与 CT 已有条目，给出校准依据（尤其 `dragonbaneKeep` 900 vs 3600）。
5. 本地化：enUS 为默认（`NewLocale(..., true, true)`），zhCN 跟随；只做本子插件命名空间的译文并回填 `Addon.L`。
6. 进游戏验证清单（§7.2）。
7. 四件套版本号（本插件自带 README/CHANGELOG；TOC 版本按项目规范）。

## 七 待确认与验证

### 7.1 待你拍板的决策

1. **范围**：本期是否只做 A 类 5 条？B 类名称增强、C 类 Warfront/WorldQuest 是否纳入或另案？
2. **相位算法**：采用 (a) baseTime→offset 换算进 CT 数据模型（改动小、仍受周重置锚点约束），还是 (b) hook `Timers:UpdateTimers` 直接写 `startsAt/endsAt`（准确、但需维护 hook）？建议先 (a)，对偏差大的事件再用 (b) 校准。
3. **已有重叠事件**：`communityFeast`（相位差）与 `dragonbaneKeep`（时长 900 vs 3600）是保留 CT 现值、还是按 IT 修正？建议实机确认后修正。
4. **Legion Invasion 参数**：用 Remix 的 52200/6h 还是常规 66600/6h？IT 当前启用的是 Remix 值（`Invasion.lua:32-34`）。
5. **插件命名与位置**：建议根目录 `ChoreTracker_EventTimers/`；若你希望并入某个现有插件的 `Extra/`，请指定。

### 7.2 进游戏验证清单

- 加载顺序：`ChoreTracker` 先加载，子插件后加载；确认无 Lua 错误、`/chores` 设置页正常打开、新计时开关出现。
- 事件触发：每个新计时在「活动中 / 下一次」两种状态的显示与倒计时，跨整分刷新是否正确。
- 相位校准：在游戏内用 `GetServerTime()` 与 POI 剩余时间核对 1~2 个事件，确认换算后误差在可接受范围。
- rotation 名称：Daycare/Tormentor 的成就条件是否返回正确名称，是否有缺字形。
- 冲突检查：与 CT 已有 `curseSurge`（areaPois 权威时间表）同时启用时是否互相干扰。
- 12.x 注意：遵循项目规则，战斗状态只改 alpha、不动态创建 secure 元素；本插件无 secure 交互，风险低。

## 八 结论

参考插件提供 8 类固定/自定义事件计时 + 大量世界任务倒计时；CT 已有 16 条周期计时但只支持「周重置 + interval/offset」模型，且已有 2 条与参考源数值/算法不一致。子插件可以零改动主插件完成补齐，核心工作量在「baseTime 相位换算」「rotation 名称显示」「选项页 category 注入」三处。范围与算法确认后即可进入编码。

### 2026-12-10 条目前缀（1.0.1）
`Init.lua` 的 CreateOptions hook 中，对每个 ET category 的 timer toggle 把 `name` 包成函数返回 `'[•] ' .. Addon.L['timer:<key>']`，使选项里的 ET 条目带 `[•]` 前缀、与 CT 自带计时区分；用函数而非字符串以跟随 `RefreshDynamicNames` 的动态名刷新。
