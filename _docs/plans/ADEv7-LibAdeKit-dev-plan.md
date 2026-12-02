# LibAdeKit 开发计划（ADE v7 首个落地库）

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> **代际定义（用户 2026-12-01 指定）**：LibAdeKit 是 **ADE v7** 的第一个落地库。v7 之前 `ade_UIKit` 自 2026-11-17 起定义为 ADE v6.5（`ADEv6.5-ade_UIKit-dev-plan.md:3`）；v7 不修改旧库版本串，只把新库定为 `v7-rXXX{-bXXX}`。版本号规范沿用 `ADEv6-settings-sys-dev-plan.md:274` 的结构（`rXXX` 首版定死、`-bXXX` 递增、`YYYY-MM-DD HH:MM` 时间戳）。首个骨架版本 `v7-r001-b001`，四件套（本计划 / TOC / CHANGELOG / README）严格一致。
>
> 客户端基线：**ADE v7 全线仅支持 12.x 正式服**，`## Interface: 120105`。**不兼容 Classic**——包括归档的 ReTradeTabs 虽声明 `16001`，但代码大量用 12.x 专属 API（见 `_backup/ADEv6-2026-12-01/ReTradeTabs-Remake/ReTradeTabs.lua:74,87,117`）；v7 不接收任何 Classic 接口号或兼容分支。
>
> 引用格式：`起始行:结束行:文件`（沿用 `ADEv6.5-ade_UIKit-dev-plan.md:7`）。
>
> 定位：**零外部依赖**的 ADE 系列公共库，两种形态（用户 2026-12-01 细化）：
> ① **独立加载库**：目录名带 `!` 前缀 **`!LibAdeKit/`**（`!LibAdeKit/!LibAdeKit.toc`），保证在按字母顺序加载时先于普通插件就绪；对外门面仍是 `GetAdeKit("LibAdeKit", true)`，库内 MAJOR 不带 `!`。
> ② **按需单文件拷贝**：宿主只拷需要的个别文件到自己的 `Libs/`，不加载整个库 AddOn、不带 `Dependencies`。例如只需数值格式化的插件**只拷 `Function/NumberFormat.lua` 一个文件**到自己的 `Libs/`，而不是把整个 LibAdeKit 拷进去。为此每个 `Function/*.lua` 必须自包含（只依赖暴雪原生 API 或同文件内代码），文件头声明「单文件拷贝时挂到宿主 `ns`」；跨文件依赖只允许 `Core/`、`Widget/` 体系，不允许 `Function/` 之间互依。
>
> 首批一次性全做，阶段 S0–S6 依赖紧密，整体落地后一次性交付（参照 `ADEv6.5-ade_UIKit-dev-plan.md:10` 的 S0–S5 模式）。
>
> v7 替换节奏（用户 2026-12-01）：LibAdeKit 先落地，**何时替换 `ade_UIKit` 后续再确认**；旧库本轮不动、不迁移任何宿主。

## 〇、目标与决策

1. 用户拍板的新库能力清单（2026-12-01）：精简版 CallbackHandler、本地化机制、数值格式化、日期格式化（各自独立文件）、对齐 ADE_TrackList 设置界面的 UI 快速构建 API、对齐 ADE_TrackList 主面板的 UI 快速构建 API、对齐 ReTradeTabs-Remake 的右侧按钮快速构建 API、持久化配置构建 API、框架拖动与定位、其他 ade_UIKit 已有公共类函数。
2. 数值格式化底本改为旧版 `ade_Commons/Function/FormatNumber.lua:56-63`——支持 `"default"/"cn"/"western"` 三风格，基于暴雪 `AbbreviateNumbers` + `CreateAbbreviateConfig`（wiki 依据 `z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md:5557,5563`）。**修正上一轮"中文万/亿无实现"的判断**：旧库已有完整中文万/亿配置（`FormatNumber.lua:30-39`）。
3. "职业/专精分级管理"用户已明确 = 按**角色职业 / 天赋专精 / 专业 / 专业专精**建立配置档（profile），不涉及战斗数据。
4. 双形态共用同一份源码，差异只允许落在加载清单层（沿用 `ade_UIKit/SYNC.md:5-8`）。
5. 一切 API 引用须在 `_docs/api/` 或 `z-ref_wow-dev-doc/wow_API_wiki.gg/` 找到原文；本计划所列原生 API 均附 wiki 行号。

## 一、参考源与 API 依据

| 项 | 真实依据 | 处理 |
|---|---|---|
| 命名空间/仲裁 | `ade_UIKit/Core/Namespace.lua:6-87` | 换 MAJOR=`LibAdeKit`、入口 `ResolveAdeKitNamespace`/`GetAdeKit`、注册表 `ADEKIT_LIBS`，保留 minor 仲裁 + LibStub 可选桥接 |
| 双形态契约 | `ade_UIKit/SYNC.md:5-22` | 改名为 `!LibAdeKit/SYNC.md`，明确"从 LibAdeKit 单向拷贝到宿主" |
| 设置窗 API 全集 | `ade_UIKit/README.md:31-53`（API 清单）、`ade_UIKit/Core/Config.lua:23-228` | 整体拷贝 22 个 Widget + Core/Config + Function/API，前缀替换 |
| 设置窗实测用例 | `ADE_TrackList/UI/Settings.lua:94-131,273-349` | 作为 `RegisterTab` 契约的固化验证用例（spec 工厂、颜色 hex 边界、单 Tab 显隐） |
| 主面板快速构建 | `ADE_TrackList/UI/Panel.lua:638-816`（Build）、`655-687`（MakeAtlasButton）、`217-318`（BuildFramePool）、`505-564`（Render） | 抽出 `CreatePanel(opts)` + `CreatePanelRowPool(opts)`，须先剥离 `GetP().autohide`/`ShowButtons`/`f` 闭包依赖 |
| 侧面按钮（通用） | `_backup/ADEv6-2026-12-01/ReTradeTabs-Remake/ReTradeTabs.lua:116-129`（CreateTab）、`27-39`（EnsureSideBar）、`190-199`（链式锚点）、`286-292`（公共表仅 IsOwnTab/ForceRebuild） | **不存在公开 API**，需新建 `SideTabs`：支持定位到指定框架的**上/下/左/右**（opts.side）；沿用 `QuestLogTabButtonTemplate` + `SetCustomOnMouseUpHandler`（`ReTradeTabs.lua:117,125-127`）；战斗中重建走 `InCombatLockdown()` + `PLAYER_REGEN_ENABLED` 延迟（`ReTradeTabs.lua:145-149,207-214`） |
| 侧面按钮（ATT 兼容） | `_backup/ADEv6-2026-12-01/ReTradeTabs-Remake/RTT_ATT_Ext.lua:17-39`（GetATTTab/CheckATT/ForceRebuild）、`:41-57`（三事件 + 0.3s 延迟）；ATT 专业侧栏 `z-ref_retail_Interface_AddOns/AllTheThings/src/UI/Windows/Retail/Tradeskills.lua:544-581`；ATT 拍卖行侧栏 `AllTheThings/src/UI/Windows/Auctions.lua:725-754`（全局 `AuctionHouseFrameTabSideBar`） | 新建 `SideTabsExtATT`：定位到专业制作 / 拍卖行等界面**右侧**时，检测同位置 ATT 页签并让自建页签堆在其下方；识别口径照 `RTT_ATT_Ext.lua:22-25`（侧栏 `Tabs[1]` 非己方即视为 ATT），事件顺序补偿照 `:48,51` 的 `C_Timer.After(0.3, ...)`；两套侧栏全局名不同（`ProfessionsFrameTabSideBar` / `AuctionHouseFrameTabSideBar`），必须分别注册 |
| 数值格式化 | `_temp/_old_ADE_1/ade_Commons/Function/FormatNumber.lua:30-63` | 移植为 `Function/NumberFormat.lua`；必须保留 `abbreviationIsGlobal = false`（`FormatNumber.lua:26-29`）与 `{config=...}` 双层 options（`FormatNumber.lua:22-24`） |
| 日期格式化 | `ade_UIKit/Function/Format.lua:15-91` | 原样迁移为 `Function/DateFormat.lua`；补 timestamp 入口与全局名缺失回退 |
| 持久化配置 | `ade_UIKit/Function/Util.lua:153-187`（DB.DeepCopy/MergeDefaults）、`ADE_TrackList/InitDB.lua:72-106`（CopyValue/Merge/clamp） | 新建 `Function/DBBuilder.lua`，把散落的 clamp 规则收编为声明式 `rules` |
| 拖动定位 | `ade_UIKit/Function/FramePosition.lua:24-109`（9 方法）、`z-ref_retail_Interface_AddOns/MyCrafting/UI.lua:71-95`（相对父窗自动选边） | 第一层直接迁移 FP；第二层新建 `SidePanelDock`，按 MyCrafting 算法重写（只读源不照搬） |
| 精简 Callbacks | `ade_UIKit/Function/Callbacks.lua:22-52`、`ade_FontPack/Libs/Callbacks.lua:1-6,49` | 取 UIKit 版语义，输出去命名空间绑定的 `CreateCallbacks()` 工厂 |
| 本地化 | `ade_UIKit/Locales/enUS.lua:1-6`、`ade_FontPack/Locales/enUS.lua:1-2`、`ADE_TrackList/InitDB.lua:7` | 统一为 `CreateLocaleTable()` + `PickLocale(locTable, locale, "enUS")` |
| 原生 API | `AbbreviateNumbers`/`CreateAbbreviateConfig` `_1-1_Main.md:5557,5563`；`BreakUpLargeNumbers` `:5559`；`C_CurrencyInfo.GetCoinTextureString` `:2621`；`C_TradeSkillUI.OpenTradeSkill` `:9269` | 仅列已核验项；实现期按 `wow-api-lookup` 流程逐个补查 |

## 二、文件清单

```
!LibAdeKit/!LibAdeKit.toc            ## Interface: 120105 / ## Version: v7-r001-b001
!LibAdeKit/README.md / CHANGELOG.md / SYNC.md
!LibAdeKit/assets/ade_128.tga        从只读源 wow-textures/ade_128.tga 拷贝；TOC 声明 ## IconTexture: Interface\AddOns\!LibAdeKit\assets\ade_128
!LibAdeKit/Core/Namespace.lua         新 MAJOR/入口/注册表，MINOR=1
!LibAdeKit/Core/Config.lua            RegisterTab 契约；Geometry 单一权威源
!LibAdeKit/Function/Callbacks.lua     去命名空间工厂 CreateCallbacks()
!LibAdeKit/Function/Locale.lua        新建：CreateLocaleTable / PickLocale
!LibAdeKit/Function/NumberFormat.lua  移植旧 ade_Commons FormatNumber（cn/western/default）
!LibAdeKit/Function/DateFormat.lua    移植 ade_UIKit Format.lua（独立文件）
!LibAdeKit/Function/DBBuilder.lua     新建：BuildDB({globalName, defaults, rules})
!LibAdeKit/Function/FramePosition.lua 移植 ade_UIKit FP 全 9 方法
!LibAdeKit/Function/Util.lua          移植 ade_UIKit Util.lua（含 DB.DeepCopy/MergeDefaults）
!LibAdeKit/Function/Icon.lua          移植 ade_UIKit Icon.lua
!LibAdeKit/Function/Meta.lua          移植 ade_UIKit Meta.lua
!LibAdeKit/Function/ShareString.lua   移植 + 补齐 SHARE_* 本地化键
!LibAdeKit/Function/OptionsStub.lua   移植 ade_UIKit OptionsStub.lua
!LibAdeKit/Function/API.lua          移植 + 新增面板/侧栏/DB 门面
!LibAdeKit/Function/SideTabs.lua     新建：CreateSideTabs(opts) → tabs；side=top|bottom|left|right，链式锚点/去重/刷新
!LibAdeKit/Function/SideTabsExtATT.lua 新建：AttachSideTabsATT(opts, tabs)；专业/拍卖行右侧 ATT 页签兼容
!LibAdeKit/Function/PanelBuilder.lua 新建：CreatePanel / CreatePanelRowPool / MakeAtlasButton
!LibAdeKit/Widget/                   ade_UIKit/Widget 全 22 文件，前缀替换
!LibAdeKit/Locales/{enUS,zhCN,zhTW}.lua
注：Function/ 每个文件须可单独拷贝；上述 SideTabs* 依赖本体，属 Widget/ 体系，不承诺单文件可用。
```

## 三、模块契约（对外 API 初稿）

```lua
-- 取库（独立形态）
local Kit = GetAdeKit and GetAdeKit("LibAdeKit", true)
-- 或内置形态：宿主本地 ResolveAdeKitNamespace 后直接用 lib

Kit.CreateCallbacks()                       -- → {Register,Unregister,Fire,Has}
Kit.CreateLocaleTable(seed)                 -- → 缺键回显 key 的 L 表
Kit.PickLocale(locTable, locale, "enUS")    -- → 选表
Kit.FormatNumber(value, style)              -- style: default|cn|western
Kit.FormatDate(day, month, year, fmt, opts) -- 原样；新增 FormatTimestamp(ts, fmt, opts)
Kit.BuildDB({globalName, defaults, rules})  -- → db（DeepCopy + Merge + clamp 一次完成）
Kit.FramePosition.*                         -- 9 方法，坐标语义 x=中心/y=顶边
Kit.CreateSideTabs({parent, side, list, template, onSelect, ...})  -- side=top|bottom|left|right；→ tabs（含 SetList/Refresh/Destroy）
Kit.AttachSideTabsATT(tabs, opts)           -- opts.frameKey=professions|auctionhouse；检测同侧 ATT 页签并重锚
Kit.CreatePanel(opts)                       -- 轻量面板 + 三态 atlas 按钮 + 拖动定位
Kit.CreatePanelRowPool(parent, opts)        -- 自绘行池（独立于设置窗 InitList）
Kit.RegisterTab(config)                     -- 原 UIKit 契约，字段表不变
```

**边界**：设置窗走 `RegisterTab` 声明式 spec；主面板走 `CreatePanel` + `CreatePanelRowPool`；侧面按钮走 `CreateSideTabs` + `AttachSideTabsATT`。三者共用 `FramePosition`、`Locale`、`NumberFormat`。**不强行合并两套行池**（`ADE_TrackList/UI/Panel.lua:218` 的 `CreateFramePool` vs `ade_UIKit/Widget/Kinds.lua:243` 的 `InitList`）——简单声明式列表走后者，带隐藏/倒计时/拖动状态的追踪面板走前者。

**SideTabs 四向定位契约（基于 `ReTradeTabs.lua:190-199` 的一维堆叠外推）**：`side="right"` 用 `TOPLEFT→TOPRIGHT` 起锚、后续 `TOP→BOTTOM` 下堆（与 ATT 一致）；`side="left"` 镜像；`side="top"` / `"bottom"` 改横向堆叠（`TOPRIGHT→TOPLEFT` 起锚、后续 `RIGHT→LEFT`）。四向统一用 `-2/-52` 首项偏移与 `-3` 堆叠间距（来自 `ReTradeTabs.lua:195,192,198`），`opts` 可覆盖。页码/箭头等超出数量后的滚动不在首批范围（ReTradeTabs 本身无此实现）。

**SideTabsExtATT 双目标**：① `frameKey="professions"` → 侧栏全局 `ProfessionsFrameTabSideBar`，ATT 页签 `app.TradeskillTab`（`Tradeskills.lua:554,579-581`）；② `frameKey="auctionhouse"` → 侧栏全局 `AuctionHouseFrameTabSideBar`，ATT 页签 `app.AuctionHouseTab`（`Auctions.lua:725-737`）。两者都在 `Tabs[1]`，识别口径统一照 `RTT_ATT_Ext.lua:22-25`；状态翻转触发 `ForceRebuild()`（`:30-39`）。ATT 缺失时 `SideTabs` 独立工作（ReTradeTabs 的 `EnsureSideBar` 有自建回退 `ReTradeTabs.lua:27-39`）。

**Geometry 决策**：以 `ade_UIKit/Core/Config.lua:15-16` 独立形态数值（`BodyTop=-76/BodyBottom=46/InnerTop=-64/InnerBottom=42`）为单一权威，删除 `Widget/Kinds.lua:12-22` 的第二份定义，改为引用 `lib.Geometry`。`ADE_TrackList/UIKit/Core/Config.lua:15-16` 的 `-48/22/-36/18` 作为内置形态旧值保留在旧库，不回写。

**拖动定位决策**：统一采用 `FramePosition` 的 UIParent 坐标语义（`ade_UIKit/Function/FramePosition.lua:24-109`）；`WindowLayout.lua:168-177` 的 `{Point,Size}` 共享存档在本库改为走 `FramePosition`，迁移路径写进 README。

## 四、阶段划分（一次性落地）

| 阶段 | 内容 | 验收 |
|---|---|---|
| S0 契约冻结 | 定 MAJOR/入口/注册表/文件清单/对外 API 签名；锁定 Geometry 单一权威 | 本计划字段表与 `ade_UIKit/README.md:31-53` 逐项对照无遗漏 |
| S1 核心函数层 | Callbacks / Locale / NumberFormat / DateFormat / DBBuilder / Util / Icon / Meta / ShareString / OptionsStub | 各纯函数可单测；`FormatNumber(1414,"cn")` 出「1414」、`FormatNumber(14140,"cn")` 出「1.4万」；lint 0 error |
| S2 定位与构建器 | FramePosition + SidePanelDock + PanelBuilder + SideTabs（四向）+ SideTabsExtATT（双目标）+ API 门面 | 四向页签按 `ReTradeTabs.lua:190-199` 的 -2/-52/-3 规则堆叠；战斗中重建走 `InCombatLockdown()` 延迟（`ReTradeTabs.lua:145-149`）；ATT 页签出现/消失触发 ForceRebuild（`RTT_ATT_Ext.lua:30-39`） |
| S3 设置窗骨架 | Core/Config + Widget 全 22 文件 + Locales，前缀替换 | `RegisterTab` 用 `ADE_TrackList/UI/Settings.lua:311-324` 原配置可直接打开；Tab/搜索/页脚/右键菜单齐全 |
| S4 双形态 | `!LibAdeKit/!LibAdeKit.toc` 独立加载 + SYNC.md 单向拷贝契约 + 单文件拷贝验证 + Demo 用例 | 独立形态 `GetAdeKit("LibAdeKit", true)` 非空；单拷 `NumberFormat.lua` 到无库宿主能独立工作；挂私有 `ns` 无全局污染 |
| S5 四件套 + 完整 CHANGELOG | TOC / CHANGELOG / README / 本计划同步 `v7-r001-b001`；**完整变更明细写在本计划，插件内 CHANGELOG 只留版本头 + 粗体摘要一行**（用户 2026-12-01 指令） | 四处版本串严格一致；TOC 首行 `## Interface` 无注释；插件内 CHANGELOG 精简 |
| S6 全量复核 | 全仓 grep 旧全局名零命中；API 逐项对照 wiki；宿主兼容验证 | 旧库宿主仍正常；新库不影响 `ade_UIKit` / `ADE_TrackList/UIKit` |

## 五、验证清单（待进游戏复核）

1. `/reload` 后独立形态 `GetAdeKit("LibAdeKit", true)` 返回非空；内置拷贝形态无 `ADEKIT_LIBS` 全局残留。
2. `FormatNumber` 三风格实测：`style="cn"` 出万/亿、`"western"` 出 K/M/B、`"default"` 随客户端 locale；确认无「1414 丢万」类空后缀（`FormatNumber.lua:26-27`）。
3. `BuildDB` 默认值 nil-merge 不覆盖 `false`；clamp 规则生效；存档重载后不丢用户值。
4. `RegisterTab` 用 ADE_TrackList 配置原样打开；颜色行 `{red,green,blue}` ↔ 8 位 hex 边界正确（`ADE_TrackList/UI/Settings.lua:77-117`）。
5. `CreatePanel` 面板可拖动、位置持久化；战斗中开关窗无 taint（关闭一律 `frame:Hide()`）。
6. `CreateSideTabs` 页签与 `QuestLogTabButtonTemplate` 视觉一致，四向定位均正确；点击 `C_TradeSkillUI.OpenTradeSkill(skillLineID)` 能切换专业；`C_Spell.IsCurrentSpell` 返回普通 bool 无 secret 污染（`ReTradeTabs.lua:107`）。
7. ATT 兼容实测：专业界面与拍卖行界面分别打开，自带页签出现在 ATT 页签下方；ATT 窗口开关导致侧栏移动时跟随正确（`RTT_ATT_Ext.lua:7-9`、`Tradeskills.lua:590-607`、`Auctions.lua:747-754`）；未装 ATT 时独立工作。
8. 单文件拷贝验证：只拷 `NumberFormat.lua` 到无库宿主，无 `ADEKIT_LIBS` 依赖也能出「1.4万 / 1.4M」。
9. 三语切换无硬编码文案；`SHARE_*` 错误键在库内可解析。
10. 首行注释 Bug 防护：`!LibAdeKit.toc` 第一行为 `## Interface: 120105`。

## 六、变更记录（完整，插件内 CHANGELOG 只留摘要）

### v7-r001-b011 - 2026-12-02 16:55

**LibAdeKit 借鉴 BazCore 补强：新增 Timers/SecretSafe/SettingsSpec/PageBuilders/BlockFactory(全套11种)/SoftDeps/ListDetail；保持极致最小化依赖与现有布局；修正 IMPORT/SYNC 过时表述。**


### v7-r001-b010 - 2026-12-02 01:55

**OptionsStub API 增加 actionBtn（文案可为函数、点击回调），供无独立设置窗的插件放操作按钮。**


### v7-r001-b009 - 2026-12-01 23:55

**OptionsStub 改为自包含单文件 API：新增全局 _G.AdeRegisterOptionsStub，零依赖插件单拷即用，保留 lib.RegisterOptionsStub 兼容。**


### v7-r001-b008 - 2026-12-01 23:38

**统一页签改为库级单例（RegisterUnifiedAddon）：只收录已启用且有完整元数据的插件，修复 tooltip 报错与多侧栏覆盖；标题栏改显插件名；OptionsStub 支持无界面命令页。**


### v7-r001-b007 - 2026-12-01 23:16

**修复 b006 删除顶部标签条代码时误删 RefreshTabs 中的 tabs 局部变量（tContains(nil) 报错），四份副本同步。**


### v7-r001-b006 - 2026-12-01 22:57

**删除顶部标签条/搜索栏/底部搜索加强项/关闭按钮的创建与引用代码（非运行时隐藏），相关文件不再加载；设置界面永久精简。**


### v7-r001-b005 - 2026-12-01 22:51

**修复本地化词条因 lib.L 的 __index 回退而从未写入（按钮显示 key）；26 键全量同步到各宿主副本，MINOR 升至 5。**


### v7-r001-b004 - 2026-12-01 22:33

**修复多宿主内置副本共存时无 minor 取库返回 nil 的缺陷（FP nil 根因）；同步紧凑上下留白参数；MINOR 提升至 4。**


### v7-r001-b003 - 2026-12-01 18:58

**取消独立语言文件，所需三语词条化入各单文件；新增 embeds.xml 作为唯一加载入口（独立形态与各宿主插件统一）。**

**现象**：LibAdeKit 原有 `Locales/{enUS,zhCN,zhTW}.lua` 三文件，单拷任一库文件时若不带 Locales 则 `lib.L` 缺键；宿主插件 TOC 逐行列出 28~43 个库文件，分散且易漏。
**根因**：本地化集中在独立文件，与「极致最小化单文件按需引入」契约冲突；逐行 TOC 无统一加载清单。
**修法**：① 逐文件核对 `lib.L` 引用，只有 `OptionsStub`(3 键)、`ContextMenu`(1)、`ListRow`(6)、`Tooltip`(1)、`WindowMixin`(15) 用到 `ADEKIT_*`，把这 26 个键的三语原文内联到各自文件的 `if not lib then return end` 之后，加载时合并进 `lib.L`（不覆盖宿主已有键）；② 独立形态与各插件 `Libs/` 均新增 `embeds.xml`，按原顺序用 `<Script file="..."/>` 列出库文件，TOC 只保留 `embeds.xml`（独立形态）或 `Libs\embeds.xml`（宿主）一行；③ `SHARE_*` 错误码词条由调用方插件自带 Locales（adeMacroAssistant 已有）；④ 更新 IMPORT.md / SYNC.md / README.md 的加载与本地化约定。
**验证**：187 个 Lua 块结构与括号平衡通过；5 个文件的 26 个键静态核对「已用=已内联」零缺失；三语原文从原 Locales 逐字提取未臆造；运行行为待进游戏复核。

### v7-r001-b002 - 2026-12-01 16:47

**图标改根目录 ade_64.tga；插件名称/描述/版本/图标统一经 GetAddOnMetadata 读取（不设兜底）；设置窗标题栏改为插件名称；新增 CreateSettingsSideTabs 统一切换 API（可选引入）。**

**现象**：用户 2026-12-01 追加四项约定——① 未单独指定图标的插件统一用 `wow-textures\ade_64.tga`，材质放插件根目录（单项例外，不进 `assets/`）；② 插件名称/描述/版本/图标（Texture/FileID/Atlas 三态）统一经 `C_AddOns.GetAddOnMetadata` 获取，非必要不设兜底；③ 新增 API 用 SideTabs 在设置界面加同系列插件切换按钮（图标取插件图标），各插件可选引入、未引入保持独立；④ v7 设置界面标题栏显示插件名称而非"选项"。
**根因**：b001 的图标在 `assets/ade_128.tga` 且 TOC 硬编码路径；`GetAddonMeta` 未读 `Notes`；`WindowPage.lua:91` 把分区名写进 `PageTitle`；缺少跨插件设置页统一入口。
**修法**：
1. 从只读源 `wow-textures/ade_64.tga` 拷到 `!LibAdeKit/ade_64.tga`，TOC `IconTexture` 改 `Interface\AddOns\!LibAdeKit\ade_64`；README 目录表同步。旧 `assets/ade_128.tga` 曾因安全守卫拦截而保留，已于 2026-12-01 用户手动放行后删除。
2. `Function/Meta.lua` 的 `GetAddonMeta` 增加 `notes` 字段，全部值直接来自 `C_AddOns.GetAddOnMetadata`（Title/Notes/Version/IconTexture/IconAtlas），无 `or` 兜底；图标三态归一为 `{texture=FileID|路径}` / `{atlas=...}`。
3. `Core/Config.lua` 的 `configFields` 增加可选 `addonName`；`Widget/WindowPage.lua:91` 在 `config.addonName` 存在时用 `C_AddOns.GetAddOnMetadata(addonName, "Title")` 写 `PageTitle`，否则保留旧 `sectionName` 契约。
4. 新建 `Function/SettingsSideTabs.lua`：`lib.CreateSettingsSideTabs({addons, parent, side, onSelect})` → `tabs`；每个页签的 `name/icon` 由 `GetAddonMeta` 提供，点击默认 `FindTab(addonName):Open()` 切换 `RegisterTab` 页面，可传 `onSelect` 自定义。`Function/SideTabs.lua` 的图标应用抽为 `ApplyTabIcon`，支持 Texture/FileID/Atlas 三态。API 门面、TOC、README、SYNC 同步。
5. MINOR `1`→`2`，四件套版本统一 `v7-r001-b002 - 2026-12-01 16:47`。
**验证**：静态检查待随 b002 收尾执行；运行行为（图标显示、标题栏名称、跨插件切换）待进游戏复核。

### v7-r001-b001 - 2026-12-01 16:16

**ADE v7 首个库骨架：双形态（!LibAdeKit 独立加载 + 按需单文件拷贝）、八类公共能力一次性落地；SideTabs 四向定位 + SideTabsExtATT 专业/拍卖行双目标 ATT 兼容。**

落地状态：S0–S6 已执行；`!LibAdeKit/` 独立形态源码就绪，旧库 `ade_UIKit` 与宿主 `ADE_TrackList` 未改动。

**现象**：需按本计划一次性落地 v7 首个公共库，覆盖八类公共能力、双形态加载、设置窗/主面板/侧栏页签构建器与 ATT 兼容。
**根因**：v6.5 `ade_UIKit` 的 API 面不足以覆盖数值/日期格式化、DB 构建、面板与侧栏页签；且无按需单文件拷贝能力。
**修法**：
1. S0 建 `!LibAdeKit/`（TOC 首行 `## Interface: 120105`，MAJOR=`LibAdeKit`、MINOR=1、入口 `ResolveAdeKitNamespace`/`GetAdeKit`、注册表 `ADEKIT_LIBS`），底本从 `_backup/ADEv6-2026-12-01/ade_UIKit/` 批量拷贝并按 `BOF_`→`ADEKIT_` 前缀替换；修正文档笔误 `!LibAdeKit/`→`!LibAdeKit/`。
2. S1 核心函数层：`Callbacks` 改为 `CreateCallbacks()` 工厂 + `lib.Callbacks` 门面；新增 `Locale`；`NumberFormat` 移植旧 `ade_Commons/Function/FormatNumber.lua:30-63` 并保留 `abbreviationIsGlobal=false` 与 `{config=...}` 双层 options；`DateFormat` 移植 `ade_UIKit/Function/Format.lua` 并新增 `FormatTimestamp`；新增 `DBBuilder`（`DeepCopy/MergeDefaults` + 声明式 clamp rules）；`Util/Icon/Meta/ShareString/OptionsStub` 移植并支持 `_G.ADEKIT_HOST_NS` 单拷钩子；三语本地化补齐 11 个 `SHARE_*` 错误键。
3. S2 构建器：`FramePosition` 全 9 方法 + `SidePanelDock`（照 `MyCrafting/UI.lua:71-95` 相对父窗自动选边）；新建 `PanelBuilder`（`CreatePanel/CreatePanelRowPool/MakeAtlasButton`，已剥离 `GetP().autohide`/`ShowButtons` 宿主闭包）；新建 `SideTabs`（四向锚点、`QuestLogTabButtonTemplate`、`SetCustomOnMouseUpHandler`、`InCombatLockdown`+`PLAYER_REGEN_ENABLED` 延迟；以 `ownMap` 跨重建保留归属记录，避免己方页签被误判成 ATT）与 `SideTabsExtATT`（professions/auctionhouse 双目标、`Tabs[1]` 非己方即 ATT、`C_Timer.After(0.3, ...)` 补偿）；`API.lua` 增补门面。
4. S3 设置窗：`Core/Config.lua` 的 Geometry 收编 `Widget/Kinds.lua` 独有字段为单一权威，删除后者第二份定义；Widget 22 文件与 Locales 三语前缀替换完成。
5. S4 双形态：`SYNC.md` 明确单向拷贝契约与单拷边界（11 个纯函数文件自包含，`API/PanelBuilder/SideTabs/SideTabsExtATT` 及 Core/Widget 不承诺单拷）；`assets/ade_128.tga` 从只读源拷贝；TOC 声明 `IconTexture`。
6. S5 四件套版本统一 `v7-r001-b001 - 2026-12-01 16:16`，插件内 CHANGELOG 只留摘要，完整记录写本节。

**验证**：静态层面已核对全部底本路径、wiki 行号、ATT 双目标全局名与图标源字节；`NumberFormat.lua` 静态依赖检查确认无 `ADEKIT_LIBS` 硬引用（仅 guard 中的 `ResolveAdeKitNamespace` 与 `_G.ADEKIT_HOST_NS`）。运行时行为（数值三风格、RegisterTab、拖动定位、四向页签、ATT 兼容）待进游戏按 §五清单复核，不臆造"已验证"。

（完整阶段明细见本计划 §四 S0–S6；后续每次 bump 把「现象 / 根因 / 修法 / 验证」明细追加到本节，插件内 `CHANGELOG.md` 只保留版本头 + 一行粗体摘要，README 只保留取用示例与能力清单。）
