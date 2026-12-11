# ADEv7.2 adeMapTab 系列开发计划

> 制定：2026-12-09　状态：**v7-r002-b001 移植完成，待进游戏复验**
> 源：_backup/ADEv6-2026-12-01/{adeMapTab, adeMapTab_Delve, adeMapTab_Portal}（v6.5-r001/r004）
> 目标：顶层三个独立目录，ADEv7.2 系列。

## 〇、用户已拍板决策（2026-12-09）
1. 库形态：**保留 adeMapTab 为顶层库插件**（LibStub + LibWorldMapTabs + AdeMapTab-1.0），Delve/Portal 仍 `## Dependencies: adeMapTab`。
2. 设置页：**保留 Tab 内嵌设置页**（MapTab.CreateSettingsFrame 骨架），只换底层依赖。
3. 本地化：**补齐 zhTW、对齐键集**（Portal 缺 4 个 enUS 键补齐）。
4. 存档：Delve=`ADEDB_MAPTAB_DELVE`、Portal=`ADEDB_MAPTAB_PORTAL`，`settings.*` 结构，**不迁移旧档**。
5. 附加：adeMapExt 也去掉旧档迁移（已完成）。

## 一、三插件定位
- **adeMapTab**：纯库插件，无 UI/SavedVariables；注册 `AdeMapTab-1.0`（LibStub）与内嵌 `LibWorldMapTabs`；提供 CreateTab/CreateContentFrame/CreateSettingsFrame/NewRefreshQueue 等。
- **adeMapTab_Delve**：世界地图 Delve 标签页——地理 POI 扫描、目录分组/过滤/搜索、统计、跨角色 Roster、小地图按钮、动态 `/way`。
- **adeMapTab_Portal**：世界地图传送标签页——1526 行传送数据表、炉石池、区域按钮、最近使用、传送通报、家宅返回、Masque 皮肤可选。

## 二、存档映射（profile.* → settings.*，不迁移）
- Delve：`ADEDB_MAPTAB_DELVE.settings.*`，扁平 20 键 + 嵌套表（roster/collapsedExpansions/filters/minimap）。
- Portal：`ADEDB_MAPTAB_PORTAL.settings.*`，扁平 22 键 + 嵌套表（teleportsPreferredHearthstone/collapsedSections/teleportFavorites/zoneButtonsCharacterFilters/zoneButtonsOffsets/recentTeleports）。
- 删除 Portal Core/Database.lua 的三段旧键迁移；Delve 嵌套补齐交 MergeDefaults。

## 三、依赖替换
| v6 依赖 | v7.2 替代 |
|---|---|
| `ade_UIKit` GetBlizzOptionsFrame → DB.MergeDefaults | 内置 `adeUtilKit/MergeDefaults.lua` |
| UIKit CreateMinimapButton / GetAddonMeta | 内置 `MinimapButton.lua` + `Metadata.lua` + `Function/IconTexture.lua` |
| UIKit ApplyIcon | `Function/IconTexture.Apply` |
| UIKit ShowContextMenu（如有） | `Function/ContextMenu.lua` |
| Portal 全局 `GetSpellInfo`（Hearthstones.lua:106） | `C_Spell.GetSpellInfo` |
| BackdropTemplate/SetBackdrop | WHITE8X8 + 四条 1px 边 |
| 直接写 `addon.L` | `Locale.Register` + `Locale.Pick` |

保留：LibStub + LibWorldMapTabs + Masque（Portal 可选）。

## 四、文件结构（顶层三目录）
```
adeMapTab/          TOC + Core.lua + Public/MapTab.lua + Libs/{LibStub,LibWorldMapTabs} + README/CHANGELOG/LICENSE
adeMapTab_Delve/    TOC + Libs/embeds.xml + Libs/adeUtilKit/* + Locales/{enUS,zhCN,zhTW} + InitDB.lua + Core.lua + Core/* + Data/* + Services/* + UI/* + README/CHANGELOG
adeMapTab_Portal/   同上 + Art/* + Bindings.xml
```
TOC：`## Version: v7-r002-b001`（库 b001、Delve b001、Portal b001）；`## IconTexture: ...ade_128.tga`；Delve/Portal `## SavedVariables: ADEDB_MAPTAB_DELVE / ADEDB_MAPTAB_PORTAL`。

## 五、改动点清单（按实施顺序）
1. 三目录建骨架、拷全量业务文件，TOC 改元信息/加载顺序。
2. adeMapTab 库：去 ade_UIKit 依赖（ApplyIcon 用 IconTexture 碎片；GetOF 兜底删除）；BackdropTemplate 改 WHITE8x8；TOC 图标。
3. Delve：内置碎片 + embeds；Locales 三语 + Locale.Register；InitDB settings.*；Core 去 UIKit；设置页骨架仍走 MapTab.CreateSettingsFrame，依赖替换；小地图按钮走碎片；Backdrop 改造。
4. Portal：同上 + GetSpellInfo 修复 + Masque 保留 + Art/Bindings 保留 + 补齐 enUS 4 键与 zhTW。
5. 三插件 README/CHANGELOG/计划四件套。

## 六、验证
- Lua 5.1 语法全过；三语键齐平；旧 API/依赖零命中；进游戏清单（Tab 显示/设置页/小地图按钮/命令/家宅返回/战斗保护/secret 场景）。

## 实施记录（v7-r002-b001，2026-12-09）
- 三顶层目录；adeMapTab 保留为库插件（LibStub+LibWorldMapTabs），去 UIKit 图标依赖走原生回退。
- Delve/Portal：业务文件 `local addon = _G.<name>` 统一全局表，内置 6 碎片 + embeds.xml；去 ade_UIKit，改用 MergeDefaults/MinimapButton/Metadata。
- 存档：ADEDB_MAPTAB_DELVE / ADEDB_MAPTAB_PORTAL，profile→settings，不迁移；Portal 三段旧键迁移删除。
- 本地化：Locale.Register 三语齐平（Delve 166 / Portal 116），Portal 补 4 个英文键。
- 修复：Portal 全局 GetSpellInfo→已删回退分支（C_Spell 已覆盖）；BackdropTemplate 遮罩改普通 Frame。
- 附加：adeMapExt 去掉旧档迁移。
- 验证：63 Lua 语法通过；三语齐平；业务代码无 UIKit/旧存档键/废弃 API 残留。
