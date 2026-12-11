# idTipExt 开发计划

> 状态：**v1.4.22**（2026-12-08）。本文为 README / CHANGELOG 的完整归档与开发约定；插件目录 `idTipExt/` 内只保留精简版 README / CHANGELOG，本文件不随插件打包。
> 客户端基线：12.1.5（TOC `## Interface: 120105`），12.x 正式服单端，零依赖，不进 ADE 生态。
> 许可：扩展代码 MIT（`idTipExt/LICENSE`）；架构基底 idTip 的版权归其原作者所有。
> 证据约定：代码注释中的依据统一为 `Gethe/wow-ui-source:Interface/...`（项目 https://github.com/Gethe/wow-ui-source）与 `Warcraft Wiki: API Xxx`（wiki.gg）条目；文档与注释均不含本地绝对路径、本地文档文件名。

---

## 一、项目定位

idTip Extension / idTip 功能扩展版：在魔兽世界 12.x 的各种鼠标提示框上显示对应 ID，方便做宏、查数据库、配合其他插件使用。

- **架构基底**：idTip 12.1.10（写入管线 / 单行合并 / collect 级联防循环）
- **扩展能力**：单段式/两段式显示与颜色配置、位面/地图/副本/区域/世界地图ID 地理监视面板、世界地图信息面板、坐骑信息、冷却ID、施法者、声望/任务面板直显
- **安全策略**：TooltipDataProcessor 通用 postCall 排除单位类，规避读取 secret 数值污染处理链；单位 ID（NPC / 物种 / 坐骑）由单独的 Unit postCall 只读取 guid 写入，并按 12.x 兼容用 `HasScript("OnTooltipSetUnit")` 判断是否回退到脚本钩子
- **零依赖**：不捆绑任何库，设置页走暴雪原生 Settings API
- **许可**：扩展代码采用 MIT 许可证（见 `LICENSE`）；架构基底 idTip 的版权归其原作者所有

### 1.1 版本支持与多语言

- `## Interface: 120105`（12.1.5），12.x 正式服单端；不做 classic 兼容分支。
- 多语言：英文（默认）、简体中文、繁体中文，随客户端语言自动切换；TOC 提供对应的 `Title` / `Notes` 本地化字段。

## 二、模块结构

| 文件 | 职责 |
| --- | --- |
| `Core.lua` | 共享核心：类型注册表、文案表骨架、secret 工具、tooltip 写入管线，以及 `ns.*` 公共设施（颜色 / 色码 / 存档访问 / tooltip 行读取 / clamp） |
| `Locales/` | 三套语言文件：`enUS.lua`（默认英文）/ `zhCN.lua`（简体中文）/ `zhTW.lua`（繁体中文），按 `GetLocale()` 覆盖；`Core.lua` 只保留文案表骨架 |
| `InitDB.lua` | 全部选项默认值（每行注释对应选项）、存档迁移与 `ns.ensureDB()` |
| `Base.lua` | TDP 数据驱动 + SetX 钩子全集 + 声望面板直显 + 任务面板叠加 + 显示施法者 |
| `GeoWatcher.lua` | 地理监视面板：位面/地图/副本/区域/世界地图ID |
| `Cooldown.lua` | 冷却管理器条目的冷却ID |
| `MountSpellLookup.lua` | 坐骑光环 spellID → mountID 映射表（DB2 SpellEffect，零依赖只读数据，源自参考插件 MN 表） |
| `MountInfo.lua` | 坐骑信息子模块：收藏状态 / 来源 / 故事；玩家单位提示框的当前坐骑名称 / 速度；两类提示框共用写入器与选项 |
| `NPCInfo.lua` | NPC 信息子模块：NPC ID（从 Core/Base 抽出）+ 单位存活时间（并入 NPCTime 逻辑）；统一注册单位 postCall |
| `Options.lua` | 原生 Settings API 设置页 |
| `Slash.lua` | 斜杠命令：`/idtip`、`/idtipext`、`/geo` |

## 三、功能规格

### 3.1 显示风格

- **两段式显示**（默认）：`XXXID: | nnnnn` 左右两列（`AddDoubleLine`）
- **单段式显示**：`XXXID: nnnnn` 左对齐一行（`AddLine`），值用 `|c` 色码独立着色（默认白，与两段式右列一致），不与前缀同色
- **首行信息前加一空行**（可选，默认开）：本插件在提示框中写入的第一行信息前补一空行，与暴雪原有内容分隔；提示框内只加一次
- 设置项用原生拾取键式左右箭头切换控件；前缀颜色可自定义（设置页色板）
- 设置页分类标题为插件名 + TOC 版本号，版本号用 `C_AddOns.GetAddOnMetadata(addonName, "Version")` 读取，不硬编码
- **前缀显示职业颜色**（文案由「前缀按职业着色」更新）：启用时所有前缀改用职业色（有单位取该单位、否则玩家自身）；设置页使用原生同行「复选框 + 色板」控件（`CreateSettingsCheckboxWithColorSwatchInitializer`，依据 `Blizzard_SettingControls.lua:1464-1575` 与 `InterfaceOverrides.lua:47-83`），勾选后同行「前缀颜色」色板禁用不可点
- **信息颜色**：ID 值（不含前缀）默认 `#3399FF`（`valueColor = "ff3399FF"`），设置页色板可自定义；单段式用 `|c` 色码、两段式用右列独立色。施法者名称按职业着色时该行值色由职业色覆盖；坐骑信息里的收藏/来源/故事文本保留各自配色
- **施法者名称按职业着色**：「显示施法者」的附属选项，名称按施法者职业色显示（两段式右列独立色、单段式用色码）
- 收藏状态着色：`已收藏` 绿色、`未拥有` 红色
- 面板滑条右侧按原生样式显示当前值

### 3.2 地理监视面板（GeoWatcher 子模块）

位面/地图/副本/区域/世界地图ID 不再走提示框，由常驻可拖动悬停面板显示：

- 位面ID：GUID 解析（检测优先级 鼠标指向 > 目标 > 自身 > 焦点 > 缓存），来源着色（青绿/浅绿/灰）
- 地图ID：当前整张地图；世界地图打开时额外显示世界地图当前显示的地图ID
- 副本ID：仅副本内显示；区域ID：当前具体地点
- **逐项开关**：位面ID / 地图ID / 世界地图ID / 副本ID / 区域ID 各自独立控制是否显示
- **生长方向**：向下生长固定左上点、内容向下延伸；向上生长固定左下点、内容向上延伸（行序不变）
- **地图名称**：不显示名称 / 同行显示 `地图: {名称} (ID)` / 单独一行 `地图: {名称}` + `地图ID: {ID}`，世界地图同款；两种风格都按单段式/两段式渲染
- 名称按 8 个中文字符估算宽度，超过 8 字符截前 6 字符 + `...`；面板默认宽度按此估算（260），可在设置里调整（160~420）
- 面板选项只对面板生效：显示/锁定/战斗隐藏/十六进制/详细悬停提示/更新间隔/字号/透明度/背景与边框颜色
- 窗口恒定扁平风格（1px 发丝边框），背景/边框颜色可调；背景/边框各有独立透明度滑条（原生色板不支持 alpha，hex 的 alpha 位忽略），对地理监视面板与世界地图信息面板同时生效
- 面板行风格跟随显示风格开关（单段式/两段式）；前缀与值颜色跟随 Tooltip 规则（前缀色 / 值白色，单段式用 `|c` 色码分色），仅位面ID 值色保留既有配色规则（青绿/浅绿/灰/橙/黄/红）；悬停详细提示同规则

### 3.3 世界地图信息面板（独立面板）

「在世界地图显示」是独立 frame，**不移动主面板、也不受「显示位面监视面板」控制**，可单独开关：

- 只显示位面、地图、世界地图三组信息，单行显示；逐项开关同样生效
- **固定单段式显示**（不跟随显示风格开关）：前缀用前缀色、值用行值色（位面状态色 / 白色），`|c` 色码分色
- 左右双锚到 `WorldMapFrame.ScrollContainer` 保证与地图同宽
- 可选位置：顶部 `TOPLEFT/TOPRIGHT` 锚到容器 `TOPLEFT/TOPRIGHT`（y=2）；底部 `TOPLEFT/TOPRIGHT` 锚到容器 `BOTTOMLEFT/BOTTOMRIGHT`（y=-4）
- 位面左对齐、地图居中、世界地图右对齐；三段宽度跟随「面板宽度」设定值（不超过容器三分之一以免重叠）
- 地图名称在单行约束下按同行模式显示 `地图: {名称} ({ID})`，「单独一行」模式在此退化为同行
- 主面板不再随世界地图开合移动或锁定

### 3.4 法术与坐骑的附属选项

- **显示施法者**（法术ID 下一行，独立开关）：光环 tooltip 上显示 `施法者: {名字}`，取自 `auraData.sourceUnit`，不与法术ID 开关联动
- **显示坐骑信息**（坐骑ID 下一行，子模块 `MountInfo.lua`，默认开）：同一套选项同时覆盖两类提示框，设置页选项顺序与显示顺序一致
  - 固定块顺序：前空行（`mountInfoBlankLine`，默认开）→ `坐骑: {名称}`（仅单位框体，无选项）→ 收藏状态 → 来源 → 故事 → 速度 → 后空行（`mountInfoBlankLineAfter`，默认开）。整块由一次 postCall 写完，速度不再由独立 `SetUnitAura` 钩子补写，避免被施法者行插入中间
  - 收藏状态：光环提示框为 `收藏状态: 已收藏/未拥有`；指向玩家的单位提示框为 `坐骑: {名称} (已收藏/未拥有)`。跟随全局显示风格，已收藏绿、未拥有红
  - 坐骑来源三态下拉（`mountSourceDisplay`，与「显示风格」同款控件）：`不显示来源` "none" / `总是显示来源` "always" / `未收集时显示来源` "uncollected"（仅当实际收藏状态为未拥有时显示，与「显示收藏状态」开关无关）；显示时 `来源:` 单独一行、下一行显示来源内容，内容不存在时不显示。旧 boolean `mountSourceEnabled` 在 `ensureDB` 中一次性迁移（true→always / false→none）
  - 显示坐骑故事：`故事:` 单独一行、下一行显示故事内容；仅当来源下拉不是「不显示来源」时可用，内容不存在时不显示
  - 显示坐骑速度（默认开）：从坐骑光环说明中提取形如 `100%` 的数值，地面/飞行/游泳多段用 `/` 连接，写作 `速度: 100%`；玩家单位提示框与坐骑光环提示框均显示，且位于整块最后
  - 指向玩家的单位提示框：单位 token 由 `GetPrimaryTooltipData().guid` + `UnitTokenFromGUID` 解析（失败退到鼠标焦点框架的 unit 属性），遍历其 `HELPFUL` 光环（`AuraUtil.ForEachAura`），首个可映射到坐骑ID 的光环即当前坐骑，显示 `坐骑: {坐骑名称} ({收藏状态})` + 来源 + 故事 + 速度；坐骑ID 行沿用独立「坐骑ID」开关，不级联法术/图标
  - 坐骑ID 映射：`GetMountFromSpell` 对坐骑光环通常返回 nil，改用内嵌 DB2 映射表 `MountSpellLookup.lua`（spellID → mountID），解析顺序与参考实现一致：`GetMountFromSpell(spellID) or ns.MOUNT_SPELL_LOOKUP[spellID]`
  - 单位钩子注册（坐骑 / NPC ID / 物种 ID 共用）：12.x GameTooltip 已无 `OnTooltipSetUnit` script（`ns.hookScript` 会因 `HasScript=false` 静默跳过），统一改走 `TooltipDataProcessor.AddTooltipPostCall(TD.Unit, ...)`，仅旧客户端回退到 `HookScript`；NPC ID 的 GUID 解析与参考实现同款取 `-(%d+)-%x+$` 并以 `Creature` 前缀门控
  - 战斗中药水/光环字段可能为 secret：`InCombatLockdown()` 时跳过；光环 `spellId` / 坐骑ID / 说明文本均先过 `ns.isSecret`，不做比较或拼接
  - 前/后空行都只在整块确有内容且当前末行不是空行时补，避免同帧重复触发叠加空行
  - 来源与故事固定单段式（`AddLine`），不做两段式
  - 子模块不提供坐骑ID 与法术ID 的级联显示，ID 行本身仍由 Core/Base 的开关控制

### 3.5 面板直显类（设置页归入「其它」分组）

| 功能 | 显示位置 |
| --- | --- |
| 声望ID | 声望面板每行声望条左侧直显阵营ID |
| 任务ID叠加 | 任务日志详情面板与 NPC 任务对话框上叠加显示；设置页中紧跟「任务ID」 |

### 3.6 NPC 信息子模块（NPCInfo.lua）

- 显示顺序：物种 ID（独立选项，不受主开关与修饰键控制）→ NPC ID / 索引 → 分层 ID → 存活时间 → 当前时间；「显示 NPC 信息」为主开关，子项按该顺序在设置页排列（索引无独立选项，跟随 NPC ID）
- NPC ID / 索引：GUID 末尾 `-(%d+)-%x+$`，`Creature` / `Vehicle` 前缀门控（物体路径另放行 `GameObject`），ID 写入走 Core 的 `ns.addLine`；索引取 GUID 倒数第 10..6 位右移 3 位，仅大于 0 时显示，紧跟 NPC ID 且无独立选项
- 分层 / 存活时间 / 当前时间：并入 NPCTime 的 GUID 解析——末 6 位十六进制是 spawnTime 低 23 位，`spawnTime = (serverTime - serverTime % 2^23) + bit.band(timeRaw, 0x7fffff)`；若落在未来则减去 `2^23 - 1`；以 `SecondsFormatterMixin` 格式化，可选附 `date("%m/%d %H:%M", spawnTime)`（`npcAliveDateTimeEnabled`）；当前时间行与 `serverID-layerUID` 分层行分别由独立开关控制
- 物体提示框：注册 `TD.Object` postCall，从 `npc` / `softinteract` / `softtarget` 取 `GameObject` guid（需启用 soft interact）
- 修饰键：`npcModifierEnabled` 开启时，所有 NPC 信息行仅在 `IsModifierKeyDown()` 为真时写入（物种 ID 不受影响）
- 相位切换：`CONSOLE_MESSAGE` 含 `new connection` 时在聊天框输出提示，启动后 1 秒内忽略（NPCTime 同款）
- 单位 token / guid 来自 `GetPrimaryTooltipData().guid` → `UnitTokenFromGUID`，失败退到 `tooltip:GetUnit()` + `UnitGUID`；单位 postCall 注册与 12.x `OnTooltipSetUnit` 兼容逻辑同 §3.4

### 3.7 资料片图标与名称（Core.lua）

- 新增「资料片图标」「资料片名称」，默认关闭，与「资料片ID」同级且可独立开启；仅当至少一项有内容时写入。
- 图标取自 `assets/textures/Exp_Logo_<id>.tga`（编号 0–11，与 ItemEra `Utils.lua:197-200` 一致），用 `CreateTextureMarkup(path, 64, 64, 14, 14, 4/64, 60/64, 4/64, 60/64)` 内联；裁剪参数是 0~1 比例（内部乘回文件尺寸），与 ItemEra 原字符串 `4:60` 等价，不能直传像素值。名称取 `_G["EXPANSION_NAME" .. expansionId]`，按资料片 ID 使用与 ItemEra `ExpansionColorsHex`（`Utils.lua:97-110`）完全一致的颜色表；仅名称套色，图标不套。
- 固定单段式 `资料片: <图标><名称>`，不受全局单/双段式设置影响；两项可单独启用，两项都关不写行，沿用提示框去重与颜色规则。
- ItemEra 已加载且其 `showExpansionLogo` 或 `showExpansionName` 任一为真时，两个选项禁用且 Core 完全不写资料片行；判定统一走 `ns.itemEraExpansionActive`。通过 AceDB `OnValueChanged` 回调触发 `SettingsPanel:DisplayCategory` 重绘当前分类即时刷新，自定义事件不注册为 frame event。
- 设置页位置紧跟资料片ID，与资料片ID同级且不依赖其开关；三语言文案见 `Locales/`。

设置页分组：物品装备 / 法术技能 / 单位与藏品 / 其它（原「世界」+「面板直显」合并）/ 地理监视面板；`InitDB.lua` 默认值 key 顺序与控件显示顺序一致。

## 四、命令与使用

### 4.1 命令

| 命令 | 用途 |
| --- | --- |
| `/idtip`、`/idtipext` | 打开设置页 |
| `/geo`、`/geowatcher` | 面板命令：空/`toggle`、`show`、`hide`、`reset`、`clear`、`hex`、`dec`、`lock`、`config`、`debug` |

### 4.2 使用

1. 装好插件重载界面。
2. `Esc → 接口设置 → 插件 → idTipExt`，或输入 `/idtip` 打开设置。
3. 不想看的类型直接取消勾选，总开关在设置页顶部。

## 五、开发约定（后续修改约束）

- `InitDB.lua` 的 `ns.DB_DEFAULTS` 是唯一默认值权威源，key 源码顺序与设置页控件显示顺序一致。
- `ns.ensureDB()` 的迁移与合法性校验只能作用于已存在的键，缺失键一律由末尾的 `DB_DEFAULTS` 补齐循环写入；非法值回退、模块内 `or` 运行时回退都必须引用 `ns.DB_DEFAULTS.<key>`，不得硬编码字面量（否则全新存档会被写入旧默认值，如 `gwWorldMapPosition=top` / `gwMapNameMode=none` / `gwGrowDirection=down`）。`gwPosX` / `gwPosY` 是运行时位置缓存，不入默认值表，唯一例外按 0 处理。
- 三套语言文件的 key 顺序与 `Core.lua` 定义一致；`Core.lua` 只保留文案表骨架，TOC 加载顺序为 `Core.lua → enUS → zhCN → zhTW → 其它模块`。
- 设置页分组固定为：物品装备 / 法术技能 / 单位与藏品 / 其它 / 地理监视面板；任务ID叠加紧跟任务ID。
- 地图信息面板固定单段式（不跟随显示风格开关），前缀与值用 `|c` 色码分色；位面ID 值色保留既有配色规则，其它值色跟随 Tooltip（白）。
- 单段式显示的值必须带独立色码（不与前缀同色）；两段式的着色行不参与多值合并，避免右列重写丢色。
- 可选空行分隔（首行信息前 / 坐骑信息前）默认开；首行判定依赖提示框重设内容时自动清空行，无需 `OnTooltipCleared` 钩子。
- 原生 Settings 色板不支持 alpha（拾色器无透明度滑条、写回强制 `ff`），背景/边框透明度由独立滑条控制，hex 的 alpha 位忽略。
- 悬停详细提示中位面ID 行位于「格式 / 来源」之前，三者同一区块。
- 存档变量仅 `idTipExtDB`，不做旧设置存档迁移；TOC `## Title-zhCN` 固定为 `idTip 功能扩展版`。
- 代码与注释中只保留 idTip 作为来源，不引入其他参考源名称；引用统一为项目地址与 Warcraft Wiki API 条目。
- **公共设施（Core.lua，跨模块复用，不得在业务模块重复实现）**：`ns.rgbHex(r,g,b)`（8 位 AARRGGBB，必须小写且恰好 8 位，`stripColor` / 值色码提取依赖此格式）、`ns.colorizeHex(text,hex)` / `ns.colorize(text,r,g,b)` / `ns.colorizeRow(prefix,value,前缀 RGB,值 RGB)`、`ns.parseHexColor(hex,兜底 RGB)`、`ns.db()`、`ns.clamp(v,lo,hi)`、`ns.tooltipCell(name,side,index)`、`ns.hasTooltipText(tooltip,name,text,side)`。Core 加载早于 `InitDB.lua` 与语言文件，公共函数体内必须延迟解引用 `idTipExtDB` / `ns.DB_DEFAULTS`。
- 模块内局部公共函数：`GeoWatcher.lua` 的 `applyPanelBackdrop` / `panelAlpha` / `anchorRowWidth` / `inlineMapRow` / `setPanelShown`，`Options.lua` 的 `registerSetting` / `dependOn` / `numberFormatter`，`Base.lua` 的 `hookIdSetter` / `updateQuestLabel`。新增同类逻辑时优先复用；`varKey(key)` 是 `SetOnValueChangedCallback` 的唯一键，任何封装不得改名。
- 两个面板的整体透明度统一 clamp 到 0.1~1.0；`gwBgAlpha` / `gwBorderAlpha` 允许 0，不套用整体透明度的 clamp 范围。

## 六、版本历史

### 1.4.22 - 2026-12-08

**新增「不在战斗时显示」选项（设置页基础组，紧跟「启用」项下方，默认关闭）：勾选后战斗中不写入本插件的任何 ID 信息与 NPC 信息。** 存档键 `hideInCombat = false`（`InitDB.lua` 基础组；旧存档由「缺失键按 DB_DEFAULTS 补齐」机制自动获得，无需迁移）；三语标签 `L.HideInCombat` 分别为 Don't Show in Combat / 不在战斗时显示 / 不在戰鬥時顯示；`Options.lua` 用既有 `registerCheckbox` 注册，位置在 `enabled` 之后、`style` 之前。

**战斗判定统一入口：`Core.lua` 新增 `ns.hideInCombat()`（`idTipExtDB.hideInCombat` + `InCombatLockdown()`，实时判定，战斗中切换选项立即生效），并接入 `ns.isEnabled(kind)`——所有经 `shouldAdd` / `ns.addLine` / `ns.collect` 的路径（Base 全模块、Cooldown、Core 的 bonus/gem/species/资料片 ID 等）自动生效。`addExpansionInfo` 的直写路径单独接入。绕过 `isEnabled` 的 `NPCInfo.lua` 直写路径（Unit postCall、Object postCall、相位切换聊天提示）逐一补 `ns.hideInCombat()` 守卫；`MountInfo.lua` 的 `process` / `addUnitMount` 原已无条件在战斗中 return，无需改动。**

验证：全部 Lua 语法编译通过（lupa Lua 5.4）；全仓写入点枚举复核（`AddLine` / `AddDoubleLine` / `SetText` / `isEnabled`），无遗漏直写路径。

### 1.4.21 - 2026-11-29

**临时诊断构建：新增 `/idtipdiag` 分级开关，定位战斗中悬停坐骑/光环/玩家提示框时暴雪侧 `CompactUnitFrame.lua:1118`（secret 血量算术）与 `:1055`（secret 距离布尔判断）报「execution tainted by 'idTipExt'」的来源。开关为内存表 `ns.TAINT_DIAG` + `ns.diagOff(name)`（Core.lua），不进存档；Slash.lua 提供 `/idtipdiag [组名|all] [on|off|toggle]` 与 `reset`，实时生效。六组：`base`（Base.lua 的 `add` / `postCall` / `addCaster`）、`mountunit`（MountInfo 的 `addUnitMount`）、`mountaura` / `mountother`（MountInfo 的 `process` 按数据类型分）、`npc`（NPCInfo 的 Unit/Object postCall）、`cooldown`（CooldownViewer 的 `RefreshTooltip` 钩子）。**

**定位依据（仅说明接入点，不指定凶手）：暴雪 `CompactUnitFrame.lua:2064-2098` 的 `CompactAuraTooltipMixin:UpdateTooltip()` 会调用 `GameTooltip:SetUnitBuffByAuraInstanceID` / `SetUnitDebuffByAuraInstanceID`，二者是 TDP accessor delegate（`TooltipDataHandler.lua:595-597`），会触发本插件 postCall；日志现场 `RaidFrameSettingsPreviewFrame` 的 unit 固定为 `player`（`Blizzard_SettingsDefinitions_Frame/Interface.lua:5-8`）。secret 值在受污染执行下禁止算术/布尔判断，见 `Secret_Values.md:22-37`。**

**定位流程：先在战斗中 `/idtipdiag all off` 确认报错停止，再 `all on` 后二分逐组关闭，记录「关闭后报错消失」的组；若全部关闭仍报错，则升级为注册级开关并检查 Core 的 `ADDON_LOADED` 分发与 NPCInfo 的 `CONSOLE_MESSAGE` 回调。定位完成后在 1.4.22 移除全部开关、落定点修复并同步四件套。本构建不做最终修复、不打包。**

### 1.4.20 - 2026-11-27

**修复加载期 `script ran too long` 报错：删除 `Base.lua` 中 11.x 遗留的第三方提示框扫描块（原 `ADDON_LOADED` 时用 `EnumerateFrames()` 遍历全客户端所有帧并逐个 `IsObjectType("GameTooltip")`，再逐框挂 `SetSpellByID` / `SetSpellBookItem` / `OnTooltipSetItem` / `OnTooltipSetSpell`）。12.x 中 `SetSpellByID` / `SetSpellBookItem` 已是 TDP accessor delegate（`TooltipDataHandler.lua:560`、`:587`），`OnTooltipSetItem` / `OnTooltipSetSpell` 脚本在客户端源码中已无调用点（`SharedTooltipTemplates.xml:95-102`），第三方自建的模板化提示框同样经 `GameTooltipTemplate` → `GameTooltipDataMixin`（`GameTooltip.lua:951`）走同一条 TDP 链，故由全局 `TooltipDataProcessor` postCall 统一覆盖即可，无需逐框扫描。**

**同版本修复法术书提示框不显示法术 ID：旧实现依赖两个 12.x 已不存在的全局——`GetSpellBookItemInfo`（Patch 11.0.0 移除，官方标注「Removed, replaced by C_SpellBook.GetSpellBookItemInfo」，客户端侧仅存迁移说明 `Blizzard_Deprecated/11_0_0_SpellBookAPITransitionGuide.lua:92-94`）与 `SpellBook_GetSpellBookSlot`（客户端源码零命中），两分支恒不成立。改用 `C_SpellBook.GetSpellBookItemInfo(slotIndex, spellBank)` 取 `SpellBookItemInfo{ actionID, spellID, itemType }`（`SpellBookDocumentation.lua:270-285`、`:947-961`），按 `Enum.SpellBookItemType`（`SpellBookConstantsDocumentation.lua:20-33`）映射：Spell 取 `spellID`，PetAction / Flyout 取 `actionID`（对应旧 API 的 ActionID / FlyoutID），FutureSpell 沿用旧逻辑跳过。钩子挂在 `GameTooltip.SetSpellBookItem(slotIndex, spellBank)`（暴雪法术书按钮 `Blizzard_SpellBookItem.lua:507` 调用，与 `:88` 取条目信息用同一对参数）；旧代码的 `SpellButton_OnEnter` 钩子因该全局不存在一并删除。若该提示框的数据类型已被全局 postCall 按「法术」类处理（`TooltipDataType.Spell` / `PetAction` 等），则不重复写入。**

### 1.4.19 - 2026-11-27

**修复坐骑光环提示框不显示坐骑速度：光环速度改从 postCall 收到的 `tooltipData.lines` 说明行取百分比（与 1.4.18 之前 `GetUnitAura` 取到的是同一张表），不再依赖已失效的光环 index；说明行缺失时仍用法术说明兜底。**

### 1.4.18 - 2026-11-26

**重排坐骑信息整块顺序：前空行 → 坐骑名（仅单位框体，附收藏状态）→ 收藏状态（仅光环）→ 来源 → 故事 → 速度 → 后空行；新增「坐骑信息后加空行」选项。速度并入坐骑 postCall 一次写完，不再被施法者行打断；设置页选项顺序同步调整。**

### 1.4.17 - 2026-11-26

**ItemEra 资料片标志/名称任一启用时，idTipExt 资料片行完全不显示；设置页禁用判定与 Core 隐藏判定统一走 `ns.itemEraExpansionActive`。资料片名称改用与 ItemEra `ExpansionColorsHex` 完全一致的颜色表。**

### 1.4.16 - 2026-11-26

**修复资料片图标黑块：`CreateTextureMarkup` 的裁剪参数由像素数改为 0~1 比例，恢复与 ItemEra 原字符串相同的 `4:60` 裁剪；图标不再套文字色码，仅名称着色。**

### 1.4.15 - 2026-11-26

**修复 1.4.14 设置页把自定义事件注册为 frame event 导致的运行报错，资料片选项恢复显示；ItemEra 状态变化改为重绘当前设置分类。设置页标题用 `C_AddOns.GetAddOnMetadata` 附加 TOC 版本号。**

### 1.4.14 - 2026-11-26

**「资料片图标」「资料片名称」改为与「资料片ID」同级，可独立开启，不再受资料片ID开关门控；ItemEra 冲突禁用保持不变。**

### 1.4.13 - 2026-11-26

**新增物品资料片图标与名称：在「资料片ID」下增加「资料片图标」「资料片名称」两个子项，按 `expansionID` 使用本地 `Exp_Logo_<id>.tga` 与 `EXPANSION_NAME<id>`，固定单段式显示 `资料片: <图标><名称>`；ItemEra 已加载且开启其「资料片标志」或「资料片名称」时两项自动禁用。**

### 1.4.12 - 2026-11-26

**NPC 信息中的当前时间与存活行刷新时刻改用 `MM/DD HH:MM` 格式（`date("%m/%d %H:%M")`）；相位切换聊天提示仍沿用原有的 `HH:MM` 格式。**

### 1.4.11 - 2026-11-26

**调整 NPC 信息显示与设置顺序：物种 ID → NPC ID / 索引 → 分层 → 存活时间 → 当前时间，首行空行随首条 ID 行移到组前；索引继续跟随 NPC ID，物种 ID 保持独立。**

### 1.4.10 - 2026-11-26

**按用户要求移除 `/npctime` 命令：删除 `Slash.lua` 的命令注册/处理及三语言的 `Cmd` / `CmdHelp` / `CmdOn` / `CmdOff` 文案，NPC 信息全部功能仅由设置页「显示 NPC 信息」的 8 个子项控制；斜杠命令仍只有 `/idtip` / `/idtipext` 打开设置页。**

### 1.4.9 - 2026-11-26

**补齐 NPCTime 全部功能（1.4.8 只移植了存活时间核心）：新增当前时间行、存活行日期时刻开关、分层 ID 行、Index 行（GUID 倒数 10..6 位右移 3 位）、物体提示框路径（`TD.Object` + softinteract token）、修饰键门控（`IsModifierKeyDown`）、相位切换聊天提示（`CONSOLE_MESSAGE` new connection，启动 1 秒宽限）；全部作为「显示 NPC 信息」子项，并注册 `/npctime` 的 current / datetime / layer / id / object / mod / phase 切换命令。**

### 1.4.8 - 2026-11-26

**NPC ID 从 Core/Base 抽出为独立 `NPCInfo.lua`，并入 NPCTime 的存活时间功能：GUID 末 6 位十六进制还原 spawnTime 低 23 位，经 `SecondsFormatterMixin` 格式化后附刷新时刻。设置页改为「显示 NPC 信息」主开关 + `NPC ID` / `显示存活时间` 两个子项（沿用 `unitEnabled` 键，无需存档迁移）；单位 postCall 与物种 ID 一并移入该子模块，Core/Base 不再持有单位钩子。**

### 1.4.7 - 2026-11-26

**修复指向 NPC 不显示 NPC ID：与坐骑问题同源——12.x GameTooltip 已无 `OnTooltipSetUnit` script，`ns.hookScript` 静默跳过导致 NPC ID 与野生宠物物种 ID 的钩子从未注册。按参考实现 `HookScriptOnTooltipSetUnit` 同款改为 Unit postCall（guid 从 `GetPrimaryTooltipData().guid` 优先取得），并移除 `hookAddonTooltip` 中同类失效钩子；`ns.npcIdFromGUID` 改用参考实现同款末尾模式 `-(%d+)-%x+$`，以 `Creature` 前缀门控避免玩家 GUID 误匹配。**

### 1.4.6 - 2026-11-26

**「显示坐骑来源」勾选框改为与「显示风格」同款的三态下拉：`不显示来源` / `总是显示来源` / `未收集时显示来源`。渲染层按实际 `info.collected` 判定第三态（与「显示收藏状态」开关无关），故事行跟随来源下拉的非 none 状态；旧 boolean 存档键 `mountSourceEnabled` 在 `ensureDB` 中一次性迁移并清理，非法枚举值回退到默认值 `always`。**

### 1.4.5 - 2026-11-26

**修复指向玩家仍不显示坐骑信息（回归根因）：12.x 的 GameTooltip 已无 `OnTooltipSetUnit` script（`ns.hookScript` 因 `HasScript=false` 静默跳过，钩子从未注册），按参考实现 `LibFroznFunctions:HookScriptOnTooltipSetUnit` 同款改走 `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ...)`；坐骑ID 映射放弃名称/图标启发式，内嵌 DB2 SpellEffect 提取的 `MountSpellLookup.lua`，按 `GetMountFromSpell(spellID) or lookup[spellID]` 解析；单位 token 增加 `mouseover` 归一化（复合 token 兜底）。**

### 1.4.4 - 2026-11-26

**设置页改造与配色更新：「前缀按职业着色」+「前缀颜色」两项合并为原生同款同行「复选框 + 色板」控件（`CreateSettingsCheckboxWithColorSwatchInitializer`），勾选职业色时同行色板禁用不可点；文案改为「前缀显示职业颜色」；新增「信息颜色」选项，ID 值默认色由白色改为 `#3399FF`，单段式与两段式统一走 `ns.valueColor()`，施法者职业色与坐骑收藏绿/红等语义色保持优先。**

### 1.4.3 - 2026-11-26

**修复三个回归：①「显示坐骑故事」的 parent 由「显示坐骑来源」改为「显示坐骑信息」——原生 `SetParentInitializer` 只订阅父控件的值变化、不沿父链级联，故取消主开关时故事不会禁用；②玩家坐骑信息不显示——`tooltip:GetUnit()` 对 nameplate/targettarget 等复合 token 退化为 mouseover 且此时可能无效，改为 `GetPrimaryTooltipData().guid` + `UnitTokenFromGUID`，失败再退到鼠标焦点框架的 unit 属性；③坐骑ID 与速度取不到——坐骑光环的 spellID 不等于坐骑日志 spellID、`GetMountFromSpell` 返回 nil，改为用 `GetMountIDs` / `GetMountInfoByID` 建立名称/图标运行时索引兜底，并在坐骑光环提示框补速度行。**

### 1.4.2 - 2026-11-26

**新增：移植 TipTac「显示坐骑」——指向玩家时显示其当前坐骑名称与速度（速度取自坐骑光环说明的百分比），与坐骑物品/法术提示框共用同一套坐骑信息选项，新增「显示坐骑速度」开关。** 两类提示框的信息写入收拢到 `MountInfo.lua` 的同一写入器；空行补充分帧去重，战斗中跳过 secret 光环字段。

### 1.4.1 - 2026-11-18

**修复：恢复被 1.4.0 误删的 `style` 下拉与 `prefixColor` 色板注册（含 `optionsContainer`）。**

### 1.4.0 - 2026-11-18

**地理监视面板与世界地图信息面板拆出为独立插件 `adeMapExt`；本插件移除 `GeoWatcher.lua`、`/geo` 命令与 `gw*` 存档键。**

### 1.3.0 - 2026-11-14

**新增：施法者名称按职业着色、前缀按职业着色（启用时自定义前缀颜色控件禁用）、收藏状态绿/红着色、可选空行分隔（首行信息前 / 坐骑信息前，均默认开）；设置页「世界」+「面板直显」合并为「其它」（任务ID叠加紧跟任务ID）、悬停详细提示的位面ID 行移到「格式 / 来源」之前、默认值 key 顺序对齐控件显示顺序；原世界地图锚定改为独立「在世界地图显示」地图信息面板（三组单行、固定单段式且前缀/值分色、左右双锚 ScrollContainer 同宽、可选顶部/底部、三列宽度跟随面板设定宽度）；单段式显示的值改用独立色码（不与前缀同色）；地理监视面板行与悬停详细提示的前缀/值色统一跟随 Tooltip 规则（前缀色/值白色），仅位面ID 值色保留既有配色规则；新增背景/边框透明度滑条（原生色板不支持 alpha，修复调透明度无效）；面板存档键 `pw*` 统一改名 `gw*`（存档 version=4 自动迁移）。**

本次发布同时更名为 idTipExt（idTip Extension），扩展代码采用 MIT 许可（新增 LICENSE），代码注释中的依据统一改为项目地址与 Warcraft Wiki API 条目；存档变量改为 `idTipExtDB`；多语言支持调整为英文（默认）/ 简体中文 / 繁体中文三套文件，TOC 补齐繁体中文 Title/Notes，各语言文件 key 顺序与代码定义一致。

**修复（2026-11-14）**：初次加载时 `ns.ensureDB()` 的校验分支对缺失键也写入硬编码旧默认值（`gwWorldMapPosition=top`、`gwMapNameMode=none`、`gwGrowDirection=down`、`style=double`），抢在 `DB_DEFAULTS` 补齐之前，导致这些设置不按 `InitDB.lua` 的默认值生效。现改为：迁移只在带版本号的旧存档执行、校验只作用于已存在的键、非法值回退到当前默认值、缺失键统一由末尾补齐循环写入；同时把 GeoWatcher / Core 共 15 处硬编码 `or` 运行时回退（面板宽度 260→240、字号 16→14、alpha 1.0→0.4/0.2、颜色 hex 等）统一改为 `ns.DB_DEFAULTS.<key>`。

**重构（2026-11-14）**：全量代码复核后把重复逻辑收拢为公共设施与模块内公共函数——颜色 hex / `|c` 混色 / 色板 hex 解析 / tooltip 行读取 / 存档访问 / clamp 共 9 个 `ns.*` 函数；两个面板的 backdrop 与整体透明度、行宽锚点、同行地图行格式化、面板显隐、设置注册与依赖、数值格式器、ID setter 钩子、任务ID叠加标签共 10 个模块内局部函数。行为保持等价（色码串逐字一致、separate 地图名称退化语义保留），额外修复地图信息面板整体透明度未 clamp 的不一致，并清理 10 处 `Gethe/wow-ui-source:` 重复前缀的注释笔误。

### 1.2.0 - 2026-11-13

**新增：面板生长方向（向上/向下）、五类信息逐项显示开关、地图名称三模式（同行/单独一行/不显示，8字符截断+6字符省略号）、可调面板宽度；法术ID 附属「显示施法者」；MountInfo.lua 坐骑信息子模块（收藏状态/来源/故事）；默认值拆到 InitDB.lua、斜杠命令拆到 Slash.lua 并改用 /geo /geowatcher。**

### 1.1.3 - 2026-11-13

**修复「显示风格」下拉显示自定义且点击无效（options 须返回 GetData 数组，修后为原生拾取键式左右切换控件）；3 个滑条右侧补当前值文本；修复监视面板行 Frame 无宽度导致文本不显示，颜色解析加兜底。**

### 1.1.2 - 2026-11-13

**修复设置页注册报错：`cooldown` 在分组表中重复出现导致 `cooldownEnabled` 变量二次注册；修复面板拖动提示 FontString 未设字体即 SetText 的报错。**

### 1.1.1 - 2026-11-13

**面板子模块改名 GeoWatcher.lua；窗口风格精简为唯一扁平风格（保留背景/边框颜色调整）。**

### 1.1.0 - 2026-11-13

**显示风格重构：单段式/两段式切换（前缀带冒号、前缀颜色可自定义，移除旧「单行显示」）；位面ID 剥离为独立悬停面板子模块（含世界地图ID 与世界地图锚定选项）。**

### 1.0.0 - 2026-11-13

**首次发布：基于 idTip 的功能扩展版（写入管线 + 多类 ID 显示 + 位面ID + 冷却ID 重写），12.x 单端，零依赖。**

## 七、参考依据与许可

- 暴雪界面源码引用统一写作 `Gethe/wow-ui-source:Interface/...`，对应项目 https://github.com/Gethe/wow-ui-source 的仓库内路径与行号，注释中不含本地文件路径。
- API 依据引用 Warcraft Wiki (wiki.gg) 的 API 条目，写作 `Warcraft Wiki: API Xxx`，不含本地文档文件名与行号。
- 本扩展代码以 MIT 许可证发布（见 `LICENSE`）；架构基底 idTip 的版权归原作者所有。

## 原 README 归档（idTipExt）

> 插件目录 README 已精简；本节保留原文完整信息。

# idTipExt

idTip Extension / idTip 功能扩展版：基于 idTip，在魔兽世界 12.x 提示框显示各类 ID（零依赖，原生 Settings API）。

- 客户端：12.1.5（`## Interface: 120105`），仅正式服
- 语言：英文（默认）/ 简体中文 / 繁体中文
- 设置：`Esc → 接口设置 → 插件 → idTip 功能扩展版`，或 `/idtip`（`/idtipext`）；分类标题附加 TOC 版本号，由 `C_AddOns.GetAddOnMetadata` 读取
- 颜色：前缀可按单位职业色显示或自定义；ID 值默认 `#3399FF`，可用「信息颜色」自定义（见开发计划 §3.1）
- 资料片：「资料片图标」「资料片名称」与「资料片ID」同级，可独立开启，固定单段式显示 `资料片: <图标><名称>`；图标按 ItemEra 同款 `4:60` 裁剪且不套文字色码，名称按资料片 ID 使用 ItemEra 同款配色；ItemEra 已加载且开启其资料片标志/名称时选项禁用且本插件资料片行不显示（见开发计划 §3.7）
- NPC 信息：完整并入 NPCTime —— 物种 ID（独立选项）→ NPC ID/索引 → 分层 ID → 存活时间（含刷新时刻开关，日期时刻格式 `MM/DD HH:MM`）→ 当前时间，另有物体提示框、修饰键门控、相位切换提示；除物种 ID 外均为「显示 NPC 信息」子项，在设置页切换（见开发计划 §3.6）
- 坐骑信息：整块依次为前空行 → 坐骑名（仅单位框体，附收藏状态）→ 收藏状态（仅光环）→ 来源 → 故事 → 速度 → 后空行；速度在光环框体与单位框体都会显示，并入整块，不与施法者交叉（见开发计划 §3.4）
- 提示框覆盖：12.x 统一由全局 `TooltipDataProcessor` postCall 驱动（含第三方插件自建的模板化提示框），不再逐框扫描客户端帧
- 法术书：条目 ID 取自 12.x 的 `C_SpellBook.GetSpellBookItemInfo`（旧全局 `GetSpellBookItemInfo` / `SpellBook_GetSpellBookSlot` 已于 11.0.0 移除）；未学会的未来法术不显示 ID
- 临时诊断：`/idtipdiag` 可逐组关闭回调（base / mountunit / mountaura / mountother / npc / cooldown）定位 secret 值污染，实时生效；定位完成后随 1.4.22 移除
- 许可：MIT（见 `LICENSE`）；idTip 版权归原作者

<!-- README-ARCHIVE -->


## 完整变更记录（原 CHANGELOG 合并归档）

> 本节为插件目录原 `CHANGELOG.md` 的完整归档（idTipExt）；插件目录不再保留 CHANGELOG。

# Changelog

| 版本 | 日期 | 要点 |
| --- | --- | --- |
| 1.4.22 | 2026-12-08 | 新增「不在战斗时显示」选项（位于「启用」下方，默认开启），勾选后战斗中不写入任何 ID 与 NPC 信息；战斗判定统一入口 `ns.hideInCombat()` 并覆盖所有直写路径 |
| 1.4.21 | 2026-11-29 | 新增 `/idtipdiag` 临时诊断开关，用于定位战斗中提示框导致的 secret 值污染报错（定位完成后移除） |
| 1.4.20 | 2026-11-27 | 修复加载时 `script ran too long` 报错：移除 11.x 遗留的 ADDON_LOADED 全客户端帧遍历扫描，第三方提示框统一由全局 TooltipDataProcessor postCall 覆盖；修复法术书提示框不显示法术 ID（改用 12.x 的 `C_SpellBook.GetSpellBookItemInfo`） |
| 1.4.19 | 2026-11-27 | 修复坐骑光环提示框不显示坐骑速度：改从 postCall 的 tooltipData 说明行取百分比，不再依赖已失效的光环索引 |
| 1.4.18 | 2026-11-26 | 重排坐骑信息为前空行 → 坐骑名（单位框体附收藏）→ 收藏（光环）→ 来源 → 故事 → 速度 → 后空行（新增选项）；速度并入整块，不再被施法者打断 |
| 1.4.17 | 2026-11-26 | ItemEra 资料片标志/名称启用时，idTipExt 资料片行完全不显示；资料片名称改用 ItemEra 同款资料片配色 |
| 1.4.16 | 2026-11-26 | 修复资料片图标黑块：`CreateTextureMarkup` 裁剪参数改为 0~1 比例，恢复与 ItemEra 相同的 `4:60` 裁剪；图标不再套文字色码 |
| 1.4.15 | 2026-11-26 | 修复 1.4.14 设置页非法自定义事件注册报错并恢复资料片选项显示；设置页标题用 `C_AddOns.GetAddOnMetadata` 附加 TOC 版本号 |
| 1.4.14 | 2026-11-26 | 「资料片图标」「资料片名称」改为与「资料片ID」同级，可独立开启，不再受资料片ID开关门控；ItemEra 冲突禁用保持不变 |
| 1.4.13 | 2026-11-26 | 新增物品「资料片图标」「资料片名称」选项，固定单段式显示 `资料片: <图标><名称>`；ItemEra 已加载且开启其资料片标志/名称时自动禁用 |
| 1.4.12 | 2026-11-26 | NPC 信息的当前时间与刷新时刻改为 `MM/DD HH:MM` 格式；相位切换聊天提示时间保持原样 |
| 1.4.11 | 2026-11-26 | 调整 NPC 信息为物种 ID → NPC ID/索引 → 分层 → 存活时间 → 当前时间，空行移至组首；索引跟随 NPC ID，物种 ID 保持独立 |
| 1.4.10 | 2026-11-26 | 移除 `/npctime` 命令及其命令文案，NPC 信息全部功能统一由设置页「显示 NPC 信息」子项控制 |
| 1.4.9 | 2026-11-26 | 补齐 NPCTime 全部功能：当前时间、存活行日期时刻开关、分层 ID、Index、物体提示框、修饰键门控、相位切换提示，并加回 `/npctime` 命令 |
| 1.4.8 | 2026-11-26 | NPC ID 抽出为独立 `NPCInfo.lua`，并入 NPCTime 的存活时间显示；选项改为「显示 NPC 信息」主开关 + NPC ID / 显示存活时间两个子项 |
| 1.4.7 | 2026-11-26 | 修复指向 NPC 不显示 NPC ID：单位钩子改走 TooltipDataProcessor 的 Unit postCall（12.x GameTooltip 已无 OnTooltipSetUnit script），GUID 解析对齐参考实现；野生宠物物种 ID 一并恢复 |
| 1.4.6 | 2026-11-26 | 「显示坐骑来源」由勾选项改为同「显示风格」的三态下拉：不显示 / 总是显示 / 未收集时显示；旧 boolean 存档自动迁移 |
| 1.4.5 | 2026-11-26 | 修复指向玩家仍不显示坐骑信息：单位钩子改为 TooltipDataProcessor 的 Unit postCall（12.x GameTooltip 已无 OnTooltipSetUnit script），按参考实现内嵌 DB2 坐骑光环映射表并复刻其解析顺序 |
| 1.4.4 | 2026-11-26 | 设置页「前缀显示职业颜色 + 前缀颜色」改为原生同行复选框/色板控件（勾选时色板禁用）；ID 值默认色改为 #3399FF，新增「信息颜色」自定义选项 |
| 1.4.3 | 2026-11-26 | 修复坐骑故事未随「显示坐骑信息」禁用、玩家坐骑与速度不显示：改用 guid 解析真实单位 token、坐骑日志名称/图标兜底映射坐骑ID，并在坐骑光环提示框补速度行 |
| 1.4.2 | 2026-11-26 | 新增指向玩家时显示其当前坐骑（移植 TipTac「显示坐骑」）与坐骑速度；与坐骑物品/法术提示框的坐骑信息共用同一套选项，新增「显示坐骑速度」开关 |
| 1.4.1 | 2026-11-18 | 修复 1.4.0 裁剪过度：设置页 `style` 下拉与 `prefixColor` 色板的 `registerDropdown/registerSwatch`（含 `optionsContainer`）被误删致 Options.lua:51 调 nil 报错，恢复（slider 及其 numberFormatter 确无消费者，保持删除） |
| 1.4.0 | 2026-11-18 | 地理监视面板与世界地图信息面板拆出为独立插件 **adeMapExt**（`v6.5-r001`，ade_UIKit 设置页）；本插件移除 GeoWatcher.lua、/geo 命令、面板选项与 gw* 存档键（旧档残留一次性清理），用户面板设置由 adeMapExt 首启一次性迁移 |
| 1.3.0 | 2026-11-14 | 职业着色、可选空行分隔、独立世界地图信息面板、透明度滑条；更名 idTipExt、MIT 许可、注释引用规范化、三语言支持；修复初次加载默认值不按 `InitDB.lua`；公共设施复用重构 |
| 1.2.0 | 2026-11-13 | 面板生长方向、逐项开关、地图名称三模式、坐骑信息子模块、InitDB / Slash 拆分 |
| 1.1.3 | 2026-11-13 | 修复显示风格下拉、滑条数值、面板行宽度与颜色兜底 |
| 1.1.2 | 2026-11-13 | 修复设置页重复注册与拖动提示字体报错 |
| 1.1.1 | 2026-11-13 | 面板改名 GeoWatcher、窗口统一扁平风格 |
| 1.1.0 | 2026-11-13 | 单段式/两段式重构、位面ID 剥离为独立面板 |
| 1.0.0 | 2026-11-13 | 首次发布 |

<!-- CHANGELOG-ARCHIVE -->
