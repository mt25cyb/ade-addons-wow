# TaxiCatalog 本地化维护

> 类型：E 类多语言表注入（`TABLE_INJECT`）；基准版本：1.3.7。

## 机制

- 插件自建 `STR = { DE, EN }` 双语表，直接内嵌在两个功能代码文件中；`STR` 只是该插件的表名，不是独立语言文件。
- `GetLang()` / `EffectiveLang()` 按 `GetLocale()` 或 `DB.lang` 选表。
- 用户已定：**不做整文件管理**，上游更新时只更新多语言字段与必要代码分支。

## 主档与落点

- `TaxiCatalog/TaxiCatalog_zhCN.lua`：版本头 + ZH 表 8 键 + `--@@` 行级补丁段。
- `TaxiCatalog/TaxiCatalog_Ace3_zhCN.lua`：版本头 + ZH 表 31 键，并给 EN/DE 表补 CHINESE 显示名 + `--@@` 补丁段。
- 代码分支改动也存主档：`GetLang` / `EffectiveLang` / 语言下拉 values 共 4 处，以 `--@@ patch/old/new/end` 注释段附在主档尾部；sync 从主档解析，主档是唯一权威。
- 安装：整块替换镜像文件中的多语言表定义（括号计数定位），再按 `--@@` 段重打行级补丁；`new` 已存在视为已打，幂等。

## 术语与保留项

- 飞行目标、仅可到达、收藏、最近目标、艾泽拉斯琉璃等按现有译法。
- 字体描边选项保留 `Outline` / `ThickOutline` 等引擎枚举词。

## 校验与变更

- 已模拟「上游重装」两次：破坏镜像侧后 sync 自动 INJECT 修复完整，复跑 EQUAL、Lua OK、版本 1.3.7 MATCH。
- 上游更新若改动多语言表增删键或分支代码，需人工把变化合并进主档，再重跑 sync。
