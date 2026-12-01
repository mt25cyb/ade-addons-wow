# API 技术依据索引

本项目所有插件开发涉及的 WoW API 引用，**必须**以本目录（整理产物）+ `z-ref_wow-dev-doc/wow_API_wiki.gg/`（原始文档）为依据，禁止凭记忆或旧项目经验臆测接口。

- 来源：warcraft.wiki.gg《World_of_Warcraft_API》及其子页面，提取时间 2026-11（对应客户端 12.1.5，TOC 120105）。
- 基线约定：以 12.0.0 为基线、按补丁逐层叠加；当前收录至 12.1.5，后续 12.1.7 / 12.2.0 等追加同一文档、不改名。重大变更点见《[api-changes-overview-12.x.md](api-changes-overview-12.x.md)》。
- `z-ref_wow-dev-doc/` 为**只读**目录，任何整理、摘录一律写入本目录。

## 查证工作流

1. **先查变更总览**：`api-changes-overview-12.x.md`——确认目标 API 在 12.x 已收录版本中未被移除/改名/限制。
2. **查 API 系统索引**：`_1-1_Main.md`（按字母序列出全部 API 系统/命名空间，如 `C_AuctionHouse`、`C_Spell`）。
3. **按类别下钻**：
   - 界面控件：`_2-1_Widget_API.md`（控件方法）、`_2-2_Widget_script.md`（脚本处理器）、`_2-3_XML_schema.md`（XML 模板/属性）
   - 事件：`_2-4_Events.md`
   - CVar：`_2-5_CVars.md`
   - 全局 Lua API：`_1-2_Lua_API.md`；FrameXML 全局：`_1-3_FrameXML_API.md`
4. **安全相关**：涉及战斗信息/受保护代码时查 `Secret_Values.md`。
5. **仍找不到**：说明 API 可能不存在或已被移除——不允许使用，改为在变更文件中确认替代 API。

## 原始文档目录（29 个文件）

| 文件 | 内容 | 何时查阅 |
|---|---|---|
| `_1-1_Main.md` | API 系统总索引（1MB，按字母序） | 确认命名空间/系统是否存在 |
| `_1-2_Lua_API.md` | Lua 全局 API 摘要 | 基础全局函数 |
| `_1-3_FrameXML_API.md` | FrameXML 层全局 API | 非 C_ 前缀的界面全局 |
| `_2-1_Widget_API.md` | 控件类方法（Frame/Texture/FontString/Cooldown…） | 所有 UI 代码 |
| `_2-2_Widget_script.md` | 控件脚本处理器（OnEvent/OnClick…） | 事件绑定 |
| `_2-3_XML_schema.md` | XML 模式（模板、属性、继承） | 写 XML 模板时 |
| `_2-4_Events.md` | 全部事件清单 | 事件驱动逻辑 |
| `_2-5_CVars.md` | 全部 CVar（1.7MB） | 读写设置项 |
| `_3-1_Macro_commands.md` | 宏命令 | 宏相关 |
| `_3-2_Combat_Log.md` | 战斗日志（COMBAT_LOG_EVENT 载荷） | 战斗分析 |
| `_3-3_Escape_sequences.md` / `UI_escape_sequences.md` | 转义序列 | 聊天/文本格式化 |
| `_3-4_Hyperlinks.md` / `Hyperlinks.md` | 超链接格式 | 链接生成 |
| `_3-5_API_changes_0.md` | 变更总索引（Retail/Classic 历史） | 追溯历史版本 |
| `_3-5_API_changes_Patch1200/1201/1205/1207/1210/1215.md`（后续补丁追加） | 12.0.0→当前收录版本（12.1.5）各补丁增删与叙事 | 版本兼容性判断 |
| `_3-6_HOWTOs.md` | 常见任务指南 | 入门任务 |
| `Class_color.md` / `ClassID.md` / `RaceID.md` / `color.md` / `ExpansionLevels.md` | 类别色/ID/等级常量 | 常量取值 |
| `Secret_Values.md` | Secret Values 机制详解 | 战斗信息相关代码 |
| `TOC_format.md` | TOC 文件指令格式 | 新建/修改 .toc |

## 更新约定

新补丁发布后：提取对应《Patch x.x/API changes》页存入原始目录旁（新文件放 `_docs/api/`，**不得写入只读目录**），并在 [`api-changes-overview-12.x.md`](api-changes-overview-12.x.md) 中追加逐版本明细、更新速览/对照表/顶部「当前收录至」行；**文件名固定 12.x，不改名、不另建版本专属文档**。同时全量检索本文档及其他规范文件中所有指向旧「最新/目标版本」的表述并同步更新。
