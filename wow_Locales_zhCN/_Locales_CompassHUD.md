# CompassHUD 本地化维护

> 类型：E 类源码级自建多语言改造；基准 CompassHUD 2.1.1。
> 修改位置明细见 [`_Locales_CompassHUD-Modification-Locations.md`](_Locales_CompassHUD-Modification-Locations.md)。

## 背景与路线

CompassHUD 全部界面文案（设置界面 / 屏幕显示 / 弹窗 / 语音 / LDB / 键位）为硬编码英文，无任何多语言机制。

1. **D 类外挂劫持补丁（已废弃）**：运行时劫持 `SetText` 做整串替换。实测只命中小地图图标 tooltip，AceConfig-3.0 + AceGUI-3.0 运行时构建的设置界面大量文本无法静态枚举劫持；外挂产物已全部删除。
2. **E 类源码级自建多语言（最终路线）**：把硬编码文本包成 `L["<英文原文>"]`（英文原文即 key），配全局语言表 + 缺键回退。

## 机制

1. 全局语言表 `CompassHUDLocale`（`Locales/enUS.lua` 头部）：
   ```lua
   _G.CompassHUDLocale = setmetatable({}, {
       __index = function(_, key) return key end,
   })
   ```
   任何语种缺失 key 时返回 key 本身（英文原文），英文零维护。
2. `Locales/enUS.lua` 只建全局表与回退机制，不登记词条；上游措辞变更导致旧 key 失效时，可在此登记 `CompassHUDLocale["<旧原文>"] = "<新文本>"` 做桥接。
3. 中文词条主档：`CompassHUD_zhCN.lua`，`local L = CompassHUDLocale` 后逐条登记，共 **520 条**（507 静态 + 13 条含 `%s` 模板，调用点以 `:format(...)` 填充）。key 逐字对齐源码字面量（含颜色码 / `\n` / 尾随空格 / 原拼写错误）。
4. 共享环境注入（`Init.lua`）：CompassHUD 本体文件跑在 `Addon.env`（`setmetatable(..., {__index = _G})`）。`Init.lua` 建 env 后执行 `Addon.env.L = CompassHUDLocale`，此后所有本体文件直接引用 `L`。
   - 前提是文件自己执行了 `setfenv(1, Addon.env)`；本体 14 个文件均满足。
   - 唯一例外 `databroker.lua` 无 setfenv（主块跑在全局环境），须先 `local L = CompassHUDLocale`；否则报 `attempt to index global 'L' (a nil value)`。
   - `Init.lua` 自身也不在共享环境内，文件内直接用 `CompassHUDLocale[...]`。
5. Profiles 页（AceDBOptions）：**不修改第三方库**。`Libs\AceDBOptions-3.0` 自带完整 zhCN 语言块（`GetLocale()=="zhCN"` 分发，20/20 与基准表齐平），中文客户端下 Profiles 页由库自行翻译；Bliz 选项树入口显示名走本体的 `L["Profiles"]`（译值「配置文件」对齐库用词）。

## 加载时序

`CompassHUD.toc` 中 **Locales 两文件必须位于 `Libs\libs.xml` 之前**：

```
Locales\enUS.lua
Locales\zhCN.lua

Libs\libs.xml
```

两个语言文件均须在 `Init.lua`（建立共享环境）之前加载；enUS 必须是第一个 Lua 文件（先建 `CompassHUDLocale` 全局表，zhCN 随后覆盖词条）。

## 成果清单

```text
wow_Locales_zhCN/
├── CompassHUD_zhCN.lua             ← zhCN 词条主档（520 条，唯一权威）
└── CompassHUD/                              ← 项目成果 = 插件目录镜像（可整目录覆盖）
    ├── CompassHUD.toc
    ├── Init.lua / Data.lua / EditMode.lua / Options.lua / Looks.lua
    ├── Speech.lua / Util.lua / API.lua / databroker.lua
    ├── Markers\  (Gathering / HandyNotes / POI / Questie / Supertracker / TomTom)
    └── Locales\  (enUS.lua = 全局表+回退说明 / zhCN.lua ← 主档同步副本)
_tools/CompassHUD_zhCN_Locations-apply.ps1   ← 一键应用脚本
```

⚠ 主档唯一权威：`CompassHUD\Locales\zhCN.lua` 是主档的同步副本；改词条只改根主档，勿直接改成果目录内的副本。

词条引用规模：`Options.lua` 478、`Looks.lua` 70、其余合计 59，共约 607 处引用，对应主档 520 条。

## 重装 / 更新

### 同版本重装（2.1.1）

```powershell
powershell -ExecutionPolicy Bypass -File "_tools\CompassHUD_zhCN_Locations-apply.ps1"
```

脚本会核对插件目录与版本基线 → 用词条主档刷新成果目录 `Locales\zhCN.lua` → 覆盖成果目录全部文件到插件目录 → 哨兵行核验（`Init.lua` 含 `Addon.env.L = CompassHUDLocale`）。也可手动整目录覆盖 `wow_Locales_zhCN\CompassHUD\`。

### 上游更新到新版本

1. 脚本会因版本不符拒绝执行（需 `-Force` 才放行），防止旧成果直接覆盖新上游。
2. 先 diff 上游新版与成果目录基准：
   ```powershell
   git diff --no-index --stat "wow_Locales_zhCN/CompassHUD" "z-ref_retail_Interface_AddOns/CompassHUD"
   ```
3. 按 [`_Locales_CompassHUD-Modification-Locations.md`](_Locales_CompassHUD-Modification-Locations.md) 逐文件对照：措辞变了更新主档 key（旧 key 可在 enUS.lua 桥接）；新增文本补包裹 + 补词条；删除文本清理死词条。
4. 更新成果目录受影响文件与版本基线，再跑脚本加 `-Force`。

### 只改词条

只改 `wow_Locales_zhCN/CompassHUD_zhCN.lua`，重跑脚本即可；不要直接改成果目录或插件目录里的 `Locales\zhCN.lua`。

## 不译清单

- 内部存档键（options 表 key、SavedVariables 值 key——译了丢存档）。
- `poiTypeEnum` / Enum 枚举值；`pointerTextures` / `texturePresets` 查找键（只译显示名）。
- LSM 媒体名；方向字母 N/E/S/W（字体无中文字形）；`AddToBlizOptions` 路径键。

## 已知局限

- `print` 类聊天消息中嵌的运行时内部值仍为英文。
- 方向字母、LSM 媒体名、存档键等见上节。

## 实机验证清单

1. 设置界面各页（主选项 / 小地图追踪 / Supertracker / 外观 / 语音播报 / 键位）全中文。
2. 外观预设：试用（trying 后缀）、导入校验错误消息、导出/分享窗口。
3. Bliz 选项树三个入口显示中文且路径正常。
4. Profiles 页整页中文（AceDBOptions 自带 zhCN 块自译；Bliz 选项树入口显示「配置文件」，走本体 `L["Profiles"]`）。
5. 语音播报：名称与距离片段（「，」/「米/码」）。
6. 键位绑定：Supertrack 条目中文且按键功能正常。
7. Questie / HandyNotes / TomTom 标记：类型标签与标题中文、无报错。
8. 标记源容错：停用某源后聊天 print 报错消息中文。
9. 英文客户端回归（可选）：`__index` 回退显示英文原文，无 key 串泄漏。
10. 重载持久化：设置改动后 `/reload` 不丢失（确认没有误译存档键）。
