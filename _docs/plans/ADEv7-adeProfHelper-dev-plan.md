# adeProfHelper 开发计划（ADE v7 / 仅 12.x 正式服）
> - v7 第一版 **（历史文档）** 本计划描述的是基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份（`_backup/ADEV7-v1-2026-12-03/`）并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> **命名**：原拟名 `adeProfCrafting` 于 2026-12-01 由用户改为 **adeProfHelper**。
>
> **代际与版本**：ADE v7（与 `ADEv7-LibAdeKit-dev-plan.md` 同代际），首个骨架 `v7-r001-b001`，四件套（本计划 / TOC / CHANGELOG / README）严格一致；沿用 `ADEv6-settings-sys-dev-plan.md:274` 的版本号结构。
>
> 客户端：**ADE v7 全线仅支持 12.x 正式服**，`## Interface: 120105`。不移植 MyCrafting 的 Classic/TBC/WotLK 兼容分支（`z-ref_retail_Interface_AddOns/MyCrafting/Compat.lua:1,325-527`），也不接收 ReTradeTabs 的 Classic 接口号 `16001`（其源码已用 12.x 专属 API）。
>
> 引用格式：`起始行:结束行:文件`。参考源 `MyCrafting/` 位于 `z-ref_retail_Interface_AddOns/`，**只读不改**；`ReTradeTabs-Remake/` 已于 2026-12-01 随其开发计划移入 `_backup/ADEv6-2026-12-01/`，作为本插件的**功能模块移植来源**（不再是独立插件保留在 main）。
>
> 定位：在保留暴雪原生专业窗口的前提下，增加**自绘配方列表/搜索/过滤**（新增功能，MyCrafting 无此实现），并移植核心四项与三项扩展。设置界面走 LibAdeKit 的 `RegisterTab`，不自建窗。零第三方依赖；LibAdeKit 以**按需单文件拷贝**形态内置（不加载外部 `!LibAdeKit` AddOn，不拷整个库），例如只用 `NumberFormat.lua` 就只拷这一个文件到 `adeProfHelper/Libs/`。

## 〇、目标与决策（2026-12-01 用户拍板）

1. 配方列表 / 搜索 / 过滤 = **新增自绘功能**。MyCrafting 无实现：全目录唯一 `EditBox` 是数量框（`MyCrafting/UI.lua:840`），唯一 `table.sort` 是利润表（`AuctionDB.lua:265`）与购物清单（`Queue.lua:170`），TOC 的 "instant search & filters"（`MyCrafting.toc:3`）无对应源码。
2. 移植范围：核心四项（队列 / 购物清单 / 成本利润 / 商人自动买）起步，扩展技能条 / 计时条 / 采集提示。
3. "职业、专精分级管理" = 按**角色职业 / 天赋专精 / 专业 / 专业专精**建立配置档（profile）。
4. 队列按角色隔离；价格缓存与商人价仍账号共享；提供"切换角色视图"。
5. LibAdeKit 先落地，替换 `ade_UIKit` 的节奏后续再定；本插件**不等待替换**——按需单文件拷贝所需库文件，不依赖 `!LibAdeKit` 独立加载。
6. **ReTradeTabs-Remake 作为功能模块移植进本插件**（用户 2026-12-01）：原独立插件与其开发计划已归档到 `_backup/ADEv6-2026-12-01/`；其专业侧栏页签能力按 `ADEv7-LibAdeKit-dev-plan.md` 拆成 `SideTabs`（四向定位）+ `SideTabsExtATT`（ATT 专业/拍卖行兼容）两个库 API，本插件负责业务数据（枚举生产技能、点击切换专业）与传参，不保留独立 TOC/框架。
7. 文档纪律（用户 2026-12-01）：**每个插件都要有自己的开发计划且包含完整 CHANGELOG**（深度明细：现象/根因/修法/验证写在本计划 §七）；插件内 `CHANGELOG.md` 只留「版本头 + 粗体摘要一行」，`README.md` 只留最精简的功能与入口说明。

## 一、参考源与 API 依据

| 项 | 真实依据 | 处理 |
|---|---|---|
| 配方枚举 | `C_TradeSkillUI.GetAllRecipeIDs` `_1-1_Main.md:9063`；`GetRecipeInfo` `:9159`；`GetRecipeSchematic` `:9181`；`GetProfessionInfoByRecipeID` `:9135` | 自绘列表数据源；统一条目结构照 `MyCrafting/Compat.lua:369-385` 的 14 字段 |
| 制造执行 | `C_TradeSkillUI.CraftRecipe` `_1-1_Main.md:9049`；`OpenTradeSkill` `:9269` | 队列执行与页签跳转；12.x 仅现代路径，删 `Compat.lua:394-524` 的 TradeSkill/Craft 分支 |
| 角色/专精识别 | `C_SpecializationInfo.GetSpecialization/GetSpecializationInfo` `_1-1_Main.md:8263,8265`；`GetProfessions/GetProfessionInfo` `:13057,13055` | profile 的四级维度；注意 `GetProfessionInfo` 第 7 返回值是 skillLine、第 9 是 specializationIndex（`_1-1_Main.md:13055`） |
| 侧面按钮（功能移植） | `C_Spell.GetSpellInfo` `:8339`；`C_SpellBook.GetSpellBookItemInfo` `:8461`；`C_Spell.IsCurrentSpell` `:8375`；底本 `_backup/ADEv6-2026-12-01/ReTradeTabs-Remake/ReTradeTabs.lua:73-129`（枚举/工厂）、`:140-205`（Rebuild 去重与锚点） | 移植为 adeProfHelper 内的**专业页签模块**：枚举生产技能、组装 entry、点击 `C_TradeSkillUI.OpenTradeSkill(skillLine)`；框架调用 LibAdeKit 的 `CreateSideTabs`，本插件不自建侧栏/页签模板 |
| ATT 兼容（功能移植） | 底本 `_backup/ADEv6-2026-12-01/ReTradeTabs-Remake/RTT_ATT_Ext.lua:17-57`；ATT 专业侧栏 `AllTheThings/src/UI/Windows/Retail/Tradeskills.lua:544-581`、拍卖行侧栏 `AllTheThings/src/UI/Windows/Auctions.lua:725-754` | 右侧页签堆在 ATT 同位置页签下方；未装 ATT 时独立工作；本插件只传 `frameKey="professions"|"auctionhouse"`，兼容逻辑走 LibAdeKit 的 `AttachSideTabsATT` |
| 价格与利润 | `MyCrafting/AuctionDB.lua:46-181`（四级回退 + CalculateRecipeProfit）、`:244-270`（利润页）；`VendorDB.lua:117-145` | 移植算法，替换外部价库探测为账号共享缓存 |
| 商店自动买 | `MyCrafting/Core.lua:154-175`；`VendorDB.lua:152-238` | 保留 shopping list → merchant match → BuyMerchantItem 流程 |
| 技能条 | `MyCrafting/UI.lua:323-520`；`Compat.lua:235-297` | 四段阈值 + 游标；视觉改 MiliUI/ADE 风格（规则 §5） |
| 计时条 | `MyCrafting/UI.lua:1346-1510` | 单件/整批进度；`OnUpdate` 驱动 |
| 采集提示 | `MyCrafting/GatheringDB.lua:115-140,323-441` | 93 条节点表 + tooltip 文本解析 + secret 守卫 |
| 设置界面 | `!LibAdeKit/Core/Config.lua` 的 `RegisterTab` 契约；`ADE_TrackList/UI/Settings.lua:94-131,273-349` | spec 工厂 + 颜色 hex 边界 + 变更计数/重置 + 单 Tab 显隐 |
| 滚动容器 | 项目记忆：12.x 用 `ScrollFrameTemplate` + `ScrollUtil.InitScrollFrameWithScrollBar` | **不用** MyCrafting 的 `FauxScrollFrame_*`（`UI.lua:664,1081,1125,1179`） |
| 数值格式化 | `!LibAdeKit/Function/NumberFormat.lua`（底本旧 `ade_Commons/Function/FormatNumber.lua:30-63`） | 利润/价格显示统一走库，不自建 |
| 本地化 | `!LibAdeKit/Function/Locale.lua`；宿主 `Locales/*.lua` | 用户可见文本全走本地化（规则 §2.6） |

## 二、文件清单

```
adeProfHelper/adeProfHelper.toc         ## Interface: 120105 / ## Version: v7-r001-b001
                                        ## SavedVariables: ADEDB_PROFHELPER
                                        ## Author: ADE 阿德
                                        ## IconTexture: Interface\AddOns\adeProfHelper\assets\textures\ade_128
adeProfHelper/assets/textures/ade_128.tga  从只读源 wow-textures/ade_128.tga 拷贝；代码侧用 C_AddOns.GetAddOnMetadata(addonName, "IconTexture") 读取，不硬编码路径（规则 §5.6）
adeProfHelper/README.md / CHANGELOG.md
adeProfHelper/InitDB.lua                settings.* 默认存档（profile / characters / shared）
adeProfHelper/Core.lua                  命名空间 / 事件编排 / slash / 模块注册
adeProfHelper/Locales/{enUS,zhCN,zhTW}.lua
adeProfHelper/Libs/                      按需单文件拷贝 LibAdeKit 的 Function/*.lua（如只需 NumberFormat 就只拷 NumberFormat.lua），不拷整个库、不加载 !LibAdeKit AddOn
adeProfHelper/Data/Recipes.lua           配方枚举 + 统一条目 + 缓存
adeProfHelper/Data/Queue.lua             队列（按角色隔离）
adeProfHelper/Data/ShoppingList.lua      购物清单聚合
adeProfHelper/Data/AHCache.lua           账号共享价格缓存
adeProfHelper/Data/VendorCache.lua       账号共享商人价 + 静态材料表
adeProfHelper/Data/Profile.lua           profile 识别 / 切换 / 分级
adeProfHelper/Data/ProfTabs.lua          ReTradeTabs 功能模块移植：生产技能枚举 + entry 组装 + 去重 key + 点击切换专业
adeProfHelper/UI/RecipeBrowser.lua       自绘配方列表 + 搜索 + 过滤 + 排序
adeProfHelper/UI/SidePanel.lua           队列/购物/利润三页签 + 右侧页签
adeProfHelper/UI/SkillBar.lua            技能难度条
adeProfHelper/UI/TimerBar.lua            施法计时条
adeProfHelper/UI/GatheringTooltip.lua    采集节点提示
adeProfHelper/UI/Settings.lua            LibAdeKit RegisterTab 适配器
```

## 三、存档结构（用户决策落地）

```lua
settings = {
  -- 账号共享：价格缓存（继承 MyCrafting 的账号级语义）
  shared = {
    ahPrices    = {}, -- [itemID] = {price, seen}  底本 AuctionDB.lua:20-34
    vendorPrices = {}, -- [itemID] = {name, cost} 底本 VendorDB.lua:90-115
  },
  -- 配置档：按 角色职业 / 天赋专精 / 专业 / 专业专精 四级维度建立
  profiles = {
    [profileKey] = {
      class = "MAGE", specID = 62,          -- 角色职业 / 天赋专精
      skillLines = { [171] = { specialization = 0 } }, -- 专业 / 专业专精
      label = "",
      options = {                           -- 界面/行为开关（原 MyCrafting options 十项）
        showSkillBar = true, showGatheringTooltips = true, showReagentTooltips = true,
        autoBuyVendor = false, playQueueSound = true, showCraftProfit = true,
        autoScanAH = true, autoConfirmEnchant = true,
      },
    },
  },
  -- 按角色隔离的数据（MyCrafting 原为账号级，本次改写）
  characters = {
    [charKey] = {
      profileKey = "MAGE-62-171-0",
      queue = {},        -- 底本 Queue.lua:60-70 的 9 字段条目
      castTimes = {},    -- [spellID] = 毫秒（MyCrafting UI.lua:1441-1444）
    },
  },
  activeProfileKey = "...",
  activeCharKey = "角色名-服务器名",  -- "切换角色视图" 指向的 key
  panel = { sidePanelPos = {}, shown = true },
}
```

- `charKey = UnitName("player") .. "-" .. GetRealmName()`，沿用 `MyCrafting/AuctionDB.lua:186-190` 的 `GetCharKey` 口径。
- `shared` 下的价格缓存仍账号共享（用户明确）；`characters[charKey].queue` 按角色隔离（用户明确）。
- "切换角色视图"只改 `activeCharKey` 的 UI 取数，不写回其它角色的数据。
- 颜色一律 `{red, green, blue}`（规则 §2.7）；默认值逐行注释对应设置项（`ADEv6-settings-sys-dev-plan.md:276`）。

## 四、阶段划分（P0–P5 一次性落地）

| 阶段 | 内容 | 验收 |
|---|---|---|
| P0 骨架与存档 | TOC / InitDB / Core / Locales / LibAdeKit 按需单文件拷贝；四级 profile 识别与 charKey 生成 | 单独启用无 error；`settings.*` 分层正确；切换角色视图不改数据 |
| P1 核心四项 | Recipes 枚举 + Queue + ShoppingList + AHCache/VendorCache + 利润计算 | 入场入队/加减/清空、购物清单排序（缺货→商人→名称，`Queue.lua:169-178`）、AH 缓存与利润框显示正确 |
| P2 自绘配方列表 | RecipeBrowser：列表 + 搜索 + 过滤 + 排序 | 12.x `C_TradeSkillUI` 三 API 取数正常；搜索/过滤实时；滚动条走 `ScrollUtil.InitScrollFrameWithScrollBar` |
| P3 设置界面 | Settings.lua 用 `LibAdeKit.RegisterTab` | 打开单例设置窗；2 组以上分组；颜色 hex 边界正确；重置即时生效不 ReloadUI |
| P4 三项扩展 | SkillBar + TimerBar + GatheringTooltip | 四段阈值/游标、单件与整批计时、采集节点五档提示；secret 守卫无报错 |
| P5 集成与四件套 | 商人自动买 / 附魔自动确认 / 侧栏三页签 + 右侧 SideTabs（专业/拍卖行，ATT 兼容，含 ReTradeTabs 功能模块移植 `ProfTabs.lua`）/ CHANGELOG+README+版本串 | 全功能串联；页签与 ATT 共存；版本四处一致；插件内 CHANGELOG/README 精简；lint 0 error |

## 五、验证清单（待进游戏复核）

1. TOC 首行 `## Interface: 120105`；无 `## Dependencies`（LibAdeKit 为内置拷贝）；`## Author: ADE 阿德`。
2. 两个角色分别登录：队列互不串档；AH/商人价格缓存跨角色共享；切换角色视图只改显示。
3. profile 四级维度（职业 / 天赋专精 / 专业 / 专业专精）切换后设置项随之变化，且不污染其它 profile。
4. 配方列表：打开专业窗口后自动枚举；搜索关键词、过滤（可制作/材料齐全/专业）、排序（名称/难度/成本）均生效。
5. 队列执行：死亡 / 战斗 / 材料不足自动暂停（`Queue.lua:300-318`）；换配方需手动 Resume（`Queue.lua:393-399`）；完成时音效可关。
6. 商人自动买：打开商人窗口自动补缺料，花费与数量回执正确（`Core.lua:154-175`）。
7. 技能条四段阈值与实际涨点概率一致；计时条单件/整批时间正确；采集节点 tooltip 在矿/草药上出现且 secret 场景无报错。
8. 设置窗：单 Tab 显隐、变更计数、恢复默认、ESC 一次关窗；战斗中开关无 taint。
9. 三语切换无硬编码文案；`SHARE_*` 等库错误键可解析。
10. 右侧页签：专业制作与拍卖行界面均出现，且与 ATT 页签同侧共存、堆在其下方；未装 ATT 时不报错。
11. 单文件拷贝验证：`adeProfHelper/Libs/` 下无完整 LibAdeKit 副本，仅有所需 Function 文件；禁用 `!LibAdeKit` 插件后本插件仍正常工作。

## 六、文档纪律（用户 2026-12-01）

- **开发计划（本文件）**：唯一完整变更记录源。每次 bump 把「现象 / 根因 / 修法 / 验证」明细写入§七。
- **插件内 `CHANGELOG.md`**：只保留「版本头 + 粗体摘要一行」，不写四段明细（沿用 adeObjectiveTracker 03.86 起的极简格式）。
- **插件内 `README.md`**：只保留最精简的功能列表、入口命令、依赖说明；阶段表与完整记录链接回本计划。
- 版本四件套（本计划 / TOC / CHANGELOG / README）严格一致。

## 七、变更记录（完整）

### v7-r001-b001 - 2026-12-01 HH:MM

**ADE v7 / 12.x 正式服新插件骨架：核心四项 + 自绘配方列表/搜索/过滤 + 设置界面 + 三项扩展；profile 四级维度与角色隔离队列；LibAdeKit 按需单文件拷贝；右侧 SideTabs 与 ATT 兼容。**

（完整阶段明细见 §四 P0–P5；后续每次 bump 把四段明细追加到本节。）
