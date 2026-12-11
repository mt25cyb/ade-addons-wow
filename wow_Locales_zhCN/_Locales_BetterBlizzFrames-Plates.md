# BetterBlizzFrames / BetterBlizzPlates 本地化维护

> 类型：A-② 官方收录 zhCN + 社区修正版对比裁决；基准：BBF v2.2.4b、BBP v2.2.6c。

## 机制

- 官方已自带**全量覆盖**的 zhCN：BBF **1948 键**、BBP **2212 键**，均与 enUS 键集合完全一致。
- 主档 = 官方 zhCN 全文 + 受控修正，脚本生成；键集合 / 键序 / 键名不动。
- 覆盖同步方式：整文件覆盖镜像 zhCN。

## <a id="betterblizzframes"></a>BetterBlizzFrames

- `BetterBlizzFrames_zhCN.lua`：零售 → 正式服 2 键 + 值内 Pandemic → 恶疾 + Forever 16 键。
- 当前 1948/1948，缺失 0、多余 0。

## <a id="betterblizzplates"></a>BetterBlizzPlates

- `BetterBlizzPlates_zhCN.lua`：值内 Pandemic → 恶疾 11 键 + Forever 6 键。
- 当前 2212/2212，缺失 0、多余 0。

## 对比裁决

- `_temp/_CN` 社区修正包为旧版本 v2.2.3c / v2.2.5c，仅改 zhCN.lua + 源码注入。
- 键级 diff：BBF 928 个译值不同（纯标点 394 + 实质 534）；BBP 519（47 + 472）。实质差异多数是排版风格（CN 半角紧贴 vs 官方全角规范），少数真实译法差异中官方版整体占优。
- 吸收的修正：
  - `Retail` →「正式服」（官方版曾错译「零售」，BBF 2 键）。
  - `Pandemic` →「恶疾」（Forever 服技能 spellID=427712，官方版保留英文，CN 版方向正确）。
  - `Forever` / `WoW Forever` / `WoW: Forever` →「“无限”」（用户提供启动器截图证实暴雪官方译名《魔兽世界》："无限"，"冒险永无止境"）。
- 刻意不改：`%1$s` / `%2$s` 位置参数（BBF `Tooltip_Icon_Tweaks_Move` 语序调换需要，koKR/deDE/zhTW 官方翻译同写法，客户端支持）；CN 版的源码注入（968 行中文更新公告）与去 Patreon 改动——超出翻译范畴，不采纳。

## 维护与校验

- 版本头首行必须严格为 `（基准 enUS <版本>）`，括号后直接闭括号，附加说明放次行；否则 check_versions 正则不识别。
- 此类「官方收录 zhCN + 修正」插件上游更新后会整体覆盖镜像 zhCN.lua；例行体检时 diff_keys 对照后**直接把修正重放**。
- 2026-11-30：官方 zhCN 被覆盖，BBF 重放 Forever 17 / 零售 2 / Pandemic 10，BBP 重放 Forever 8 / Pandemic 11，并补 BBP 两条新增长文本中的「无限」；双 0 缺失，值内残留 0，版本 MATCH。
- 工具链：sync / check_versions / diff_keys 三处登记。
