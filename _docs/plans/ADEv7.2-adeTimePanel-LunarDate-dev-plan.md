# adeTimePanel 农历日期显示 开发计划（中式风格扩展）

> 状态：**L1–L3 已执行（2026-12-03）**，待进游戏验证。
> 依据：主插件 `adeTimePanel`（v7-r002-b008）、子插件 `adeTimePanel_CNStyle`（v7-r002-b002）、独立 API `_temp/lunarDay.lua`。
> 行号格式 `起始行:结束行:文件`；以下落点全部来自真实代码。

## 〇、需求（用户 2026-12-03）

1. 在「外观」分组上面新增分组「中式风格计时」，把「使用中国传统计时法」选项移入该分组。
2. 引入农历换算，可选用农历日期替换日期文本；格式 `<干支年|生肖年><月日|传统节日或节气>`，如「甲辰年冬月廿六」「辰龙年元宵节」「甲辰年雨水」；**年份是否显示沿用「日期不显示年份」**（`dateHideYear`）。
3. 新增勾选「显示农历」控制日期替换，与「使用中国传统计时法」同行并列。
4. 新增「显示传统节日/节气」勾选、「传统纪年」下拉（干支纪年/生肖纪年）、「显示公历日期」勾选，三项同行并列，仅在「显示农历」启用时可用。
5. 新增选项可在主插件先预留接口（子插件加载后接入）。
6. 传统节日与节气同日时**只显示传统节日**。
7. 启用「显示农历」+「显示公历日期」时，在被替换的日期区（附加下左+附加下右）**下方居中**显示公历日期（手绘图：主时间下方常规时间行 20:41 的右侧、附加下左/右的下方）。

## 一、真实代码落点

### 1.1 设置页（`adeTimePanel/Settings.lua`）

- 分组标题：`S.BuildRows()` 中 7 个 `Subheading`，「外观」在 `Settings.lua:143`（`L.SUBH_APPEARANCE`）；其上是 `RenderSlot("weekday")`（`:141`），槽位定义在 `:61-69`。
- 扩展槽 API：`S.RegisterRows(slot, builder)`（`Settings.lua:63-66`），builder 以 `S` 为唯一参数调用（`:67-69`），可用 `ui.Subheading`（`Libs/adeUtilKit/SettingsUI/Row.lua:33`）、`ui.Toggle`、`ui.SideBySide`、`ui.Select`、`ui.WritePath`、`ui.Apply`。
- 现有三槽：`traditional`（渲染 `:114`，子插件接入 `Core.lua:56-67`）、`meridiem`（渲染 `:127`，接入 `Core.lua:69-78`）、`weekday`（渲染 `:141`，**目前空置**，仅注释 `Core.lua:80-81` 说明留给农历）。
- 存档读写：`S.WritePath` / `S.Apply`（`Libs/adeUtilKit/SettingsUI/Path.lua:18,29`）。

### 1.2 渲染链路（`adeTimePanel/Modules/Clock.lua`）

- `RefreshLayout()`（`:54-209`）每秒由 `OnUpdate`（`:349-355`）调用；`ApplyAll()`（`:280-286`）也调用。
- FontString 创建 `:334-341`：`fs.time`/`fs.timeColon`/`fs.timeRight`（主时间三段）、`fs.normalTime`（常规时间行 20:41）、`fs.prefix`、`fs.top`（附加上）、`fs.bl`（附加下左）、`fs.br`（附加下右）。
- 文本分流 `:83-112`：`dateText`（`:84` 由 `FormatDateText` 生成）、`weekText`（`:85`）按 `use24`/`dateMode` 写入 `topText`/`blText`/`brText`（`:110-112`）。**日期替换的接入点就是 `:84` 之前/之后**。
- 锚点：`fs.top` 相对 `fs.timeRight` 右侧（`:186-191`）、`fs.bl` 相对 `fs.timeRight` 右下（`:192-195`）、`fs.br` 相对 `fs.top` 右下（`:196-200`）、`fs.normalTime` 相对 `fs.timeRight` 底部（`:166-169`）。
- 尺寸：`:130-155` 用 `topW/blW/brW` 算 `extraW/extraH`；新增公历日期行须计入 `extraH`，否则溢出。
- 字体：`F.ApplyTo(fs.top, ...)` 用 `font.date`（`:120`），农历文本沿用该组，无需新增字体组。
- 现有 settings 读取：`dateMode :83`、`dateFormat/dateHideYear :84`、`weekdayStyle :85`、`useTraditionalTime :64`。

### 1.3 存档（`adeTimePanel/InitDB.lua`）

`settings` 默认块 `:31-66`，日期键集中在 `:46-49`（`dateMode`/`dateFormat`/`dateHideYear`/`weekdayStyle`）。`Core.lua:21-27` 用 MergeDefaults 深合并，新增默认值自动补旧档。

### 1.4 扩展点与子插件

- `TF.RegisterCNStyle(style)`：`Modules/TimeFormat.lua:23-37`，`map`（`:27-32`）只覆盖 8 个函数字段；`WeekdayLocal` 由 `Settings.lua:53` 直接读 `TF.CNStyle.WeekdayLocal`。**无农历字段**。
- 子插件 `Core.lua`：`RegisterCNStyle` 调用 `:25-35`、`RegisterRows("traditional")` `:56-67`、`RegisterRows("meridiem")` `:69-78`；`weekday` 槽空置。
- 子插件 TOC `adeTimePanel_CNStyle.toc:11` 声明 `## Dependencies: adeTimePanel`，模块加载顺序 `:13-19`（Locales → 3 模块 → Core.lua）。
- 本地化：两插件三语文件均用 `ns.Locale.Register(locale, {...})`（主 `Locales/zhCN.lua:5`、子 `Locales/zhCN.lua:4`），注册表返回表引用（`Libs/adeUtilKit/Locale.lua:29-31`），子插件追加键对主插件 `ns.L` 可见。

### 1.5 农历 API（`_temp/lunarDay.lua`）

`M.Convert(y,m,d)` 返回（真实运行 2025-01-29）：`year=2025`、`yearGanZhi="乙巳"`、`yearZhi="巳"`、`zodiac="蛇"`、`lunarDate="正月初一"`、`festival="春节"`、`solarTerm=nil`、`monthName/dayName`、`dayGanZhi` 等。早期版本不含独立的地支字段，曾靠 `yearGanZhi:sub(2)` 取地支，但 Lua 按字节截取 UTF-8 汉字会产生乱码（`v7-r002-b008` 修复）；现在 `yearZhi` 由 `DI_ZHI[(l.year - 4) % 12 + 1]` 直接给出，生肖纪年必须使用它。

## 二、API 设计（新增，基于现有扩展点）

### 2.1 `TF.RegisterCNStyle` 扩展字段

在 `TimeFormat.lua:27-32` 的 `map` 中新增 `LunarText = "LunarText"`（函数）：

```lua
--- 子插件注册：LunarText(y, m, d, opts) -> string|nil
--- opts = { hideYear=bool, showFestival=bool, yearStyle="GANZHI"|"ZODIAC"|"REPUBLIC" }
--- 返回拼好的农历日期文本（节日优先于节气）；未注册返回 nil
```

主插件 `Clock.lua` 在 `:84` 后尝试 `TF.CNStyle.LunarText`，拿到非 nil 就用它替换 `dateText`；`dateHideYear` 由 opts 传入。

### 2.2 新增设置槽（主插件预留）

在 `Settings.lua:62` 的 `S.ExtensionRows` 新增 `cnStyle = {}`，在 `:143`（`S.Subheading(L.SUBH_APPEARANCE)`）之前插入 `RenderSlot("cnStyle")`。子插件在该槽一次性渲染：

- `ui.Subheading(L.SUBH_CN_STYLE)`（「中式风格计时」分组标题）
- `ui.SideBySide({ Toggle useTraditionalTime, Toggle lunarEnabled }, {1,1})` —— 两项同行
- `ui.SideBySide({ Toggle lunarShowFestival, Select lunarYearStyle, Toggle lunarShowGregorian }, {1,1,1})` —— 三项同行，`disabled` 用 `function() return P().lunarEnabled ~= true end`

同时把现有 `traditional` 槽中「使用中国传统计时法」的 builder 移除（改由 cnStyle 槽渲染），避免重复。存档默认值加入 `InitDB.lua:49` 之后：`lunarEnabled=false`、`lunarShowFestival=false`、`lunarYearStyle="GANZHI"`、`lunarShowGregorian=false`。

### 2.3 公历日期行（主插件预留）

`Clock.lua` 新增 `fs.gregorian`（`CreateFontString` 于 `:341` 后），仅在「农历+显示公历日期」时显示：
- 文本：被替换掉的公历 `dateText`（`:84` 的原值）
- 锚点：`SetPoint("TOP", fs.bl, "BOTTOM", 0, -GAPY)`（若 `fs.bl` 无内容则锚 `fs.top` 的 BOTTOM 居中）——即附加下左/右下方居中
- 尺寸：`extraH` 计入该行高度（`:146` 之后）；字体沿用 `font.date`（`:120` 附近 `F.ApplyTo(fs.gregorian, f.date or f.weekday, csize)`）
- `RefreshLayout()` 末尾 `fs.gregorian:SetShown(showGregorian)`，无内容时 `SetText("")`。

## 三、子插件实现

1. 新增 `adeTimePanel_CNStyle/Modules/LunarDate.lua`：把 `_temp/lunarDay.lua` 的 283 行代码改造为模块（顶部加 `local ns = _G.ADE_TimePanel`，末尾导出 `ns.CNStyle_LunarDate = M`；保留 `Convert` 算法与数据逐字不动），TOC 在 `Modules/ChineseWeekday.lua` 后、`Core.lua` 前加载。
2. `Core.lua`：
   - 取 `ns.CNStyle_LunarDate`；
   - 注册 `LunarText = function(y,m,d,opts) ... end`：调 `Lunar.Convert`，按 opts 拼 `<年><月日|节日|节气>`；节日优先：`if opts.showFestival and r.festival then suffix = r.festival elseif opts.showFestival and r.solarTerm then suffix = r.solarTerm else suffix = r.lunarDate end`；年份按 `yearStyle` 取 `r.yearGanZhi.."年"` 或 `r.yearGanZhi:sub(2)..r.zodiac.."年"`，`hideYear` 时省略；API 返回 nil（超范围）时回退公历。
   - `S.RegisterRows("cnStyle", builder)` 渲染上述 3 组选项。
3. 三语 `Locales/*.lua` 新增键：`SUBH_CN_STYLE`、`LABEL_LUNAR_ENABLED`、`LABEL_LUNAR_FESTIVAL`、`LABEL_LUNAR_YEAR_STYLE`、`LUNAR_YEAR_GANZHI`、`LUNAR_YEAR_ZODIAC`、`LABEL_LUNAR_GREGORIAN`。

## 四、验收清单（进游戏验证）

1. 只加载主插件：设置页无「中式风格计时」分组，日期仍为公历，面板无公历日期行。
2. 加载子插件：设置页「外观」上方出现「中式风格计时」，第一行为「使用中国传统计时法」+「显示农历」并列；第二行三项禁用。
3. 开启「显示农历」：日期文本变农历（如 2024-02-05 → 「甲辰年腊月廿六」）；勾选「日期不显示年份」后变「腊月廿六」。
4. 「传统纪年」切到生肖纪年 → 「辰龙年…」；切到共和国纪年 → 公历 1949 年显示「共和国元年…」、2026 年显示「共和国七十八年…」（1949 为元年，年数中文数字）；「显示传统节日/节气」开启后节日/节气替换月日，同日时节日优先；「显示公历日期」开启后下方居中显示公历。
5. 面板尺寸随公历日期行增高，不溢出、不遮挡。

## 五、版本四件套与同步

- 主插件 bump `v7-r002-b009`；子插件 bump `v7-r002-b003`；同步 TOC/CHANGELOG/README/对应开发计划。
- 主 README 现存不一致（`:31` 写 `v6-r001-b005`、`:9` 仍列中式计时为自身功能）一并修正。
- 2026-12-03 追加：子插件 `v7-r002-b005` 在「传统纪年」新增「共和国纪年」（公历年 1949 为元年，年数中文数字）；`v7-r002-b006` 把首年显示改为「共和国元年」，`v7-r002-b007` 将纪年逻辑抽为 `Modules/RepublicEra.lua`；`v7-r002-b008` 新增 `yearZhi` 地支字段并修复生肖纪年乱码，详见 `ADEv7.2-adeTimePanel_CNStyle-dev-plan.md` §十。
- `_temp/lunarDay.lua` 为独立 API，不改动本体；子插件模块为其拷贝（顶部/底部适配），需在注释中标注来源。

## 六、阶段划分

| 阶段 | 内容 | 验收 |
|---|---|---|
| L1 | 主插件预留：InitDB 4 键、Settings cnStyle 槽、Clock LunarText 调用 + gregorian FontString | 主插件独立运行无回归；接口存在但无行为 |
| L2 | 子插件 LunarDate 模块 + Core 注册 LunarText + cnStyle 设置行 + 三语 | 子插件加载后选项出现，日期可切农历 |
| L3 | 四件套同步、语法/运行时校验、进游戏清单 | 全量检索无遗漏 |

---

请确认：以上规划中，**公历日期行的锚点**（附加下左/右下方居中，阶段 2.3）与 **「显示农历」默认关闭** 是否符合预期。确认后我按 L1→L3 执行。
