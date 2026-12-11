# ADE v7.2 — adeBagPack 移植开发计划

> 版本：`v7-r002-b001`。基线：v6.5-r001-a21（`_backup/ADEv6-2026-12-01/adeBagPack/`，只读源）。
> 依据：`_docs/ADE-v7.2-CodeStyle-Convention.md`、`!adeUtilKit/` 碎片库、已落地样板 `adeTimePanel/`、`adeMacroAssistant/`。

## 一、移植决策（用户 2026-12-07 确认）

1. 存档结构对齐 v7.2（`ADEDB_BACKPACK.settings.*`），**不考虑旧档迁移**。
2. 小地图 radius 对齐 v7.2（固定半径，去掉 v6 的 `minimap.radius` 选项）。
3. `Function/OptionsStub.lua` 对齐 v7.2（不新写，设置窗走 `S.Window.Create`）。
4. 战团银行存入方向**保持禁用**：查证 12.x 原生只有 `C_Bank.AutoDepositItemsIntoBank` 批量黑盒（`BankDocumentation.lua:20-28`），无逐件精确存入 API，与 Pack 的逐件迁移语义不符（与 v6 `Pack.lua:25-33` 注释一致）。

## 二、v6 → v7.2 映射

| v6（ade_UIKit） | v7.2（adeUtilKit 碎片） |
|---|---|
| `GetAddonMeta` | `C_AddOns.GetAddOnMetadata` 直接调用 |
| `DB.MergeDefaults` | `MergeDefaults.lua`（`ns.MergeDefaults`） |
| `DB.DeepCopy` | **新增** `Function/DeepCopy.lua`（`ns.DeepCopy`） |
| `RegisterTab` / `RegisterOptionsStub` | `SettingsUI/Window.lua` 的 `S.Window.Create(spec)` 多页 |
| `IsAddOnLoaded` | 原生 `C_AddOns.IsAddOnLoaded` |
| `CreateMinimapButton` | `MinimapButton.lua` + `Function/IconTexture.lua` + `Function/MinimapOrbit.lua` |
| `ShowContextMenu` | `Function/ContextMenu.lua`（`ns.ContextMenu.Show`） |
| `WindowName` / `Internal.Geometry` | `ABP.GetSettingsFrame()` + v7 几何常量 |
| `Widget/ListRow`（438 行） | **新增** `Widgets/List.lua`（`S.ListRow`），含跨页行池 spec 同步修复 |

## 三、新增库碎片（已回填顶层 `!adeUtilKit/`）

- `Function/DeepCopy.lua`：递归深拷贝（`ns.DeepCopy(t)`）。
- `Widgets/List.lua`：list 行工厂（拖入物品/法术、唯一去重、四向排序按钮、拖动排序、斑马纹、跨页行池 spec 动态同步），从 v6 `ade_UIKit/Widget/ListRow.lua` 438 行移植。

顶层副本绑定 `ADE_TimePanel`，宿主副本绑定 `adeBagPack`（公约要求保留各副本 ns 绑定差异）。

## 四、改动清单

1. 顶层新建 `adeBagPack/`（23 文件从只读备份拷贝）。
2. `Libs/embeds.xml`：23 个碎片逐行按依赖序加载（常量→状态→布局原语→控件工厂→组合布局）。
3. `.toc`：`Interface 120105`/`Author ADE 阿德`/`Version v7-r002-b001`/去 `Dependencies`/`Libs\embeds.xml` 首行业务加载。
4. `Locales/`：三语改 `ns.Locale.Register`，修复 v6 遗留的 `TRANSFER_BAG2BANK` 粘连语法错误，补 `MENU_CLOSE` 与 List 的 `BOF_*` 键（各 133 键）。
5. `InitDB.lua`：`settings.*` 结构、radius→minimapAngle、`ns.L = ns.Locale.Pick()`。
6. `Core.lua`：去 UIKit 取库、元数据走 `C_AddOns`、存档装配改 `MergeDefaults`/`DeepCopy`、删旧档迁移链、加 `ContextMenuCloseLabel`。
7. `Options.lua`：`S.Window.Create` 四页（pack/sort/interface/external），16 键映射，list 走新 `S.ListRow`，`S.Apply` 挂 `AfterSet` 即时生效。
8. `Minimap.lua`：`MinimapButton.Create` + db 代理（metatable 读写透传真实存档，避免覆盖拖动脚本）。
9. `UI/RuleDialog.lua`：遮罩按 v7 几何、菜单走 `ABP.ContextMenu`。
10. `Extra/Bagnon.lua`：右键菜单走 `ABP.ContextMenu`。
11. 业务模块 `Modules/*`、`Extra/*`、`External.lua`、`Debug.lua` 逻辑保留。

## 五、验证

- 43 个 Lua 语法检查通过（luaparser）。
- 全仓旧框架代码符号（GetBlizzOptionsFrame/ResolveBOFNamespace/BOF_LIBS/UIKit./ADE.Create/ade_Commons/db.profile）零命中。
- TOC 20 个 Lua、embeds 23 个碎片全部存在；加载桩 42/43 通过（唯一 Config.lua 桩缺 `C_Item.GetItemSubClassInfo` 返回值，非代码问题）。

## 六、进游戏验证清单（未执行，不臆造）

1. 加载无报错；`/adebp` 打开设置窗，四页签切换正常。
2. 分类顺序两个 list：按钮排序、拖入物品、RuleDialog 弹窗、与排序即时生效。
3. 小地图按钮显示/拖动角度持久化/右键菜单。
4. 整理背包/银行/战团银行（存入方向禁用）、材料袋；原生按钮接管与自建按钮。
5. Baganator / Bagnon 集成（若已安装）。
6. 存档 `ADEDB_BACKPACK.settings.*` 写入与重载保持。

## 七、版本记录

### v7-r002-b001（2026-12-07）
- 从 v6.5-r001-a21 移植到 v7.2 碎片化库体系；新增 DeepCopy/List 两个碎片并回填顶层；存档对齐 settings.* 不迁移；战团存入保持禁用。

## 八、修复记录

### 分类顺序清单空白（2026-12-07）
- 现象：设置页「排序」页签的分类顺序两个 list 清单看不见（只有标题/说明/按钮）。
- 根因：`Widgets/List.lua` 的 `S.ListRow` 工厂调 `list:Init(option, nil)`，但 `ListRowMixin:Init` 读 `element.Option`（`:271`），传参缺 `.Option` 包装 → `:273` 早退，Spec/View/DataProvider 全未初始化。
- 修复：`list:Init({ Option = option }, nil)`；宿主副本与顶层 `!adeUtilKit/Widgets/List.lua` 双向同步。
- 验证：加载桩确认 Spec/View/DataProvider 均建立；43 Lua 语法通过。

### 分类顺序清单 L nil 报错（2026-12-07，二次修复）
- 现象：修复 Init 传参后，切到「排序」页报错 `List.lua:121: attempt to index upvalue 'L' (a nil value)`，整个排序页空白。
- 根因：`Widgets/List.lua:36` 的 `local L = ns.L` 在加载期捕获，但 TOC 顺序是 `embeds.xml → Locales → InitDB`，List.lua 加载时 `ns.L` 尚未由 `Locale.Pick()` 设置，故 L 恒 nil；Init 不再早退后走到 `:121` 访问 `L.BOF_LIST_DELETE` 即报错。
- 修复：改为运行时懒取 `local function Loc(key) return ns.L and ns.L[key] or key end`，6 处 `L.BOF_*` 改为 `Loc("BOF_*")`；宿主副本与顶层 `!adeUtilKit/Widgets/List.lua` 双向同步。
- 验证：按真实加载顺序桩（加载期 ns.L=nil，运行时才设）确认 Spec/View/DataProvider 均建立且无报错；两份副本各 6 处 Loc 调用、无加载期捕获；43 Lua 语法通过。

### 设置页分页调整（2026-12-07）
- 「界面」页的 3 项（显示整理消息 / 消息输出位置 / 显示小地图图标）移入「整理」页；删除「小地图按钮位置」项（连同 BuildInterfacePage 与 interface 页签，现 3 页：pack/sort/external）。
- 「整理」页改名「综合」（GROUP_PACK 三语）；LABEL_MINIMAP_HIDE 文案改为「显示小地图图标」，因存档键为 minimap.hide（语义相反），用 toggle 的 get/set 反转读写（get = not ReadPath，set = WritePath(not v) + AfterSet）。
- 验证：43 Lua 语法通过、三语 139 键齐平、页签 3 个、无 minimapAngle 残留。


## 2026-12-08 小地图图标选项统一

文案统一为「显示小地图图标 / Show Minimap Icon / 顯示小地圖圖示」，功能统一为勾选=显示。adeStatPlus 的 minimap.hide 存档键加 get/set 反转；adeMinimapPlus 补缺失开关并新增本地化键 LABEL_MINIMAP_ICON。版本 v7-r002-b002。

## 2026-12-08 滑动条值编辑框字号

Widgets/Range.lua 值编辑框由 NumberFont_Shadow_Small（12px ARIALN+阴影）改为 SetFont("Fonts\ARIALN.TTF", 10, "OUTLINE")，字号 12→10（用户选小两号）。SetFont 不支持阴影，改用 OUTLINE。主库 !adeUtilKit 与 6 个内嵌副本共 7 份同步。版本 v7-r002-b003。
