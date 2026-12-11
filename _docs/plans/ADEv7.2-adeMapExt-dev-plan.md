# ADEv7.2 adeMapExt 开发计划

> 制定：2026-12-09　状态：**v7-r002-b001 移植完成，待进游戏复验**
> 源：_backup/ADEv6-2026-12-01/adeMapExt/（v6.5-r004，硬依赖 ade_UIKit）
> 目标：顶层独立目录 adeMapExt/，ADEv7.2 系列，内置 adeUtilKit 碎片，零外部依赖。

## 〇、用户已拍板决策（2026-12-09）
1. 目录与命名空间：顶层 `adeMapExt/`，保留全局 `adeMapExt`，存档键改 **`ADEDB_MAPEXT`**。
2. 存档结构：扁平 gw* → `db.settings.{panel,appearance,behavior}` 分组，迁移旧键。
3. 设置页：内置 adeUtilKit 碎片，`S.Window.Create` 原生自绘（不恢复 ade_UIKit）。
4. 视觉：**全面套用 v7.2**——强调色 #EEE4AE、图标自备 ade_128.tga、配色 v7.2 基线；BackdropTemplate 改 WHITE8x8 + 1px 边。

## 一、功能范围（源自 v6，零功能损失）
- 地理监视面板 `adeMapExtGeoPanel`：7 行（phase/mapName/map/worldMapName/worldmap/instance/zone），single/double 样式、上/下增长、拖动/锁定/位置持久化、详细 tooltip、右键菜单。
- 世界地图信息面板 `adeMapExtMapInfoPanel`：3 cell（phase/map/worldmap）锚到 WorldMapFrame.ScrollContainer。
- 数据源：C_Map.*、GUID 解析、GetInstanceInfo/IsInInstance、zone text、WorldMapFrame:GetMapID。
- 命令：`/mapgeo`（保留 v6 的 `/adegeo` 别名）。
- secret-safe：issecretvalue / issecrettable / pcall 保留。

## 二、存档映射（gw* → settings.*）
| 新路径 | 旧键 | 默认 |
|---|---|---|
| settings.panel.showPhase | gwShowPhase | true |
| settings.panel.useHexadecimal | gwUseHexadecimal | false |
| settings.panel.showMap | gwShowMap | true |
| settings.panel.showWorldMap | gwShowWorldMap | true |
| settings.panel.showInstance | gwShowInstance | true |
| settings.panel.showZone | gwShowZone | true |
| settings.panel.showPanel | gwShowPanel | true |
| settings.panel.worldMapPanel | gwWorldMapPanel | false |
| settings.panel.worldMapPosition | gwWorldMapPosition | "bottom" |
| settings.panel.worldMapOffsetTop | gwWorldMapOffsetTop | 2 |
| settings.panel.worldMapOffsetBottom | gwWorldMapOffsetBottom | -4 |
| settings.appearance.style | style | "double" |
| settings.appearance.mapNameMode | gwMapNameMode | "inline" |
| settings.appearance.panelWidth | gwPanelWidth | 240 |
| settings.appearance.fontSize | gwFontSize | 14 |
| settings.appearance.alpha | gwAlpha | 1.0 |
| settings.appearance.bgColor | gwBgColor | v7.2 深色 |
| settings.appearance.bgAlpha | gwBgAlpha | 0.4 |
| settings.appearance.borderColor | gwBorderColor | v7.2 边框 |
| settings.appearance.borderAlpha | gwBorderAlpha | 0.2 |
| settings.appearance.prefixClassColorEnabled | gwPrefixClassColorEnabled | false |
| settings.appearance.prefixColor | gwPrefixColor | #EEE4AE |
| settings.behavior.locked | gwIsLocked | false |
| settings.behavior.autoHideInCombat | gwAutoHideInCombat | false |
| settings.behavior.showTooltip | gwShowTooltip | true |
| settings.behavior.growDirection | gwGrowDirection | "up" |
| settings.behavior.updateInterval | gwUpdateInterval | 0.5 |
| settings.minimap.enabled | — | true |
| settings.minimap.angle | — | 225 |

迁移：InitDB 读旧 `adeMapExtDB` 的 gw* 扁平键映射到新路径；保留 idTipExtDB → 旧键的一次性迁移链（用户已同意迁移）。

## 三、文件结构
```
adeMapExt/
  adeMapExt.toc
  Libs/embeds.xml
  Libs/adeUtilKit/{Locale,Color,MergeDefaults,Metadata,FramePosition,ContextMenu}.lua
  Libs/adeUtilKit/Function/{DeepCopy,IconTexture,MinimapOrbit}.lua
  Libs/adeUtilKit/SettingsUI/{Constants,Path,Label,Row,Section,FrameShell,ScrollContent,TabBar,Window,Format}.lua
  Libs/adeUtilKit/Widgets/{Checkbox,Dropdown,TextEdit,Button,Range,ColorSwatch,ColorPicker}.lua
  assets/textures/ade_128.tga   ← 从 wow-textures/ 拷贝
  Locales/{enUS,zhCN,zhTW}.lua  ← ns.Locale.Register 机制
  InitDB.lua
  Core.lua
  Panel.lua
  Options.lua
  Slash.lua
  README.md / CHANGELOG.md
```
TOC：`## Version: v7-r002-b001`，`## SavedVariables: ADEDB_MAPEXT`，`## IconTexture: Interface\AddOns\adeMapExt\assets\textures\ade_128`。

## 四、改动点清单（按实施顺序）
1. 建目录、拷碎片与贴图、写 TOC/embeds。
2. Locales：79 键从直接写 ns.L 改 Locale.Register（保留 Sections/Panel 子表→扁平化为带前缀键）。
3. InitDB：DEFAULTS.settings 分组 + 旧键迁移。
4. Core：元数据/ACCENT/Get/Set/ApplyAll/事件/slash，去 ade_UIKit 依赖。
5. Panel：BackdropTemplate→WHITE8x8+1px 边；颜色读新路径；字体 STANDARD_TEXT_FONT 保留；ContextMenu→ns.ContextMenu；位置→FramePosition 碎片。
6. Options：S.Window.Create 两/三页；行控件 KeySpec 走 S.ReadPath/WritePath。
7. README/CHANGELOG/计划四件套。

## 五、验证
- Lua 5.1 语法全过；三语键齐平；死键零命中；进游戏清单（面板显示/拖动/设置页/命令/世界地图面板/secret 场景）。

## 实施记录（v7-r002-b001，2026-12-09）
- 建顶层 adeMapExt/，拷 28 个 adeUtilKit 碎片 + ade_128.tga；碎片命名空间批量重定向到 adeMapExt。
- TOC：Interface 120105 / Version v7-r002-b001 / SavedVariables ADEDB_MAPEXT / IconTexture ade_128；embeds.xml 按依赖序加载 27 碎片。
- Locales：79 原键 + 13 新键 = 92 键，三语齐平；Locale.Register 机制。
- InitDB：DEFAULTS.settings 四分组 + v6 gw* 迁移映射。
- Core：DB_MAP 代理层让 Panel.lua 沿用 db().gwXXX（零改业务逻辑）；v6 工具函数全移植；Metadata/ACCENT/minimap 入口。
- Panel：BackdropTemplate/SetBackdrop → WHITE8X8 + 4×1px 边；UIKit 右键菜单 → 内置 ContextMenu。
- Options：S.Window.Create 三页 + KeySpec + Color/Select/Toggle/Range + 分组重置。
- 验证：36 Lua 文件语法通过；三语键齐平；无旧绘制/UIKit 业务残留。
