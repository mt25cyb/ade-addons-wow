# Lueur-Retail

Lueur 的正式服（Retail）适配分支。基于无限服版 Lueur 2.2.1 的模块化源码重建，靠近矿脉、草药、木料、任务物体、宝箱与鱼漂时显示可定制光效，使用暴雪原生软目标机制。

- 版本：`2.2.1-retail.1`（与 `Lueur-Retail.toc` 一致）
- 接口：`120105`（12.1.5）
- 完整计划：`_docs/plans/Lueur-Retail-DevPlan.md`（依据、改动点、阶段与进游戏验证清单）
- 参考源：`_temp/Lueur/`、`_temp/Lueur-Retail_old/`，只读，不做回改

## 功能

- 15 种可切换光效，按类别设置颜色、大小、强度、偏移、文字、图标、声音与人物剪影；配置档可按角色切换。
- 类别：矿石、草药、木料（正式服专属）、任务、宝箱、鱼漂、其他；可分别开关、忽略指定物体。
- 正式服适配：移除不存在的 `SoftTargetInteractOnlyInRange` 与 `nameplateGameObjectMaxDistance`；专业判定改走 `GetProfessions` / `C_TradeSkillUI`，不再依赖空的 `C_SkillInfo`；木料按追踪法术 1256697 判定。
- 简中本地化与中文命令词（如 `/lueur 开`、`/lueur 木料`）来自旧正式服分支，与上游 10 语言表逐键合并。
- 可选诊断模块：`Nodes.lua` / `NodeScan.lua` 默认不启用扫描，仅保留 `/lueur scan` 诊断入口。

## 命令

`/lueur` 打开设置窗口。常用子命令：`on` / `off` / `preview` / `effect` / `range` / `arc` / `wood` / `status` / `scan` / `language` / `help`；简中客户端可用中文命令词。三个按键绑定见 `Bindings.xml`。

## 已知限制

- 正式服缺少小地图虚拟鼠标所需接口（`Minimap:SetUsingSoftCursor` / `UpdateMouseoverAtPoint`），资源点扫描不可用；诊断模块因此默认不启用。
- 追踪法术 2383 / 8387 / 2580 / 8388、预览模型 fileID 与 SoundKit ID 沿用上游数据，尚未在正式服逐项实机核对。
- 12.1.7 的 GUID 混淆化可能影响按 GUID 数字段识别物体；当前目标接口为 120105，升级前需实机确认。
- 存档沿用 `LueurDB` / `LueurCharDB`，旧正式服分支的 `schema=8` 设置由现有 8→12 迁移路径继承。
