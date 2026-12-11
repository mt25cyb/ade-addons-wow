# D 类外挂补丁本地化维护

> 类型：D 类外挂插件；通用方法见 [`_Locales_External-Locale-Patch-Handbook.md`](_Locales_External-Locale-Patch-Handbook.md)。

本文件收录两个已落地补丁：Retrace 与 CooldownManagerProfiles。两者都通过运行时劫持文本输出实现，不修改目标插件源码。

## <a id="retrace"></a>Retrace_LocalesPatch

### 判定

- 目标插件无任何本地化机制，文本走标准控件 `SetText` / `AddLine`。
- 有具名锚点 `RetraceReplayFrame`、`RetraceMinimapButton`；另有两个无名根帧可从插件表取引用（`Retrace.xpBarFrame`、`Retrace._BuildOptions()` 返回的设置面板，首次构建后有缓存）。

### 补丁结构

- 主仓库：`Patches/Retrace_LocalesPatch/`（TOC + `Lang_zhCN.lua` + `LocalesPatch.lua`）。
- 镜像：`z-ref_retail_Interface_AddOns\Retrace_LocalesPatch\`。
- 字典 **98 条**，全部经「Lua 反转义后与源码字面量逐字一致」校验（含前导双空格、`|cff` 色码、`\n`）。

### 覆盖范围

- 设置面板全部文案（含 BACKUP 长文本）、回放筛选/按钮/侧栏提示、日志搜索与分类（15 类）、地下城档案统计标签与页签提示、小地图按钮提示、经验追踪提示、3 条确认弹窗。
- 动态串走 `PrefixRules`：`Lv N` → 等级 N、`Speed xN` → 速度 xN、`Level N · …` → 等级 N · …、`Restore removed entries (N)` / `Notable loot (N)`、`recording paused` 状态段、`(blue) = within the Trail window:`。
- 已知局限：事件叙述/日期/距离统计等运行时格式化串、地图事件气泡内容、`Atlas.lua` 内置经典副本与首领英文名（数据类，未译）、聊天命令输出（走 `print`）保留英文。

## <a id="cooldownmanagerprofiles"></a>CooldownManagerProfiles_LocalesPatch

### 判定与来源

- 目标插件 `CooldownManagerProfiles` 2.3.1（AqueGen）无任何本地化机制——无 AceLocale/语言目录，文案硬编码在 `UI.lua`（102KB）/ `Settings.lua` / `ProfileStore.lua` / `Presets.lua`。
- 控件全部为标准类型、frame 名规律清晰，适合 D 类外挂劫持。
- 本补丁就是 D 类手册的原型。
- 来源：`_temp/_old_ADE/CooldownManagerProfiles_LocalesPatch/`（旧 ADE 项目成果，字典 157 键基准 2.3.0）按手册 Checklist 迁入 `Patches/CooldownManagerProfiles_LocalesPatch/`。

### 字典核对

- 比对方法：模拟 hook 去色逻辑——先把源码剥 `|cxxxxxxxx` / `|r` 再查 key；反向从源码抽取 `:SetText(` 字面串查字典，剔除拼接前缀（尾部 `..` 续行）与 `' '` / `'v'` / `'|cFF'` 等噪音。
- 基准 2.3.0 → 2.3.1：真失效仅 2 键——`Import failed.`（2.3.1 移除，导入失败改由 `%s` 动态消息承载）、Settings 长描述（改为动态拼接，hook 不可覆盖）；真缺失 2 键——`Delete Template` / `Paste from Clipboard`（2.3.1 新增按钮）。字典 155 → 157。
- `LocalesPatch.lua` 机制锚点 2.3.1 全部有效（`CMP_` 弹窗 key 前缀、`CM Profiles\n\n` POPUP_PREFIX、`CooldownManagerProfilesFrame` / `Cooldown Manager Profiles` frame 名、Settings 分类名、LDB label `CM Profiles`），原样迁移。
- TOC 按手册模板重写：`Interface: 120001, 120005, 120007, 120100`（与目标主 TOC 一致）、Title「多语言支持」、`Dependencies: CooldownManagerProfiles`、Version 1.0.1。

### 二轮补全（版本仍 2.3.1）

- **弹窗前缀双形态适配**：2.3.1 弹窗 text 前缀 `CM Profiles\n\n`（2 个长提示弹窗）与 `CM Profiles\n`（14 个输入类弹窗）并存，原加载器只剥双换行，单换行弹窗全部漏翻；改为 `POPUP_PREFIXES` 表长前缀优先、命中后拼回原前缀。
- **拼接常量整串作 key**：Settings 面板信息段（多行常量拼接经 `SetText` 显示）以拼接结果整串作 key 补译；`None` / `Select a profile on the left` 两条「色码常量 + 纯常量」形态同法补齐。
- **修复迁移脚本插入 bug**：上轮「2.3.1 新增」4 键被误插到文件尾 `CMPLang or {...}` 初始化表内、随即被 `CMPLang.zhCN = L` 覆盖而从未生效；已移入 `L` 字典并恢复注册表为 `CMPLang = CMPLang or {}`。教训：向 `local L = {...}` 表尾追加的脚本应定位 `local L` 表的闭合 `}`，而非 `rindex("}")`。
- 补齐后复检：弹窗 text 缺失 0、可提取常量缺失 0（字典 160 键）。含 `%s` 的弹窗消息实际可覆盖（`dialog.text` 层整串查表，`%s` 照常 format）；真正不可覆盖的只有 `AddLine` 与运行时变量拼接。

### 与另一开发者版本对比

- `_temp/_old_ADE/CooldownManagerProfiles_zhCN/` 单文件字典+加载器合一、128 键。
- 仅吸收 3 处：补 `Sync from Blizz` / `Load to Blizz` 2 个短形态键；`Create a Copy` 采其译法「创建副本」（语境=导入冲突弹窗）；清理旧 ADE 继承的 3 个重复键。
- 其余独有键为过时/失效形态：弹窗 key 按「拆段」登记且 `WARNING:` key 带色码（违反去色规范）；2.3.1 弹窗整串含新增第二段，整串匹配下全部失效。我方字典弹窗 key 为完整整串（含第二段），无此问题。

## 维护

- 补丁主仓库保存于 `Patches/<TARGET>_LocalesPatch/`；安装 = 整目录镜像进 AddOns 根。
- `zhcn_sync.py` 的 `PATCHES` 登记，首次 `NEW`，复跑 `EQUAL`；D 类不参与 check_versions（同 Retrace 先例）。
- 目标插件重装/更新后重跑一次 sync 即恢复；目标插件卸载时不落盘。
