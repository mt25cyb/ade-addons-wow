# MyCrafting 简体中文本地化开发说明（E 类源码级改造）

基线版本：**1.3.0**（TOC `## Version: 1.3.0`）
完成日期：2026-12-01
类型：**E 类源码级自建多语言改造**（同 `CompassHUD`/`BattlePetBreedID`/`RecipeRecorder` 先例）

## 一、为什么是 E 类而不是 D 类外挂补丁

盘点结论（真实源码证据）：

- **无任何本地化机制**：全目录 `GetLocale` / `L[` / `LibStub` / `AceLocale` 零命中，无语言文件、无 `Locales/` 目录。
- **文案走四种通道**：`SetText`（按钮/文本）、`GameTooltip:AddLine`/`AddDoubleLine`/`SetText`（tooltip）、
  `DEFAULT_CHAT_FRAME:AddMessage`（聊天命令/状态反馈）、`OPTION_DEFS` 数据表（`label`/`tip`）。
  D 类外挂只劫持 `SetText`，其余三种通道覆盖不到。
- **约 67 条是运行时拼接模板**（`string.format` / `..`），整串劫持无法精确匹配。
- **14 个具名 frame 分散在多个注入函数**（`MyCraftingEventFrame`/`MyCraftingSidePanel`/
  `MyCraftingQueueButton`/`MyCraftingOptionsFrame`/`MyCraftingAHScanBtn` 等），无统一劫持锚点。
- 无 AceGUI，但「多输出通道 + 动态模板」与踩坑 #17 情形同类，外挂补丁注定半覆盖。

## 二、改造方案

### 2.1 语言表（Locale.lua，TOC 首位加载）

```lua
local ADDON_NAME, NS = ...
local L = {}
local ZH = { ["英文原文"] = "中文译文", ... }
local zhCN = (GetLocale and GetLocale()) == "zhCN"
setmetatable(L, {
    __index = function(_, key)
        if zhCN then return ZH[key] or key end
        return key
    end,
})
NS.L = L
```

- key = **英文原文逐字对齐**（含颜色码 `|c..|r`、占位符 `%s`/`%d`），不另行发明键名。
- zhCN 命中返回中文；enUS/deDE/缺键一律返回 key 原文 → **英文客户端零感知**。
- `GetLocale` 依据：`z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md:5549`。
- 8 个源文件均为 `local ADDON_NAME, NS = ...`、无 `setfenv`，故各文件顶部
  `local L = NS.L` 可直接取用（无踩坑 #18 风险）。

### 2.2 包裹范围

| 文件 | 包裹处数 | 通道 |
|---|---:|---|
| `UI.lua` | 87 | SetText / AddLine / AddDoubleLine / 按钮 / tooltip |
| `Options.lua` | 26 | OPTION_DEFS 的 `label`/`tip` + 按钮 + 面板 |
| `Core.lua` | 26 | AddMessage（命令帮助 10 条 + 状态反馈） |
| `AuctionDB.lua` | 19 | 按钮 / tooltip / AddMessage |
| `Queue.lua` | 17 | AddMessage / 购物清单文本 |
| `GatheringDB.lua` | 6 | tooltip 动态模板 |
| `Compat.lua` | 2 | `Unknown Recipe` / `Recipe` 默认值 |
| `VendorDB.lua` | 0 | 纯数据表（物品名数据不译） |
| **合计** | **183 处 / 166 个唯一 key** | |

`MyCrafting.toc` 仅在首位插入 `Locale.lua` 加载行；按用户裁决**不追加** `Notes-zhCN` / `Category-zhCN`。

### 2.3 不译清单

- 物品名数据表（`VendorDB.lua` 的 `VENDOR_REAGENTS`、采集节点 `displayName`）——游戏数据，非插件文案。
- 产品名 `MyCrafting`、第三方名 `Skillet`、命令字面量 `/mc`、频道 `SELF`/`RAID`/`PARTY`、
  来源标识 `"Vendor"`（逻辑比较用，`source == "Vendor"`）——保持英文，避免破坏逻辑。
- 纯格式骨架：`"%dx %s"`、`"%s — %s"` 等无英文词者不包。
- `CHANGES.txt` 为开发变更记录，不在游戏内显示，不译。

## 三、目录结构

```
wow_Locales_zhCN/MyCrafting/
├── MyCrafting/                          # 成果插件（可整目录覆盖 AddOns）
│   ├── Locale.lua                       # 生成的语言表（勿手工改）
│   ├── Compat.lua / VendorDB.lua / GatheringDB.lua / AuctionDB.lua
│   ├── Queue.lua / UI.lua / Options.lua / Core.lua
│   └── MyCrafting.toc                   # 首位加载 Locale.lua
├── _Locales_MyCrafting_zhCN.lua         # 中英对照词条主档（唯一权威，166 条）
├── _Locales_MyCrafting_zhCN_Development-Notes.md   # 本文件
└── _tools/
    ├── _mc_zh_data.py                   # 译文数据（被 build 读取）
    ├── _mc_build.py                     # 幂等构建
    ├── _mc_verify.py                    # 校验
    └── _pristine/                       # 原始 8 Lua + TOC 快照（只读）
```

## 四、重新应用（插件重装/更新后）

E 类产物**不登记** `zhcn_sync` / `check_versions` / `diff_keys`。重装或上游更新后：

```bash
# 1. 若上游版本升级，先用新源码刷新 _tools/_pristine/ 快照（只读源来自镜像）
#    并按新 enUS 对照 _mc_zh_data.py 增删词条

# 2. 重建成果目录并覆盖镜像
python wow_Locales_zhCN/MyCrafting/_tools/_mc_build.py --apply-mirror

# 3. 校验
python wow_Locales_zhCN/MyCrafting/_tools/_mc_verify.py
```

若只需刷新成果目录不碰镜像，去掉 `--apply-mirror`。

## 五、校验结果（2026-12-01）

| 项目 | 结果 |
|---|---|
| 词条 key 命中原始源码 | 166/166，缺失 0 |
| 占位符一致 | 0 处不一致 |
| Lua 语法（Lua 5.4 `load`） | 9/9 通过 |
| `local L = NS.L` 声明顺序 | 7 个含 L 引用文件全部先声明后使用 |
| 用户可见英文残留 | 0 |
| 选表模拟（zhCN/enUS/deDE） | zhCN 中文、其余原文，符合预期 |
| 构建幂等 / 镜像一致 | 复跑 EQUAL，镜像 10/10 一致 |

## 六、进游戏验证清单（交用户执行）

1. `/reload` 后打开专业窗口，确认侧栏标题「（拖动）」、三个页签「队列／购物／利润」、按钮「配置／清空／分享到聊天／向商人购买」为中文。
2. 选中一个配方：确认利润框四行（制造成本／商人／拍卖行／耗时）中文；悬停查看「制造总成本／商人出售／拍卖行利润」tooltip 中文。
3. 悬停技能难度条：确认「橙／黄／绿／灰」四档说明与「转灰等级」中文。
4. 点击「+ 队列」注入按钮：确认 tooltip「加入制造队列」与聊天反馈中文。
5. 打开 `/mc` 命令帮助：确认 10 条命令说明全中文；逐条执行确认状态反馈中文。
6. 打开 `/mc config`：确认 9 组选项标签与说明、按钮「重置位置／清空队列／关闭」中文。
7. 打开拍卖行：确认「扫描材料价格」按钮与「商人利润」按钮 tooltip 中文；扫描过程聊天输出中文。
8. 采集草药／挖矿悬停节点：确认采集 tooltip 的「过低／橙／黄／绿／灰」与「转灰」说明中文。
9. 队列执行：确认「队列执行已开始／暂停／继续／已完成」与死亡／战斗暂停提示中文。
10. 英文客户端回归：如可切换 enUS，确认界面显示英文原文且无报错。

## 七、踩坑与经验

1. **先判类型再动手**：初看是「硬编码英文」易误选 D 类外挂，但聊天 `AddMessage` 与 tooltip `AddLine`
   不在 `SetText` 劫持范围，必须 E 类。决策前先枚举全部输出通道。
2. **短 key 包裹要查比较上下文**：`AH`/`Recipe`/`reagents` 等短词需确认未用于 `==` 比较；
   `"Vendor"` 因 `source == "Vendor"` 逻辑比较刻意排除，避免翻译后逻辑失效。
3. **占位符必须逐字对齐**：`100%%` 在 Lua `string.format` 中表示字面 `%`，译文必须保留 `%%`，
   否则 `string.format` 报「invalid option」。构建前用正则比对两侧占位符集合。
4. **颜色码不可丢**：`|cffff8040` 等前缀与 `|r` 全部原样保留，仅译其后的可见文字与标点（半角冒号→全角）。
5. **加载顺序**：`Locale.lua` 必须排 TOC 首位；各文件顶部 `local L = NS.L` 必须早于首个 `L[` 引用，
   校验脚本已做静态顺序检查。
