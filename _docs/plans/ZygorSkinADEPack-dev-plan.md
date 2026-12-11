# ZygorSkinADEPack 开发计划

> 制定：2026-12-10　状态：**1.0.0 已落地；MiliUI 兼容按用户澄清重新定义为「挂载 Zygor 到 MiliUI 标题栏下方」，待实现与验证**
> 形态：**参考插件轻量形态**（用户 2026-12-10 确认）——不引入 adeUtilKit / ADE v7.2 设置窗，不建 CHANGELOG。
> 参考源（只读）：`z-ref_retail_Interface_AddOns/ZygorGlass/`、`ZygorForeverSkin/`、`ZygorBlizzardStyle/`、`ZygorGuidesViewer/`、`MiliUI_QuestTracker/`。
> 铁律：基于真实代码与文档、不臆造 API、过程信息简体中文。

## 〇、目标

以 `ZygorGlass` 为骨架新建 `ZygorSkinADEPack/`。一个插件内置**暴雪 / 永恒 / 玻璃**三套 Zygor 向导外观，可在三者间即时切换；不改动 Zygor 本体，不依赖三个参考插件运行，参考源目录保持只读。另加 MiliUI_QuestTracker 兼容：**启用时把 Zygor 向导窗体挂载到 MiliUI 标题栏下方**；M+ 计时面板启用时可另行选择收起 Zygor（附加选项）。

**用户已确认（2026-12-10）**：目录名 `ZygorSkinADEPack`；「三种网格」= 三套皮肤风格；三套全部内置到新插件；代码走参考插件轻量形态；兼容层照搬 M+ 面板做法，把 Zygor 挂到 MiliUI 标题栏下方；挂载时联动 Zygor「锁定指南窗口」，解锁拖动即脱离挂载并同步关闭兼容开关；「启用操作栏」时按操作栏实际高度 + 10px 间距避让。

## 一、结构与文件清单

```
ZygorSkinADEPack/
  ZygorSkinADEPack.toc  -- 单入口，首行非注释
  Locales\              -- Init / enUS / zhCN / zhTW / Load，用户可见文本词条化
  Core.lua              -- 存档、事件、style 注册、切换调度、公共 hook
  Palettes.lua          -- 三套配色/材质表（从 ForeverSkin/Style.lua 与 BlizzardStyle/Style.lua 提取）
  Glass.lua             -- 玻璃：透明度、层叠、隐藏原生任务追踪器（源自 ZygorGlass.lua）
  Forever.lua           -- 永恒：调色板/字体/图标 hook（源自 ZygorForeverSkin/Core.lua）
  Blizzard.lua          -- 暴雪：AddStyle、金属边框、贴图、箭头（源自 ZygorBlizzardStyle/*）
  MiliUI.lua            -- MiliUI_QuestTracker 兼容：独立挂载帧 + M+ 面板状态订阅
  Options.lua           -- 原生 Settings 面板 + 斜杠命令
  Media/                -- 从只读参考源拷贝的材质
  README.md             -- 极简定位 / 版本 / 入口 / 计划链接
```

材质来源与去向（用户已确认参考源材质无版权、可自由拷贝）：

| 目标文件 | 来源 |
|---|---|
| `Media/Icon.tga` | `wow-textures/ade_128.tga` 拷贝（不改源目录） |
| `Media/titlebuttons.tga` 等 8 个 UI 贴图 | `ZygorBlizzardStyle/Media/` 同名牌 |
| `Media/arrow-{gold,red,green}.tga` | `ZygorBlizzardStyle/Media/` 同名牌 |

不拷贝任何字体文件（遵循本仓库「不得引入参考插件自带字体」约束）。

## 二、API 依据（全部来自真实文件）

| 用途 | API / 字段 | 依据 |
|---|---|---|
| 注册 style | `ZGV.Skins:GetSkin("default")`、`SkinProto:AddStyle(id,name,inherit)` | `z-ref_retail_Interface_AddOns/ZygorGuidesViewer/Skins.lua:19-30,62-64` |
| style 继承 | `StyleProto` 的 `__index` 回退到 `inheritedStyle` | 同上 `:38-45` |
| 切换风格 | `ZGV:SetSkin(skin,style)`，写入 `db.profile.skinstyle` 后触发 `SKIN_UPDATED` 与 `skindata:CreateFrame()` | 同上 `:106-133` |
| 透明变体 | `opacitytoggle` 开启时取 `style.."-glass"`，故每个自定义 style 必须注册 `-glass` 变体 | 同上 `:117-120` |
| 风格下拉 | `ZGV.optiontables.display.args.skinstyle` 的 `values/get/set`；`GUIHidden` 在 `:419` 过滤 | `ZygorGuidesViewer/Options.lua:413-434` |
| 覆写下拉 | 保留原 `values/get`，把自定义 id 注入；参考实现 | `ZygorBlizzardStyle/Core.lua:409-426` |
| 皮肤刷新 hook | `hooksecurefunc(ZGV,"ApplySkin",...)` / `Tabs.SetAsCurrent` / `Tabs.ReanchorTabs` | `ZygorGlass.lua:190-209`、`ZygorBlizzardStyle/Core.lua:444-476` |
| 窗体绘制 hook | `hooksecurefunc(menu,"ApplySkin",...)` / `Pointer:AddArrowSkin` | `ZygorForeverSkin/Core.lua:287-319`、`ZygorBlizzardStyle/Arrow.lua:15` |
| 设置面板 | `Settings.RegisterVerticalLayoutCategory` / `RegisterAddOnSetting` / `CreateCheckbox` / `CreateSlider` | `ZygorGlass.lua:213-280` |
| 金属边框 | `NineSliceUtil.GetLayout("ButtonFrameTemplateNoPortrait")`、`C_Texture.GetAtlasInfo` | `ZygorBlizzardStyle/Core.lua:152-206` |
| 层叠 / 隐藏追踪器 | `SetFrameStrata("BACKGROUND")`、`ZGV.db.profile.opacitymain` | `ZygorGlass.lua:125-183` |
| MiliUI 命名空间 | `_G.MiliUIQuestTracker = ns`，外部可读 `RegisterCallback` / `Fire` / `MythicPlus` / `Chrome` | `MiliUI_QuestTracker/Core/Init.lua:58`、`Libs/Callbacks.lua` |
| M+ 面板锚点 | `Chrome.GetBar()`，面板锚到标题栏 `BOTTOMLEFT/BOTTOMRIGHT` | `MiliUI_QuestTracker/Modules/Chrome.lua`（`function Chrome.GetBar`）、`Modules/MythicPlus.lua:205-216` |
| M+ 面板显示条件 | `mythicPlus.enabled && state.inChallenge && T.IsHidden()` | `MiliUI_QuestTracker/Modules/MythicPlus.lua:670-685`、`Core/Tracker.lua`（`T.IsHidden`） |
| M+ 折叠状态 | `ns.MythicPlus.IsInChallenge()`；`Fire("TrackerHiddenChanged")` / `Fire("Apply")` | `MiliUI_QuestTracker/Modules/MythicPlus.lua:133-135`、`Core/Tracker.lua`、`Modules/Visibility.lua` |
| M+ 开关键 | `MiliUI_QuestTracker_DB.mythicPlus.enabled`（默认 `true`） | `MiliUI_QuestTracker/Core/DB.lua:123-139` |

## 三、存档与切换

`## SavedVariables: ZygorSkinADEPackDB`（新插件，无旧存档迁移）：

```lua
ZygorSkinADEPackDB = {
  style = "glass",       -- "blizzard" | "forever" | "glass"
  glassPct = 35,
  headerPct = 15,
  backLayer = true,
  hideTracker = true,
  hideZygorWhenMythicPlus = true,   -- M+ 计时面板启用时收起 Zygor 向导窗体
}
```

自定义 style id：`zygorskinade-blizzard` / `zygorskinade-forever` / `zygorskinade-glass`，各自注册 `-glass` 变体并设 `GUIHidden = true`，由插件自行注入 Zygor 下拉。

切换流程：写 `ZygorSkinADEPackDB.style` → `ZGV:SetSkin("default", 对应 style)` → 重播当前风格的专属 hook → 刷新原生 Settings 面板。三套 hook 均常驻但以 `IsActive(styleId)` 守卫，避免切换后残留上一套的改动。

## 四、MiliUI_QuestTracker 兼容层（新增）

**挂载**：`MiliUI.lua` 在 `UIParent` 上创建独立帧 `ZygorSkinADEPackMiliUIAnchor`（非 MiliUI 子帧），用 `Chrome.GetBar()` 取标题栏，锚到其 `BOTTOMLEFT/BOTTOMRIGHT`，与 M+ 面板同位置同层级策略（照搬 `MythicPlus.lua:210-215`）。该帧只作挂载与状态载体，不渲染内容；M+ 面板出现时由它驱动 Zygor 窗体收起。

**状态来源**：通过 `_G.MiliUIQuestTracker` 读 `MythicPlus.IsInChallenge()`、`db.mythicPlus.enabled`；通过 `RegisterCallback("TrackerHiddenChanged", "zygorskinadepack", fn)` 与 `RegisterCallback("Apply", "zygorskinadepack", fn)` 订阅折叠与设置变化（key 固定避免重复注册，依据 `Libs/Callbacks.lua`）。

**显隐策略**：仅当 `hideZygorWhenMythicPlus` 开启、MiliUI 的 M+ 面板确实会显示（选项开启 + 处于钥石 + 清单折叠）时，隐藏 `ZGV.Frame` 与 `ZygorGuidesViewerFrameMaster`；条件消失后恢复原本可见状态（记录进入前的 `IsShown()`，不无条件 Show）。战斗中 `Show/Hide` 受保护，用 `InCombatLockdown()` 守卫并在 `PLAYER_REGEN_ENABLED` 补做（同 `ZygorGlass.lua:60-65,300-304` 的做法）。

**与 `hideTracker` 共存**：M+ 期间 MiliUI 自己折叠清单，本插件的 `hideTracker` 照常作用于原生 ObjectiveTracker，不重复隐藏；两者互不覆盖。

## 五、改动点清单

1. 新建 `ZygorSkinADEPack/` 全部文件与 `Media/` 材质；三个参考源与 `wow-textures/` 只读，不写入。
2. `Core.lua`：DB 默认值与钳制、`ADDON_LOADED`/`PLAYER_LOGIN`/`PLAYER_REGEN_ENABLED` 事件、style 注册与切换调度。
3. `Palettes.lua`：永恒色板（`ZygorForeverSkin/Style.lua:3-100`）、暴雪色板（`ZygorBlizzardStyle/Style.lua:17-221`）、玻璃透明度参数，按 style 分表。
4. `Glass.lua`：照搬 `ZygorGlass.lua:53-205` 的透明度/层叠/追踪器逻辑，改为 style 守卫。
5. `Forever.lua`：照搬 `ZygorForeverSkin/Core.lua:14-226` 的窗体/菜单/页签/进度条 hook，改为 style 守卫。
6. `Blizzard.lua`：照搬 `ZygorBlizzardStyle/Core.lua:118-362` 的边框绘制与 `Style.lua:223-259` 的四个 style 定义、`Arrow.lua` 箭头皮肤，改为本插件路径与 style id。
7. `MiliUI.lua`：按第四节实现独立挂载帧、状态订阅与 Zygor 窗体显隐联动。
8. `Options.lua`：原生设置面板三风格选择 + 玻璃参数 + `hideZygorWhenMythicPlus` 开关；`/zygorskinadepack` 命令（含 `blizzard|forever|glass` 子命令）。
9. TOC：`## Interface: 120105, 120107`、`## Author: ADE 阿德`、`## Version: 1.0.0`、`## Dependencies: ZygorGuidesViewer`、`## OptionalDeps: MiliUI_QuestTracker`、`## SavedVariables: ZygorSkinADEPackDB`、`## IconTexture: Interface\AddOns\ZygorSkinADEPack\Media\Icon`。
10. `README.md`：定位 / 版本 / 入口 / 本计划链接；不建 `CHANGELOG.md`。

## 六、验证清单

1. Lua 语法/结构检查通过；TOC 首行不以 `#` 开头；`Media/` 全部声明路径存在。
2. 全仓 grep：参考插件专属全局（`ZygorGlassDB` / `ZygorBlizzardStyleDB` / `ZygorForeverSkin` 命名空间）在新插件里零命中；材质路径全部指向 `Interface\AddOns\ZygorSkinADEPack\`。
3. 进游戏人工验证：加载无报错 → 三种风格切换即时生效 → 关闭「透明」时 `-glass` 变体不报错 → Zygor 原生「Viewer skin」下拉显示三风格 → 玻璃的透明度/层叠/隐藏追踪器生效 → `/reload` 后风格保持 → 战斗中切换不触发受保护操作报错。
4. MiliUI 兼容验证：装 MiliUI_QuestTracker 进钥石 → M+ 面板显示时 Zygor 向导窗体收起 → 离开钥石后恢复到进入前的可见状态 → 关掉「M+ 时隐藏 Zygor」选项后两者可同时显示 → 未装 MiliUI 时本兼容层静默不报错 → 战斗中进入 M+ 不触发受保护操作报错。

## 七、版本

轻量形态：`ZygorSkinADEPack.toc` / `README.md` / 本计划统一 `1.0.0`。

## 八、首轮运行报错修复与改名（2026-12-10）

依据 `_docs/_debug.log` 的真实报错，逐项修复并全量复核同类情况：

| 报错 | 根因 | 修法 |
|---|---|---|
| `Palettes.lua:325 function arguments expected near 'and'` | `starlight:GetDir and ...` 把 `:方法名` 当 `and` 操作数；Lua 语法要求 `:Name` 后必须紧跟调用参数 | 改为 `type(starlight.GetDir) == "function" and starlight:GetDir()`；全文件 grep 同族写法仅此一处 |
| `Forever.lua:5 attempt to index field 'Palettes'` | 上一行语法错误使 Palettes.lua 整体未加载，级联 | 语法修复后消失；`ns.Palettes` 由 Palettes.lua 顶层建表 |
| `Skins.lua:115 attempt to index local 'styledata'`（4 次，从 Zygor Options 下拉触发） | 同一级联：style 未注册；此外 `DEFAULTS.style` 原存 `"glass"`，会被 Zygor `SetSkin` 的 `style=="glass"→"starlight"` 分支重定向 | 默认值改为完整 id `zygorskinade-glass`；下拉 value 也改用完整 id；对注入的 `option.set` 加无效 id 守卫 |

**改名与本地化**：目录 / TOC / SavedVariables / style id / 命令 / 全局帧名 / 回调 key 全量同步为 `ZygorSkinADEPack`（grep 旧名零命中）；Title 去掉 `[ADE]` 系列标签，定位为独立插件；新增 `Locales/` 五文件，设置项、风格名、命令提示全部走 `ns.L`，沿用 `Boussole_TrackerExt/Locales` 的 Init→三语→Load 模式。

## 九、第二轮反馈修复（2026-12-10）

- **暴雪皮肤边框 / 背景不可见**：材质已拷齐，根因是 `UpdateLightBorder` 误用 Heavy 布局的 `KNOBS`（其 `bg` 只有 `left/right/band/thin`，没有 `top/bottom`），`-knobs.bg.top` 对 nil 取负抛错，中断整条绘制链。改为独立的 `LIGHT_KNOBS`（照搬 `ZygorBlizzardStyle/Knobs.lua` retail light 段：`edge=16, outset=5, bg={left=-2,right=-1,top=-2,bottom=-1}`）；边框色改读 `ns.Palettes.BORDER`，outset / edgeSize 也改读 light 布局。
- **MiliUI 选项**：拆成两级。第一项 `miliuiCompatEnabled`（启用 Mili_QT 兼容），用 `C_AddOns.IsAddOnLoaded("MiliUI_QuestTracker")` 检测；未加载时 `AddModifyPredicate` 禁用该行并把缺失说明并入提示（本仓库无 `Settings.CreateText` 依据，不臆造 API）。第二项沿用 `hideZygorWhenMythicPlus`，文案改为「史诗钥石隐藏 Zygor」，用 `SetParentInitializer(compatSetting, fn)` 依赖第一项（依据 `idTipExt/Options.lua:35-37`）。运行时 `MiliUI.Install` 与 `ApplyVisibility` 均受总开关约束。
- 三语各新增 `SETTINGS_MILIUI_COMPAT` / `_TIP` / `SETTINGS_MILIUI_MISSING` 三键，共 21 键齐平。

## 十、第三轮运行报错修复（2026-12-10）

`_docs/_debug.log` 两条报错同源：

| 报错 | 根因 |
|---|---|
| `Skins.lua:115 styledata nil`（栈指向 `ZygorGuidesViewer.lua:390 SetSkin`） | Zygor 在自身 `OnInitialize`(ADDON_LOADED) 就用存档 `profile.skinstyle` 调 SetSkin；本插件 style 到 PLAYER_LOGIN 才注册，存档若留着 `zygorskinade-*` 则 `GetStyle` 返回 nil |
| `ZygorGuidesViewer.lua:2874 self.Frame nil`（ApplySkin） | 上一条 SetSkin 报错使 `skindata:CreateFrame()`（Skins.lua:132）没执行，`ZGV.Frame` 一直为空 |

修法（参考 `ZygorBlizzardStyle/Core.lua:20,428-430,480-483` 的 `FALLBACK_STYLE_ID` + `PLAYER_LOGOUT` 做法）：

1. `PLAYER_LOGOUT`：若 `ZGV.db.profile.skinstyle` 是本插件 id，改回 `starlight`，杜绝污染存档。
2. `ADDON_LOADED`（自身）：对已被旧版本污染的存档，也把 id 改回 `starlight`；此处**不调用** SetSkin（Zygor 初始化未完，调用会再次触发 ApplySkin）。
3. `PLAYER_LOGIN` 的 `Install()`：若 `ZGV.Frame` 为空则 `pcall(ZGV.SetSkin, ZGV, "default", "starlight")` 重建 Frame，再走正常 ApplyAll 切到玩家选的皮肤。

12 个 Lua 文件块配对检查通过；临时脚本已清理。需进游戏复验：旧存档登录不再报 styledata/Frame 错、三皮肤切换正常、`/reload` 后风格保持。

## 十一、第四轮修复（2026-12-10）

用户反馈：报错已消失，但设置项看不见、暴雪边框/背景仍不可见。

- **设置项不可见**：`SetParentInitializer` 是 `SettingsListElementInitializer` 的方法（`z-ref_wow-dev-git/wow-ui-source/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingControls.lua:299`），即 `Settings.CreateCheckbox` 的返回值；原先误在 `RegisterAddOnSetting` 返回的 setting 上调用，抛错后被 `Core.lua` 的 `pcall(ns.Options.Register)` 吞掉，导致 `Settings.RegisterAddOnCategory` 从未执行。改为用 `mplusControl:SetParentInitializer(compatControl, fn)`；同时移除 `pcall`，让注册错误暴露。签名依据：`Blizzard_Settings.lua:174-176,388-395,410-413`。
- **暴雪边框/背景不可见**：`Blizzard.lua` 的 `IsBlizzardStyle` / `IsSolid` 只读本插件 `db.style`；玩家若从 Zygor 原生「Viewer skin」下拉切换，`ZGV.CurrentSkinStyle.id` 已变而 db 未同步，判断为 false 使边框隐藏。改为以 `ZGV.CurrentSkinStyle.id`（剥掉 `-glass` 后缀）为准；`Core.lua` 的 `ns.IsActive` 同步采用该口径，让 Glass / Forever 也覆盖原生下拉切换。
- 验证：12 个 Lua 块配对通过；`SetParentInitializer` 调用对象已核对为 initializer；三语 21 键齐平；设置注册无 `pcall` 包裹。

## 十二、MiliUI 兼容重新定义：挂载而非隐藏（2026-12-10）

用户澄清：原设计的 MiliUI_QT 兼容是**参考 M+ 面板做法把 Zygor 向导窗体挂载到 MiliUI 标题栏下方**；此前实现的「M+ 时隐藏 Zygor」只是附加选项。用户确认两点：

1. 挂载时联动 Zygor「锁定指南窗口」（`ZGV.db.profile.windowlocked`，`Options.lua:400` -> `UpdateLocking()`，`ViewerFrame.xml:539` 未锁定才 `StartMoving`）；玩家取消锁定/拖动后即脱离挂载，并同步把本插件「启用 Mili_QT 兼容」勾选取消。
2. Zygor「启用操作栏」时按实际操作栏高度 + 10px 吸附间距下移避让（`ActionBar.lua:21,400`）。

`MiliUI.lua` 重写要点：

- `Mount()`：`ZGV.Frame:GetParent()`（即 `ZygorGuidesViewerFrameMaster`）锚到 `Chrome.GetBar()` 的 `BOTTOMLEFT/BOTTOMRIGHT`；操作栏启用且显示时偏移 `GetHeight()*GetEffectiveScale()+10`；战斗中跳过。
- `hooksecurefunc(ZGV, "AlignFrame", ...)`：Zygor 自身重排 master 后重新覆盖锚点（`mounting` 标志防自调用）。
- `hooksecurefunc(ZGV, "UpdateLocking", OnLockingChanged)`：解锁即置 `miliuiCompatEnabled=false` 并调 `ns.Options.RefreshControls()`（照搬 `idTipExt/Options.lua:46-51` 的重绘当前分类做法）。
- `Apply()`：兼容关闭时只 `RestoreZygor()`，不强制改回 Zygor 锁定状态；开启时确保锁定并挂载。
- `Options.lua`：`Changed()` 联动 `ns.MiliUI.Refresh()`；新增 `RefreshControls()` 供解锁时同步设置页勾选。

12 个 Lua 块配对检查通过；关键函数、联动入口、避让字段均已核对。
