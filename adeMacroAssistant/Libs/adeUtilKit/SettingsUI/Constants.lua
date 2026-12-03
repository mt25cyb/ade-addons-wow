-- adeUtilKit / SettingsUI/Constants.lua — 设置界面常量与共享状态。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local L = ns.L or {}

S.ROW_H = 28
S.SUBH_H = 26
S.NOTE_H = 32
S.SLIDER_H = 44
S.LEFT = 16
S.RIGHT = 16
S.WIN_W, S.WIN_H = 720, 600   -- v7 设置界面统一尺寸

-- 模块状态：Build() 时初始化 frame/scroll/content，BuildRows() 重置 rows。
S.frame, S.scroll, S.content = nil, nil, nil
S.rows = {}
S.built = false

local ROW_H, SUBH_H, NOTE_H = S.ROW_H, S.SUBH_H, S.NOTE_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
