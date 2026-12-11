# 本地化通用踩坑

> 记录跨插件通用问题；插件特有的踩坑细节放在对应插件文档，本文只保留一句摘要和链接。

1. **插件更新 / 重装会抹掉镜像里的 zhCN**。游戏解压插件必然以原版文件覆盖镜像目录。对策：更新或重装后重跑 `_tools/zhcn_sync.py`，并用 `zhcn_check_versions.py` 确认版本基线。
2. **AceLocale 的 enUS 段不是完备基线**（VanasKoS）。未注册 key 会回退为 key 本身，zhCN 段里「enUS 没有」的 key 仍可能被源码引用，不能当废弃 key 删除。见 [`_Locales_VanasKoS.md`](_Locales_VanasKoS.md)。
3. **enUS 段的值可能是实际显示文本而非占位**（VanasKoS）。此时译「值」而非译 key；值内含 `|cFF..|r` 时保留色码。
4. **缺失标记要连标记行一起删**。`--[[Translation missing --]]` + 被注释的空译文是作者的缺失标记，补齐后残留会误导维护。
5. **注册表型 locale 的 Apply 会先 wipe 再铺英文基准**。凡在英文基准捕获之后声明的 key 不会进基准，必须由 zhCN 包自带，否则显示原始 key。
6. **转义形式不同 = 字符串不同**。enUS 用数字转义 `\124c`（即 `|c`）时，zhCN 按约定写常规 `|cFF..|r`；`\n` 与 `\\n` 经 Lua 解析后不相等。校验工具必须按 Lua 转义规则解析。
7. **不要从 zhTW 直转，也不要反向回填官方 zhCN**。官方/上游自带 zhCN 普遍不完整且有错；一律以 enUS 为基准自译，上游 zhCN 只作术语参考。
8. **落点文件名以插件实际为准**。TLDRMissions 是全小写 `Locales/zhcn.lua`，MinimalArchaeology 是首字母大写 `addon/locales/ZhCN.lua`；落点已登记在 `zhcn_sync.py` 的 `ADDONS`。
9. **命令词 / 宏名 / 方法名硬编码不可译**。命令处理器按字面匹配输入、宏名带 `-- DO NOT TRANSLATE` 标注，译了会「显示中文却输入不生效」。
10. **机翻基底必须全量复核**。Krowi 元成就子插件的原 zhCN 是机翻，除英文残留外部分译文语义有误；补齐后仍需逐条精修。
11. **比对工具必须吃下多行长括号字符串**。zhCN 常用 `L["KEY"] = [[多行译文]]`；`zhcn_diff_keys.py` 已在提取前折叠为单行。
12. **跨行赋值也要吃下**。`["KEY"] =\n "值"` 在逐行扫描里会漏；工具已把 `] =` 与值之间的换行并回一行，写语言文件时尽量 key/value 同行。
13. **A-① 必须同步登记加载清单**。新建语言文件后必须在 `.toc` 或 `Locale.xml` 追加加载行；文件存在但 TOC 不加载等于没做，插件重装后要重新登记。
14. **enUS 基准不一定在 enUS 文件里**。Fitter 的 enUS 是字符串清单表（`local strings = {...}`）；Questwise 是 enUS 只有 `setmetatable` 回退、真实 key 散在源码。使用 `enus_mode="list"` / `"scan"`。
15. **D 类字典 key 必须与 `SetText` 实收串逐字一致**。注意前导空格、拼接串、调试 `print` 串；动态串走 `PrefixRules`。见 [`_Locales_Patches.md`](_Locales_Patches.md)。
16. **清单表提取器不能截取表体**。`local strings = {...}(.*?)^}` 非贪婪截断会在表内有行首 `}` 时提前结束；改用全文抓字符串字面量 + 去注释行。
17. **D 类外挂补丁对 AceGUI/框架内文本覆盖不全时，升级为 E 类源码改造**。AceConfig/AceGUI 运行时构建的设置界面无法静态枚举劫持。见 [`_Locales_CompassHUD.md`](_Locales_CompassHUD.md)。
18. **包裹全局语言表引用前，先确认目标文件是否进入共享环境**。CompassHUD 的 `databroker.lua` 没有 `setfenv`，顶层 `L[...]` 会报 `attempt to index global 'L' (a nil value)`；不进环境的文件先 `local L = CompassHUDLocale`。
