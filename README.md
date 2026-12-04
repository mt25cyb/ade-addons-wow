# wow-ade-addons

World of Warcraft 插件开发仓库。**ADE v7 全线仅支持 12.x 正式服**（客户端 12.1.5 / TOC `120105`），不接收任何 Classic 接口号或兼容分支；ADE v6 / v6.5 插件与开发计划已归档到 `ADEv6` 分支及本地 `_backup/ADEv6-2026-12-01/`。

## 分支策略

| 分支 | 用途 | 状态 |
|---|---|---|
| `main` | **ADE v7 开发主线**：LibAdeKit + adeProfHelper，从零搭建 | 当前工作分支 |
| `ADEv6` | v6 / v6.5 插件与开发计划的完整快照，已设分支保护（禁删除 / 禁强推） | 只读归档，不再开发 |

需要查阅旧插件源码或 v6/v6.5 计划时，从 `ADEv6` 分支读取，或看本地 `_backup/ADEv6-2026-12-01/`；不要回写到 main。

## ADE v7 方向

- **LibAdeKit**：ADE v7 首个落地库，零外部依赖，两种形态——① 独立加载库 `!LibAdeKit/`（`!` 前缀保证优先加载，库内 MAJOR 仍为 `LibAdeKit`）；② **按需单文件拷贝**：宿主只拷需要的 `Function/*.lua`，例如只需数值格式化就只拷 `NumberFormat.lua`。每个 `Function/` 文件必须自包含、互不依赖。
- **adeProfHelper**：仅 12.x 正式服。移植 MyCrafting 核心四项（队列 / 购物清单 / 成本利润 / 商人自动买）+ 三项扩展（技能条 / 计时条 / 采集提示），新增**自绘配方列表 / 搜索 / 过滤**；**ReTradeTabs-Remake 作为功能模块移植进来**（专业侧栏页签 + ATT 兼容，拆成 `ProfTabs.lua` 与 LibAdeKit 的 `SideTabs` / `SideTabsExtATT`）。存档走 `settings.*`，队列按角色隔离、价格缓存账号共享；支持按角色职业 / 天赋专精 / 专业 / 专业专精建立 profile。
- **版本规范**：`v7-rXXX{-bXXX}`（首版 `v7-r001-b001`，`-bXXX` 递增），TOC / CHANGELOG / README / 开发计划四处严格一致。
- **库 API 修订纪律**：在独立插件中修改从 LibAdeKit 拷来的 API 时，必须先回写 `!LibAdeKit/` 源，再同步所有引用该 API 的插件副本，避免分叉。
- **替换节奏**：LibAdeKit 先落地，何时替换 `ade_UIKit` 后续再定；ADEv6 分支上的旧库不动。

## 开发计划

| 计划 | 内容 |
|---|---|
| [`ADEv7.2-adeMinimapPlus-dev-plan.md`](_docs/plans/ADEv7.2-adeMinimapPlus-dev-plan.md) | 小地图按钮组收纳、定位/增长方向、资料片避让、Plumber 兼容 |
| [`ADEv7.2-adeTimePanel-dev-plan.md`](_docs/plans/ADEv7.2-adeTimePanel-dev-plan.md) | 时钟 HUD、设置面板、碎片库 |
| [`ADEv7.2-adeMacroAssistant-dev-plan.md`](_docs/plans/ADEv7.2-adeMacroAssistant-dev-plan.md) | 宏助手功能、存档、阶段 |
| [`ADEv7.2-adeUtilKit-FragmentRefactor-dev-plan.md`](_docs/plans/ADEv7.2-adeUtilKit-FragmentRefactor-dev-plan.md) | adeUtilKit 碎片拆分明细 |

其余插件（含非 ADE 生态）计划同在 [`_docs/plans/`](_docs/plans/)；v7 第一版（r001）历史计划已归档至 `_backup/ADEv7-v1-2026-12-03/plans/`（前缀 `ADEv7.1-`）。

**文档纪律**：每个插件目录**不保留 CHANGELOG**，只留极简 README（插件名、一句话定位、版本、使用入口、开发计划链接）；完整信息（功能、根因、修法、验证、完整变更记录）统一放各自开发计划文档。

## 项目目录说明

- **wow-textures**：软链接目录，自备素材，可自由拷贝使用（只读）
- **z-ref_wow-addons-libs**：软链接目录，第三方库本地副本（只读）
- **z-ref_retail_Interface_AddOns**：软链接目录，游戏端插件镜像（只读）
- **z-ref_retail_WTF**：软链接目录，游戏端配置镜像（只读）
- **z-ref_wow-dev-doc**：软链接目录，插件开发文档；`wow_API_wiki.gg/` 为 wiki.gg 提取的 API 信息（只读）
- **z-ref_wow-dev-git**：软链接目录，有用的开源项目本地克隆（只读）
- **_docs**：项目文档（API 整理、开发计划、规范），**v7 起纳入版本库**
- **_backup**：备份目录，含 `ADEv6-2026-12-01/`（v6/v6.5 本地备份），不入版本库
- **_temp**：临时文件，不入版本库
- **_tools**：仓库级工具脚本目录（zhCN 本地化同步三件套、`wow_dict/` 词典库工具）
- **wow_Locales_zhCN**：子项目，为第三方插件提供简体中文语言包（见其目录内 README）

除 `wow_Locales_zhCN` 子项目按其同步规则例外外，`wow-textures` 与全部 `z-ref_*` 目录一律只读；摘录与整理产物写入 `_docs/`。

## 开发依据与规范

- **API 技术依据**：[`_docs/api/README.md`](_docs/api/README.md)（查证工作流）、[`_docs/api/api-changes-overview-12.x.md`](_docs/api/api-changes-overview-12.x.md)（12.x 逐版本变更与迁移对照，新补丁追加同一文档）。
- **本地化术语流程**：[`_docs/Localization-Terminology-Workflow.md`](_docs/Localization-Terminology-Workflow.md)；涉及本地化的工作一律遵守。
- **外部插件支持规范**：[`_docs/External-Addon-Support-Convention.md`](_docs/External-Addon-Support-Convention.md)。
- **开发规则 / 技能 / 代理协作规范**：见 `.codebuddy/rules/`、`.codebuddy/skills/`、`.codebuddy/agents/`（规划 → API 查证 → 开发 三关流程）。
- **行为规范（最高优先级）**：一切分析、修改必须基于真实代码与文档，禁止臆想；结论须能给出「文件:行号」，查不到依据就停下来报告。
- **举例非穷举**：任务或文档中举的例子只覆盖部分情况，须主动全量挖掘同类情况后再动手。
- **12.x 基线纪律**：不使用 `getglobal` / `setglobal`、不用 `Blizzard_Deprecated*` 回退；Secret Values 场景需做守卫；滚动容器用 `ScrollFrameTemplate + ScrollUtil.InitScrollFrameWithScrollBar`。

## 插件目录结构

每个插件 = 一个顶层目录，目录名与 TOC 文件名一致：

```
<AddonName>/
├── <AddonName>.toc
├── README.md           # 极简：定位 / 版本 / 入口 / 计划链接（无 CHANGELOG）
├── InitDB.lua          # settings.* 默认存档
├── Core.lua / Data/ / UI/ / Locales/ ...
└── Libs/               # 仅按需单文件拷贝的 LibAdeKit 文件
```

库插件例外：`!LibAdeKit/` 目录名带 `!` 前缀，TOC 为 `!LibAdeKit/!LibAdeKit.toc`。

## 当前保留的非 ADE 生态插件

这些目录按归档时的排除清单保留在 main，不参与 v7 的 ADE 体系开发：

| 目录 | 版本 | 说明 |
|---|---|---|
| `Boussole_TrackerExt/` | 1.2.0 | Boussole / Compass 追踪器扩展 |
| `HandyNotes_WorldMapButton_fork/` | — | HandyNotes 世界地图按钮 fork |
| `LibWMT_LeatrixMaps_Patch/` | v6.5-r002 | 世界地图标签页偏移补丁 |
| `MapPinEnhanced_FixTrackerPatch/` | 1.1.0 | MapPinEnhanced 追踪器补丁 |
| `ProtoformSynthesisJournal/` | v6-r010 | 原型合成手册 |
| `idTipExt/` | 1.4.21 | 物品提示扩展（不进 ADE 生态） |
| `wow_Locales_zhCN/` | — | 第三方插件简中语言包子项目 |

> `ReTradeTabs-Remake/` 已于 2026-12-01 随其开发计划移入 `_backup/ADEv6-2026-12-01/`：它作为功能模块移植进 adeProfHelper，不再作为独立插件保留在 main。

## 同步与发布流程

1. 在 dev 工作区开发，确认插件内版本四件套已更新（TOC / CHANGELOG / README / 开发计划），完整变更明细写入对应开发计划。
2. 若改动涉及从 LibAdeKit 拷来的 API，先回写 `!LibAdeKit/` 源并 bump MINOR，再同步所有引用该 API 的插件副本。
3. 提交并推送（手动发布，不引入 `.pkgmeta`，不使用 GitHub Actions 自动打包）：

```powershell
git add .
git commit -m "feat(<AddonName>): <本次摘要>"
git push origin main
```

- **打包**：仅用户明确要求「发布 / 打包」时执行，输出到 `_release_package/{AddonName}_{Version}.zip`。
- **作者署名**：TOC `## Author: ADE 阿德`。
- **TOC 首行**必须为 `## Interface`，不得以 `#` 注释开头（12.0.7 已知 Bug）。

## License

[MIT](LICENSE)
