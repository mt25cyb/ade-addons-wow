# Questwise（已停止支持）

> 归档：2026-11-13。后续不再为 Questwise 做汉化。

## 停更原因

插件不符合使用需求，决定不再提供支持。

## 已移除产物

- 主档 `Questwise_zhCN.lua`。
- 镜像 `Locales/zhCN.lua` 与 TOC 登记行。
- 三脚本登记（sync / check_versions / diff_keys）。

## 遗留经验

- A-① 创建语言文件后必须同步登记加载清单，插件重装后要重新登记。
- `enus_mode="scan"` 型 enUS 基准：enUS 文件只有 `setmetatable` 回退、真实 key 散在源码 `L["..."]` 调用点时使用。
- `scan` 模式作为通用能力保留在 `zhcn_diff_keys.py`。
