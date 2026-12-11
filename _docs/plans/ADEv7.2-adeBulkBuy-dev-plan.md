# ADEv7.2 adeBulkBuy 开发计划

> 制定：2026-12-10　状态：**v7-r002-b001 已实施，待进游戏复验**
> 源：`z-ref_retail_Interface_AddOns/BuyEmAll/`（报错不可用，数量区外观来源）+ `z-ref_retail_Interface_AddOns/TKBulkBuy/`（**整体外观基线** + 核心算法）
> 目标：顶层独立目录 `adeBulkBuy/`，ADEv7.2 系列（v7-r002-b001），零外部依赖，内置 adeUtilKit 碎片，**必须多语言**。

## 〇、用户决策（2026-12-10，截图确认）
1. **整体外观以 TKBulkBuy 为基础**（大窗：物品图标+名称+价格、持有量、状态行、Buy/Cancel）。
2. **「- 数值 +」数量输入区改用 BuyEmAll 的外观**（金边黑底 MoneyFrame 条 + 左右箭头，替代 TKBulkBuy 的红方块 -/+ 与 InputBox）。
3. **必须支持多语言**（TKBulkBuy 原本全英文硬编码，BuyEmAll 有 9 语言——adeBulkBuy 用 ADEv7.2 `Locale.Register` 机制，至少 enUS/zhCN/zhTW，并保留 BuyEmAll 的其余语言译文）。
4. 本轮只更新计划，不实施。

## 一、BuyEmAll 报错根因（必须根治，不能照搬）
1. `BuyEmAll.lua:108` 全局 `GetItemFamily`、`:109` 全局 `GetItemInfo`——12.1.5 移除全局回退（`_docs/api/api-changes-overview-12.x.md:174,17`；wiki Patch1215 废弃清单）→ `C_Item.GetItemFamily`、`C_Item.GetItemInfo`。
2. `BuyEmAll.lua:267` 全局 `GetItemCount` → `C_Item.GetItemCount`（同表 :179）。
3. `BuyEmAll.toc:1` Interface 仅 `120000, 120001`，不含 120105 → 拒载。
- 次级风险：`:70-71` `C_TooltipInfo.GetItemByID` 的 `line.leftText=='Unique'` 未实证，实机核对。
- 已排除：`MerchantItemButton_OnModifiedClick`、`C_MerchantFrame.GetItemInfo`、`C_Item.*` 主路径、SetBackdrop/字体/secure 均无问题。

## 二、外观基线：TKBulkBuy 大窗（UI.lua:42-140 逐控件）
截图对应（大图）——按 TKBulkBuy 布局，纯 Lua `CreateFrame` 实现：
- 主 Frame `adeBulkBuyFrame`：TKBulkBuy 310×222（UI.lua:44-45）、DIALOG、Clamped、Mouse、`UISpecialFrames`（:57 Escape 关闭）。
- 顶部：物品图标 32×32（UI.lua:59-61,205）+ 物品名 GameFontNormal（:63-67,206）+ 单价「N silver N copper each」（:69-72,207-208）+ 持有量「You have N (N with your banks)」（:74-77,209-210）。
- **数量区（关键差异）**：TKBulkBuy 原为红色方块 `-`/`+`（:79-80,:88-89）+ InputBox（:81-87）+ Stack/Max（:90-93）。**本插件改为 BuyEmAll 数量条外观**（见第三节），Stack/Max 保留 TKBulkBuy 的 56×22 红底金字按钮。
- 复选框 upTo（:95-100）、总价行 `f.total`（:102-105）、限制原因 `f.note`（:107-110）、警示 `f.warning` 橙色（:112-116）。
- 底部 Buy/Cancel 90×22（:118-121），锚 BOTTOMLEFT/BOTTOMRIGHT（:266）。
- 价格用 `GetMoneyString` + `|T%s:0|t` 内联货币纹理（UI.lua:15-24）。
- 打开时锚商人按钮 BOTTOMLEFT→TOPLEFT,0,4（:212-217），不拖拽不持久化（同两源插件）。

## 三、数量区：BuyEmAll 外观（截图小图的金边黑底条）
用 BuyEmAll.xml:28-80 的 MoneyFrame 视觉重做 TKBulkBuy 的 `- [输入框] +` 段：
- 条体：`Interface\MoneyFrame\UI-MoneyFrame2` 纹理拉伸（BuyEmAll.xml:46-56，金边黑底圆角）+ Top/Bottom 贴图（:28-45）；宽约 204（BuyEmAll 货币框 :177-253），高约 24-33。
- 左箭头：16×16，`Arrow-Left-Up/Down/Disabled`（BuyEmAll.xml:84-103），替换 TKBulkBuy 红方块 minus；点击 `Step(-1)`。
- 右箭头：16×16，`Arrow-Right-*`（:104-123），替换 red plus；点击 `Step(1)`。
- 数字显示：FontString `GameFontHighlight` 右对齐（:72-80），显示 TKBulkBuy 的 `Amount()`（UI.lua:142-144）——**沿用 BuyEmAll 无 EditBox 的键盘输入**（Frame OnChar:547-575 / OnKeyDown:580-604，ENTER 确认 / ESC 关闭 / 方向键增减 / BACKSPACE 退位），叠加 BuyEmAll Stack 右键减（:520-537）。
- 该条 UI 元素归属：数量条 + 箭头 + 数字 FontString；Stack/Max 按钮仍按 TKBulkBuy 红色样式（外观基线的延续）。

## 四、核心算法基线（TKBulkBuy Core.lua，全部 C_* 合规）
- 取商人槽位 `BB:Info`（:27-63，`C_MerchantFrame.GetItemInfo`）、持有量 `BB:Owned`（:66-72，含战团银行）、目标量 `BB:ToReach`（:75-78）、容量 `BB:BagRoom`（:105-126，专业包/材料包）、上限 `BB:MaxBuyable`（:130-143）、拆单 `BB:Chunks`（:160-169）、按 itemID 重定位 `BB:FindIndex`（:183-188）、0.3s 循环下单 `BB:Step`（:199-214）、错误/关商人停单（:242-249）。
- 保留 BuyEmAll 独有分支：替代货币/货币买货币（BuyEmAll.lua:179-186,247-307）、Unique 限购（:65-78,215-216）、大额 StaticPopup 确认（:10-28,487-490）。
- **清除 TKBulkBuy 残留 fallback**：`Core.lua:20/67` 的 `or GetItemCount` 删除，统一 `C_Item.GetItemCount`。

## 五、多语言（用户明确要求）
- 机制：ADEv7.2 `Locale.Register(locale, entries)` + `Locale.Pick()`（`!adeUtilKit/Locale.lua`；TOC 顺序 `Libs\embeds.xml` → `Locales\*` → `InitDB.lua`）。
- 语言集：**enUS / zhCN / zhTW 必有**（TKBulkBuy 无本地化，需全新建）；BuyEmAll 另有 deDE/esES/frFR/koKR/ptBR/ruRU——复制其译文（`localisation/*.lua:4-15`，10 键）补入，实现 9 语言。
- 键来源：BuyEmAll 10 键（MAX/STACK/CONFIRM/STACK_PURCH/STACK_SIZE/PARTIAL/MAX_PURCH/FIT/AFFORD/AVAILABLE）+ TKBulkBuy 硬编码文案转键（物品名标题格式、单价、持有量含银行、买到此数量、总价/进度/限制原因/警示、Buy/Cancel、tooltip 提示、命令帮助、订单错误文案）。
- 全部用户可见字符串走 `L[...]`，源码零硬编码英文（TKBulkBuy 原 UI.lua:100,207-210,335、Core.lua:91-98 等必须全部包键）。
- 术语：按工作区词典库与暴雪官方术语（金币/银币/铜币、背包/战团银行、商人、整组）。

## 六、ADEv7.2 结构
```
adeBulkBuy/
  adeBulkBuy.toc             Interface 120105 / Version v7-r002-b001 / Author ADE 阿德
                             IconTexture 自备 ade_128 / SavedVariables ADEDB_BULKBUY
  Libs/embeds.xml            Locale + MergeDefaults + Metadata + IconTexture（按需）
  Locales/{enUS,zhCN,zhTW,deDE,esES,frFR,koKR,ptBR,ruRU}.lua
  InitDB.lua                 DEFAULTS.settings = { last={}, hint=true, upTo=false, confirm=true, ... }
  Core.lua                   命名空间/存档/订单算法/slash（TKBulkBuy Core + BuyEmAll 分支）
  UI.lua                     TKBulkBuy 大窗布局 + BuyEmAll 数量条（纯 Lua CreateFrame）
  README.md / CHANGELOG.md
```
- 存档 `ADEDB_BULKBUY.settings.*`（新插件无旧档，不迁移）。
- 本体是锚商人按钮的购买窗，非设置窗；设置仅 slash 开关（`/adebulkbuy hint|confirm`），无需 S.Window.Create。
- 图标：自备 `wow-textures/ade_128.tga` 放插件根目录，TOC 用 `Interface\AddOns\adeBulkBuy\ade_128`。
- 绘制后端：窗口主体用 WHITE8x8 + 四条 1px 边（项目规则 §5.4）；TKBulkBuy 原 `BackdropTemplate`+Tooltip 边框贴图、BuyEmAll 的 MoneyFrame 金边贴图属视觉核心，作为纹理层保留，边框按规则实现。

## 七、实施顺序（待确认后执行）
1. 目录骨架、TOC/embeds/本地化(9 语言)/InitDB/Core 存档层。
2. UI.lua：TKBulkBuy 大窗逐控件重建 + BuyEmAll 数量条替换 `- 数值 +` 段。
3. Core.lua：TKBulkBuy 订单算法（C_*）+ BuyEmAll 替代货币/Unique/确认分支，接 UI。
4. 9 语言全译与键齐平校验。
5. 四件套版本同步；Lua 5.1 语法 + 多语言键齐平 + 废弃 API 零命中。

## 八、进游戏验证清单（不臆造已验证）
- shift+左键商人物品弹大窗、数量条箭头/键盘输入/Stack 左加右键减/Max、Enter 购买/Esc 关闭。
- 金币与替代货币、Unique 物品、战团银行计数、高花费确认、买满自动停单、商人关闭停单。
- 9 语言切换（重点 zhCN/zhTW）、`/adebulkbuy` 命令。

---
## 更新记录
- 2026-12-10 初版（BuyEmAll 外观基线）。
- 2026-12-10 按两张截图与用户决策改为：**TKBulkBuy 大窗外貌 + BuyEmAll 数量条 + 必须多语言**；算法基线改为 TKBulkBuy（12.x 合规），BuyEmAll 仅提供独有分支与 9 语言译文。

## 实施记录（v7-r002-b001，2026-12-10）
- 顶层 adeBulkBuy/：TOC（Interface 120105 / Author ADE 阿德 / IconTexture ade_128 / SavedVariables ADEDB_BULKBUY）；内置 4 个 adeUtilKit 碎片 + embeds。
- 3 语言 Locale.Register（46 键，zhCN/zhTW 全译；CONFIRM 换行须写成 \n 字面转义，禁止真实换行）；InitDB settings.{last,hint,upTo,confirm}。
- Core：移植 TKBulkBuy 订单算法（C_* 全部合规，删 GetItemCount fallback），A.L 文案键，slash /adebulkbuy hint。
- UI：TKBulkBuy 大窗（310×222，物品图标/名称/价格/持有量/状态行/Buy Cancel），数量区换 BuyEmAll 金边 MoneyFrame 条 + 左右箭头 + 数字 FontString，键盘走可见 bar；BackdropTemplate 改 WHITE8x8+1px 边。
- 四件套版本 v7-r002-b001；全量 Lua 语法通过。进游戏验证清单见第七节。
