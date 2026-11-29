# CHANGELOG

## v6-r007 - 2026-11-25

**对照 TextTools 重写开关：插件页与常规页的勾选框全部改用普通 Button + 存档取反 + 显式标记刷新（TextTools `Settings.lua:36-57,207,221` 同款），彻底移除不可靠的 CheckButton checked 机制；整行可点。**

## v6-r006 - 2026-11-25

**修复插件页勾选框无响应：勾选改为以存档状态取反并显式 `SetChecked`/`SetShown`，不再依赖无模板 CheckButton 的 `GetChecked()` 自动切换；常规页开关同步修正，插件行支持整行点击。**

## v6-r005 - 2026-11-25

**修复预设列表 `MakeButton` 参数错位导致的 `SetSize` 报错（再次中断刷新链、使插件页勾选回写不显示），并把分类页阴影控件移到描边下一行，消除按钮重叠与溢出；全仓复核 13 处 MakeButton 调用参数一致。**

## v6-r004 - 2026-11-25

**修复打开设置即报错并中断整轮刷新（`knob:Enable():SetAlpha()` 链式调用索引 nil）、插件页条目无名称且勾选无效（`row.addon` 未赋值、勾选语义反向、标记未同步）、预设页按钮溢出内容区；预设列表改双列排布。**

## v6-r003 - 2026-11-25

**需求方向更正：改为直接调整暴雪原生界面字体而不碰布局——新增 `FontCatalog.lua`/`FontEngine.lua` 按 12 类接管字体/字号/描边/阴影，支持插件排除、搜索、自定义 `.ttf` 与预设；重写 `Core.lua` 存档与 `Settings.lua` 五页窗口（常规/分类/插件/字体/预设），三语补齐文案；登录即应用已保存设置。**

## v6-r002 - 2026-11-25

**新增独立字体设置功能（不强依赖 ade_UIKit）：`/fp` 或 `/fontpack` 打开自绘窗口（字体列表/搜索/悬停预览、字号 8–36、描边、阴影、恢复默认、底部预览行），原生设置页提供打开按钮。`Libs\Util.lua`/`Libs\Callbacks.lua` 摘取 UIKit 无副作用公共函数挂私有 ns；`Core.lua` 新增独立存档 `ADEDB_FONTPACK.settings.*`、`ns.GetFont` 与基于 `LSM:SetGlobal` 的全局默认应用，战斗中延后、pcall 保护与失败回退；不改写其它插件字体对象。三语补齐设置文案，自有字体数量文档修正 18→21。**

## v6-r001-b001 - 2026-11-13

**移植至 ADE v6（首版）：v5-r001 全量直拷；版本规范/图标对齐 v6（`## Version: v6-r001-b001`、`assets\ade_128.tga` + `## IconTexture`）；自带 LSM（LibStub / CallbackHandler-1.0 / LibSharedMedia-3.0，取自 `z-ref_wow-addons-libs\LibSharedMedia-3.0`，MAJOR MINOR = 12000005，即 12.0.0 v5，与只读源逐字节一致）保证独立运行；`Libs\`/`Locales\` 目录大小写对齐仓库约定；注册逻辑、三语 Locales、素材全部保持不变。**
