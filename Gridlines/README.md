# Gridlines

基于 Alignment_Grids 的对齐网格插件，增加红色水平/垂直中心线。

- 版本：`1.1.2`
- 命令：`/Gridlines` 或 `/gline`
  - 无参数：显示/隐藏网格
  - `<数字>`：设置网格大小并显示，如 `/gline 64`、`/gline 128`（范围 2–512，默认 32）
  - `help`：显示帮助
- 网格线：白色半透明（1px）；中心线：红色（1, 0.15, 0.15, 0.9）、2px，分别位于屏幕水平/垂直正中
- 屏幕尺寸变化时自动重绘；线对象池复用，不重复创建
- 网格大小存入 `GRIDLINES_DB.scale`，重载后保留
- 无设置界面

## 1.1.1：可移动快捷组件

使用命令显示网格时，同步显示一个自绘小组件：
- 左侧深灰方块为拖动柄（可移动，位置存入 `GRIDLINES_DB.widget`）
- 四个浅灰按钮 `16×16` / `32×32` / `64×64` / `128×128`，点击即切换网格大小
- 隐藏网格时组件同步隐藏

## 1.1.2：修复组件无法拖动

`GridlinesWidget:StartMoving()` 报 "Frame is not movable" 并引发 Taint——根因是 `Widget.lua` 建窗时漏了 `SetMovable(true)`。已补，拖拽恢复正常。


## 首次 /gline 状态修复

`CreateFrame` 默认可见，导致首次 `/gline` 误判为已显示而走隐藏分支。已在 `EnsureFrame()` 创建后显式 `Hide()`；重载后第一次命令即正常显示网格与组件。

## 快捷操作组件调整

- 尺寸（含文字）缩小为原来的一半：197×20（原 394×40），文字高度 8px
- 初始位置改为屏幕左上角 `TOPLEFT, 8, -8`
- 层级固定在最高层：`TOOLTIP` strata + frameLevel 1000
- 修复位置无法保存：原 `SavePos()` 只存 x/y、恢复时硬编码 `BOTTOMLEFT`，锚点语义变化即错位；现保存完整锚点（point/relativeTo/relativePoint/x/y）并原样恢复
