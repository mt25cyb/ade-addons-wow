# idTipExt

idTip Extension / idTip 功能扩展版：基于 idTip，在魔兽世界 12.x 提示框显示各类 ID（零依赖，原生 Settings API）。

- 客户端：12.1.5（`## Interface: 120105`），仅正式服
- 语言：英文（默认）/ 简体中文 / 繁体中文
- 设置：`Esc → 接口设置 → 插件 → idTip 功能扩展版`，或 `/idtip`（`/idtipext`）；分类标题附加 TOC 版本号，由 `C_AddOns.GetAddOnMetadata` 读取
- 颜色：前缀可按单位职业色显示或自定义；ID 值默认 `#3399FF`，可用「信息颜色」自定义（见开发计划 §3.1）
- 资料片：「资料片图标」「资料片名称」与「资料片ID」同级，可独立开启，固定单段式显示 `资料片: <图标><名称>`；图标按 ItemEra 同款 `4:60` 裁剪且不套文字色码，名称按资料片 ID 使用 ItemEra 同款配色；ItemEra 已加载且开启其资料片标志/名称时选项禁用且本插件资料片行不显示（见开发计划 §3.7）
- NPC 信息：完整并入 NPCTime —— 物种 ID（独立选项）→ NPC ID/索引 → 分层 ID → 存活时间（含刷新时刻开关，日期时刻格式 `MM/DD HH:MM`）→ 当前时间，另有物体提示框、修饰键门控、相位切换提示；除物种 ID 外均为「显示 NPC 信息」子项，在设置页切换（见开发计划 §3.6）
- 坐骑信息：整块依次为前空行 → 坐骑名（仅单位框体，附收藏状态）→ 收藏状态（仅光环）→ 来源 → 故事 → 速度 → 后空行；速度在光环框体与单位框体都会显示，并入整块，不与施法者交叉（见开发计划 §3.4）
- 提示框覆盖：12.x 统一由全局 `TooltipDataProcessor` postCall 驱动（含第三方插件自建的模板化提示框），不再逐框扫描客户端帧
- 法术书：条目 ID 取自 12.x 的 `C_SpellBook.GetSpellBookItemInfo`（旧全局 `GetSpellBookItemInfo` / `SpellBook_GetSpellBookSlot` 已于 11.0.0 移除）；未学会的未来法术不显示 ID
- 临时诊断：`/idtipdiag` 可逐组关闭回调（base / mountunit / mountaura / mountother / npc / cooldown）定位 secret 值污染，实时生效；定位完成后随 1.4.22 移除
- 许可：MIT（见 `LICENSE`）；idTip 版权归原作者
