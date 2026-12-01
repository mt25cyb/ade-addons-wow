# MarketLens 系列简体中文本地化开发计划与记录

基线版本：**1.7.1**（11 个插件 TOC 统一版本）
完成日期：2026-12-01
成果：`wow_Locales_zhCN/MarketLens/`（主档，28 个文件）→ 同步覆盖 `z-ref_retail_Interface_AddOns/` 镜像

## 一、目标与范围

为 MarketLens 主插件及 10 个模块补齐简体中文。子项目产出**只是语言文件本身**，
但 MarketLens 系列没有独立的语言文件槽位，文案表以 `ns.L` / `local L` 形式内联在源码中，
因此按 **B 类（整文件覆盖）** 处理：主档保存镜像文件的完整副本，sync 逐文件覆盖。

覆盖插件：MarketLens、MarketLens_Analytics、MarketLens_Auctions、MarketLens_Buyer、
MarketLens_Crafting、MarketLens_Deals、MarketLens_Inventory、MarketLens_Sales、
MarketLens_Scanner、MarketLens_Seller、MarketLens_Watch。

## 二、机制勘查结论（基于真实源码）

| 机制 | 插件 | 证据 |
|---|---|---|
| A1 英文默认 + deDE 覆盖 | MarketLens | `Localization.lua:3-81` 英文表，`83-161` deDE 块，`163` `ns.L = L` |
| A1 同上 | MarketLens_Inventory | `Localization.lua:3-8` 英文表，`10-15` deDE 块，`17` `ns.L = L` |
| A1 同上 | MarketLens_Scanner | `Localization.lua:3-54` 英文表，`56-105` deDE 块，`107` `ns.L = L` |
| B 三元选表 | MarketLens_Buyer | `Localization.lua:3` `local de`，`5-123` `ns.L = de and {德} or {英}` |
| C 德语默认 + 非deDE 英文 | MarketLens_Seller | `Localization.lua:3-37` 德语表，`39-75` 英文覆盖，`77` `ns.L = L` |
| C 同上 | MarketLens_Watch | `Localization.lua:3-48` 德语表，`50-97` 英文覆盖，`99` `ns.L = L` |
| D 内联三元 | MarketLens_Auctions | `Core.lua:3` `isGerman`，`4-30` L 表 |
| D 内联三元 | MarketLens_Crafting | `Core.lua:2` `isGerman`，`3-57` L 表（86 键，最大单表） |
| D 内联三元 | MarketLens_Deals | `Core.lua:4` `isGerman`，`5-165` L 表；`246-252` 品质表、`307` 市场值标签表 |
| D 内联三元 | MarketLens_Sales | `Core.lua:3` `isGerman`，`4-68` L 表；tooltip 硬编码 2 处 |
| D 内联三元（3 文件各自有表） | MarketLens_Analytics | `AnalyticsUI.lua:2-34`(53)、`LedgerUI.lua:3-28`(54)、`UI.lua:3-24`(32)；`de`/`isGerman` 变量 |
| E 混合 | MarketLens_Inventory | `Localization.lua`(4 键) 与 `UI.lua:3-14`(16 键) 两表独立、不共享 |

**关键坑**：`MarketLens_Inventory` 有两份互不共享的 L 表，必须都改；Seller/Watch 默认表是德语，
不能照搬 A1 的「英文默认 + 覆盖」写法；Analytics 三个文件各有一张表，不能只改一处。

## 三、改动点清单

### 3.1 主档与镜像（28 文件）

主档根目录 `wow_Locales_zhCN/MarketLens/<插件>/`：

| 插件 | 文件 | zhCN 接入 |
|---|---|---|
| MarketLens | `Localization.lua` | 英文表后插 `if zhCN then L.* = 中文 end`（72 键） |
| MarketLens | `Core.lua` | `Unknown realm` 硬编码扩三元 |
| MarketLens | `Settings.lua` | `Scan market value` 硬编码扩三元 |
| MarketLens | `Tooltip.lua` | `Scanner variants` 硬编码扩三元 |
| MarketLens_Buyer | `Localization.lua` | `ns.L = zh and {中} or de and {德} or {英}`（58 键） |
| MarketLens_Inventory | `Localization.lua` | 4 键 zhCN 块 |
| MarketLens_Inventory | `UI.lua` | 16 键内联表加 `isZh` 分支 |
| MarketLens_Scanner | `Localization.lua` | 44 键 zhCN 块 |
| MarketLens_Seller | `Localization.lua` | `if zhCN then L={中} elseif ~deDE then L={英} end`（33 键） |
| MarketLens_Watch | `Localization.lua` | 同上（44 键） |
| MarketLens_Auctions | `Core.lua` | 12 键内联表加 `isZh` 分支 |
| MarketLens_Crafting | `Core.lua` | 86 键内联表加 `isZh` 分支 |
| MarketLens_Deals | `Core.lua` | 79 键表 + 8 品质名 + 4 市场值标签 |
| MarketLens_Sales | `Core.lua` | 37 键表 + 2 处 tooltip 硬编码 |
| MarketLens_Analytics | `AnalyticsUI.lua` | 53 键表（`de` → `zh`） |
| MarketLens_Analytics | `LedgerUI.lua` | 54 键表 + 5 处 tooltip 硬编码 |
| MarketLens_Analytics | `UI.lua` | 32 键表 |

代表文件（每个插件一个）首行加版本头：
`-- <插件名> 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）`

### 3.2 TOC（11 文件）

在 `## Notes-deDE:` 行后插 `## Notes-zhCN: <中文说明>`；
在 `## Category-deDE:` 行后插 `## Category-zhCN: 拍卖`。
分类用词参照现网 `Auctionator.toc:21` / `Collectionator.toc:17` / `Journalator.toc:19` 的 `拍卖`。

### 3.3 工具登记

- `_tools/zhcn_sync.py` `ADDONS`：11 插件 × 28 条 `(项目路径, 镜像路径)`。
- `_tools/zhcn_check_versions.py` `HEADER_FILES`：11 个代表文件。
- `_tools/zhcn_diff_keys.py`：
  - 新增 `BARE_RE` / `extract_bare()`（`KEY = "值"` 裸键型，跳过注释行）。
  - `main()` 支持 `en_p = TOOLS_DIR.parent / cfg["enus"]`（enus 路径以 `wow_Locales_zhCN/` 开头时）。
  - `compare_dicts()` 新增 `keep` 参数（产品名同文键白名单）。
  - 登记 14 条表级条目，enUS 基准取 `MarketLens/_verify/*_enUS.lua`，zhCN 对照取 `*_zhCN.lua`。
- `wow_Locales_zhCN/MarketLens/_verify/`：28 个对照文件（14 表 × enUS/zhCN），由生成器产出。

## 四、译文口径

- 产品/模块名保留：`MarketLens`、`Scanner`、`Buyer`、`Deals`、`Analytics`、`Crafting`、`Companion`。
- 术语：`Auction House`=拍卖行、`Warband`=战团（词典 term 已确认）、`Warband Bank`=战团银行、
  `Market Value`=市场价值、`Smart Market`=智能市场、`Connected Realm`=连接服务器、
  `Commodity`=商品、`Buyout`=一口价、`Deposit`=押金、`Vendor`=商人、
  `Concentration`=专注、`Multicraft`=多重制造、`Resourcefulness`=足智多谋、`Ingenuity`=独具匠心、
  `Provenance`=溯源、`Ledger`=账本、`Watchlist`=关注列表、`Shopping List`=购物清单、
  `AH cut`=拍卖行手续费、`Flip`=倒卖、`Reagent`=材料、`Recipe`=配方。
- 占位符 `%s`/`%d`/`%.1f%%`、颜色码 `|cffff5555...|r`、`\n`、`/` 命令字面量原样保留。
- 刻意保留英文 11 键：`TITLE`/`INFO_TITLE`/`TAB`/`TAB_TITLE`/`COLUMN`（值含产品名），
  已登记 `diff_keys` 的 `keep`，非漏译。

## 五、生成与复现流程

生成器与数据文件在 `_temp/`（不入库，仅本次开发期使用）：
- `_ml_extract.py`：从 pristine 快照提取英文表 → `_ml_en.json`
- `_ml_zh_data.py`：译文主数据（14 张表 × 624 键）
- `_ml_pristine/`：28 个原始文件快照（只读）
- `_ml_generate.py`：读快照 + 译文，生成主档与镜像
- `_verify/` 对照文件由一次性脚本从 `_ml_en.json` + `_ml_zh_data.py` 生成

复现命令：
```bash
python _temp/_ml_generate.py                    # 重新生成主档 + 镜像
python _tools/zhcn_sync.py --plugin MarketLens ... # 复跑同步
python _tools/zhcn_check_versions.py --plugin MarketLens ...
python _tools/zhcn_diff_keys.py --addon "MarketLens/..." ...
```

上游更新后：先更新 `_ml_pristine/`，按新 enUS 复查 `_ml_zh_data.py` 增删键，
再跑生成器 + 同步。`_tools/zhcn_sync.py` 只同步已登记文件，新增文件需先补登记。

## 六、验证记录

| 项目 | 结果 |
|---|---|
| 英文 key 提取 | 624 键（14 表） |
| 译文覆盖 | 624/624，缺失 0 / 多余 0 |
| `zhcn_diff_keys.py`（14 表） | 全 0 缺失 / 0 多余 / 0 值相同（keep 白名单生效） |
| Lua 5.4 `load` 语法 | 17/17 通过 |
| lupa 模拟 enUS | 14 表零中文污染 |
| lupa 模拟 deDE | 14 表零中文污染 |
| lupa 模拟 zhCN | 14 表正确选中译文（产品名同文键除外） |
| `zhcn_sync.py` 复跑 | 28/28 EQUAL |
| `zhcn_check_versions.py` | 11/11 MATCH（1.7.1） |

## 七、进游戏验证清单（交用户执行）

1. `/reload` 后打开每个插件的设置页 / 主面板，确认标签、说明、按钮、下拉项为中文。
2. 主插件 `/marketlens status`、`/marketlens <ItemID>` 输出中文状态与用法。
3. 把鼠标悬停在带市场数据的物品上，确认 MarketLens tooltip 行中文（`24 小时`/`7 天`/`30 天`、平均买卖价、持有量）。
4. Scanner 打开拍卖行后点「立即更新」，确认步骤条、状态、错误提示中文。
5. Seller 在背包中选一个可拍卖物品，确认建议价、警告、分类下拉为中文。
6. Buyer 追踪一个专业配方，确认「追踪配方 / 配方与材料 / 加入清单」中文；创建/重命名/删除购物清单走中文弹窗。
7. Watch 关注一个物品并设目标价，确认「关注列表 / 目标价格 / 已达目标」中文。
8. Deals 应用筛选、保存搜索、查看「为什么显示这条」，确认中文说明与品质名。
9. Analytics 三个页签（概览 / 分析 / 账本）切换，确认统计卡、来源标签、账本事件类型中文。
10. Crafting 选一个配方，确认成本/利润/专注/加工段落与统计重置弹窗中文。
11. Sales / Auctions / Inventory 页签与列头中文。
12. 若客户端为英文或德文，确认界面仍显示原文（回归验证）。

## 八、踩坑记录

1. **A1 类 zhCN 块漏写 `if ... then` 包裹**：首版生成器只插了赋值行，导致 enUS 客户端也被中文覆盖。
   现象：lupa 模拟 enUS 时 MarketLens / Inventory 表内 72/4 键全中文。
   对策：`patch_a1()` 改为插入完整 `if GetLocale() == "zhCN" then ... end` 块；
   生成后必须用 lupa 模拟三种语言逐一验证选表，不能只看 Lua 语法。
2. **变量声明写法不统一**：`isGerman = GetLocale and GetLocale() == "deDE"` 与
   `isGerman=GetLocale and GetLocale()=="deDE"`（Crafting / Analytics）并存，
   `local L = ...` 与 `local L=...` 也并存。对策：生成器用多锚点候选 + 断言恰好命中一次。
3. **Inventory 双表**：`Localization.lua` 与 `UI.lua` 各有独立 L 表，`ns.L` 不共享。
   对策：两处都登记、都改，diff_keys 按两张表分别登记。
4. **diff_keys 无法解析裸键表**：原工具只认 `L["K"]=v` / `L.K=v`，MarketLens 是 `KEY = "v"`。
   对策：新增 `bare` 模式 + `_verify/` 对照文件，避免改动插件源码结构。
5. **刻意保留的产品名被判「未译」**：`TITLE = "MarketLens - Buyer"` 等 11 键同文。
   对策：diff_keys `compare_dicts()` 增加 `keep` 白名单参数，按表登记。
6. **Sales tooltip 的跨行三元**：`GameTooltip:AddLine(isGerman and "德" or "英", ...)` 跨两行，
   简单替换会留下重复德语段。对策：用整段（含 `GameTooltip:AddLine` 与缩进）做单次精确替换。
