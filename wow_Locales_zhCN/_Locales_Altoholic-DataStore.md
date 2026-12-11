# Altoholic / DataStore 套件本地化维护

> 类型：AddonFactory `SetLocale` 注册表型；Altoholic 9 模块、DataStore 8 模块，另含 1 个无落点的 DataStore_Talents。

## 机制

- 套件使用 **AddonFactory:SetLocale 注册表型**：`local L = AddonFactory:SetLocale(addonName, "zhCN")`。
- 每模块独立 `Locales/zhCN.lua`，由各自 `Locale.xml` 加载；均自带 zhCN 登记，清单无需改动。
- 套件版本头用旧式格式：`-- <模块名> <版本> (zhCN 汉化 / Ade)`，`zhcn_check_versions.py` 已兼容。

## <a id="altoholic"></a>Altoholic

- 镜像版本：9 个模块 `12.1.007`。
- 已用 `zhcn_diff_keys.py` 逐模块核对（如 `Altoholic_Options` 268=268、`Altoholic_Summary` 285=285），0 缺失、0 废弃。
- 17 个套件文件已同步至镜像各模块 `Locales/zhCN.lua`。
- 2026-11-30：`Altoholic_Characters` 的 zhCN 被覆盖 1 行（`Invalid tradeskill link` 由「无效的专业技能连结」变为「无效的技能连结」），已回同步主档；其余 17 个套件文件 EQUAL。

## <a id="datastore"></a>DataStore

- 镜像版本：8 个模块 `2026.10.14`，与语言文件版本头基线一致。
- 8 个模块（Achievements / Agenda / Containers / Currencies / Pets / Reputations / Spells / Stats）上游本就**无本地化机制**（纯数据层、无可翻译字符串），本项目不维护，属正常排除。
- `DataStore_Talents` 新版上游移除了该模块的本地化机制（无 `Locales/` 与 `Locale.xml`），项目文件 `Altoholic/DataStore_Talents_zhCN.lua` 保留备查，`zhcn_sync.py` 报 `NO_LOCALE`。
- 上游打包痕迹（旧镜像实测）：`DataStore_Talents` 目录内曾混有 `DataStore_Quests.*` 副本，两模块 enUS/zhCN 内容完全相同；若上游日后把 Talents 的 enUS 改成真正天赋文本，译文须拆开处理。
