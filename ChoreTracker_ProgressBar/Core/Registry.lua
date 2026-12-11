-- ChoreTracker_ProgressBar 1.0.0 · 共享命名空间与注册中心
-- 取父插件 AceAddon 表；写全局表 + 私有 ns（二者都可用）。
local addonName, ns = ...
local CT = LibStub('AceAddon-3.0'):GetAddon('ChoreTracker')
if not CT then error('ChoreTracker_ProgressBar: ChoreTracker 未加载，请检查 Dependencies 声明') end

local G = _G.ChoreTrackerProgressBarNS or {}
_G.ChoreTrackerProgressBarNS = G
G.Addon = CT
G.L = LibStub('AceLocale-3.0'):GetLocale('ChoreTracker_ProgressBar')
ns.Addon, ns.L = G.Addon, G.L
