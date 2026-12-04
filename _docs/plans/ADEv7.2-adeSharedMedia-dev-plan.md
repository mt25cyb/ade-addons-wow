# ADE v7.2 ade_SharedMedia 开发计划

> 制定：2026-12-04　状态：**v7-r002-b001 已落地，待进游戏验证**
> 铁律：一切基于真实代码与文档；禁止臆想 API；过程信息一律简体中文。

## 一、目标与边界

合并 ADE v6 的 `ade_FontPack`（v6-r007）与 `ade_MediaPack`（v6-r001-b001）为 v7.2 的 `ade_SharedMedia`，**只保留媒体包功能**：向 LibSharedMedia-3.0 注册字体/状态条/边框/背景/声音。

剔除的额外功能：
- FontPack：`FontEngine.lua`（改写暴雪原生字体）、`Settings.lua`（字体设置窗）、`FontCatalog.lua`（字体发现，服务修改功能）、存档 `ADEDB_FONTPACK`、`/fp` 命令、`Libs/Util.lua` + `Libs/Callbacks.lua`
- MediaPack：`StyleWigs.lua`/`StyleDBM.lua`（BigWigs/DBM 计时条皮肤）、`OptionalDeps`、顶层冗余 `background/border/sound/statusbar/textures`

## 二、材质外置结构（核心决策）

用户实证 `Interface\CustomMaterials` 可在游戏中读取，且 `C_UIFileAsset.IsKnownFile` 接受 known local loose file（`z-ref_wow-dev-doc/wow_API_wiki.gg/_3-5_API_changes_Patch1207.md:50`）。因此材质放**游戏目录**、不随插件打包：

```
Interface\CustomMaterials\ADE\
├── font\                                   ADE 自有字体 21（.ttf，174 MiB）
└── _3rd-party\
    ├── Blizzlike\{font,border,statusbar}\
    ├── ElvUI\{font,statusbar}\
    ├── Mono\font\
    ├── SharedMedia_TBD\statusbar\
    ├── ToriWhite\{font,sound,statusbar}\
    ├── Visitor\font\
    └── mMT\{font,background,border,sound,statusbar}\
```

共 670 个材质文件、约 242 MiB。目标路径：`F:\BlizzardGames\World of Warcraft\_retail_\Interface\CustomMaterials\ADE`。

## 三、代码结构

```
ade_SharedMedia/
├── ade_SharedMedia.toc          # 纯代码，无材质
├── Core.lua                     # LSM 初始化 + ns.Register + ADE 21 字体注册
├── Font_*.lua (6)               # 第三方字体注册（52）
├── Media_*.lua (5)              # 第三方媒体注册（597）
├── Libs/{LibStub,CallbackHandler,LibSharedMedia,Locale}
├── Locales/{enUS,zhCN,zhTW}.lua # 仅字体显示名 11 键（v6 原值保留）；无中文提示不走多语言
└── assets/ade_128.tga           # TOC 图标
```

- 命名空间 `ns = _G.ade_SharedMedia`；无 SavedVariables、无设置窗、无事件帧。
- `ns.Register(mediaType, name, path, mask)` 包装 `LSM:Register`（`LibSharedMedia-3.0.lua:242`）。字体带 `zhALL` 掩码（`Core.lua:203`），其它媒体不传。
- 路径常量：ADE 自有 `Interface\CustomMaterials\ADE\font\`；第三方 `Interface\CustomMaterials\ADE\_3rd-party\<来源>\...`。

## 四、v6 → v7.2 迁移映射

| v6 文件 | v7.2 文件 | 处理 |
|---|---|---|
| `ade_FontPack/Core.lua:202-247` | `Core.lua` | 保留注册入口 + 21 字体，路径改 CustomMaterials |
| `FontPack_{Blizzlike,ElvUI,mMT,Mono,ToriWhite,Visitor}.lua` | `Font_*.lua` | ROOT 加 `\font\`，注册逻辑不变 |
| `ade_MediaPack/Core.lua` | 并入 `Core.lua` | `ns.Register` 合并 |
| `MediaPack_{Blizzlike,ElvUI,mMT,TBD,ToriWhite}.lua` | `Media_*.lua` | ROOT 改 CustomMaterials，注册逻辑不变 |
| `Locales/*` | `Locales/*` | 保留 11 个字体显示名键，改用 `ns.Locale.Register`；`NO_CHINESE` 按用户要求改为 Core.lua 硬编码 `" (无中文)"`（媒体名跨客户端稳定），不做多语言 |
| `Libs/{LibStub,CallbackHandler,LibSharedMedia}` | 同名 | 原样复制 |
| `FontEngine/Settings/FontCatalog/Util/Callbacks/StyleWigs/StyleDBM` | — | 删除 |

## 五、验证（2026-12-04）

- 19 个 Lua 语法全通过；TOC 加载项零缺失。
- Lua 桩完整执行全部注册文件：**670 个注册零错误**，**670 条路径全部对应游戏目录实际文件**（与复制的 670 个材质一一对应）。
- 材质复制：670 文件、242 MiB 到 `F:\...\Interface\CustomMaterials\ADE`；7 个来源目录正确。
- 媒体 key 冲突检查：字体在 `MediaType.FONT` 表，其余在 `STATUSBAR/BORDER/BACKGROUND/SOUND` 表，LSM 按 `(mediatype, key)` 去重（`LibSharedMedia-3.0.lua:283`），两包同名前缀（如 `-mMT-`）不冲突。

## 六、进游戏验证清单

1. `/dump C_UIFileAsset.IsKnownFile("Interface\\CustomMaterials\\ADE\\font\\Genshin.ttf")` 返回 true。
2. 插件加载无 LSM 报错（若 `IsKnownFile` 对 CustomMaterials 字体返回 false，LSM 会报 `invalid font`）。
3. `/dump LibStub("LibSharedMedia-3.0"):List("font")` 含 73 个 ADE 字体（21 + 52）。
4. `List("statusbar")` / `List("sound")` / `List("border")` / `List("background")` 数量与预期一致（597 条媒体按类型分布）。
5. 在某个用 LSM 的插件（如 WeakAuras/Details）下拉里能看到 `-ade-` / `-mMT-` 等前缀的媒体并可正常显示/播放。

## 七、维护约束

- 材质不在插件包内，换机/重装游戏需单独拷贝 `Interface\CustomMaterials\ADE`。
- 插件版本更新只更新代码，不动材质。
- 新增媒体：在对应 `Font_*.lua`/`Media_*.lua` 加注册行，并把文件放进 CustomMaterials 对应目录，保持两边同步。
