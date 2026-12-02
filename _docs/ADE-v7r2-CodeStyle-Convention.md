# ADE v7 第二版（v7-r002+）代码风格公约

> 生效日期：2026-12-03。适用：ADE v7r2 全部插件。
> 本文件取代 `_docs/ADE-v7-CodeStyle-Convention.md`（v7-r001 旧公约）。
> 一切结论基于真实代码：首个落地插件 `adeTimePanel/`（`v7-r002-b001`），源码权威 `!adeUtilKit/`。

## 〇、代际定义

| 代际 | 版本串 | 共享库 | 状态 |
|---|---|---|---|
| v7 第一版 | `v7-r001{-bXXX}` | `!LibAdeKit`（集中式框架） | 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行 |
| v7 第二版 | `v7-r002{-bXXX}` | `adeUtilKit`（碎片化、宿主内置） | 当前方向 |

## 一、核心方向（用户 2026-12-03 指定）

1. **不优先构建共享框架与基础库**：不再先建一个集中式库再让插件适配。
2. **共享代码产自插件开发过程**：开发某个插件时，把可共享的代码放进该插件自身的 `Libs\adeUtilKit\` 目录。
3. **源码权威 `!adeUtilKit`**：每完成一个新插件，把新增/修订的碎片同步到顶层 `!adeUtilKit/`；下一个插件开发前**先复盘这里**再复用。
4. **极致碎片化**：一个独立能力一个文件，能拆就拆；宿主 `Libs\embeds.xml` 逐行按需加载（TOC 只写 `Libs\embeds.xml` 一行），未用的能力不加载。
5. **保留视觉外观**：从 v6 迁移的插件（如 `adeTimePanel`）必须完整保留原主面板/设置界面视觉，只改代码组织结构。

## 二、目录与命名

- 每个插件一个顶层目录，目录名与 `.toc` 文件名一致（如 `adeTimePanel/adeTimePanel.toc`）。
- 共享碎片统一放 `Libs\adeUtilKit\`，可再按域分子目录（`SettingsUI\`、`Widgets\`）。
- 碎片文件顶部 `local ns = _G.<宿主全局名> or {}` 是**宿主绑定**：复制到新插件时改这一行，其它逻辑不动。
- 内部全局 `ns` / 存档键在迁移时**保留 v6 原值**（如 `adeTimePanel` 保留 `_G.ADE_TimePanel`、`ADEDB_TIMEPANEL`），避免用户设置丢失。

## 三、碎片间依赖纪律

- 跨文件共享的 local 辅助函数改为挂到共享表（如 `S._MakeCheckbox`、`S._MakeDropdown`），禁止用全局变量传递。
- 宿主 `Libs\embeds.xml` 严格按依赖顺序逐行加载，TOC 只保留 `Libs\embeds.xml` 一行：常量 → 状态/路径 → 布局原语 → 控件工厂 → 组合布局 → 宿主业务。
- 每个碎片文件必须能单独复制使用，不依赖"某个大文件已加载"的隐含前提（依赖必须在文件头注释与 TOC 顺序中写明）。

## 三.5、多语言 API（adeUtilKit/Locale.lua）

- 共享碎片 `Locale.lua` 提供 `Locale.Register(locale, entries)` 与 `Locale.Pick()`。
- **语言文件必须通过 API 注册**：`ns.Locale.Register("zhCN", { KEY = "文案", ... })`，禁止直接写 `ns.L` 或 `ns.Loc` 表（后者会被后加载语言覆盖，导致永远显示最后一种语言）。
- `InitDB.lua` 用 `ns.L = ns.Locale.Pick()` 选定当前语言表；`Pick()` 返回表引用而非拷贝，扩展子插件后注册的键对已取到的 `ns.L` 同步可见。
- TOC 加载顺序必须是 `Libs\embeds.xml` → `Locales\*` → `InitDB.lua` → 业务模块，保证 API 先于语言文件可用。
- 主插件与扩展子插件共用同一 `ns.Locale` 注册表；按 v7r2 碎片化方向，本 API 是单拷碎片，复制到新插件时改顶部 `ns` 绑定即可。

## 四、版本四件套

沿用 ADE 约定：`.toc` 的 `## Version:`、CHANGELOG、README、开发计划四者版本号严格一致，格式 `v7-r002-bXXX`。首个插件 `adeTimePanel` 为 `v7-r002-b001`。

## 五、验证纪律

- 碎片拆分后必须做：结构检查（function/if/do/end 与括号平衡）+ 符号自检（所有 `S.xxx` 调用点都有定义）。
- 插件加载顺序必须在 TOC 中显式逐行声明，不接受隐式加载。
- 涉及运行时行为的改动列出进游戏验证清单，不臆造"已验证"。

## 六、相关文档

- 首个插件计划：`_docs/plans/ADEv7-adeTimePanel-dev-plan.md`
- 共享库 README：`!adeUtilKit/README.md`
- v7-r001 旧公约（仅历史参考）：`_docs/ADE-v7-CodeStyle-Convention.md`
- v7-r001 旧计划（全部已废弃）：`_docs/plans/ADEv7-*.md` 中标注"第一版"的各份
