# 外部插件支持选项统一口径（2026-11-18，用户明确要求）

> 适用范围：**所有 ADE 系列插件（已开发与将开发）**中「对外部第三方插件的可选支持/联动」类选项。
> 判定 API：`ade_UIKit.IsAddOnLoaded(name)`（b039 新增，封装 `C_AddOns.IsAddOnLoaded`，name = 目标插件 TOC 目录名）。

## 规则

1. **外部联动类选项必须挂加载判定**：`disabled = function() return not lib.IsAddOnLoaded("目标目录名") end`——目标插件未加载时选项**禁用（不可点）**，不得静默闲置（开关可点但不生效 = 欺骗用户）。
2. **desc 动态说明**：未加载时 desc 提示「未检测到 XX，此选项已禁用」；已加载时显示功能说明。UIKit b039 起 `desc` 支持**函数式**（每次取描述求值）；加载状态登录后不变，构建期一次性求值亦可。
3. **函数式 disabled**：UIKit 每次 Refresh 重估（`option:IsDisabled()`），窗口开着时装了插件（极少见）也会恢复可用。
4. **不做运行时兜底文案**：选项被禁用即足够，运行时守卫（`if not X then return end`）继续保留作为双保险。
5. **不是联动的除外**：
   - **库类软依赖**（LibSharedMedia 等）→ 自动即时合并，无开关不适用（statPlus/MediaPack/FontPack 模式）；
   - **硬依赖插件**（TOC Dependencies）→ 不存在「未加载时选项可用」的问题；宿主缺失走运行时降级 + 聊天框提示（TrackerExt 模式）；
   - **自动皮肤注册**（无用户开关，MediaPack × BigWigs/DBM）→ 不适用。

## 落实情况（2026-11-18 审计）

| 插件 | 外部联动 | 状态 |
|---|---|---|
| adeAchDateFormat × Krowi_AchievementFilter / Prat-3.0 | enableKrowi / enablePrat | ✅ b006 起接入（disabled + 动态 desc） |
| adeBlizzDemo | demoExt（DBM 演示项） | ✅ b019 起演示口径 |
| adeStatPlus × 来源插件（GearInsight/ClassCodex） | 来源下拉 | ✅ 本就按已加载动态列出（等价语义） |
| adeStatPlus / ade_MediaPack / ade_FontPack × LSM | 自动合并无开关 | ✅ 不适用（库类） |
| ade_MediaPack × BigWigs / DBM | 自动皮肤无开关 | ✅ 不适用（自动注册） |
| Boussole_TrackerExt × Boussole、MapPinEnhanced_FixTrackerPatch | 硬依赖 | ✅ 运行时降级 + 提示（硬依赖模式） |
| adeMacroAssistant × MacroToolkit | 无用户选项（纯运行时守卫） | ✅ 无需选项侧处理 |
| adeBagPack（将开发）× Dejunk / ItemEra / Baganator | 计划中 | ⚠ 计划文档已补记：外部支持选项按本口径实现 |
| adeStatesTimer（将开发） | 无外部联动 | ✅ 不涉及 |

> 备注：`ade_AddonFramework`（已退役至 _backup）**并无**插件加载 API（全量核查过）；本口径的判定 API 由 ade_UIKit b039 提供并长期承载。
