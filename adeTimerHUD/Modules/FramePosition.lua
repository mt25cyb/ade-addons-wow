--[==[ adeTimerHUD / Modules/FramePosition.lua — 薄 shim（公共实现已下沉 ade_UIKit b053）

原 r061~r071 的统一拖动定位实现已提取为 ade_UIKit/Function/FramePosition.lua，
对外导出 OF.FramePosition.*（子表形式）。本文件只做命名空间转发，使既有
ns.FramePosition.* 调用点零改动；API 语义与坐标依据见公共模块文件头。

ade_UIKit 在本插件 TOC 中是硬依赖（## Dependencies），故本行加载时库已就绪。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local lib = GetBlizzOptionsFrame and GetBlizzOptionsFrame("ade_UIKit", true)
if not lib or not lib.FramePosition then return end

ns.FramePosition = lib.FramePosition
return ns.FramePosition
