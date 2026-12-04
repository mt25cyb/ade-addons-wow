-- adeMinimapPlus / Modules/ButtonGroup/Buttons.lua — 按钮组装配（消费 RingButton/ExtraButtonAPI）
-- 按钮组 = 收纳锚点（Collector 三杠）+ 额外按钮（自建按钮 Builtin/* 与外部扩展通过 API 注册）。
-- 自建按钮（宝库/好友）在自己模块里调用 ns.RegisterExtraButton；本文件只负责按 spec 创建/布局。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local BG = ns.ButtonGroup
BG.buttons = BG.buttons or {}

local function IsShown(key)
    local s = ns.db and ns.db.settings
    if not s then return false end
    local hidden = s.hideExtraBtns
    return not (hidden and hidden[key])
end

--- 按已注册 spec 创建/更新按钮；tooltip 走 spec.tooltip（内容由按钮提供，外观由 Tooltip.Template 负责）。
function BG.EnsureButtons()
    if not ns.db then return end
    for _, spec in ipairs(BG.SortedExtraSpecs()) do
        local btn = BG.buttons[spec.key]
        if not btn then
            btn = BG.CreateRingButton(spec.key, spec.atlas, spec.over, spec.down, spec.onClick)
            BG.buttons[spec.key] = btn
            if spec.tooltip then
                btn:SetScript("OnEnter", function(self)
                    if self._overAtlas then self._icon:SetAtlas(self._overAtlas) end
                    if ns.Collector and ns.Collector.GetFFD(self).freeMoveJustDragged then return end
                    spec.tooltip(self, GameTooltip)
                end)
                btn:SetScript("OnLeave", function(self)
                    if self._upAtlas then self._icon:SetAtlas(self._upAtlas) end
                    if ns.Tooltip then ns.Tooltip.Hide() end
                end)
            end
        end
        btn:SetShown(IsShown(spec.key))
    end
end

--- 按钮组数组：三杠收纳锚点是起点，其后为按 order 排序的额外按钮。
function BG.OrderedButtons()
    local s = ns.db and ns.db.settings
    local out = {}
    local C = ns.Collector
    if C and C.collectorToggle then
        local hidden = s and s.hideExtraBtns and s.hideExtraBtns.groupButton
        C.collectorToggle:SetShown(not hidden)
        if not hidden then out[#out + 1] = C.collectorToggle end
    end
    for _, spec in ipairs(BG.SortedExtraSpecs()) do
        local btn = BG.buttons[spec.key]
        if btn and btn:IsShown() then out[#out + 1] = btn end
    end
    return out
end

return BG
